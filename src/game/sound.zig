//! Lifted m4a (MusicPlayer2000) track parameter handlers and audio driver entry wrappers.

const std = @import("std");
const rt = @import("runtime");
const save_flash = @import("save_flash.zig");
const dispatch = @import("dispatch.zig");
const math = @import("math.zig");
const legacy_clusters = @import("legacy_clusters.zig");
const bios = @import("bios.zig");
const lz77 = @import("lz77.zig");
const abi = @import("abi.zig");
const campaign = @import("campaign.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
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
    if (!abi.call(campaign.scoring.campaignSaveAudioCueAndProcAbi, 0x0803DAF5)) return;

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

pub fn fadeOutBgmAndSpawnProc() callconv(.c) void {
    if (!abi.enter(0x0803D988)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0803D9A8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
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
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803D9AC);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(forwardChannelCountAbi, 0x0803D99B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803D9B0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803D9A3)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn isBgmFadeProcActive() callconv(.c) void {
    if (!abi.enter(0x0803D9B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0803D9CC);
            if (!proc.allocProcSlotCall(0x0803D9BD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn restartPendingBgm() callconv(.c) void {
    if (!abi.enter(0x0803D9D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0803D9F0);
            rt.r[0] = abi.read32(0x0803D9F4);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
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
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(switchBgmAndSyncVolume, 0x0803D9ED)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn resumePendingBgm() callconv(.c) void {
    if (!abi.enter(0x0803D9F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0803DA10);
            rt.r[0] = abi.read32(0x0803DA14);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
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
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(triggerOrDeferBgmAbi, 0x0803DA0D)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn playBgmOrSpawnWait() callconv(.c) void {
    if (!abi.enter(0x0803D830)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[4] = abi.read32(0x0803D878);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(playTrackEntryAbi, 0x0803D84B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803D87C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.allocProcSlotCall(0x0803D85D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803D871)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn switchBgmAndSyncVolume() callconv(.c) void {
    if (!abi.enter(0x0803D8C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[6] = abi.read32(0x0803D908);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803D90C);
            if (!proc.killProcByCallbackCall(0x0803D8E1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 16);
            if (!abi.call(playTrackEntryAbi, 0x0803D8E7)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803D910);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(0x0803D914);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803D918);
            rt.r[1] = abi.read32(0x0803D91C);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            if (!abi.call(m4aPlyTrackUpdateAbi, 0x0803D903)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}








pub fn m4aMPlayFadeOutAllAbi() callconv(.c) void {
    if (!abi.enter(0x080781B4)) return;
    abi.fetches(9);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[12] = rt.r[0];
    abi.setRegNz(&rt.r[1], rt.r[1] << 24);
    abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
    abi.setRegNz(&rt.r[7], rt.r[2] << 24);
    rt.cpuSub(null, rt.r[6], 0xB2, true);
    legacy_clusters.clusterBattleSceneAudioStep(if (!rt.CPU_C or rt.CPU_Z) 3 else 2);
}

pub fn m4aSongNumStartAbi() callconv(.c) void {
    if (!abi.enter(0x08078728)) return;
    m4aSongNumStartHelper(0);
}

pub fn m4aSoundMainLoopAbi() callconv(.c) void {
    if (!abi.enter(0x080788B8)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 0x4;
    rt.r[0] = abi.read32(0x08078918);
    rt.r[2] = abi.read32(rt.r[0] +% 0x0);
    rt.r[1] = abi.read32(rt.r[2] +% 0x0);
    rt.r[3] = abi.read32(0x0807891C);
    rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
    rt.cpuSub(null, rt.r[0], 0x1, true);
    m4aSongNumStartHelper(if (rt.CPU_C and !rt.CPU_Z) 15 else 10);
}

pub fn m4aSongNumStopAbi() callconv(.c) void {
    if (!abi.enter(0x08078934)) return;
    m4aSongNumStopHelper(0);
}

pub fn m4aSongNumContinueAbi() callconv(.c) void {
    if (!abi.enter(0x08078970)) return;
    abi.fetches(9);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.copyRegFlags(&rt.r[7], rt.r[0]);
    abi.copyRegFlags(&rt.r[6], rt.r[1]);
    abi.setRegNz(&rt.r[2], rt.r[2] << 24);
    abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
    rt.cpuSub(null, rt.r[4], 0x0, true);
    m4aSongNumStartHelper(if (rt.CPU_Z) 24 else 16);
}

pub fn m4aSoundClearAbi() callconv(.c) void {
    if (!abi.enter(0x08077EB0)) return;
    abi.fetches(8);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
    rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
    rt.r[1] = abi.read8(rt.r[5] +% 0x0);
    abi.setRegNz(&rt.r[0], 0x80);
    rt.updateNz(rt.r[0] & rt.r[1]);
    if (rt.CPU_Z) {
        legacy_clusters.clusterHwBgSync(11); return;
    }
    legacy_clusters.clusterHwBgSync(10); return;
}

pub fn m4aMPlayImmInitAbi() callconv(.c) void {
    if (!abi.enter(0x08078424)) return;
    abi.fetches(8);
    legacy_clusters.pushRegs(&.{ 4, 5, 14 });
    rt.r[0] = abi.read32(0x08078448);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (rt.CPU_Z) {
        legacy_clusters.clusterProcOverlayStep(6); return;
    }
    legacy_clusters.clusterProcOverlayStep(3); return;
}

pub fn m4aMPlayTrackStartAbi() callconv(.c) void {
    if (!abi.enter(0x08078A9C)) return;
    abi.fetches(8);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
    rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
    rt.r[1] = abi.read32(rt.r[6] +% 0x34);
    rt.r[0] = abi.read32(0x08078AD8);
    rt.cpuSub(null, rt.r[1], rt.r[0], true);
    if (!rt.CPU_Z) {
        legacy_clusters.clusterProcFadeStep(9); return;
    }
    legacy_clusters.clusterProcFadeStep(8); return;
}

pub fn m4aMPlayStartAbi() callconv(.c) void {
    if (!abi.enter(0x08078258)) return;
    legacy_clusters.clusterM4aMPlayStartStep(0);
}

pub fn m4aMPlayPitchControlAbi() callconv(.c) void {
    if (!abi.enter(0x080784E0)) return;
    legacy_clusters.clusterM4aPitchStep(0);
}

pub fn m4aMPlayTempoControlAbi() callconv(.c) void {
    if (!abi.enter(0x08078630)) return;
    legacy_clusters.clusterM4aTempoStep(0);
}

pub fn m4aSongNumStartOrChangeAbi() callconv(.c) void {
    if (!abi.enter(0x080787CC)) return;
    abi.fetches(10);
    legacy_clusters.pushRegs(&.{ 4, 5, 14 });
    rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
    rt.r[0] = abi.read32(0x08078858);
    rt.r[5] = abi.read32(rt.r[0] +% 0x0);
    rt.r[1] = abi.read32(rt.r[5] +% 0x0);
    rt.r[0] = abi.read32(0x0807885C);
    rt.cpuSub(null, rt.r[1], rt.r[0], true);
    if (!rt.CPU_Z) {
        legacy_clusters.clusterM4aMPlayStartStep(6); return;
    }
    legacy_clusters.clusterM4aMPlayStartStep(5); return;
}

pub fn m4aMPlayTrackStepAbi() callconv(.c) void {
    if (!abi.enter(0x080789E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0x34);
            rt.r[0] = abi.read32(0x08078A98);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            abi.fetches(24);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x34, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[5] +% 0x4, rt.r[1]);
            abi.write32(rt.r[5] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            abi.write32(rt.r[5] +% 0x30, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[7] +% 0x2);
            abi.write8(rt.r[5] +% 0x9, @truncate(rt.r[0]));
            abi.write32(rt.r[5] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.write16(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x22, @truncate(rt.r[1]));
            abi.write16(rt.r[5] +% 0x24, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = abi.read32(rt.r[5] +% 0x2C);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.r[8] = rt.r[6];
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[7] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(m4aSoundClearAbi, 0x08078A37)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x3);
            if (!abi.call(m4aSongNumStartOrChangeAbi, 0x08078A8B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08078A98);
            abi.write32(rt.r[5] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(m4aSoundClearAbi, 0x08078A6D)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[4] +% 0x40, rt.r[0]);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 6;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn m4aTrackStopAbi() callconv(.c) void {
    if (!abi.enter(0x08078ADC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read16(rt.r[6] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[6] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x26, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08078B24);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write16(rt.r[6] +% 0x28, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.write16(rt.r[6] +% 0x26, @truncate(rt.r[2]));
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(m4aSoundClearAbi, 0x08078B17)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            rt.r[7] = abi.read16(rt.r[6] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 2);
            abi.write8(rt.r[4] +% 0x13, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 1;
        },
        13 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn m4aChnKillAbi() callconv(.c) void {
    if (!abi.enter(0x08078B5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[2] +% 0x13);
            rt.r[1] = abi.read8(rt.r[2] +% 0x12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 5);
            rt.r[4] = abi.read8(rt.r[2] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 7);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[1], 0x15);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.r[1] = abi.read8(rt.r[2] +% 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xC);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0xA);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 8));
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[1]));
            continue :blk 6;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 8);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 8);
            abi.write8(rt.r[2] +% 0x11, @truncate(rt.r[0]));
            continue :blk 2;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x7F);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn m4aPlySetBufAbi() callconv(.c) void {
    if (!abi.enter(0x08078C10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[12] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x14, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 7;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x82, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x15, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x3B, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(36);
            rt.r[3] = abi.read32(0x08078CB0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x08078CB4);
            abi.setRegNz(&rt.r[2], 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 4));
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.armAsr(rt.r[6], rt.r[0] & 0xFF));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 4));
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[1] & 0xFF));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x82);
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[12] = rt.r[1];
            continue :blk 7;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08078C44);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x3B);
            continue :blk 9;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn m4aPlyFineAbi() callconv(.c) void {
    if (!abi.enter(0x08079340)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read32(rt.r[6] +% 0x34);
            rt.r[0] = abi.read32(0x080793B0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[9] = rt.r[8];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080793B0);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            abi.write8(rt.r[4] +% 0x17, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(m4aPlyEndAbi, 0x08079393)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn m4aPlyGotoAbi() callconv(.c) void {
    if (!abi.enter(0x080793B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read32(rt.r[6] +% 0x34);
            rt.r[0] = abi.read32(0x08079424);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[9] = rt.r[8];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08079424);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            abi.write8(rt.r[4] +% 0x19, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(m4aPlyEndAbi, 0x08079407)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn m4aPlyPattAbi() callconv(.c) void {
    if (!abi.enter(0x08079428)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x40);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[2]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[0]);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x11, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[1] = abi.read32(0x08079458);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080794A4 => { continue :blk 20; },
                0x080794A8 => continue :blk 3,
                0x080794B0 => continue :blk 4,
                0x080794B8 => continue :blk 5,
                0x080794C2 => continue :blk 6,
                0x080794D0 => continue :blk 7,
                0x080794DE => continue :blk 8,
                0x080794E6 => continue :blk 9,
                0x080794EE => continue :blk 10,
                0x080794F6 => continue :blk 11,
                0x080794FE => continue :blk 12,
                0x08079506 => continue :blk 13,
                0x0807950E => continue :blk 14,
                0x0807951C => continue :blk 15,
                0x0807952A => continue :blk 16,
                0x08079538 => continue :blk 17,
                0x08079546 => continue :blk 18,
                0x08079554 => continue :blk 19,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 21;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        8 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        9 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        10 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        11 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        12 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 27;
        },
        13 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 28;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 29;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 30;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 31;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 32;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 33;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 34;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            continue :blk 34;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08079570);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(math.callViaR2, 0x0807956D)) return;
            continue :blk 35;
        },
        24 => {
            abi.fetches(3);
            continue :blk 34;
        },
        25 => {
            abi.fetches(3);
            continue :blk 34;
        },
        26 => {
            abi.fetches(3);
            continue :blk 34;
        },
        27 => {
            abi.fetches(3);
            continue :blk 34;
        },
        28 => {
            abi.fetches(3);
            continue :blk 34;
        },
        29 => {
            abi.fetches(3);
            continue :blk 34;
        },
        30 => {
            abi.fetches(3);
            continue :blk 34;
        },
        31 => {
            abi.fetches(3);
            continue :blk 34;
        },
        32 => {
            abi.fetches(3);
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            continue :blk 34;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[0]);
            continue :blk 21;
        },
        35 => {
            abi.fetches(3);
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn m4aSoundMixChannelsAbi() callconv(.c) void {
    if (!abi.enter(0x08077D4A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[3] = rt.r[10];
            rt.r[4] = rt.r[11];
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x40);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x19);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 12;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.r[1] = abi.read8(rt.r[5] +% 0x7);
            continue :blk 15;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x40, rt.r[2]);
            rt.cpuSub(null, rt.r[1], 0xBD, true);
            if (!rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.write32(rt.r[7] +% 0x4, rt.r[0]);
            continue :blk 20;
        },
        14 => {
            abi.fetches(5);
            abi.write32(rt.r[7] +% 0x4, rt.r[4]);
            rt.r[0] = abi.read16(rt.r[7] +% 0x22);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x96, true);
            continue :blk 21;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if (!rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(3);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[1]));
            continue :blk 15;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(3);
            continue :blk 4;
        },
        19 => {
            abi.fetches(8);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[3]);
            rt.r[11] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08077EAC);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            legacy_clusters.popRegsSeq(&.{ 0, 1, 2, 3, 4, 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[10] = rt.r[2];
            rt.r[11] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 3 });
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            abi.write16(rt.r[7] +% 0x22, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x96, true);
            if (!rt.CPU_C) {
                continue :blk 29;
            }
            continue :blk 30;
        },
        22 => {
            abi.fetches(10);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xCF, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(m4aSoundClearStepAbi, 0x08077D2F)) return;
            continue :blk 31;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xB0, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        24 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 2;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[5] +% 0x1A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (!rt.CPU_N) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        27 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 38;
        },
        28 => {
            abi.fetches(3);
            rt.r[15] = rt.r[3]; rt.recompReturn(rt.r[3]); return;
        },
        29 => {
            abi.fetches(4);
            rt.r[2] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            continue :blk 39;
        },
        30 => {
            abi.fetches(3);
            continue :blk 40;
        },
        31 => {
            abi.fetches(3);
            continue :blk 3;
        },
        32 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB1, true);
            abi.write8(rt.r[7] +% 0xA, @truncate(rt.r[0]));
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[3] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = abi.read32(rt.r[3] +% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(m4aSoundClearStepAbi, 0x08077D4B)) return;
            continue :blk 0;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08077EA4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x80, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            continue :blk 3;
        },
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            continue :blk 41;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[1], true);
            continue :blk 41;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(dispatchAudioHelper1Abi, 0x08077CD9)) return;
            continue :blk 43;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(dispatchAudioHelper2Abi, 0x08077CED)) return;
            continue :blk 44;
        },
        39 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        40 => {
            abi.fetches(6);
            rt.r[6] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        41 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read8(rt.r[5] +% 0x16);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 47;
        },
        42 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x10, @truncate(rt.r[0]));
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 48;
        },
        43 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        44 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[5] +% 0xF, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write8(rt.r[5] +% 0x13, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x16);
            abi.write8(rt.r[5] +% 0x19, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x6, true);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 3;
        },
        45 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xF);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 49;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 50;
        },
        47 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x16, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[5] +% 0x18);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        48 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 43;
        },
        49 => {
            abi.fetches(7);
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(m4aChnKillAbi, 0x08077E05)) return;
            continue :blk 53;
        },
        50 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 20;
        },
        51 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xC);
            continue :blk 54;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 54;
        },
        53 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        55 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        56 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            continue :blk 46;
        },
        57 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(dispatchAudioHelper1Abi, 0x08077E19)) return;
            continue :blk 59;
        },
        58 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        59 => {
            abi.fetches(3);
            continue :blk 62;
        },
        60 => {
            abi.fetches(4);
            if (!abi.call(m4aSoundModeAbi, 0x08077E2D)) return;
            continue :blk 63;
        },
        61 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 64;
        },
        62 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 56;
        },
        63 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 65;
        },
        64 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            if (!rt.CPU_N) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        65 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 61;
        },
        66 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 67;
        },
        67 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        68 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(m4aSoundClearStepAbi, 0x08077E5F)) return;
            continue :blk 70;
        },
        69 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            if (!abi.call(m4aMPlayFadeOutAllAbi, 0x08077E75)) return;
            continue :blk 71;
        },
        70 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 62;
        },
        71 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 62;
        },
        else => unreachable,
    }
}

