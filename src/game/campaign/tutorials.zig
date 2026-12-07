//! Lifted Advance Wars campaign/save unlock bitsets (`0x0201_F9A8`) and mission record accessors (`0x0201_F9F0`).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const scoring = @import("scoring.zig");
const world_map = @import("world_map.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const pathfinding = @import("../pathfinding.zig");

const save_flags = @import("save_flags.zig");



fn triggerBattleCmdIfCursorAt(comptime addr: u32, comptime xy: u32) void {
    if (!abi.enter(addr)) return;
    if (mem.readU32(types.addr.cursor_tile_x) == xy) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
        rt.r[0] = 1;
    } else {
        rt.r[0] = 0;
    }
    abi.retLr();
}

fn triggerBattleCmdIfCursorIn2(comptime addr: u32, comptime xy1: u32, comptime xy2: u32) void {
    if (!abi.enter(addr)) return;
    const cur = mem.readU32(types.addr.cursor_tile_x);
    if (cur == xy1 or cur == xy2) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
        rt.r[0] = 1;
    } else {
        rt.r[0] = 0;
    }
    abi.retLr();
}

fn triggerBattleCmdLatchBit(comptime addr: u32, comptime ptr_va: u32, comptime test_mask: u8, comptime keep_mask: u8, comptime set_mask: u8, comptime trigger_when_set: bool) void {
    if (!abi.enter(addr)) return;
    const p = mem.readU32(ptr_va);
    const cur = mem.readU8(p);
    const is_set = (cur & test_mask) != 0;
    if (is_set == trigger_when_set) {
        mem.writeU8(p, (cur & keep_mask) | set_mask);
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
    rt.r[0] = 0;
    abi.retLr();
}

fn triggerBattleCmdEntityFlag(comptime addr: u32, comptime mask: u8, comptime trigger_when_set: bool) void {
    if (!abi.enter(addr)) return;
    const ent = mem.readU32(types.addr.entity_table_ptr);
    const v = mem.readU8(ent +% 0xE2);
    if (((v & mask) != 0) == trigger_when_set) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
    rt.r[0] = 0;
    abi.retLr();
}

fn triggerBattleCmdByteEq(comptime addr: u32, comptime is_entity: bool, comptime off: u32, comptime val: u8) void {
    if (!abi.enter(addr)) return;
    const base = if (is_entity) mem.readU32(types.addr.entity_table_ptr) else types.addr.battle_ui_state;
    if (mem.readU8(base +% off) == val) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
    rt.r[0] = 0;
    abi.retLr();
}

/// Tutorial cursor trigger at `0x00050003` (`0x08036918`).
pub fn tutorialCursorTriggerStep1AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036918, 0x00050003); }
/// Tutorial cursor trigger at `0x00050006` (`0x0803693C`).
pub fn tutorialCursorTriggerStep1BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x0803693C, 0x00050006); }
/// Tutorial cursor trigger at `0x00030005` (`0x08036960`).
pub fn tutorialCursorTriggerStep2AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036960, 0x00030005); }
/// Tutorial cursor trigger at `0x00030008` or `0x00040007` (`0x08036984`).
pub fn tutorialCursorTriggerStep2BAbi() callconv(.c) void { triggerBattleCmdIfCursorIn2(0x08036984, 0x00030008, 0x00040007); }
/// Tutorial cursor trigger at `0x00050006` (`0x080369B0`).
pub fn tutorialCursorTriggerStep3AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080369B0, 0x00050006); }
/// Tutorial cursor trigger at `0x00050009` (`0x080369D4`).
pub fn tutorialCursorTriggerStep3BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080369D4, 0x00050009); }
/// Tutorial cursor trigger at `0x0004000A` (`0x08036A10`).
pub fn tutorialCursorTriggerStep4AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036A10, 0x0004000A); }
/// Tutorial cursor trigger at `0x0006000B` or `0x0007000A` (`0x08036A34`).
pub fn tutorialCursorTriggerStep4BAbi() callconv(.c) void { triggerBattleCmdIfCursorIn2(0x08036A34, 0x0006000B, 0x0007000A); }
/// Tutorial cursor trigger at `0x00050009` (`0x08036A60`).
pub fn tutorialCursorTriggerStep5AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036A60, 0x00050009); }
/// Tutorial cursor trigger at `0x00030003` (`0x08036A9C`).
pub fn tutorialCursorTriggerStep5BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036A9C, 0x00030003); }
/// Tutorial cursor trigger at `0x00030006` (`0x08036AC0`).
pub fn tutorialCursorTriggerStep6AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036AC0, 0x00030006); }
/// Tutorial cursor trigger at `0x00060003` (`0x08036AF0`).
pub fn tutorialCursorTriggerStep6BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036AF0, 0x00060003); }
/// Tutorial cursor trigger at `0x00060005` (`0x08036B14`).
pub fn tutorialCursorTriggerStep7AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036B14, 0x00060005); }
/// Tutorial cursor trigger at `0x00030001` (`0x08036B8C`).
pub fn tutorialCursorTriggerStep7BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036B8C, 0x00030001); }
/// Tutorial cursor trigger at `0x00030004` (`0x08036BB0`).
pub fn tutorialCursorTriggerStep8AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036BB0, 0x00030004); }
/// Tutorial cursor trigger at `0x00060001` (`0x08036BD4`).
pub fn tutorialCursorTriggerStep8BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036BD4, 0x00060001); }
/// Tutorial cursor trigger at `0x00060003` (`0x08036BF8`).
pub fn tutorialCursorTriggerStep9AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036BF8, 0x00060003); }
/// Tutorial cursor trigger at `0x00030004` (`0x08036C1C`).
pub fn tutorialCursorTriggerStep9BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036C1C, 0x00030004); }
/// Tutorial cursor trigger at `0x00060003` (`0x08036C40`).
pub fn tutorialCursorTriggerStep10AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036C40, 0x00060003); }
/// Tutorial cursor trigger at `0x00030003` (`0x08036CDC`).
pub fn tutorialCursorTriggerStep11AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036CDC, 0x00030003); }
/// Tutorial cursor trigger at `0x0004000A` (`0x08036D00`).
pub fn tutorialCursorTriggerStep11BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036D00, 0x0004000A); }
/// Tutorial cursor trigger at `0x00040005` (`0x08036D24`).
pub fn tutorialCursorTriggerStep12AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036D24, 0x00040005); }
/// Tutorial cursor trigger at `0x00040004` (`0x08036D48`).
pub fn tutorialCursorTriggerStep12BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036D48, 0x00040004); }
/// Tutorial cursor trigger at `0x00040006` (`0x08036D6C`).
pub fn tutorialCursorTriggerStep13AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036D6C, 0x00040006); }
/// Tutorial cursor trigger at `0x00040005` (`0x08036D90`).
pub fn tutorialCursorTriggerStep13BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036D90, 0x00040005); }
/// Tutorial cursor trigger at `0x00030003` (`0x08036DB4`).
pub fn tutorialCursorTriggerStep14AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036DB4, 0x00030003); }
/// Tutorial cursor trigger at `0x00020002` (`0x08036DD8`).
pub fn tutorialCursorTriggerStep14BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036DD8, 0x00020002); }
/// Tutorial cursor trigger at `0x00020005` (`0x08036DFC`).
pub fn tutorialCursorTriggerStep15AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036DFC, 0x00020005); }
/// Tutorial cursor trigger at `0x00030005` (`0x08036E20`).
pub fn tutorialCursorTriggerStep15BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036E20, 0x00030005); }
/// Tutorial cursor trigger at `0x00010002` (`0x08036E50`).
pub fn tutorialCursorTriggerStep16AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036E50, 0x00010002); }
/// Tutorial cursor trigger at `0x00010008` (`0x08036E74`).
pub fn tutorialCursorTriggerStep16BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036E74, 0x00010008); }
/// Tutorial cursor trigger at `0x00020001` (`0x08036E98`).
pub fn tutorialCursorTriggerStep17AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036E98, 0x00020001); }
/// Tutorial cursor trigger at `0x00020003` (`0x08036EBC`).
pub fn tutorialCursorTriggerStep17BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036EBC, 0x00020003); }
/// Tutorial cursor trigger at `0x00020003` (`0x08036EE0`).
pub fn tutorialCursorTriggerStep18AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036EE0, 0x00020003); }
/// Tutorial cursor trigger at `0x00020005` (`0x08036F04`).
pub fn tutorialCursorTriggerStep18BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036F04, 0x00020005); }
/// Tutorial cursor trigger at `0x00020005` (`0x08036F28`).
pub fn tutorialCursorTriggerStep19AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036F28, 0x00020005); }
/// Tutorial cursor trigger at `0x0002000B` (`0x08036F4C`).
pub fn tutorialCursorTriggerStep19BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036F4C, 0x0002000B); }
/// Tutorial cursor trigger at `0x0002000C` (`0x08036F70`).
pub fn tutorialCursorTriggerStep20AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036F70, 0x0002000C); }
/// Tutorial cursor trigger at `0x0008000C` (`0x08036F94`).
pub fn tutorialCursorTriggerStep20BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036F94, 0x0008000C); }
/// Tutorial cursor trigger at `0x00040001` (`0x08036FB8`).
pub fn tutorialCursorTriggerStep21AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036FB8, 0x00040001); }
/// Tutorial cursor trigger at `0x00030001` (`0x08036FDC`).
pub fn tutorialCursorTriggerStep21BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08036FDC, 0x00030001); }
/// Tutorial cursor trigger at `0x00030001` (`0x08037000`).
pub fn tutorialCursorTriggerStep22AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037000, 0x00030001); }
/// Tutorial cursor trigger at `0x00090001` (`0x08037024`).
pub fn tutorialCursorTriggerStep22BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037024, 0x00090001); }
/// Tutorial cursor trigger at `0x00030002` (`0x08037054`).
pub fn tutorialCursorTriggerStep23AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037054, 0x00030002); }
/// Tutorial cursor trigger at `0x00050006` or `0x00060005` (`0x08037078`).
pub fn tutorialCursorTriggerStep23BAbi() callconv(.c) void { triggerBattleCmdIfCursorIn2(0x08037078, 0x00050006, 0x00060005); }
/// Tutorial cursor trigger at `0x00060003` (`0x080370DC`).
pub fn tutorialCursorTriggerStep24BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080370DC, 0x00060003); }
/// Tutorial cursor trigger at `0x00020003` (`0x08037100`).
pub fn tutorialCursorTriggerStep25AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037100, 0x00020003); }
/// Tutorial cursor trigger at `0x00040004` (`0x080371F4`).
pub fn tutorialCursorTriggerStep25BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080371F4, 0x00040004); }
/// Tutorial cursor trigger at `0x00040005` (`0x08037224`).
pub fn tutorialCursorTriggerStep26AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037224, 0x00040005); }
/// Tutorial cursor trigger at `0x0002000B` (`0x08037308`).
pub fn tutorialCursorTriggerStep26BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037308, 0x0002000B); }
/// Tutorial cursor trigger at `0x00010006` (`0x0803732C`).
pub fn tutorialCursorTriggerStep27AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x0803732C, 0x00010006); }
/// Tutorial cursor trigger at `0x00010006` (`0x08037350`).
pub fn tutorialCursorTriggerStep27BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037350, 0x00010006); }
/// Tutorial cursor trigger at `0x00010009` (`0x08037374`).
pub fn tutorialCursorTriggerStep28AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037374, 0x00010009); }
/// Tutorial cursor trigger at `0x00040001` (`0x080373A4`).
pub fn tutorialCursorTriggerStep28BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080373A4, 0x00040001); }
/// Tutorial cursor trigger at `0x00080006` (`0x080373D4`).
pub fn tutorialCursorTriggerStep29AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080373D4, 0x00080006); }
/// Tutorial cursor trigger at `0x0008000A` (`0x080373F8`).
pub fn tutorialCursorTriggerStep29BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080373F8, 0x0008000A); }
/// Tutorial cursor trigger at `0x00070003` (`0x08037428`).
pub fn tutorialCursorTriggerStep30AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037428, 0x00070003); }
/// Tutorial cursor trigger at `0x00070005` (`0x0803744C`).
pub fn tutorialCursorTriggerStep30BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x0803744C, 0x00070005); }
/// Tutorial cursor trigger at `0x00070002` (`0x08037470`).
pub fn tutorialCursorTriggerStep31AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037470, 0x00070002); }
/// Tutorial cursor trigger at `0x00070005` (`0x08037494`).
pub fn tutorialCursorTriggerStep31BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037494, 0x00070005); }
/// Tutorial cursor trigger at `0x00070005` (`0x080374B8`).
pub fn tutorialCursorTriggerStep32AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080374B8, 0x00070005); }
/// Tutorial cursor trigger at `0x00040006` (`0x080374DC`).
pub fn tutorialCursorTriggerStep32BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080374DC, 0x00040006); }
/// Tutorial cursor trigger at `0x00030006` (`0x08037500`).
pub fn tutorialCursorTriggerStep33AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037500, 0x00030006); }
/// Tutorial cursor trigger at `0x00050006` (`0x08037524`).
pub fn tutorialCursorTriggerStep33BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037524, 0x00050006); }
/// Tutorial cursor trigger at `0x0008000A` (`0x08037554`).
pub fn tutorialCursorTriggerStep34AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037554, 0x0008000A); }
/// Tutorial cursor trigger at `0x00070004` (`0x08037584`).
pub fn tutorialCursorTriggerStep34BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037584, 0x00070004); }
/// Tutorial cursor trigger at `0x00070007` (`0x080375A8`).
pub fn tutorialCursorTriggerStep35AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080375A8, 0x00070007); }
/// Tutorial cursor trigger at `0x00020003` (`0x080375CC`).
pub fn tutorialCursorTriggerStep35BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080375CC, 0x00020003); }
/// Tutorial cursor trigger at `0x00020005` (`0x080375F0`).
pub fn tutorialCursorTriggerStep36AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x080375F0, 0x00020005); }
/// Tutorial cursor trigger at `0x00020007` or `0x00010008` (`0x08037630`).
pub fn tutorialCursorTriggerStep36BAbi() callconv(.c) void { triggerBattleCmdIfCursorIn2(0x08037630, 0x00020007, 0x00010008); }
/// Tutorial cursor trigger at `0x00070003` (`0x08037700`).
pub fn tutorialCursorTriggerStep37AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037700, 0x00070003); }
/// Tutorial cursor trigger at `0x00070004` (`0x08037724`).
pub fn tutorialCursorTriggerStep37BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037724, 0x00070004); }
/// Tutorial cursor trigger at `0x00070002` (`0x08037748`).
pub fn tutorialCursorTriggerStep38AAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037748, 0x00070002); }
/// Tutorial cursor trigger at `0x00060009` (`0x0803781C`).
pub fn tutorialCursorTriggerStep38BAbi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x0803781C, 0x00060009); }
/// Tutorial cursor trigger at `0x00060005` or `0x00060004`, returning 0 (`0x08036C64`).
pub fn tutorialCursorTriggerStep10BAbi() callconv(.c) void {
    if (!abi.enter(0x08036C64)) return;
    const cur = mem.readU32(types.addr.cursor_tile_x);
    if (cur == 0x00060005 or cur == 0x00060004) mem.writeU32(types.addr.battle_cmd_flag, 1);
    rt.r[0] = 0;
    abi.retLr();
}
/// Tutorial cursor trigger when packed cursor word == 2 (`0x08037614`).
pub fn tutorialCursorTriggerWord2Abi() callconv(.c) void { triggerBattleCmdIfCursorAt(0x08037614, 2); }
/// Tutorial latch `*(0x082B9600)` bit 0 (`0x0803765C`).
pub fn tutorialLatchSetA0Bit0Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x0803765C, 0x082B9600, 0x01, 0xFF, 0x01, false); }
/// Tutorial latch `*(0x082B9608)` bit 1 (`0x08037684`).
pub fn tutorialLatchSetB0Bit1Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x08037684, 0x082B9608, 0x02, 0xFF, 0x02, false); }
/// Tutorial latch `*(0x082B9608)` bit 2 (`0x080376AC`).
pub fn tutorialLatchSetB0Bit2Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x080376AC, 0x082B9608, 0x04, 0xFF, 0x04, false); }
/// Tutorial latch `*(0x082B9608)` bits `0xF8` (`0x080376D4`).
pub fn tutorialLatchSetB0MaskF8Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x080376D4, 0x082B9608, 0xF8, 0x07, 0x08, false); }
/// Tutorial latch `*(0x082B9604)` bit 0 when set (`0x0803776C`).
pub fn tutorialLatchSetA4Bit0Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x0803776C, 0x082B9604, 0x01, 0xFF, 0x01, true); }
/// Tutorial latch `*(0x082B9604)` bit 1 when set (`0x08037798`).
pub fn tutorialLatchSetA4Bit1Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x08037798, 0x082B9604, 0x02, 0xFF, 0x02, true); }
/// Tutorial latch `*(0x082B9604)` bits `0xFC` when set (`0x080377C4`).
pub fn tutorialLatchSetA4MaskFCAbi() callconv(.c) void { triggerBattleCmdLatchBit(0x080377C4, 0x082B9604, 0xFC, 0x03, 0x04, true); }
/// Tutorial latch `*(0x082B9608)` bit 0 (`0x080377F4`).
pub fn tutorialLatchSetB0Bit0Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x080377F4, 0x082B9608, 0x01, 0xFF, 0x01, false); }
/// Tutorial latch `*(0x082B9600)` bit 1 (`0x08037840`).
pub fn tutorialLatchSetA0Bit1Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x08037840, 0x082B9600, 0x02, 0xFF, 0x02, false); }
/// Tutorial latch `*(0x082B9600)` bit 2 (`0x08037868`).
pub fn tutorialLatchSetA0Bit2Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x08037868, 0x082B9600, 0x04, 0xFF, 0x04, false); }
/// Tutorial latch `*(0x082B9600)` bit 3 (`0x08037890`).
pub fn tutorialLatchSetA0Bit3Abi() callconv(.c) void { triggerBattleCmdLatchBit(0x08037890, 0x082B9600, 0x08, 0xFF, 0x08, false); }

