//! Lifted Link Cable, CO Cutscenes & Post-AI UI (`0x08069749..0x0806DFFF`).

const rt = @import("runtime");
const clusters = @import("clusters.zig");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const battle = @import("battle.zig");
const scene_bg = @import("battle/scene_bg.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const co = @import("co.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hw = @import("hw.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const menu = @import("menu.zig");
const proc = @import("proc.zig");
const save_flash = @import("save_flash.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");










pub fn linkSioIndirectDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x08069FB4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r5 = rt.r[0];
    const r6 = rt.r[1];
    var r2 = rt.r[2];
    const r3 = rt.r[3] & 0xFF;
    const r7 = abi.read32(rt.r[13] +% 0x14) & 0xFF;
    var r4 = rt.r[4];

    const needs_reset = blk: {
        if (abi.read8(r5 +% 0x18) != 0) break :blk true;
        if (abi.read8(r5 +% 0x1E) == 0) break :blk true;
        if (abi.read8(r5 +% 0x4A) != 0) break :blk true;
        abi.write32(r5 +% 0x20, r6);
        r2 = (r2 +% 0xF) & (~@as(u32, 0xF));
        const r1 = r2 +% (@as(u32, @bitCast(@as(i32, -0x10))) -% 0xF0);
        if (r1 > abi.read32(0x08069FF8)) break :blk true;
        break :blk false;
    };
    if (needs_reset) {
        rt.r[0] = r5;
        if (!abi.call(hw.resetSioRegistersAbi, 0x08069FF5)) return;
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popRegsSeq(&.{ 0 });
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
        return;
    }

    abi.write32(r5 +% 0x24, r6 +% r2);
    const r1_s = r7 << 24;
    const r0_idx = @as(u32, @bitCast(@as(i32, @bitCast(r1_s +% (0x80 << 19))) >> 24));
    if (r0_idx <= 8) {
        const tbl_entry = abi.read32(abi.read32(0x0806A01C) +% (r0_idx << 2));
        const r1_asr: u32 = @bitCast(@as(i32, @bitCast(r1_s)) >> 24);
        switch (tbl_entry & ~@as(u32, 1)) {
            0x0806A044 => {
                r4 = (r3 << 3) | (0x3 -% r1_asr);
            },
            0x0806A04E => {
                r4 = r3 | 0x38;
            },
            0x0806A054 => {
                r4 = (r3 << 3) | (r1_asr -% 0x1);
            },
            else => {
                rt.r[0] = tbl_entry;
                rt.r[2] = r1_s;
                rt.r[3] = r3;
                rt.r[4] = r4;
                rt.r[5] = r5;
                rt.r[6] = r6;
                rt.r[7] = r7;
                dispatch.awre_cpu_bx(tbl_entry | 1);
                return;
            },
        }
    }

    r4 &= 0x3F;
    const neg7f: u32 = @bitCast(@as(i32, -0x7F));
    abi.write8(r5 +% 0x1C, @truncate((r4 << 1) | neg7f));
    abi.write8(r5 +% 0x18, 0xD0);
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkInputSyncResetAndSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806DCBC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });

    var r6: u32 = 0x7;
    var r5: u32 = 0x54;
    const step_x: u32 = 0x20;
    const step_y: u32 = @bitCast(@as(i32, -8));
    const r8_ptr = abi.read32(0x0806DDA8);
    const r7_base: u32 = 0xC0 << 7;

    var r4: i32 = 0;
    while (r4 <= 6) : (r4 += 1) {
        const idx: u32 = @intCast(r4);
        rt.r[0] = abi.read32(0x0806DDAC);
        rt.r[1] = 0x3;
        if (!proc.spawnProcCall(0x0806DCE9)) return;
        const p = rt.r[0];
        const obj = abi.read32(r8_ptr);
        abi.write32(obj +% 0x58 +% (idx << 2), p);
        abi.write8(p +% 0x46, 0);
        abi.write16(p +% 0x28, @truncate(r6));
        abi.write16(p +% 0x38, @truncate(r5));
        r6 +%= step_x;
        r5 +%= step_y;
        abi.write16(p +% 0x24, @truncate(@as(u32, @intCast(6 - r4))));
        const idx2 = idx << 1;
        abi.write16(p +% 0x3E, @truncate(r7_base +% abi.read16(abi.read32(0x0806DDB0) +% idx2)));
        abi.write16(p +% 0x40, @truncate(r7_base +% abi.read16(abi.read32(0x0806DDB4) +% idx2)));
        abi.write8(p +% 0x4B, @truncate(abi.read16(abi.read32(0x0806DDB8) +% idx2)));
        abi.write8(p +% 0x48, abi.read8(obj +% 0x88 +% idx));
        abi.write32(p +% 0x4C, abi.read32(abi.read32(0x0806DDBC) +% (idx << 2)));
        abi.write8(p +% 0x47, abi.read8(abi.read32(0x0806DDC0) +% idx));
    }

    const r1 = abi.read32(r8_ptr);
    if (abi.read8(r1 +% 0x24) == 1) {
        const slot = abi.read32(r1 +% 0x70) +% 0x4B;
        abi.write8(slot, abi.read8(slot) -% 1);
    }
    const obj2 = abi.read32(r8_ptr);
    const p68 = abi.read32(obj2 +% 0x68);
    abi.write8(p68 +% 0x4B, @truncate((abi.read8(obj2 +% 0x16) -% abi.read8(obj2 +% 0x15)) +% 2));
    rt.r[0] = 0x7;
    rt.r[1] = 0xF0 << 1;
    rt.r[2] = 0xF;
    if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806DD97)) return;
    if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806DD9B)) return;

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkSioHandshakeResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A088)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r3 = rt.r[0];
    const sio_state = abi.read8(r3 +% 0x18);

    var do_e0 = (sio_state == 0xE0);
    if (!do_e0 and (sio_state == 0xE7 or sio_state == 0xE8)) {
        const r5 = abi.read8(r3 +% 0x1E);
        var r4: u32 = 3;
        while (r4 != 0) : (r4 -= 1) {
            const r2 = abi.read16(abi.read32(0x0806A15C) +% (r4 << 1));
            if (((r5 >> @intCast(r4)) & 0x1) != 0 and r2 != abi.read32(r3 +% 0x4)) {
                rt.r[0] = r3;
                if (!scene_bg.call643CF(hw.resetSioRegistersAbi, 0x0806A167)) return;
                rt.r[0] = 0x71;
                abi.popRegsSeq(&.{ 4, 5, 6 });
                abi.popRegsSeq(&.{ 1 });
                rt.r[15] = rt.r[1];
                rt.recompReturn(rt.r[1]);
                return;
            }
        }
        const next_s = (abi.read8(r3 +% 0x18) +% 1) & 0xFF;
        abi.write8(r3 +% 0x18, @truncate(next_s));
        if (next_s == 0xE9) {
            rt.r[0] = 0;
            abi.popRegsSeq(&.{ 4, 5, 6 });
            abi.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        }
        const p = abi.read32(r3 +% 0x28);
        const val = (@as(u32, abi.read8(p +% 0xAF)) << 8) | abi.read8(p +% 0xAE);
        abi.write32(r3 +% 0x0, val);
        abi.write32(r3 +% 0x4, val);
        rt.r[1] = abi.read16(r3 +% 0x0);
        rt.r[0] = r3;
        if (!scene_bg.call643CF(linkSioRegsResetPrimaryAbi, 0x0806A10D)) return;
        abi.popRegsSeq(&.{ 4, 5, 6 });
        abi.popRegsSeq(&.{ 1 });
        rt.r[15] = rt.r[1];
        rt.recompReturn(rt.r[1]);
        return;
    }

    if (!do_e0) {
        const r5 = abi.read8(r3 +% 0x1E);
        var r1 = abi.read32(0x0806A110);
        var r4: u32 = 3;
        while (r4 != 0) {
            const r2 = abi.read16(r1);
            if (((r5 >> @intCast(r4)) & 0x1) != 0 and r2 != abi.read32(r3 +% 0x4)) {
                do_e0 = true;
                break;
            }
            r1 -%= 2;
            r4 -= 1;
        }
        if (!do_e0) {
            abi.write8(r3 +% 0x18, abi.read8(r3 +% 0x18) +% 1);
            const w0 = abi.read32(r3 +% 0x0);
            abi.write32(r3 +% 0x4, abi.read16(r3 +% 0x0));
            if (w0 == 0) {
                const p = abi.read32(r3 +% 0x28);
                const val = (@as(u32, abi.read8(p +% 0xAD)) << 8) | abi.read8(p +% 0xAC);
                abi.write32(r3 +% 0x4, val);
                abi.write32(r3 +% 0x0, val << 5);
            }
            abi.write32(r3 +% 0x0, abi.read32(r3 +% 0x0) >> 5);
            rt.r[1] = abi.read16(r3 +% 0x0);
            rt.r[0] = r3;
            if (!scene_bg.call643CF(linkSioRegsResetPrimaryAbi, 0x0806A10D)) return;
            abi.popRegsSeq(&.{ 4, 5, 6 });
            abi.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        }
    }

    // state == 0xE0 or mismatch fallback
    abi.write8(r3 +% 0x18, 0xE1);
    abi.write32(r3 +% 0x4, 0);
    abi.write32(r3 +% 0x0, 0x80 << 13);
    rt.r[0] = r3;
    if (!scene_bg.call643CF(linkSioRegsResetPrimaryAbi, 0x0806A10D)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn linkMultiBootTransferRunAbi() callconv(.c) void {
    if (!abi.enter(0x08069B58)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });

    const r6 = rt.r[0];
    const ret_pop = struct {
        fn f(val: u32) void {
            rt.r[0] = val;
            abi.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            abi.popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
        }
    }.f;

    if (!abi.call(linkSioStateClearAbi, 0x08069B69)) return;
    if (rt.r[0] != 0) {
        ret_pop(0);
        return;
    }

    const r10 = r6 +% 0x4A;
    const cnt_4a = abi.read8(r10);
    if (cnt_4a > 0xF) {
        abi.write8(r10, cnt_4a -% 1);
        ret_pop(0);
        return;
    }

    var skip_step = false;
    while (true) {
        if (!skip_step) {
            const p48 = r6 +% 0x48;
            if (abi.read8(p48) != 0) {
                abi.write8(p48, 0);
                const r4_mask = abi.read16(abi.read32(0x08069BA8)) & 0xFC;
                if (r4_mask != 0x8) {
                    rt.r[0] = r6;
                    if (!scene_bg.call643CF(hw.resetSioRegistersAbi, 0x08069BA3)) return;
                    ret_pop(0x8 ^ r4_mask);
                    return;
                }
            }
        }
        skip_step = false;

        const r2_18 = abi.read8(r6 +% 0x18);
        if (r2_18 > 0xDF) {
            rt.r[0] = r6;
            if (!abi.call(linkSioHandshakeResetAbi, 0x08069BB9)) return;
            const r4_ret = rt.r[0];
            if (r4_ret != 0) {
                ret_pop(r4_ret);
                return;
            }
            if (abi.read8(r6 +% 0x4B) == 1 and abi.read8(r6 +% 0x18) > 0xE1) {
                rt.r[0] = r6;
                if (!abi.call(linkSioStateClearAbi, 0x08069BE3)) return;
                if (rt.r[0] != 0) {
                    ret_pop(0);
                    return;
                }
                const rem = abi.read16(r6 +% 0x16);
                if (rem != 0) {
                    abi.write16(r6 +% 0x16, rem -% 1);
                    ret_pop(0);
                    return;
                }
                rt.r[0] = r6;
                if (!abi.call(hw.resetSioRegistersAbi, 0x08069BF5)) return;
                ret_pop(0x71);
                return;
            }
            rt.r[0] = r6;
            if (!abi.call(linkSioStateClearAbi, 0x08069BD7)) return;
            if (rt.r[0] != 0) {
                rt.r[0] = r6;
                if (!abi.call(linkSioStateClearAbi, 0x08069BE3)) return;
                if (rt.r[0] != 0) {
                    ret_pop(0);
                    return;
                }
                const rem = abi.read16(r6 +% 0x16);
                if (rem != 0) {
                    abi.write16(r6 +% 0x16, rem -% 1);
                    ret_pop(0);
                    return;
                }
                rt.r[0] = r6;
                if (!abi.call(hw.resetSioRegistersAbi, 0x08069BF5)) return;
                ret_pop(0x71);
                return;
            }
            if (!abi.call(linkSessionInitAndResetAbi, 0x08069F29)) return;
            continue;
        }

        const r7 = r6 +% 0x49;
        var do_block_47 = false;
        var do_block_67 = false;
        var do_block_104 = false;
        var do_block_114_r1: u32 = 0;

        if (r2_18 == 2) {
            const r9 = abi.read32(0x08069D80);
            const r8 = abi.read32(0x08069D84);
            var r4: u32 = 3;
            while (r4 != 0) : (r4 -= 1) {
                var r3 = abi.read8(r7);
                const r2 = r4 - 1;
                if (((r3 >> @intCast(r4)) & 1) != 0) {
                    if (abi.read16(r8 +% (r4 << 1)) != abi.read16(r9 +% (r2 << 1))) {
                        r3 ^= @as(u8, @truncate(@as(u32, 1) << @intCast(r4)));
                        abi.write8(r7, @truncate(r3));
                    }
                }
            }
            do_block_67 = true;
        } else if (r2_18 > 2) {
            if (r2_18 == 0xD0) {
                var r5: u32 = 1;
                const r12 = r6 +% 0x19;
                const r8 = abi.read32(0x08069DEC);
                var r4: u32 = 3;
                while (r4 != 0) : (r4 -= 1) {
                    const r3 = abi.read16(abi.read32(0x08069DF0) +% (r4 << 1));
                    const r2 = r4 - 1;
                    abi.write8(r12 +% r2, @truncate(r3));
                    if (((abi.read8(r7) >> @intCast(r4)) & 1) != 0) {
                        const hi = @as(u32, r3) >> 8;
                        if (hi != 0x72 and hi != 0x73) {
                            r5 = 0;
                        } else if (r3 != abi.read16(r8 +% (r2 << 1))) {
                            r5 = 0;
                        }
                    }
                }
                if (r5 == 0) {
                    do_block_114_r1 = @as(u32, abi.read8(r6 +% 0x1C)) | (0xC6 << 7);
                } else {
                    abi.write8(r6 +% 0x18, 0xD1);
                    var csum: u32 = 0x11;
                    var i: u32 = 3;
                    while (i != 0) : (i -= 1) {
                        csum +%= abi.read8(r12 +% (i - 1));
                    }
                    abi.write8(r6 +% 0x14, @truncate(csum));
                    rt.r[0] = r6;
                    rt.r[1] = (csum & 0xFF) | (0xC8 << 7);
                    if (!abi.call(linkSioRegsResetPrimaryAbi, 0x08069E23)) return;
                    ret_pop(rt.r[0]);
                    return;
                }
            } else if (r2_18 == 0xD1) {
                const r1_mask = abi.read8(r7);
                var r2_ptr = abi.read32(0x08069E64);
                var r4: u32 = 3;
                var bad = false;
                while (r4 != 0) : ({
                    r2_ptr -%= 2;
                    r4 -= 1;
                }) {
                    const r3 = abi.read16(r2_ptr);
                    if (((r1_mask >> @intCast(r4)) & 1) != 0 and (@as(u32, r3) >> 8) != 0x73) {
                        bad = true;
                        break;
                    }
                }
                if (bad) {
                    rt.r[0] = r6;
                    if (!abi.call(hw.resetSioRegistersAbi, 0x08069F31)) return;
                    ret_pop(0x60);
                    return;
                }
                rt.r[0] = r6;
                if (!abi.call(bios.multiBootSwiAbi, 0x08069E53)) return;
                if (rt.r[0] != 0) {
                    rt.r[0] = r6;
                    if (!abi.call(hw.resetSioRegistersAbi, 0x08069E6F)) return;
                    abi.write8(r10, 0x1E);
                    ret_pop(0x70);
                    return;
                }
                abi.write8(r6 +% 0x18, 0xE0);
                abi.write16(r6 +% 0x16, 0x190);
                ret_pop(0);
                return;
            } else {
                const target = 0x62 -% (abi.read8(r6 +% 0x18) >> 1);
                var r4: u32 = 3;
                while (r4 != 0) : (r4 -= 1) {
                    var r5 = abi.read8(r7);
                    if (((r5 >> @intCast(r4)) & 1) != 0) {
                        const r3 = abi.read16(abi.read32(0x08069ED8) +% (r4 << 1));
                        const bit = @as(u32, 1) << @intCast(r4);
                        if ((@as(u32, r3) >> 8) != target or (r3 & 0xFF) != bit) {
                            r5 ^= @as(u8, @truncate(bit));
                            abi.write8(r7, @truncate(r5));
                        }
                    }
                }
                if (abi.read8(r6 +% 0x18) == 0xC4) {
                    abi.write8(r6 +% 0x1E, abi.read8(r7) & 0xE);
                    abi.write8(r6 +% 0x18, 0);
                    do_block_104 = true;
                } else {
                    do_block_67 = true;
                }
            }
        } else if (r2_18 == 0) {
            var r5: u32 = 0xE;
            var r4: u32 = 3;
            const r1 = abi.read16(abi.read32(0x08069C68) +% 6);
            const r7_1e = abi.read8(r6 +% 0x1E);
            if (r1 == abi.read32(0x08069C6C)) {
                var ptr = abi.read32(0x08069C70);
                while (true) {
                    r5 >>= 1;
                    ptr -%= 2;
                    r4 -= 1;
                    if (r4 == 0) break;
                    if (abi.read16(ptr) != r1) break;
                }
            }
            r5 &= 0xE;
            abi.write8(r6 +% 0x1D, @truncate(r5));
            const r3_val = abi.read16(abi.read32(0x08069C68) +% 6);
            if (((r7_1e >> 3) & 1) != 0 and r3_val != abi.read32(0x08069C74)) {
                r5 = 0;
            } else {
                var idx: u32 = 2;
                while (idx != 0) : (idx -= 1) {
                    const r3_i = abi.read16(abi.read32(0x08069CCC) +% (idx << 1));
                    if (((r7_1e >> @intCast(idx)) & 1) != 0) {
                        const exp = (r1 << @intCast(idx)) | (0xE4 << 7);
                        if (r3_i != exp) {
                            r5 = 0;
                            break;
                        }
                    }
                }
            }
            abi.write8(r6 +% 0x1E, @truncate(r5 & r7_1e));
            if (r5 == 0) {
                abi.write8(r10, 0xF);
            }
            const c_4a = abi.read8(r10);
            if (c_4a != 0) {
                abi.write8(r10, c_4a -% 1);
                do_block_104 = true;
            } else if (abi.read8(r6 +% 0x1D) == abi.read8(r6 +% 0x1E)) {
                do_block_104 = true;
            } else {
                rt.r[0] = r6;
                if (!abi.call(linkSioRegsResetSecondaryAbi, 0x08069CCB)) return;
                do_block_47 = true;
            }
        } else {
            // r2_18 == 1
            do_block_47 = true;
        }

        if (do_block_47) {
            abi.write8(r7, 0);
            const r5_ptr = abi.read32(0x08069D34);
            var r4: u32 = 3;
            while (r4 != 0) : (r4 -= 1) {
                const r3 = abi.read16(abi.read32(0x08069D38) +% (r4 << 1));
                if ((@as(u32, r3) >> 8) == 0x72) {
                    abi.write16(r5_ptr +% ((r4 - 1) << 1), @truncate(r3));
                    if ((r3 & 0xFF) == (@as(u32, 1) << @intCast(r4))) {
                        abi.write8(r7, @truncate(r3 | abi.read8(r7)));
                    }
                }
            }
            if (abi.read8(r6 +% 0x1D) == abi.read8(r7)) {
                abi.write8(r6 +% 0x18, 2);
                do_block_114_r1 = @as(u32, abi.read8(r7)) | (0xC2 << 7);
            } else {
                do_block_104 = true;
            }
        }

        if (do_block_67) {
            if (abi.read8(r7) == 0) {
                rt.r[0] = r6;
                if (!abi.call(hw.resetSioRegistersAbi, 0x08069EE9)) return;
                ret_pop(0x50);
                return;
            }
            const next_s = (abi.read8(r6 +% 0x18) +% 2) & 0xFF;
            abi.write8(r6 +% 0x18, @truncate(next_s));
            if (next_s == 0xC4) {
                do_block_104 = true;
            } else {
                const base = abi.read32(r6 +% 0x28) +% next_s;
                const val = (@as(u32, abi.read8(base -% 3)) << 8) | abi.read8(base -% 4);
                rt.r[0] = r6;
                rt.r[1] = val;
                if (!abi.call(linkSioRegsResetPrimaryAbi, 0x08069F15)) return;
                if (rt.r[0] != 0) {
                    ret_pop(rt.r[0]);
                    return;
                }
                if (abi.read8(r6 +% 0x4B) == 1) {
                    if (!abi.call(linkSessionInitAndResetAbi, 0x08069F29)) return;
                    skip_step = true;
                    continue;
                }
                ret_pop(0);
                return;
            }
        }

        if (do_block_104) {
            do_block_114_r1 = @as(u32, abi.read8(r6 +% 0x1E)) | (0xC4 << 7);
        }

        rt.r[0] = r6;
        rt.r[1] = do_block_114_r1;
        if (!abi.call(linkSioRegsResetPrimaryAbi, 0x08069DE9)) return;
        ret_pop(rt.r[0]);
        return;
    }
}