pub fn m4aSoundInitAbi() callconv(.c) void {
    if (!abi.enter(0x08077F24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = rt.r[8];
            rt.r[5] = rt.r[9];
            rt.r[6] = rt.r[10];
            rt.r[7] = rt.r[11];
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7 });
            rt.r[13] -%= 0x18;
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[1] = abi.read32(0x0807811C);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[1] = abi.read32(0x08078120);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[5] +% 0x4, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(rt.r[5] +% 0x40);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x24, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.updateNz(rt.r[0] & rt.r[2]);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x5, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x5);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[2]);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.r[9] = rt.r[4];
            rt.r[3] = abi.read8(rt.r[5] +% 0x5);
            continue :blk 9;
        },
        5 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[5] +% 0x40, rt.r[3]);
            continue :blk 1;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read8(rt.r[6] +% 0x9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1D);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[5] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[5] +% 0x4, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 6;
        },
        11 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[9] = rt.r[1];
            rt.r[6] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.updateNz(rt.r[0] & rt.r[2]);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[4] = abi.read32(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            rt.r[3] = abi.read8(rt.r[4] +% 0x6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            continue :blk 22;
        },
        18 => {
            abi.fetches(10);
            rt.r[13] +%= 0x18;
            legacy_clusters.popRegsSeq(&.{ 0, 1, 2, 3, 4, 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[10] = rt.r[2];
            rt.r[11] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[6] +% 0x3);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            continue :blk 18;
        },
        21 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 6);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xC0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            continue :blk 9;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(dispatchAudioHelper1Abi, 0x0807806B)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x13);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 26;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[4] +% 0x30, rt.r[1]);
            rt.r[3] = abi.read32(rt.r[5] +% 0x20);
            abi.write32(rt.r[4] +% 0x34, rt.r[3]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        32 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        33 => {
            abi.fetches(3);
            abi.write32(rt.r[3] +% 0x30, rt.r[4]);
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            abi.write32(rt.r[5] +% 0x20, rt.r[4]);
            abi.write32(rt.r[4] +% 0x2C, rt.r[5]);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1B);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[6] = abi.read8(rt.r[4] +% 0x13);
            rt.r[7] = abi.read32(rt.r[4] +% 0x2C);
            continue :blk 42;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x13);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 45;
        },
        38 => {
            abi.fetches(3);
            continue :blk 18;
        },
        39 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 26;
            }
            continue :blk 46;
        },
        40 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(m4aCgbOscZeroAbi, 0x0807808B)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(m4aChnKillAbi, 0x08078093)) return;
            continue :blk 47;
        },
        42 => {
            abi.fetches(3);
            rt.r[8] = rt.r[4];
            continue :blk 37;
        },
        43 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(rt.r[4] +% 0x2C);
            continue :blk 42;
        },
        44 => {
            abi.fetches(3);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 37;
            }
            continue :blk 48;
        },
        45 => {
            abi.fetches(5);
            rt.r[4] = rt.r[8];
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 26;
        },
        46 => {
            abi.fetches(3);
            continue :blk 18;
        },
        47 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            abi.write32(rt.r[4] +% 0x10, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[4] +% 0x13, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[4] +% 0x14, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[7] = abi.read32(rt.r[6] +% 0x4);
            abi.write32(rt.r[4] +% 0x24, rt.r[7]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x8);
            abi.write32(rt.r[4] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            if (!abi.call(m4aSoundModeAbi, 0x080780B9)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        49 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            if (!rt.CPU_N) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        50 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 42;
        },
        51 => {
            abi.fetches(3);
            if (!rt.CPU_C) {
                continue :blk 37;
            }
            continue :blk 42;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 53;
        },
        53 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        54 => {
            abi.fetches(9);
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x2);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[6] +% 0x3);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        55 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(m4aMPlayFadeOutAllAbi, 0x080780FD)) return;
            continue :blk 58;
        },
        56 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x70);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x8);
            continue :blk 59;
        },
        58 => {
            abi.fetches(9);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        59 => {
            abi.fetches(10);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[1]));
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.r[3] = abi.read32(rt.r[3] +% 0x30);
            if (!abi.call(m4aSoundClearStepAbi, 0x080780F1)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(3);
            continue :blk 58;
        },
        else => unreachable,
    }
}