pub fn tutorialCursorTriggerStep24AAbi() callconv(.c) void { triggerBattleCmdEntityFlag(0x080370B0, 0x01, false); }
pub fn tutorialPhaseStateStepAAbi() callconv(.c) void { triggerBattleCmdEntityFlag(0x0803799C, 0x40, true); }
pub fn tutorialPhaseStateStepHAbi() callconv(.c) void { triggerBattleCmdEntityFlag(0x08037AEC, 0x40, true); }
pub fn tutorialPhaseStateStepIAbi() callconv(.c) void { triggerBattleCmdEntityFlag(0x08037BC8, 0x40, true); }
pub fn tutorialPhaseStateStepJAbi() callconv(.c) void { triggerBattleCmdEntityFlag(0x08037C08, 0x40, true); }
pub fn tutorialPhaseStateStepKAbi() callconv(.c) void { triggerBattleCmdEntityFlag(0x08037CB8, 0x40, true); }

pub fn tutorialPhaseStateStepBAbi() callconv(.c) void { triggerBattleCmdByteEq(0x080379BC, true, 0x85, 4); }
pub fn tutorialPhaseStateStepCAbi() callconv(.c) void { triggerBattleCmdByteEq(0x080379D8, true, 0x85, 2); }
pub fn tutorialPhaseStateStepDAbi() callconv(.c) void { triggerBattleCmdByteEq(0x080379F4, true, 0x85, 1); }
pub fn tutorialPhaseStateStepEAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037A10, true, 0x85, 2); }
pub fn tutorialPhaseStateStepFAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037A54, true, 0x85, 1); }
pub fn tutorialPhaseStateStepGAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037A70, true, 0x85, 2); }
pub fn tutorialPhaseStateStepLAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037D08, true, 0x85, 2); }
pub fn tutorialPhaseStateStepMAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037D24, true, 0x85, 4); }

pub fn tutorialPhaseStateStepNAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037D40, false, 0x3F, 5); }
pub fn tutorialPhaseStateStepOAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037D5C, false, 0x3F, 3); }
pub fn tutorialPhaseStateStepPAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037D78, false, 0x40, 8); }
pub fn tutorialPhaseStateStepQAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037D94, false, 0x40, 6); }
pub fn tutorialCheckUnitListStateAbi() callconv(.c) void { triggerBattleCmdByteEq(0x08037DB0, false, 0x40, 9); }


fn hasArmy2UnitType(unit_type: u8) bool {
    const base = mem.readU32(types.addr.unit_list_ptr);
    var i: u32 = 1;
    while (i <= 63) : (i += 1) {
        const idx = i | 0x40;
        if (mem.readU8(base +% (idx *% 12)) == unit_type) return true;
    }
    return false;
}

/// Trigger `battle_cmd_flag = 1` if army 2 has no Infantry (`0x08036B44`).
pub fn tutorialCheckArmy2NoInfantryAbi() callconv(.c) void {
    if (!abi.enter(0x08036B44)) return;
    if (!hasArmy2UnitType(1)) mem.writeU32(types.addr.battle_cmd_flag, 1);
    abi.retLr();
}

/// Trigger `battle_cmd_flag = 1` if army 2 has no Battleship or Cruiser (`0x08037130`).
pub fn tutorialCheckArmy2NoNavalEscortAbi() callconv(.c) void {
    if (!abi.enter(0x08037130)) return;
    if (!hasArmy2UnitType(0x10) and !hasArmy2UnitType(0x11)) mem.writeU32(types.addr.battle_cmd_flag, 1);
    abi.retLr();
}

