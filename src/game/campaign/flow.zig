const rt = @import("runtime");
const abi = @import("../abi.zig");
const mem = @import("../mem.zig");
const types = @import("../types.zig");

/// Export move path `(x, y)` deltas into `path_step_buf`, terminated by `4` (`0x0803AAB8`).
pub fn exportMovePathToStepBufNative() void {
    const p = mem.readU32(0x082E_26D4);
    const len = mem.readI8(p +% 0x42);
    var i: i8 = 1;
    while (i <= len) : (i += 1) {
        const ui_idx: u32 = @intCast(i);
        const dx = mem.readI8(p +% 0x20 +% ui_idx) - mem.readI8(p +% 0x20 +% (ui_idx - 1));
        const dy = mem.readI8(p +% 0x2B +% ui_idx) - mem.readI8(p +% 0x2B +% (ui_idx - 1));
        const dir: u8 = if (dx < 0) 0 else if (dx > 0) 1 else if (dy < 0) 2 else 3;
        mem.writeU8(types.addr.path_step_buf +% (ui_idx - 1), dir);
    }
    mem.writeU8(types.addr.path_step_buf +% @as(u32, @intCast(i - 1)), 4);
}
/// Export move path deltas into `path_step_buf` (`0x0803AAB8`).
pub fn exportMovePathToStepBuf() callconv(.c) void {
    if (!abi.enter(0x0803AAB8)) return;
    exportMovePathToStepBufNative();
    abi.retLr();
}

/// Return 1 if all `(x, y)` steps in move path are distinct, else 0 (`0x0803ABE0`).
pub fn hasUniqueMovePathCoordsNative() u8 {
    const p = mem.readU32(0x082E_26D4);
    var i = mem.readI8(p +% 0x42);
    while (i > 0) : (i -= 1) {
        const xi = mem.readI8(p +% 0x20 +% @as(u32, @intCast(i)));
        const yi = mem.readI8(p +% 0x2B +% @as(u32, @intCast(i)));
        var j = i - 1;
        while (j >= 0) : (j -= 1) {
            if (mem.readI8(p +% 0x20 +% @as(u32, @intCast(j))) == xi and mem.readI8(p +% 0x2B +% @as(u32, @intCast(j))) == yi) {
                return 0;
            }
        }
    }
    return 1;
}
/// Return 1 if all steps in move path are distinct, else 0 (`0x0803ABE0`).
pub fn hasUniqueMovePathCoords() callconv(.c) void {
    if (!abi.enter(0x0803ABE0)) return;
    rt.r[0] = hasUniqueMovePathCoordsNative();
    abi.retLr();
}

pub const updateLastCampaignMissionId = @import("legacy_wrap.zig").func_0803A0A4;
pub const calcAverageCampaignScore = @import("legacy_wrap.zig").func_0803A0E8;
pub const advanceWarRoomOrVsAfterBattle = @import("legacy_wrap.zig").func_0803A244;
pub const resetBattleUiDefaultsForMode = @import("legacy_wrap.zig").func_0803A270;
pub const countOptionsMenuItems = @import("legacy_wrap.zig").func_0803A2E8;
pub const readOptionsMenuItemValue = @import("legacy_wrap.zig").func_0803A318;
pub const writeOptionsMenuItemValue = @import("legacy_wrap.zig").func_0803A354;
pub const closeOptionsMenuAndSync = @import("legacy_wrap.zig").func_0803A61C;
pub const isPlayerTeamAlive = @import("legacy_wrap.zig").func_0803A664;
pub const noopCampaignHook = @import("legacy_wrap.zig").func_0803A6B4;
pub const setCampaignCursorBytes = @import("legacy_wrap.zig").func_0803A6B8;
pub const findMovePathStepIndex = @import("legacy_wrap.zig").func_0803A948;
pub const recordCampaignMissionEntry = @import("legacy_wrap.zig").func_0803A00C;
pub const advanceCampaignAfterBattle = @import("legacy_wrap.zig").func_0803A140;
pub const renderOptionsMenuSprites = @import("legacy_wrap.zig").func_0803A38C;
pub const handleOptionsMenuInput = @import("legacy_wrap.zig").func_0803A4DC;
pub const recalcMovePathRemainingCost = @import("legacy_wrap.zig").func_0803A6C8;
pub const pushMovePathStep = @import("legacy_wrap.zig").func_0803A828;
pub const applyPathStepBufToMovePath = @import("legacy_wrap.zig").func_0803A9B8;