pub fn linkSioStateClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806A078)) return;
    rt.r[0] = if (abi.read8(rt.r[0] +% 0x18) == 0xE9) 1 else 0;
    rt.recompReturn(rt.r[14]);
}

pub fn linkSioRegsResetPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08069F44)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r2 = rt.r[0];
    const r1 = rt.r[1] & 0xFFFF;
    const r3 = abi.read32(0x08069F70);
    const r4 = abi.read16(r3) & 0x8C;
    if (r4 == 0x8) {
        abi.write16(abi.read32(0x08069F74), @truncate(r1));
        abi.write16(r3, @truncate(abi.read32(0x08069F78)));
        abi.write8(r2 +% 0x48, 0x1);
        rt.r[0] = 0;
    } else {
        rt.r[0] = r2;
        if (!abi.call(hw.resetSioRegistersAbi, 0x08069F83)) return;
        rt.r[0] = r4 ^ 0x8;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn linkSioRegsResetSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x08069F90)) return;
    abi.pushLr();
    const r1 = rt.r[0];
    if (abi.read8(r1 +% 0x18) == 0) {
        abi.write8(r1 +% 0x4A, 0);
        abi.write8(r1 +% 0x1E, 0);
        abi.write8(r1 +% 0x18, 1);
    } else {
        rt.r[0] = r1;
        if (!abi.call(hw.resetSioRegistersAbi, 0x08069FA1)) return;
    }
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkSessionFlagResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A174)) return;
    const region = rt.r[15] >> 24;
    const step: i32 = if (region == 2) 0xC else if (region == 8) 0xD else 4;
    var r0: i32 = @bitCast(rt.r[0]);
    while (true) {
        r0 -%= step;
        if (r0 <= 0) break;
    }
    rt.r[0] = @bitCast(r0);
    rt.recompReturn(rt.r[14]);
}