/// Trigger `battle_cmd_flag = 1` if army 2 has no Submarine (`0x080371AC`).
pub fn tutorialCheckArmy2NoSubmarineAbi() callconv(.c) void {
    if (!abi.enter(0x080371AC)) return;
    if (!hasArmy2UnitType(0x13)) mem.writeU32(types.addr.battle_cmd_flag, 1);
    abi.retLr();
}

/// Trigger `battle_cmd_flag = 1` and show CO Power prompt if army 1 CO Power is ready (`0x080378D8`).
pub fn tutorialCoPowerPromptTriggerAbi() callconv(.c) void {
    if (!abi.enter(0x080378D8)) return;
    const saved_lr = rt.r[14];
    if (co.isCoPowerReadyNative(1) != 0) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
        rt.r[0] = 0x082CAFEC;
        _ = abi.call(state.init.stateResolveAssetStringAbi, 0x080378F7);
        _ = abi.call(state.init.stateClearLockAndDecrementRefAbi, 0x080378FB);
        rt.r[0] = 1;
    } else {
        rt.r[0] = 0;
    }
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Show CO Power tutorial text and trigger `battle_cmd_flag = 1` if army 1 CO Power is ready (`0x08037918`).
pub fn tutorialCoPowerTextTriggerAbi() callconv(.c) void {
    if (!abi.enter(0x08037918)) return;
    const saved_lr = rt.r[14];
    if (co.isCoPowerReadyNative(1) != 0) {
        rt.r[0] = 0x082CAF8C;
        _ = abi.call(state.init.stateResolveAssetStringAbi, 0x0803792D);
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Trigger `battle_cmd_flag = 1` and query save flag `(1, 1)` if entity[2]+0x12 bit 0 is set (`0x08037950`).
pub fn tutorialCheckEntity2FlagBit0Abi() callconv(.c) void {
    if (!abi.enter(0x08037950)) return;
    const saved_lr = rt.r[14];
    const ent = mem.readU32(types.addr.entity_table_ptr);
    if ((mem.readU8(ent +% 0xE2) & 1) != 0) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
        rt.r[0] = 1;
        rt.r[1] = 1;
        _ = abi.call(world_map.campaignMissionFlagQueryPairAbi, 0x08037971);
    }
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Trigger `battle_cmd_flag = 1` if any of campaign missions 2, 3, 4 are not cleared (`0x08037B5C`).
pub fn tutorialCheckMissions234UnclearedAbi() callconv(.c) void {
    if (!abi.enter(0x08037B5C)) return;
    const saved_lr = rt.r[14];
    if (!isMissionClearedNative(2) or !isMissionClearedNative(3) or !isMissionClearedNative(4)) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    } else {
        mem.writeU32(types.addr.battle_cmd_flag, 0);
        rt.r[0] = 1;
    }
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

fn isMissionClearedNative(bit: u32) bool {
    const loc = save_flags.bitLocation(types.addr.save_flags, 0x1D, bit);
    return (mem.readU8(loc.addr) & loc.mask) != 0;
}

/// Evaluate campaign mission clear flags and update `battle_ui_state` unlock tiers (`0x08037DCC`).
pub fn refreshCampaignStageUnlocksNative() void {
    const ui_base = types.addr.battle_ui_state;
    const m0 = isMissionClearedNative(0);
    const m1 = isMissionClearedNative(1);
    mem.writeU8(ui_base +% 0x3F, if (m0) 5 else if (m1) 3 else 2);

    mem.writeU8(ui_base +% 0x40, 4);
    mem.writeU8(ui_base +% 0x36, 3);

    if (isMissionClearedNative(14) and isMissionClearedNative(15) and isMissionClearedNative(16) and isMissionClearedNative(17)) {
        mem.writeU8(ui_base +% 0x40, 8);
        mem.writeU8(ui_base +% 0x36, 3);
        rt.r[0] = 0x12;
        rt.r[1] = 1;
        _ = abi.call(world_map.campaignMissionFlagQueryPairAbi, 0x08037E57);
        return;
    }
    if (isMissionClearedNative(5)) {
        mem.writeU8(ui_base +% 0x40, 6);
        mem.writeU8(ui_base +% 0x36, 4);
        return;
    }
    if (isMissionClearedNative(6) and isMissionClearedNative(7) and isMissionClearedNative(8) and isMissionClearedNative(9)) {
        mem.writeU8(ui_base +% 0x40, 9);
        mem.writeU8(ui_base +% 0x36, 3);
    }
}
/// Evaluate campaign mission clear flags and update `battle_ui_state` unlock tiers (`0x08037DCC`).
pub fn refreshCampaignStageUnlocks() callconv(.c) void {
    if (!abi.enter(0x08037DCC)) return;
    const saved_lr = rt.r[14];
    refreshCampaignStageUnlocksNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Return 1 if `*(u16*)0x030031B8 == 0`, else 0 (`0x08037F28`).
pub fn tutorialCheckHalfword31B8ZeroAbi() callconv(.c) void {
    if (!abi.enter(0x08037F28)) return;
    rt.r[0] = if (mem.readU16(0x030031B8) == 0) 1 else 0;
    abi.retLr();
}

/// Trigger `battle_cmd_flag = 1` if `result_summary_buf[0] != 0` (`0x08037F3C`).
pub fn tutorialCheckResultSummaryBufAbi() callconv(.c) void {
    if (!abi.enter(0x08037F3C)) return;
    if (mem.readU8(types.addr.result_summary_buf) != 0) mem.writeU32(types.addr.battle_cmd_flag, 1);
    abi.retLr();
}