pub fn m4aSoundMainAbi() callconv(.c) void {
    if (!abi.enter(0x08077C5E)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 0, 14 });
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            legacy_clusters.popRegsSeq(&.{ 0 });
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7 });
            rt.r[4] = rt.r[8];
            rt.r[5] = rt.r[9];
            rt.r[6] = rt.r[10];
            rt.r[7] = rt.r[11];
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[0] +% 0x3C);
            if (!abi.call(m4aSoundClearStepAbi, 0x08077C6D)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08077EA8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(m4aTrackStopAbi, 0x08077C91)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08077EAC);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            legacy_clusters.popRegsSeq(&.{ 0, 1, 2, 3, 4, 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[10] = rt.r[2];
            rt.r[11] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 3 });
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[7] +% 0x22);
            rt.r[1] = abi.read16(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[15] = rt.r[3]; rt.recompReturn(rt.r[3]); return;
        },
        8 => {
            abi.fetches(5);
            abi.write16(rt.r[7] +% 0x22, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x96, true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[2] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[6] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xF);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(7);
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(m4aChnKillAbi, 0x08077E05)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 5;
        },
        18 => {
            abi.fetches(3);
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[3]);
            rt.r[11] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        22 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        24 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            continue :blk 14;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 15;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(dispatchAudioHelper1Abi, 0x08077CD9)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(dispatchAudioHelper2Abi, 0x08077CED)) return;
            continue :blk 38;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(dispatchAudioHelper1Abi, 0x08077E19)) return;
            continue :blk 41;
        },
        33 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.write32(rt.r[7] +% 0x4, rt.r[0]);
            continue :blk 5;
        },
        35 => {
            abi.fetches(5);
            abi.write32(rt.r[7] +% 0x4, rt.r[4]);
            rt.r[0] = abi.read16(rt.r[7] +% 0x22);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x96, true);
            continue :blk 8;
        },
        36 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x10, @truncate(rt.r[0]));
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 44;
        },
        37 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 23;
        },
        38 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[5] +% 0xF, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write8(rt.r[5] +% 0x13, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x16);
            abi.write8(rt.r[5] +% 0x19, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x6, true);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 31;
        },
        39 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x40);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        40 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x19);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        41 => {
            abi.fetches(3);
            continue :blk 49;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(m4aSoundModeAbi, 0x08077E2D)) return;
            continue :blk 50;
        },
        43 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 51;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 37;
        },
        45 => {
            abi.fetches(4);
            rt.r[1] = abi.read8(rt.r[5] +% 0x7);
            continue :blk 52;
        },
        46 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x40, rt.r[2]);
            rt.cpuSub(null, rt.r[1], 0xBD, true);
            if (!rt.CPU_C) {
                continue :blk 52;
            }
            continue :blk 53;
        },
        47 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 54;
        },
        48 => {
            abi.fetches(4);
            rt.r[3] = rt.r[10];
            rt.r[4] = rt.r[11];
            continue :blk 21;
        },
        49 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 55;
        },
        51 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            if (!rt.CPU_N) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if (!rt.CPU_C) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        53 => {
            abi.fetches(3);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[1]));
            continue :blk 52;
        },
        54 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        55 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 43;
        },
        56 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 57;
        },
        57 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        58 => {
            abi.fetches(10);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xCF, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(m4aSoundClearStepAbi, 0x08077D2F)) return;
            continue :blk 64;
        },
        59 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xB0, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        60 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 48;
        },
        61 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[5] +% 0x1A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (!rt.CPU_N) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        62 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(m4aSoundClearStepAbi, 0x08077E5F)) return;
            continue :blk 69;
        },
        63 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            if (!abi.call(m4aMPlayFadeOutAllAbi, 0x08077E75)) return;
            continue :blk 70;
        },
        64 => {
            abi.fetches(3);
            continue :blk 31;
        },
        65 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB1, true);
            abi.write8(rt.r[7] +% 0xA, @truncate(rt.r[0]));
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[3] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = abi.read32(rt.r[3] +% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(m4aSoundClearStepAbi, 0x08077D4B)) return;
            continue :blk 71;
        },
        66 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08077EA4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x80, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            continue :blk 31;
        },
        67 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            continue :blk 72;
        },
        68 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[1], true);
            continue :blk 72;
        },
        69 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 49;
        },
        70 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 49;
        },
        71 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 73;
        },
        72 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read8(rt.r[5] +% 0x16);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 74;
        },
        73 => {
            abi.fetches(3);
            continue :blk 31;
        },
        74 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x16, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[5] +% 0x18);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        75 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xC);
            continue :blk 77;
        },
        76 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 77;
        },
        77 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 48;
        },
        else => unreachable,
    }
}