pub fn linkInputSyncClearVariantBAbi() callconv(.c) void {
    if (!abi.enter(0x0806DF10)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4 = rt.r[0];
    const sum = abi.read16(r4 +% 0x3A) +% abi.read16(r4 +% 0x3C);
    abi.write16(r4 +% 0x3A, @truncate(sum));
    const v2a: u16 = @truncate(abi.read16(r4 +% 0x2A) +% sum);
    abi.write16(r4 +% 0x2A, v2a);
    const v2a_s: i16 = @bitCast(v2a);
    if (v2a_s < -0x20) {
        rt.r[0] = abi.read8(abi.read32(0x0806DF44));
        if (!proc.clearProcSlotCall(0x0806DF37)) return;
    }
    rt.r[0] = r4;
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup21Abi, 0x0806DF3D)) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkSessionInitAndResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A18C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r3 = abi.read32(0x0806A1C0);
    if ((abi.read16(r3) & 0x80) != 0) {
        var r2: i32 = 0;
        const limit: i32 = @bitCast(abi.read32(0x0806A1C4));
        while ((abi.read16(r3) & 0x80) != 0) {
            r2 += 1;
            if (r2 > limit) break;
        }
    }
    rt.r[0] = 0x96 << 2;
    if (!abi.call(linkSessionFlagResetAbi, 0x0806A1B9)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkInputSyncClearVariantAAbi() callconv(.c) void {
    if (!abi.enter(0x0806DE9C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r4 = rt.r[0];
    const r5 = abi.read32(0x0806DEB4);
    const v24 = rt.sext16(abi.read16(r4 +% 0x24));
    if (v24 == 0) {
        const idx = rt.sext16(abi.read16(r4 +% 0x26));
        abi.write16(r4 +% 0x2A, abi.read16((idx << 1) +% abi.read32(0x0806DEDC)));
        rt.r[0] = r4;
        if (!abi.call(ui.dialogs.uiDlgBgTileSetup21Abi, 0x0806DECD)) return;
        const v26 = rt.sext16(abi.read16(r4 +% 0x26));
        if (v26 == 0) {
            const p = abi.read32(r5) +% 0x2D;
            abi.write8(p, abi.read8(p) -% 1);
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806DEEF)) return;
            rt.r[0] = abi.read8(abi.read32(0x0806DEFC));
            if (!proc.clearProcSlotCall(0x0806DEF7)) return;
        } else {
            abi.write16(r4 +% 0x26, @truncate(v26 -% 1));
        }
    } else {
        abi.write16(r4 +% 0x24, @truncate(v24 -% 1));
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkInputSyncClearVariantCAbi() callconv(.c) void {
    if (!abi.enter(0x0806DF64)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4 = rt.r[0];
    const sum = abi.read16(r4 +% 0x3A) +% abi.read16(r4 +% 0x3C);
    abi.write16(r4 +% 0x3A, @truncate(sum));
    abi.write16(r4 +% 0x2A, @truncate(abi.read16(r4 +% 0x2A) +% sum));
    rt.r[0] = r4;
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup21Abi, 0x0806DF7D)) return;
    const v2a_s: i16 = @bitCast(abi.read16(r4 +% 0x2A));
    if (v2a_s > 0xA0) {
        const p = abi.read32(abi.read32(0x0806DFA4)) +% 0x2D;
        abi.write8(p, abi.read8(p) -% 1);
        if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806DF95)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806DFA8));
        if (!proc.clearProcSlotCall(0x0806DF9D)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkInputSyncClearVariantDAbi() callconv(.c) void {
    if (!abi.enter(0x0806DFDC)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r4 = rt.r[0];
    const r5 = abi.read32(0x0806DFF4);
    const v24 = rt.sext16(abi.read16(r4 +% 0x24));
    if (v24 == 0) {
        const idx = rt.sext16(abi.read16(r4 +% 0x26));
        const tbl_val = abi.read16((idx << 1) +% abi.read32(0x0806E020));
        abi.write16(r4 +% 0x2A, @truncate(abi.read16(r4 +% 0x38) +% tbl_val));
        rt.r[0] = r4;
        if (!abi.call(ui.dialogs.uiDlgBgTileSetup21Abi, 0x0806E011)) return;
        const v26 = rt.sext16(abi.read16(r4 +% 0x26));
        if (v26 == 0) {
            const p = abi.read32(r5) +% 0x2D;
            abi.write8(p, abi.read8(p) -% 1);
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E033)) return;
            rt.r[0] = abi.read8(abi.read32(0x0806E040));
            if (!proc.clearProcSlotCall(0x0806E03B)) return;
        } else {
            abi.write16(r4 +% 0x26, @truncate(v26 -% 1));
        }
    } else {
        abi.write16(r4 +% 0x24, @truncate(v24 -% 1));
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

