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

pub const updateLastCampaignMissionId = @import("scoring.zig").campaignFlowScoringHelperBAbi;
pub const calcAverageCampaignScore = @import("scoring.zig").campaignFlowScoringDivAbi;
pub const advanceWarRoomOrVsAfterBattle = @import("scoring.zig").campaignFlowRestoreUiAndSettingsAbi;
pub const resetBattleUiDefaultsForMode = @import("scoring.zig").campaignFlowScoringTransitionAbi;
pub const countOptionsMenuItems = @import("scoring.zig").campaignFlowRouteStepAAbi;
pub const readOptionsMenuItemValue = @import("scoring.zig").campaignFlowRouteStepBAbi;
pub const writeOptionsMenuItemValue = @import("scoring.zig").campaignFlowRouteStepCAbi;
pub const closeOptionsMenuAndSync = @import("scoring.zig").campaignFlowKillProcCallbackAbi;
pub const isPlayerTeamAlive = @import("scoring.zig").campaignFlowCheckArmyAliveAbi;
pub const noopCampaignHook = @import("scoring.zig").campaignFlowRouteTailAAbi;
pub const setCampaignCursorBytes = @import("scoring.zig").campaignFlowRouteTailBAbi;
pub const findMovePathStepIndex = @import("scoring.zig").campaignFlowRouteMaskCheckAbi;
pub const recordCampaignMissionEntry = @import("scoring.zig").campaignFlowScoringHelperAAbi;
pub const advanceCampaignAfterBattle = @import("scoring.zig").campaignFlowBonusMapUnlockStepAbi;
pub const renderOptionsMenuSprites = @import("scoring.zig").campaignFlowBlendAndSpawnAnimAbi;
pub const handleOptionsMenuInput = @import("scoring.zig").campaignFlowPathPreviewStepAbi;
pub const recalcMovePathRemainingCost = @import("scoring.zig").campaignFlowRouteBoundsCheckAbi;
pub const pushMovePathStep = @import("scoring.zig").campaignFlowRouteStepEvalAbi;
pub const applyPathStepBufToMovePath = @import("scoring.zig").campaignFlowRouteDispatchEvalAbi;