pub fn m4aPlyStepTracksAbi() callconv(.c) void {
    if (!abi.enter(0x08078D70)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            rt.r[0] = abi.read32(0x08078D90);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.write8(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[4] = abi.read32(rt.r[0] +% 0x1C);
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[6] = rt.r[9];
            rt.r[4] = rt.r[8];
            rt.cpuSub(null, rt.r[6], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08078DF4);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078DF8);
            rt.r[2] = abi.read32(0x08078DFC);
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 4;
        },
        11 => {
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
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 19;
        },
        15 => {
            abi.fetches(3);
            continue :blk 20;
        },
        16 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08078DDC);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078DE0);
            rt.r[2] = abi.read32(0x08078DE4);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            continue :blk 20;
        },
        18 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08078E14);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078E18);
            rt.r[2] = abi.read32(0x08078E1C);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            continue :blk 19;
        },
        19 => {
            abi.fetches(12);
            abi.write32(rt.r[13] +% 0x14, rt.r[2]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08078E7C);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078E80);
            rt.r[2] = abi.read32(0x08078E84);
            continue :blk 14;
        },
        21 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[3]);
            if (!abi.call(m4aPlyLfodlSetAbi, 0x08078E6B)) return;
            continue :blk 27;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(m4aPlyModSetAbi, 0x08078F57)) return;
            continue :blk 28;
        },
        25 => {
            abi.fetches(15);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        29 => {
            abi.fetches(3);
            continue :blk 35;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 36;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0xB);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        34 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 7;
        },
        35 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        36 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0xFC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x7);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        38 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[4] +% 0xB);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 48;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        41 => {
            abi.fetches(11);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        43 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 57;
        },
        44 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 58;
        },
        45 => {
            abi.fetches(13);
            rt.r[2] = abi.read8(rt.r[4] +% 0xC);
            rt.r[1] = abi.read8(rt.r[4] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 59;
        },
        46 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 47;
        },
        47 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(m4aPlyLfodlSetAbi, 0x08078FB5)) return;
            continue :blk 60;
        },
        48 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 31;
        },
        49 => {
            abi.fetches(3);
            continue :blk 61;
        },
        50 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1F);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 33;
        },
        51 => {
            abi.fetches(3);
            continue :blk 61;
        },
        52 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        53 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x40);
            continue :blk 54;
        },
        54 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            continue :blk 64;
        },
        55 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 65;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        57 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0807915C);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & ~rt.r[2]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        58 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[4] +% 0x7);
            abi.write32(rt.r[13] +% 0x18, rt.r[2]);
            continue :blk 38;
        },
        59 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 35;
        },
        60 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        61 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        62 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08078EE0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x24);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.write32(rt.r[4] +% 0x28, rt.r[2]);
            continue :blk 63;
        },
        63 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        64 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0x40);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        65 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080790C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        66 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 78;
        },
        67 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 78;
        },
        68 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08079160);
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 79;
        },
        69 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x80);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 80;
        },
        70 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 81;
            }
            continue :blk 45;
        },
        71 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        72 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            continue :blk 64;
        },
        73 => {
            abi.fetches(6);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[2]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            continue :blk 64;
        },
        74 => {
            abi.fetches(3);
            continue :blk 84;
        },
        75 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[2]));
            continue :blk 38;
        },
        76 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[1] = abi.read32(0x080790C8);
            continue :blk 85;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 86;
        },
        78 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x21, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 43;
        },
        79 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1A);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            continue :blk 34;
        },
        80 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 87;
        },
        81 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[4] +% 0x7);
            continue :blk 88;
        },
        82 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x19);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            continue :blk 88;
        },
        83 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 90;
            }
            continue :blk 89;
        },
        84 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 91;
            }
            continue :blk 92;
        },
        85 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 56;
        },
        86 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(0x080790E8);
            continue :blk 85;
        },
        87 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        88 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[0]));
            continue :blk 38;
        },
        89 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[2] = abi.read8(rt.r[4] +% 0x19);
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 93;
            }
            continue :blk 91;
        },
        90 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[4] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 94;
            }
            continue :blk 84;
        },
        91 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 95;
        },
        92 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0xA);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 97;
        },
        93 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            continue :blk 88;
        },
        94 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[4] +% 0x4);
            continue :blk 88;
        },
        95 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xFC);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 45;
        },
        96 => {
            abi.fetches(11);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 98;
        },
        97 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[4] +% 0x5);
            abi.write32(rt.r[13] +% 0x18, rt.r[2]);
            continue :blk 38;
        },
        98 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            continue :blk 82;
        },
        else => unreachable,
    }
}

