//! Barrel facade for `ai` submodules under `src/game/ai/`.

pub const scoring = @import("ai/scoring.zig");
pub const actions = @import("ai/actions.zig");
pub const turn = @import("ai/turn.zig");

test {
    _ = scoring;
    _ = actions;
    _ = turn;
}