pub fn m4aSoundVSyncOnAbi() callconv(.c) void {
    if (!abi.enter(0x08077C50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08077EAC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x34);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[0] +% 0x34, rt.r[3]);
            m4aSoundMainAbi(); return;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn m4aCgbOscZeroAbi() callconv(.c) void {
    if (!abi.enter(0x08078164)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[1] +% 0x16, @truncate(rt.r[2]));
            abi.write8(rt.r[1] +% 0x1A, @truncate(rt.r[2]));
            rt.r[2] = abi.read8(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xC);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayAllStopAbi() callconv(.c) void {
    if (!abi.enter(0x08078180)) return;
    abi.fetches(7);
    rt.r[2] = abi.read32(rt.r[1] +% 0x40);
    rt.cpuAdd(&rt.r[3], rt.r[2], 0x1, true);
    abi.write32(rt.r[1] +% 0x40, rt.r[3]);
    rt.r[3] = abi.read8(rt.r[2] +% 0x0);
    rt.recompReturn(rt.r[14]); return;
}

pub fn m4aMPlayAllContinueAbi() callconv(.c) void {
    if (!abi.enter(0x0807818C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[12] = rt.r[14];
            if (!abi.call(m4aMPlayAllStopAbi, 0x08078193)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.write8(rt.r[1] +% 0x19, @truncate(rt.r[3]));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            dispatch.awre_cpu_bx(rt.r[12]); return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(m4aCgbOscZeroAbi, 0x0807819D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn m4aSoundVSyncCheckAbi() callconv(.c) void {
    if (!abi.enter(0x080781A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[12] = rt.r[14];
            if (!abi.call(m4aMPlayAllStopAbi, 0x080781A7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.write8(rt.r[1] +% 0x17, @truncate(rt.r[3]));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            dispatch.awre_cpu_bx(rt.r[12]); return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(m4aCgbOscZeroAbi, 0x080781B1)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayStopAbi() callconv(.c) void {
    if (!abi.enter(0x0807821C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(rt.r[2] +% 0x34);
            rt.r[0] = abi.read32(0x08078230);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.r[1] = abi.read32(0x08078234);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayOpenAbi() callconv(.c) void {
    if (!abi.enter(0x08078238)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[3] = abi.read32(rt.r[2] +% 0x34);
            rt.r[0] = abi.read32(0x08078254);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.write16(rt.r[2] +% 0x26, @truncate(rt.r[1]));
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x28, @truncate(rt.r[0]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn m4aPlyEndAbi() callconv(.c) void {
    if (!abi.enter(0x08079320)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1A, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x16, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xC);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn m4aPlyPendAbi() callconv(.c) void {
    if (!abi.enter(0x080794A4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[2]));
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

pub fn m4aSoundModeAbi() callconv(.c) void {
    if (!abi.enter(0x08077EF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            rt.r[1] = abi.read8(rt.r[4] +% 0x12);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x80);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            rt.r[0] = abi.read8(rt.r[5] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x7F);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            rt.r[0] = abi.read8(rt.r[5] +% 0x11);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x3, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayFadeOutTemporarilyAbi() callconv(.c) void {
    if (!abi.enter(0x080783BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = abi.read32(0x080783E8);
            rt.r[1] = abi.read32(0x080783EC);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 13);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(m4aMPlayTrackStartAbi, 0x080783E3)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayFadeInAbi() callconv(.c) void {
    if (!abi.enter(0x080783F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = abi.read32(0x0807841C);
            rt.r[1] = abi.read32(0x08078420);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 13);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(m4aMPlayStopAbi, 0x08078417)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayVolumeControlAbi() callconv(.c) void {
    if (!abi.enter(0x0807845C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08078480);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            rt.r[5] = abi.read32(0x08078484);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(m4aMPlayStopAbi, 0x08078473)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xC, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn m4aPlyNoteStopAbi() callconv(.c) void {
    if (!abi.enter(0x080791B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[3] = abi.read32(rt.r[2] +% 0x34);
            rt.r[0] = abi.read32(0x080791D8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[1]));
            rt.r[4] = abi.read16(rt.r[2] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn m4aSoundVSyncAbi() callconv(.c) void {
    if (!abi.enter(0x08077C04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08077EA8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08077EAC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[0] +% 0xB);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x08077C48);
            rt.r[1] = abi.read32(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            if (!rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08077C4C);
            abi.write32(rt.r[2] +% 0x8, rt.r[1]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08077C4C);
            abi.write32(rt.r[2] +% 0x14, rt.r[1]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[1]));
            abi.write16(rt.r[2] +% 0x16, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xB6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[1]));
            abi.write16(rt.r[2] +% 0x16, @truncate(rt.r[1]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn m4aCgbSoundAbi() callconv(.c) void {
    if (!abi.enter(0x08078124)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5 });
            rt.r[2] = abi.read32(rt.r[1] +% 0x40);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.r[3] = abi.read8(rt.r[1] +% 0x5);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[1] +% 0x40, rt.r[2]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[1] +% 0x20);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x83);
            abi.setRegNz(&rt.r[5], 0x40);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            rt.recompReturn(rt.r[14]); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.updateNz(rt.r[2] & rt.r[4]);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.updateNz(rt.r[2] & rt.r[5]);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[1] +% 0x34);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x11);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayContinueAbi() callconv(.c) void {
    if (!abi.enter(0x0807831C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = abi.read32(0x08078348);
            rt.r[1] = abi.read32(0x0807834C);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 13);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[1] +% 0x4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(m4aMPlayTrackStepAbi, 0x08078345)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(m4aMPlayTrackStepAbi, 0x08078365)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayFadeOutAbi() callconv(.c) void {
    if (!abi.enter(0x08078368)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = abi.read32(0x08078394);
            rt.r[1] = abi.read32(0x08078398);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 13);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[1] +% 0x4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(m4aMPlayTrackStepAbi, 0x08078391)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(m4aMPlayTrackStepAbi, 0x080783AD)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(m4aMPlayStopAbi, 0x080783B9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn m4aMPlayPanpotControlAbi() callconv(.c) void {
    if (!abi.enter(0x08078498)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[5] = abi.read8(rt.r[0] +% 0x8);
            rt.r[4] = abi.read32(rt.r[0] +% 0x2C);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x80);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(dispatchAudioHelper2Abi, 0x080784BF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[4] +% 0xF, @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% 0x13, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[0], 0x16);
            abi.write8(rt.r[4] +% 0x19, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn m4aSongNumStartOrContinueAbi() callconv(.c) void {
    if (!abi.enter(0x08078864)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x080788B0);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read32(0x080788B4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0xC);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[6] +% 0x1C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080788B4);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(rt.r[6] +% 0x2C);
            if (!abi.call(math.callViaR1, 0x0807889D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn m4aPlyModSetAbi() callconv(.c) void {
    if (!abi.enter(0x08078CB8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08078CE4);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            continue :blk 11;
        },
        7 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08078CDC);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08078CF0);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x80);
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x08078D04);
            continue :blk 5;
        },
        12 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn m4aPlyLfodlSetAbi() callconv(.c) void {
    if (!abi.enter(0x08078D08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
            rt.r[3] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if (!rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            rt.r[2] = abi.read8(rt.r[1] +% 0x3);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 4);
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x3);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 4);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0xF);
            continue :blk 7;
        },
        9 => {
            abi.fetches(16);
            rt.r[2] = abi.read8(rt.r[1] +% 0x6);
            rt.r[3] = abi.read8(rt.r[1] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write8(rt.r[1] +% 0x19, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x1C);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn m4aPlyTrackUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x080791DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[6], rt.r[2] << 16);
            rt.r[3] = abi.read32(rt.r[4] +% 0x34);
            rt.r[0] = abi.read32(0x08079240);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[6], rt.r[6] >> 18);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[12] = rt.r[0];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08079240);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(6);
            abi.write8(rt.r[1] +% 0x13, @truncate(rt.r[6]));
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn m4aPlyFadeStepAbi() callconv(.c) void {
    if (!abi.enter(0x08079244)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            rt.r[3] = abi.read32(rt.r[4] +% 0x34);
            rt.r[0] = abi.read32(0x080792B4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x8);
            rt.r[3] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[8] = rt.r[0];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080792B4);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x50, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[7]));
            abi.write8(rt.r[3] +% 0xD, @truncate(rt.r[6]));
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn m4aPlyVolPanUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x080792B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 24);
            rt.r[3] = abi.read32(rt.r[4] +% 0x34);
            rt.r[0] = abi.read32(0x0807931C);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[12] = rt.r[0];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807931C);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(6);
            abi.write8(rt.r[1] +% 0x15, @truncate(rt.r[6]));
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn m4aSoundClearStepAbi() callconv(.c) void { legacy_clusters.bxRegLegacy(0x08077EA0, 3); }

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



fn m4aSongNumStartHelper(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.copyRegFlags(&rt.r[2], rt.r[0]);
            rt.r[0] = abi.read32(0x080787A8);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x080787AC);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[4] +% 0x10, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xC6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.copyRegFlags(&rt.r[1], rt.r[5]);
            if (!math.divSigned32Call(0x08078753)) return;
            abi.fetches(10);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080787B0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.r[1] = abi.read32(0x080787B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080787B8);
            if (!math.divSigned32Call(0x08078763)) return;
            abi.fetches(8);
            abi.copyRegFlags(&rt.r[1], rt.r[0]);
            abi.write32(rt.r[4] +% 0x14, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            if (!math.divSigned32Call(0x0807876F)) return;
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            rt.r[0] = abi.read32(0x080787BC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[4] = abi.read32(0x080787C0);
            rt.r[0] = abi.read32(0x080787C4);
            abi.copyRegFlags(&rt.r[1], rt.r[5]);
            if (!math.divSigned32Call(0x08078783)) return;
            abi.fetches(6);
            legacy_clusters.negNzcv(0, rt.r[0]);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(m4aSongNumStopAbi, 0x0807878B)) return;
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080787C8);
            while (true) {
                abi.fetches(5);
                rt.r[0] = abi.read8(rt.r[1] +% 0x0);
                rt.cpuSub(null, rt.r[0], 0x9F, true);
                if (!rt.CPU_Z) break;
            }
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080787C8);
            while (true) {
                abi.fetches(5);
                rt.r[0] = abi.read8(rt.r[1] +% 0x0);
                rt.cpuSub(null, rt.r[0], 0x9F, true);
                if (rt.CPU_Z) break;
            }
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080787BC);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popReturnTo(0);
        },
        10 => {
            abi.fetches(12);
            abi.copyRegFlags(&rt.r[0], rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08078920);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 18);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                abi.fetches(4);
                rt.r[0] = abi.read32(0x08078924);
                abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            }
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08078928);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                abi.fetches(4);
                rt.r[0] = abi.read32(0x08078924);
                abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            }
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0807892C);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            abi.copyRegFlags(&rt.r[1], rt.r[3]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xD4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read32(0x08078930);
            rt.r[0] = rt.r[13];
            if (!abi.call(bios.cpuSetAbi, 0x08078911)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.r[13] +%= 0x4;
            legacy_clusters.popReturnTo(0);
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x10, true);
            if (rt.CPU_C and !rt.CPU_Z) {
                abi.fetches(3);
                abi.setRegNz(&rt.r[4], 0x10);
            }
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080789DC);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x080789E0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.copyRegFlags(&rt.r[0], rt.r[7]);
            if (!abi.call(dispatchAudioHelper2Abi, 0x0807899B)) return;
            abi.fetches(9);
            abi.write32(rt.r[7] +% 0x2C, rt.r[6]);
            abi.write8(rt.r[7] +% 0x8, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.write32(rt.r[7] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                abi.fetches(3);
                abi.setRegNz(&rt.r[1], 0x0);
                while (true) {
                    abi.fetches(9);
                    abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
                    rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
                    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
                    abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
                    rt.cpuAdd(&rt.r[6], rt.r[6], 0x50, true);
                    rt.cpuSub(null, rt.r[4], 0x0, true);
                    if (rt.CPU_Z) break;
                }
            }
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            m4aSongNumStopHelper(if (rt.CPU_Z) 4 else 3);
        },
        24 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popReturnTo(0);
        },
        else => unreachable,
    }
}


fn m4aSongNumStopHelper(start_block: u32) void {
    switch (start_block) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x08078964);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x08078968);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                abi.fetches(15);
                rt.r[0] = abi.read32(0x0807896C);
                abi.setRegNz(&rt.r[4], 0xB6);
                abi.setRegNz(&rt.r[4], rt.r[4] << 8);
                abi.copyRegFlags(&rt.r[1], rt.r[4]);
                abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
                rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
                abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
                rt.r[0] = abi.read8(rt.r[2] +% 0x4);
                abi.setRegNz(&rt.r[0], 0x0);
                abi.write8(rt.r[2] +% 0x4, @truncate(rt.r[0]));
                abi.copyRegFlags(&rt.r[0], rt.r[3]);
                rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
                abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            }
            abi.fetches(5);
            rt.r[4] = abi.popReg();
            legacy_clusters.popReturnTo(0);
        },
        3 => {
            abi.fetches(7);
            abi.write32(rt.r[7] +% 0x38, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            abi.write32(rt.r[7] +% 0x3C, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            abi.fetches(8);
            abi.write32(rt.r[5] +% 0x24, rt.r[7]);
            rt.r[0] = abi.read32(0x080789E4);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read32(0x080789E0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            m4aSongNumStartHelper(24);
        },
        4 => {
            abi.fetches(8);
            abi.write32(rt.r[5] +% 0x24, rt.r[7]);
            rt.r[0] = abi.read32(0x080789E4);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read32(0x080789E0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            m4aSongNumStartHelper(24);
        },
        else => unreachable,
    }
}







