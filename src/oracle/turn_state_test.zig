const std = @import("std");
const rt = @import("runtime");
const game = @import("game");
const oracle = @import("../oracle_test.zig");

const types = game.types;
const co = game.co;
const map = game.map;
const pathfinding = game.pathfinding;
const unit = game.unit;
const battle = game.battle;
const math = game.math;
const turn = game.turn;
const state = game.state;
const ui = game.ui;
const ai = game.ai;

test "oracle 9I.4-b1: SIO timer, timeout, watchdog, slot masks & link state predicates" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write32(types.addr.reg_siomlt_recv, 0xFFFF_FFFF);
            rt.bus_write32(types.addr.reg_siomlt_recv +% 4, 0xFFFF_FFFF);
            rt.bus_write16(types.addr.reg_ime, 0);
        }
    }.f;

    // 1. stepLinkSioBaudOrTimeoutNative (0x08030010) & checkLinkSioWordsAndAdvanceNative (0x08030034)
    {
        for ([_]u32{ 0, 3, 7 }) |init_idx| {
            oracle.resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, init_idx);
            state.link.stepLinkSioBaudOrTimeoutNative();
            const nat_idx = rt.bus_read32(types.addr.link_sio_state_98);

            oracle.resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, init_idx);
            _ = oracle.runInterp(0x08030010, .{ 0, 0, 0, 0 });
            const int_idx = rt.bus_read32(types.addr.link_sio_state_98);
            try std.testing.expectEqual(int_idx, nat_idx);
        }

        const word_cases = [_][4]u16{
            .{ 0x1111, 0x2222, 0x3333, 0x4444 }, // none match
            .{ 0x7FFF, 0x0000, 0x0000, 0x0000 }, // w0 == 0x7FFF
            .{ 0x0000, 0x0000, 0x7FFF, 0x0000 }, // w2 == 0x7FFF
            .{ 0x5FFF, 0x1234, 0x5678, 0x9ABC }, // w0 == 0x5FFF
            .{ 0x1234, 0x5FFF, 0x5FFF, 0x5FFF }, // w0 != 0x5FFF, w1..3 == 0x5FFF -> does NOT advance
        };
        for (word_cases) |wc| {
            oracle.resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, 2);
            state.link.checkLinkSioWordsAndAdvanceNative(wc[0], wc[1], wc[2], wc[3]);
            const nat_idx = rt.bus_read32(types.addr.link_sio_state_98);

            oracle.resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, 2);
            _ = oracle.runInterp(0x08030034, .{ wc[0], wc[1], wc[2], wc[3] });
            const int_idx = rt.bus_read32(types.addr.link_sio_state_98);
            try std.testing.expectEqual(int_idx, nat_idx);
        }
    }

    // 2. startLinkTm3TimerNative (0x08030098) & onLinkSioIrqTimerRearmNative (0x080300AC)
    {
        for ([_]u16{ 0, 150, 0x8000 }) |ticks| {
            oracle.resetWram();
            resetSioIo();
            state.link.startLinkTm3TimerNative(ticks);
            const nat_l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const nat_h = rt.bus_read16(types.addr.reg_tm3cnt_h);

            oracle.resetWram();
            resetSioIo();
            _ = oracle.runInterp(0x08030098, .{ ticks, 0, 0, 0 });
            const int_l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const int_h = rt.bus_read16(types.addr.reg_tm3cnt_h);
            try std.testing.expectEqual(int_l, nat_l);
            try std.testing.expectEqual(int_h, nat_h);
        }

        for ([_]struct { s90: u32, flags: u32, baud: u32 }{
            .{ .s90 = 0, .flags = 0, .baud = 2 },
            .{ .s90 = 1, .flags = 0, .baud = 1 },
            .{ .s90 = 0, .flags = 2, .baud = 3 },
            .{ .s90 = 0, .flags = 1, .baud = 3 },
        }) |tc| {
            oracle.resetWram();
            resetSioIo();
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0x00C3);
            rt.bus_write16(types.addr.reg_siomlt_send, 0x1234);
            rt.bus_write32(types.addr.link_sio_state_90, tc.s90);
            rt.bus_write32(types.addr.link_sio_flags, tc.flags);
            rt.bus_write32(types.addr.link_sio_baud_bits, tc.baud);
            state.link.onLinkSioIrqTimerRearmNative();
            const nat_tm3 = rt.bus_read16(types.addr.reg_tm3cnt_h);
            const nat_sio = rt.bus_read16(types.addr.reg_siocnt);
            const nat_recv = rt.bus_read32(types.addr.reg_siomlt_recv);

            oracle.resetWram();
            resetSioIo();
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0x00C3);
            rt.bus_write16(types.addr.reg_siomlt_send, 0x1234);
            rt.bus_write32(types.addr.link_sio_state_90, tc.s90);
            rt.bus_write32(types.addr.link_sio_flags, tc.flags);
            rt.bus_write32(types.addr.link_sio_baud_bits, tc.baud);
            _ = oracle.runInterp(0x080300AC, .{ 0, 0, 0, 0 });
            const int_tm3 = rt.bus_read16(types.addr.reg_tm3cnt_h);
            const int_sio = rt.bus_read16(types.addr.reg_siocnt);
            const int_recv = rt.bus_read32(types.addr.reg_siomlt_recv);
            try std.testing.expectEqual(int_tm3, nat_tm3);
            try std.testing.expectEqual(int_sio, nat_sio);
            try std.testing.expectEqual(int_recv, nat_recv);
        }
    }

    // 3. tickLinkConnectionWatchdogNative (0x080307C8)
    {
        for ([_]struct { old2: u16, siocnt: u16, cnt1f: u8 }{
            .{ .old2 = 0x0008, .siocnt = 0x0000, .cnt1f = 9 },
            .{ .old2 = 0x0000, .siocnt = 0x0008, .cnt1f = 10 },
            .{ .old2 = 0x0000, .siocnt = 0x0000, .cnt1f = 9 },
            .{ .old2 = 0x0000, .siocnt = 0x0000, .cnt1f = 10 },
        }) |tc| {
            oracle.resetWram();
            resetSioIo();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write16(tm +% 2, tc.old2);
            rt.bus_write16(types.addr.reg_siocnt, tc.siocnt);
            rt.bus_write8(tm +% 0x1F, tc.cnt1f);
            const nat_res = state.link.tickLinkConnectionWatchdogNative();
            const nat_1f = rt.bus_read8(tm +% 0x1F);
            const nat_2 = rt.bus_read16(tm +% 2);

            oracle.resetWram();
            resetSioIo();
            rt.bus_write16(tm +% 2, tc.old2);
            rt.bus_write16(types.addr.reg_siocnt, tc.siocnt);
            rt.bus_write8(tm +% 0x1F, tc.cnt1f);
            const int_res: u8 = @truncate(oracle.runInterp(0x080307C8, .{ 0, 0, 0, 0 }));
            const int_1f = rt.bus_read8(tm +% 0x1F);
            const int_2 = rt.bus_read16(tm +% 2);
            try std.testing.expectEqual(int_res, nat_res);
            try std.testing.expectEqual(int_1f, nat_1f);
            try std.testing.expectEqual(int_2, nat_2);
        }
    }

    // 4. Bit/slot predicates & counters (0x0803081C..0x080308EC, 0x080316B4, 0x08031870)
    {
        for ([_]u8{ 0x00, 0x03, 0x05, 0x07, 0x0F, 0xFF }) |mask| {
            for ([_]i8{ -1, 0, 1, 2, 3, 4, 7, 8 }) |slot| {
                oracle.resetWram();
                const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                rt.bus_write8(tm +% 9, mask);
                rt.bus_write8(tm +% 8, mask ^ 0x0A);
                const nat_conn = state.link.isLinkPlayerConnectedNative(slot);
                const nat_m8 = state.link.isLinkPlayerMask8BitSetNative(slot);

                const raw_slot: u32 = @bitCast(@as(i32, slot));
                const int_conn = (oracle.runInterp(0x0803081C, .{ raw_slot, 0, 0, 0 }) & 1) != 0;
                const int_m8 = (oracle.runInterp(0x0803083C, .{ raw_slot, 0, 0, 0 }) & 1) != 0;
                try std.testing.expectEqual(int_conn, nat_conn);
                try std.testing.expectEqual(int_m8, nat_m8);
            }

            oracle.resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 8, mask);
            rt.bus_write8(tm +% 9, mask);
            const nat_m8_cnt = state.link.buildConnectedLinkMaskFrom8Native();
            const nat_cnt = state.link.countConnectedLinkPlayersNative();
            const nat_t7 = rt.bus_read8(tm +% 7);

            oracle.resetWram();
            rt.bus_write8(tm +% 8, mask);
            rt.bus_write8(tm +% 9, mask);
            const int_m8_cnt: i8 = @bitCast(@as(u8, @truncate(oracle.runInterp(0x080308BC, .{ 0, 0, 0, 0 }))));
            const int_cnt: i8 = @bitCast(@as(u8, @truncate(oracle.runInterp(0x080308EC, .{ 0, 0, 0, 0 }))));
            const int_t7 = rt.bus_read8(tm +% 7);
            try std.testing.expectEqual(int_m8_cnt, nat_m8_cnt);
            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqual(int_t7, nat_t7);
        }

        for ([_]struct { mask: u8, s: [4]u8 }{
            .{ .mask = 0x03, .s = .{ 5, 5, 0, 0 } },
            .{ .mask = 0x03, .s = .{ 5, 1, 0, 0 } },
            .{ .mask = 0x07, .s = .{ 5, 5, 5, 0 } },
            .{ .mask = 0x0F, .s = .{ 5, 5, 5, 5 } },
            .{ .mask = 0x05, .s = .{ 5, 0, 5, 0 } },
        }) |tc| {
            oracle.resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 9, tc.mask);
            for (tc.s, 0..) |v, i| rt.bus_write8(tm +% 0xA +% @as(u32, @intCast(i)), v);
            const nat_ready = state.link.areAllConnectedPlayersReadyNative();
            const int_ready = (oracle.runInterp(0x0803085C, .{ 0, 0, 0, 0 }) & 1) != 0;
            try std.testing.expectEqual(int_ready, nat_ready);
        }

        for ([_]u8{ 0, 2, 0xFF }) |slot_byte| {
            oracle.resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 6, slot_byte);
            const nat_slot = state.link.getLocalLinkPlayerSlotNative();
            const int_raw = oracle.runInterp(0x080308AC, .{ 0, 0, 0, 0 });
            const int_slot: i8 = @bitCast(@as(u8, @truncate(int_raw)));
            try std.testing.expectEqual(@as(i32, int_slot), @as(i32, nat_slot));
            try std.testing.expectEqual(int_raw, @as(u32, @bitCast(@as(i32, nat_slot))));
        }

        for ([_]u8{ 0, 1, 2 }) |submode| {
            oracle.resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 1, submode);
            const nat_rep = state.link.isLinkReplayInputActiveNative();
            const int_rep = (oracle.runInterp(0x080316B4, .{ 0, 0, 0, 0 }) & 1) != 0;
            try std.testing.expectEqual(int_rep, nat_rep);
        }

        oracle.resetWram();
        const tm_p5 = rt.bus_read32(types.addr.turn_mode_ptr);
        state.link.setLinkStateToPhase5Native();
        const nat_p5 = rt.bus_read16(tm_p5 +% 4);
        oracle.resetWram();
        _ = oracle.runInterp(0x08031870, .{ 0, 0, 0, 0 });
        const int_p5 = rt.bus_read16(tm_p5 +% 4);
        try std.testing.expectEqual(int_p5, nat_p5);
    }
}

test "oracle 9I.4-b1: session reset, multiplay IRQ, packet ring-buffer & save merge" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write32(types.addr.reg_siomlt_recv, 0xFFFF_FFFF);
            rt.bus_write32(types.addr.reg_siomlt_recv +% 4, 0xFFFF_FFFF);
            rt.bus_write16(types.addr.reg_ime, 0);
        }
    }.f;

    // 1. resetLinkSessionStateNative (0x080303E0) & initLinkSessionAfterHandshakeNative (0x08030634)
    {
        const dirtyEnv = struct {
            fn f() void {
                oracle.resetWram();
                const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                var i: u32 = 0;
                while (i < 0x1AB0) : (i += 1) rt.bus_write8(tm +% i, @truncate(i ^ 0xA5));
                i = 0;
                while (i < 0x220) : (i += 1) rt.bus_write8(rb +% i, @truncate(i ^ 0x5A));
                i = 0;
                while (i < 0x400) : (i += 1) rt.bus_write16(types.addr.link_send_ring_buf +% i, @truncate(i + 1));
                i = 0;
                while (i < 0x400) : (i += 1) rt.bus_write8(types.addr.link_merged_save_buf +% i, @truncate(i ^ 0x3C));
                rt.bus_write16(types.addr.link_send_head_idx, 12);
                rt.bus_write16(types.addr.link_send_tail_idx, 34);
                rt.bus_write32(types.addr.link_tx_active_flag, 1);
            }
        }.f;

        dirtyEnv();
        state.link.resetLinkSessionStateNative();
        state.link.initLinkSessionAfterHandshakeNative();
        const tm = rt.bus_read32(types.addr.turn_mode_ptr);
        var nat_tm: [0x1AB0]u8 = undefined;
        oracle.readBytes(tm, &nat_tm);
        var nat_send: [0x400]u8 = undefined;
        oracle.readBytes(types.addr.link_send_ring_buf, &nat_send);
        var nat_save: [0x200]u8 = undefined;
        oracle.readBytes(types.addr.link_merged_save_buf, &nat_save);
        var nat_names: [52]u8 = undefined;
        oracle.readBytes(types.addr.link_lobby_player_names, &nat_names);

        dirtyEnv();
        _ = oracle.runInterp(0x080303E0, .{ 0, 0, 0, 0 });
        _ = oracle.runInterp(0x08030634, .{ 0, 0, 0, 0 });
        var int_tm: [0x1AB0]u8 = undefined;
        oracle.readBytes(tm, &int_tm);
        var int_send: [0x400]u8 = undefined;
        oracle.readBytes(types.addr.link_send_ring_buf, &int_send);
        var int_save: [0x200]u8 = undefined;
        oracle.readBytes(types.addr.link_merged_save_buf, &int_save);
        var int_names: [52]u8 = undefined;
        oracle.readBytes(types.addr.link_lobby_player_names, &int_names);

        try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        try std.testing.expectEqualSlices(u8, &int_send, &nat_send);
        try std.testing.expectEqualSlices(u8, &int_save, &nat_save);
        try std.testing.expectEqualSlices(u8, &int_names, &nat_names);
    }

    // 2. enqueueLinkSendPacketNative (0x0803093C), dequeueLinkRecvPacketNative (0x08030A20), readLinkRecvFrameWordsNative (0x08030CE8)
    {
        const pkt_src: u32 = 0x0201_FE00;
        const out_buf: u32 = 0x0201_FE80;
        for ([_]struct { head: u16, tail: u16, len: u16 }{
            .{ .head = 0, .tail = 0, .len = 4 },
            .{ .head = 0, .tail = 510, .len = 26 }, // ring wraparound at 512
            .{ .head = 3, .tail = 1, .len = 8 }, // overflow -> -1
        }) |tc| {
            oracle.resetWram();
            rt.bus_write16(types.addr.link_send_head_idx, tc.head);
            rt.bus_write16(types.addr.link_send_tail_idx, tc.tail);
            var j: u32 = 0;
            while (j < tc.len) : (j += 1) rt.bus_write8(pkt_src +% j, @truncate(0x10 + j));
            const nat_ret = state.link.enqueueLinkSendPacketNative(pkt_src, tc.len);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_ring: [0x400]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &nat_ring);

            oracle.resetWram();
            rt.bus_write16(types.addr.link_send_head_idx, tc.head);
            rt.bus_write16(types.addr.link_send_tail_idx, tc.tail);
            j = 0;
            while (j < tc.len) : (j += 1) rt.bus_write8(pkt_src +% j, @truncate(0x10 + j));
            const int_ret: i32 = @bitCast(oracle.runInterp(0x0803093C, .{ pkt_src, tc.len, 0, 0 }));
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_ring: [0x400]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &int_ring);

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_ring, &nat_ring);
        }

        // Round-trip packet from send ring into slot 1 recv ring (wrapping across 1024) + bad checksum (-3) + empty (-2)
        const seedRecvFromSend = struct {
            fn f(slot: u32, start_rd: u16, corrupt_csum: bool) void {
                oracle.resetWram();
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
                const payload = [_]u8{ 0x3F, 0x01, 0x02, 0x00, 0xAA, 0xBB, 0xCC, 0xDD };
                oracle.writeBytes(pkt_src, &payload);
                _ = state.link.enqueueLinkSendPacketNative(pkt_src, payload.len);
                const count = rt.bus_read16(types.addr.link_send_tail_idx);
                rt.bus_write16(types.addr.link_recv_read_idx +% (slot << 1), start_rd);
                var idx: u16 = 0;
                while (idx < count) : (idx += 1) {
                    var w = rt.bus_read16(types.addr.link_send_ring_buf +% (@as(u32, idx) << 1));
                    if (corrupt_csum and idx == 2) w ^= 1;
                    const r_pos = (start_rd +% idx) & 0x3FF;
                    rt.bus_write16(types.addr.link_recv_ring_buf +% (slot << 1) +% (@as(u32, r_pos) << 3), w);
                }
                rt.bus_write16(types.addr.link_recv_write_idx +% (slot << 1), (start_rd +% count) & 0x3FF);
            }
        }.f;

        for ([_]struct { slot: i8, start_rd: u16, corrupt: bool }{
            .{ .slot = 1, .start_rd = 0, .corrupt = false },
            .{ .slot = 2, .start_rd = 1021, .corrupt = false }, // wrap across 1024
            .{ .slot = 1, .start_rd = 5, .corrupt = true }, // bad checksum -> -3
        }) |tc| {
            seedRecvFromSend(@intCast(tc.slot), tc.start_rd, tc.corrupt);
            const nat_len = state.link.dequeueLinkRecvPacketNative(tc.slot, out_buf);
            const nat_rd = rt.bus_read16(types.addr.link_recv_read_idx +% (@as(u32, @intCast(tc.slot)) << 1));
            var nat_out: [16]u8 = undefined;
            oracle.readBytes(out_buf, &nat_out);

            seedRecvFromSend(@intCast(tc.slot), tc.start_rd, tc.corrupt);
            const int_len: i16 = @bitCast(@as(u16, @truncate(oracle.runInterp(0x08030A20, .{ @as(u32, @intCast(tc.slot)), out_buf, 0, 0 }))));
            const int_rd = rt.bus_read16(types.addr.link_recv_read_idx +% (@as(u32, @intCast(tc.slot)) << 1));
            var int_out: [16]u8 = undefined;
            oracle.readBytes(out_buf, &int_out);

            try std.testing.expectEqual(int_len, nat_len);
            try std.testing.expectEqual(int_rd, nat_rd);
            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }

        // readLinkRecvFrameWordsNative (0x08030CE8): state_90==1, empty ring, full frame
        for ([_]u32{ 1, 0, 2 }) |mode_case| {
            const seedWordsEnv = struct {
                fn f(mc: u32) void {
                    oracle.resetWram();
                    if (mc == 1) {
                        rt.bus_write32(types.addr.link_sio_state_90, 1);
                    } else if (mc == 2) {
                        for (0..4) |p| {
                            const off: u32 = @as(u32, @intCast(p)) << 1;
                            rt.bus_write16(types.addr.link_recv_read_idx +% off, 1023);
                            rt.bus_write16(types.addr.link_recv_write_idx +% off, 0);
                            rt.bus_write16(types.addr.link_recv_ring_buf +% off +% (1023 << 3), @truncate(0x1100 + p));
                        }
                    }
                }
            }.f;

            seedWordsEnv(mode_case);
            const nat_r = state.link.readLinkRecvFrameWordsNative(0, out_buf);
            var nat_w: [8]u8 = undefined;
            oracle.readBytes(out_buf, &nat_w);

            seedWordsEnv(mode_case);
            const int_r: i32 = @bitCast(oracle.runInterp(0x08030CE8, .{ 0, out_buf, 0, 0 }));
            var int_w: [8]u8 = undefined;
            oracle.readBytes(out_buf, &int_w);

            try std.testing.expectEqual(int_r, nat_r);
            try std.testing.expectEqualSlices(u8, &int_w, &nat_w);
        }
    }

    // 3. sendLinkSyncWordNative (0x08030C28) & onLinkMultiplayIrqNative (0x080300EC)
    {
        const word_ptr: u32 = 0x0201_FE00;
        const cfg_ptr: u32 = 0x0201_FE10;
        for ([_]struct { status: u32, cfg_a: u16, s88: u32, start_tm3: i32, flags: u32 }{
            .{ .status = 4, .cfg_a = 10, .s88 = 0, .start_tm3 = 1, .flags = 0 },
            .{ .status = 1, .cfg_a = 10, .s88 = 0, .start_tm3 = 1, .flags = 0 },
            .{ .status = 0, .cfg_a = 0, .s88 = 1, .start_tm3 = 1, .flags = 0 },
            .{ .status = 0, .cfg_a = 10, .s88 = 1, .start_tm3 = 1, .flags = 0 },
            .{ .status = 0, .cfg_a = 10, .s88 = 1, .start_tm3 = -1, .flags = 0x800 },
        }) |tc| {
            const seedSendEnv = struct {
                fn f(c: @TypeOf(tc)) void {
                    oracle.resetWram();
                    resetSioIo();
                    rt.bus_write16(word_ptr, 0x4567);
                    rt.bus_write32(types.addr.link_sio_cfg_ptr, cfg_ptr);
                    rt.bus_write16(cfg_ptr +% 0xA, c.cfg_a);
                    rt.bus_write32(types.addr.link_sio_status, c.status);
                    rt.bus_write32(types.addr.link_sio_state_88, c.s88);
                    rt.bus_write32(types.addr.link_sio_flags, c.flags);
                    rt.bus_write32(types.addr.link_sio_state_98, 2);
                }
            }.f;

            seedSendEnv(tc);
            const nat_r = state.link.sendLinkSyncWordNative(word_ptr, tc.start_tm3);
            const nat_tm3l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const nat_sio = rt.bus_read16(types.addr.reg_siocnt);
            const nat_s88 = rt.bus_read32(types.addr.link_sio_state_88);

            seedSendEnv(tc);
            const int_r: i32 = @bitCast(oracle.runInterp(0x08030C28, .{ word_ptr, @bitCast(tc.start_tm3), 0, 0 }));
            const int_tm3l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const int_sio = rt.bus_read16(types.addr.reg_siocnt);
            const int_s88 = rt.bus_read32(types.addr.link_sio_state_88);

            try std.testing.expectEqual(int_r, nat_r);
            try std.testing.expectEqual(int_tm3l, nat_tm3l);
            try std.testing.expectEqual(int_sio, nat_sio);
            try std.testing.expectEqual(int_s88, nat_s88);
        }

        for ([_]struct { s90: u32, submode: u8, phase: u16, slot: u8 }{
            .{ .s90 = 0, .submode = 1, .phase = 5, .slot = 0 },
            .{ .s90 = 1, .submode = 1, .phase = 6, .slot = 0 },
            .{ .s90 = 1, .submode = 2, .phase = 5, .slot = 1 },
            .{ .s90 = 1, .submode = 3, .phase = 5, .slot = 0 },
        }) |tc| {
            const seedIrqEnv = struct {
                fn f(c: @TypeOf(tc)) void {
                    oracle.resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write32(types.addr.link_sio_cfg_ptr, cfg_ptr);
                    rt.bus_write16(cfg_ptr +% 0xA, 10);
                    rt.bus_write32(types.addr.link_sio_state_90, c.s90);
                    rt.bus_write32(types.addr.link_sio_flags, 0xC000);
                    rt.bus_write8(tm +% 1, c.submode);
                    rt.bus_write16(tm +% 4, c.phase);
                    rt.bus_write8(tm +% 6, c.slot);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0xE, 0xFFFF);
                    rt.bus_write16(rb +% 6, 0x1234);
                    rt.bus_write16(types.addr.link_send_head_idx, 0);
                    rt.bus_write16(types.addr.link_send_tail_idx, 1);
                    rt.bus_write16(types.addr.link_send_ring_buf, 0x4FFF);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 0, 0x5678);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 2, 0x5678);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 4, 0xFFFF);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 6, 0xFFFF);
                }
            }.f;

            seedIrqEnv(tc);
            state.link.onLinkMultiplayIrqNative();
            var nat_tm: [0x30]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            var nat_rb: [0x218]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.link_ring_buf_ptr), &nat_rb);
            const nat_tx = rt.bus_read32(types.addr.link_tx_active_flag);

            seedIrqEnv(tc);
            _ = oracle.runInterp(0x080300EC, .{ 0, 0, 0, 0 });
            var int_tm: [0x30]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            var int_rb: [0x218]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.link_ring_buf_ptr), &int_rb);
            const int_tx = rt.bus_read32(types.addr.link_tx_active_flag);

            try std.testing.expectEqual(int_tx, nat_tx);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_rb, &nat_rb);
        }
    }

    // 4. mergeLinkArmySaveRecordsNative (0x08031364)
    {
        const pkt_ptr: u32 = 0x0201_FE00;
        for ([_]u16{ 0, 2 }) |slot| {
            const seedMerge = struct {
                fn f(s: u16) void {
                    oracle.resetWram();
                    _ = s;
                    rt.bus_write8(types.addr.link_merged_save_buf, 0x05);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 3, 0x10);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 6, 0x01);
                    var i: u32 = 0;
                    while (i < 0x80) : (i += 1) rt.bus_write8(pkt_ptr +% i, @truncate(0x20 + i));
                }
            }.f;

            seedMerge(slot);
            state.link.mergeLinkArmySaveRecordsNative(slot, pkt_ptr);
            var nat_buf: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.link_merged_save_buf, &nat_buf);

            seedMerge(slot);
            _ = oracle.runInterp(0x08031364, .{ slot, pkt_ptr, 0, 0 });
            var int_buf: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.link_merged_save_buf, &int_buf);

            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }
    }
}

test "oracle 9I.4-b1: input sync buffers, frame replay & packet dispatcher" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write16(types.addr.reg_ime, 0);
            rt.bus_write16(types.addr.reg_keyinput, 0x03FF);
        }
    }.f;

    // 1. resetLinkInputSyncBuffersNative (0x08031488) & pushLinkInputFrameNative (0x080314F8)
    {
        for ([_]u16{ 0, 7 }) |init_seq| {
            oracle.resetWram();
            resetSioIo();
            const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
            rt.bus_write16(rb, init_seq);
            state.link.resetLinkInputSyncBuffersNative();
            var nat_rb: [0x14]u8 = undefined;
            oracle.readBytes(rb, &nat_rb);
            const nat_ime = rt.bus_read16(types.addr.reg_ime);

            oracle.resetWram();
            resetSioIo();
            rt.bus_write16(rb, init_seq);
            _ = oracle.runInterp(0x08031488, .{ 0, 0, 0, 0 });
            var int_rb: [0x14]u8 = undefined;
            oracle.readBytes(rb, &int_rb);
            const int_ime = rt.bus_read16(types.addr.reg_ime);

            try std.testing.expectEqual(int_ime, nat_ime);
            try std.testing.expectEqualSlices(u8, &int_rb, &nat_rb);
        }

        for ([_]u8{ 0, 63 }) |rd| {
            oracle.resetWram();
            const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
            rt.bus_write8(rb +% 5, rd);
            for (0..4) |p| {
                rt.bus_write16(rb +% 8 +% (@as(u32, rd) << 3) +% (@as(u32, @intCast(p)) << 1), @truncate(0x8001 + p));
            }
            state.link.pushLinkInputFrameNative();
            const nat_rd = rt.bus_read8(rb +% 5);
            var nat_out: [8]u8 = undefined;
            oracle.readBytes(rb +% 0x208, &nat_out);

            oracle.resetWram();
            rt.bus_write8(rb +% 5, rd);
            for (0..4) |p| {
                rt.bus_write16(rb +% 8 +% (@as(u32, rd) << 3) +% (@as(u32, @intCast(p)) << 1), @truncate(0x8001 + p));
            }
            _ = oracle.runInterp(0x080314F8, .{ 0, 0, 0, 0 });
            const int_rd = rt.bus_read8(rb +% 5);
            var int_out: [8]u8 = undefined;
            oracle.readBytes(rb +% 0x208, &int_out);

            try std.testing.expectEqual(int_rd, nat_rd);
            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 2. applyLinkInputFrameToPlayersNative (0x08031544) & pollAndSyncLinkInputFrameNative (0x080316CC)
    {
        for ([_]struct { w0: u16, w1: u16 }{
            .{ .w0 = 0x8401, .w1 = 0x8402 }, // normal seq=1 match
            .{ .w0 = 0x5FFF, .w1 = 0x8402 }, // special word -> fallback to frame_input_state+6
            .{ .w0 = 0x8401, .w1 = 0x8802 }, // seq mismatch -> zero + tm+0x1B++
        }) |tc| {
            const seedApply = struct {
                fn f(c: @TypeOf(tc)) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(rb +% 0x208, c.w0);
                    rt.bus_write16(rb +% 0x20A, c.w1);
                    rt.bus_write16(types.addr.frame_input_state +% 6, 0x0008);
                    rt.bus_write16(types.addr.frame_input_state +% 0x14 +% 6, 0x0004);
                }
            }.f;

            seedApply(tc);
            state.link.applyLinkInputFrameToPlayersNative();
            var nat_fis: [80]u8 = undefined;
            oracle.readBytes(types.addr.frame_input_state, &nat_fis);
            const nat_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            seedApply(tc);
            _ = oracle.runInterp(0x08031544, .{ 0, 0, 0, 0 });
            var int_fis: [80]u8 = undefined;
            oracle.readBytes(types.addr.frame_input_state, &int_fis);
            const int_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            try std.testing.expectEqual(int_1b, nat_1b);
            try std.testing.expectEqualSlices(u8, &int_fis, &nat_fis);
        }

        const ai_input_buf: u32 = 0x0201_FE00;
        for ([_]struct { skip_fuel: u8, submode: u8, slot: u8, w0: u16, w1: u16 }{
            .{ .skip_fuel = 0, .submode = 2, .slot = 0, .w0 = 0x8401, .w1 = 0x8402 },
            .{ .skip_fuel = 1, .submode = 2, .slot = 0, .w0 = 0x8401, .w1 = 0x8402 },
            .{ .skip_fuel = 1, .submode = 2, .slot = 0, .w0 = 0x5FFF, .w1 = 0x8402 },
            .{ .skip_fuel = 1, .submode = 2, .slot = 0, .w0 = 0x8401, .w1 = 0x8802 },
        }) |tc| {
            const seedPoll = struct {
                fn f(c: @TypeOf(tc)) void {
                    oracle.resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ai_input_buf);
                    rt.bus_write16(ai_input_buf +% 6, 0x0040);
                    rt.bus_write8(types.addr.battle_ui_state +% 0x32, c.skip_fuel);
                    rt.bus_write8(tm +% 1, c.submode);
                    rt.bus_write8(tm +% 6, c.slot);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(rb +% 0, 1);
                    rt.bus_write8(rb +% 5, 0);
                    rt.bus_write16(rb +% 8, c.w0);
                    rt.bus_write16(rb +% 10, c.w1);
                    rt.bus_write16(types.addr.reg_keyinput, @as(u16, 0x03FF) & ~@as(u16, 0x0001));
                }
            }.f;

            seedPoll(tc);
            const nat_keys = state.link.pollAndSyncLinkInputFrameNative();
            const nat_210 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x210);
            const nat_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            seedPoll(tc);
            const int_keys: u16 = @truncate(oracle.runInterp(0x080316CC, .{ 0, 0, 0, 0 }));
            const int_210 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x210);
            const int_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            try std.testing.expectEqual(int_keys, nat_keys);
            try std.testing.expectEqual(int_210, nat_210);
            try std.testing.expectEqual(int_1b, nat_1b);
        }
    }

    // 3. processLinkIncomingPacketsNative (0x08030DF8) safe branches
    {
        const enqueueIntoRecvSlot = struct {
            fn f(slot: u32, pkt_bytes: []const u8) void {
                const tmp: u32 = 0x0201_FE40;
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
                oracle.writeBytes(tmp, pkt_bytes);
                _ = state.link.enqueueLinkSendPacketNative(tmp, @intCast(pkt_bytes.len));
                const cnt = rt.bus_read16(types.addr.link_send_tail_idx);
                rt.bus_write16(types.addr.link_recv_read_idx +% (slot << 1), 0);
                var idx: u16 = 0;
                while (idx < cnt) : (idx += 1) {
                    const w = rt.bus_read16(types.addr.link_send_ring_buf +% (@as(u32, idx) << 1));
                    rt.bus_write16(types.addr.link_recv_ring_buf +% (slot << 1) +% (@as(u32, idx) << 3), w);
                }
                rt.bus_write16(types.addr.link_recv_write_idx +% (slot << 1), cnt);
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
            }
        }.f;

        for ([_]u8{ 0, 1, 2, 3, 4 }) |case_id| {
            const seedDisp = struct {
                fn f(cid: u8, enq: *const fn (u32, []const u8) void) void {
                    oracle.resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    if (cid == 0) {
                        rt.bus_write16(tm +% 4, 4); // early return
                    } else if (cid == 1) {
                        rt.bus_write16(tm +% 4, 6);
                        rt.bus_write8(tm +% 0x1A, 60); // > 60 timeout -> phase 2 + proc
                    } else if (cid == 2) {
                        enq(1, &[_]u8{ 0x36, 0x00, 0x02, 0x00 }); // join ack
                    } else if (cid == 3) {
                        enq(1, &[_]u8{ 0x3A, 0x01, 0x00, 0x00 }); // ready mask
                    } else if (cid == 4) {
                        var pkt2c = std.mem.zeroes([26]u8);
                        pkt2c[0] = 0x2C;
                        pkt2c[1] = 0x01;
                        pkt2c[2] = 0x00;
                        pkt2c[6] = 'A';
                        pkt2c[7] = 'W';
                        enq(1, &pkt2c);
                        rt.bus_write8(tm +% 9, 0x01); // slot 1 not yet connected -> emits 0x35
                    }
                    _ = rb;
                }
            }.f;

            seedDisp(case_id, enqueueIntoRecvSlot);
            state.link.processLinkIncomingPacketsNative();
            var nat_tm: [0x1C0]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            const nat_ready = rt.bus_read8(types.addr.link_player_ready_mask);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_names: [32]u8 = undefined;
            oracle.readBytes(types.addr.link_lobby_player_names, &nat_names);

            seedDisp(case_id, enqueueIntoRecvSlot);
            _ = oracle.runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            var int_tm: [0x1C0]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            const int_ready = rt.bus_read8(types.addr.link_player_ready_mask);
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_names: [32]u8 = undefined;
            oracle.readBytes(types.addr.link_lobby_player_names, &int_names);

            try std.testing.expectEqual(int_ready, nat_ready);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_names, &nat_names);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.4-b2 — Action Command Queue, Link Lobby/Turn Flow & Overlay UI (0x08031880..0x08032FC8)
// ---------------------------------------------------------------------------

test "oracle 9I.4-b2: action command queues (20-byte & 128-byte) & link mode transitions" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write32(types.addr.reg_siomlt_recv, 0xFFFF_FFFF);
            rt.bus_write32(types.addr.reg_siomlt_recv +% 4, 0xFFFF_FFFF);
            rt.bus_write16(types.addr.reg_ime, 0);
        }
    }.f;

    // 1. enqueueLocalActionCommandPacketNative (0x08031BA0), enqueueExtendedActionCommandPacketNative (0x08031C1C), popLocalActionCommandPacketNative (0x08031AD0)
    {
        for ([_]struct { idx: u8, seq: u16, extended: bool }{
            .{ .idx = 0, .seq = 0x1234, .extended = false },
            .{ .idx = 31, .seq = 0xFFFF, .extended = false },
            .{ .idx = 5, .seq = 0x0042, .extended = true },
            .{ .idx = 31, .seq = 0x0100, .extended = true },
        }) |tc| {
            var payload: [128]u8 = undefined;
            for (&payload, 0..) |*b, i| b.* = @truncate(0x30 +% i *% 3);
            const payload_addr: u32 = 0x0201_FD00;
            const out_len_addr: u32 = 0x0201_FE00;

            const seedEnq = struct {
                fn f(c: @TypeOf(tc), p_addr: u32, p_bytes: []const u8) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 2);
                    rt.bus_write16(tm +% 0x20, c.seq);
                    rt.bus_write8(tm +% 0x1AAC, c.idx);
                    rt.bus_write8(tm +% 0x1AAD, c.idx);
                    oracle.writeBytes(p_addr, p_bytes);
                }
            }.f;

            seedEnq(tc, payload_addr, &payload);
            if (tc.extended) {
                turn.cycle.enqueueExtendedActionCommandPacketNative(payload_addr);
            } else {
                turn.cycle.enqueueLocalActionCommandPacketNative(payload_addr);
            }
            const nat_pop = turn.cycle.popLocalActionCommandPacketNative(out_len_addr);
            const nat_len = rt.bus_read32(out_len_addr);
            const nat_pop_empty = blk: {
                rt.bus_write8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAC, (tc.idx +% 1) & 0x1F);
                break :blk turn.cycle.popLocalActionCommandPacketNative(out_len_addr);
            };
            var nat_entry: [136]u8 = undefined;
            oracle.readBytes(nat_pop, &nat_entry);
            const nat_seq = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x20);
            const nat_wr = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAD);

            seedEnq(tc, payload_addr, &payload);
            _ = oracle.runInterp(if (tc.extended) @as(u32, 0x08031C1C) else 0x08031BA0, .{ payload_addr, 0, 0, 0 });
            const int_pop = oracle.runInterp(0x08031AD0, .{ out_len_addr, 0, 0, 0 });
            const int_len = rt.bus_read32(out_len_addr);
            const int_pop_empty = blk: {
                rt.bus_write8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAC, (tc.idx +% 1) & 0x1F);
                break :blk oracle.runInterp(0x08031AD0, .{ out_len_addr, 0, 0, 0 });
            };
            var int_entry: [136]u8 = undefined;
            oracle.readBytes(int_pop, &int_entry);
            const int_seq = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x20);
            const int_wr = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAD);

            try std.testing.expectEqual(int_pop, nat_pop);
            try std.testing.expectEqual(int_len, nat_len);
            try std.testing.expectEqual(int_pop_empty, nat_pop_empty);
            try std.testing.expectEqual(int_seq, nat_seq);
            try std.testing.expectEqual(int_wr, nat_wr);
            try std.testing.expectEqualSlices(u8, &int_entry, &nat_entry);
        }
    }

    // 2. enqueueRemoteActionCommandPacketNative (0x08031B28), dequeueRemoteActionCommandPacketNative (0x08031C98), dequeueExtendedRemoteActionCommandPacketNative (0x08031D84)
    {
        const pkt_addr: u32 = 0x0201_FD00;
        const out_addr: u32 = 0x0201_FE00;

        for ([_]struct { rx_idx: u8, len: u16 }{
            .{ .rx_idx = 0, .len = 0 },
            .{ .rx_idx = 3, .len = 20 },
            .{ .rx_idx = 15, .len = 128 },
        }) |tc| {
            var pkt: [134]u8 = undefined;
            pkt[0] = 0x3F;
            pkt[1] = 1;
            pkt[2] = 0x05;
            pkt[3] = 0x00;
            pkt[4] = @truncate(tc.len);
            pkt[5] = @truncate(tc.len >> 8);
            for (pkt[6..], 0..) |*b, i| b.* = @truncate(0xA0 +% i);

            oracle.resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 0x1AAF, tc.rx_idx);
            oracle.writeBytes(pkt_addr, &pkt);
            turn.cycle.enqueueRemoteActionCommandPacketNative(pkt_addr);
            var nat_slot: [136]u8 = undefined;
            oracle.readBytes(tm +% 0x122C +% (@as(u32, tc.rx_idx) *% 136), &nat_slot);
            const nat_tail = rt.bus_read8(tm +% 0x1AAF);

            oracle.resetWram();
            rt.bus_write8(tm +% 0x1AAF, tc.rx_idx);
            oracle.writeBytes(pkt_addr, &pkt);
            _ = oracle.runInterp(0x08031B28, .{ pkt_addr, 0, 0, 0 });
            var int_slot: [136]u8 = undefined;
            oracle.readBytes(tm +% 0x122C +% (@as(u32, tc.rx_idx) *% 136), &int_slot);
            const int_tail = rt.bus_read8(tm +% 0x1AAF);

            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_slot, &nat_slot);
        }

        // Dequeue cases: 0=empty, 1=self-sender, 2=seq match (20B), 3=stale seq then match (20B), 4=seq match (128B)
        for ([_]u8{ 0, 1, 2, 3, 4 }) |cid| {
            const seedDeq = struct {
                fn f(case_id: u8, p_addr: u32) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0); // local slot = 0
                    rt.bus_write8(tm +% 0x1AAE, 14);
                    rt.bus_write8(tm +% 0x1AAF, 14);
                    rt.bus_write16(tm +% 0x24 +% 2, 7); // expected seq for slot 1 = 7

                    var p: [134]u8 = undefined;
                    for (&p, 0..) |*b, i| b.* = @truncate(0x10 +% i);
                    p[0] = 0x3F;
                    p[4] = if (case_id == 4) 0x80 else 0x14;
                    p[5] = 0;

                    if (case_id == 0) {
                        // empty (tag != 0x3F)
                    } else if (case_id == 1) {
                        p[1] = 0; // self sender
                        oracle.writeBytes(p_addr, &p);
                        turn.cycle.enqueueRemoteActionCommandPacketNative(p_addr);
                    } else if (case_id == 2 or case_id == 4) {
                        p[1] = 1;
                        p[2] = 7;
                        p[3] = 0;
                        oracle.writeBytes(p_addr, &p);
                        turn.cycle.enqueueRemoteActionCommandPacketNative(p_addr);
                    } else if (case_id == 3) {
                        // stale seq=5 at idx 14, valid seq=7 at idx 15 (wrap to 0)
                        p[1] = 1;
                        p[2] = 5;
                        p[3] = 0;
                        oracle.writeBytes(p_addr, &p);
                        turn.cycle.enqueueRemoteActionCommandPacketNative(p_addr);
                        p[2] = 7;
                        p[6] = 0xEE;
                        oracle.writeBytes(p_addr, &p);
                        turn.cycle.enqueueRemoteActionCommandPacketNative(p_addr);
                    }
                }
            }.f;

            const is_ext = cid == 4;
            seedDeq(cid, pkt_addr);
            const nat_ret = if (is_ext) turn.cycle.dequeueExtendedRemoteActionCommandPacketNative(out_addr) else turn.cycle.dequeueRemoteActionCommandPacketNative(out_addr);
            var nat_out: [128]u8 = undefined;
            oracle.readBytes(out_addr, &nat_out);
            const nat_tm_rx = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAE);
            const nat_seq1 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x26);
            const nat_send_tail = rt.bus_read16(types.addr.link_send_tail_idx);

            seedDeq(cid, pkt_addr);
            const int_ret: i32 = @bitCast(oracle.runInterp(if (is_ext) @as(u32, 0x08031D84) else 0x08031C98, .{ out_addr, 0, 0, 0 }));
            var int_out: [128]u8 = undefined;
            oracle.readBytes(out_addr, &int_out);
            const int_tm_rx = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAE);
            const int_seq1 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x26);
            const int_send_tail = rt.bus_read16(types.addr.link_send_tail_idx);

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqual(int_tm_rx, nat_tm_rx);
            try std.testing.expectEqual(int_seq1, nat_seq1);
            try std.testing.expectEqual(int_send_tail, nat_send_tail);
            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 3. Link mode transitions: 0x08031880, 0x080318F8, 0x08031964, 0x080319D4, 0x08031A58
    {
        for ([_]u32{ 0x08031880, 0x080318F8, 0x08031964, 0x080319D4, 0x08031A58 }) |fn_addr| {
            const seedMode = struct {
                fn f() void {
                    oracle.resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 1, 9);
                    rt.bus_write16(tm +% 4, 9);
                    rt.bus_write32(types.addr.link_sio_status, 5); // skip echo poll loop
                    rt.bus_write16(types.addr.link_send_head_idx, 17);
                    rt.bus_write16(types.addr.link_send_tail_idx, 3);
                    for (0..4) |i| {
                        rt.bus_write16(types.addr.link_recv_read_idx +% (@as(u32, @intCast(i)) << 1), @intCast(10 + i));
                    }
                    rt.bus_write8(0x0300_4448, 0x55);
                    rt.bus_write8(types.addr.link_player_ready_mask, 0x0F);
                    rt.bus_write8(types.addr.link_player_ack_mask, 0x0F);
                    rt.bus_write16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x212, 0x1234);
                }
            }.f;

            seedMode();
            switch (fn_addr) {
                0x08031880 => turn.cycle.enterLinkBattleInputModeNative(),
                0x080318F8 => turn.cycle.enterLinkLobbyHostWaitModeNative(),
                0x08031964 => turn.cycle.enterLinkLobbyClientWaitModeNative(),
                0x080319D4 => turn.cycle.enterLinkResumeSyncModeNative(),
                0x08031A58 => turn.cycle.exitLinkModeAndClearFlagsNative(),
                else => unreachable,
            }
            var nat_tm: [0x20]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            var nat_timer: [16]u8 = undefined;
            oracle.readBytes(types.addr.link_sio_timer_state, &nat_timer);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_rwr: [8]u8 = undefined;
            oracle.readBytes(types.addr.link_recv_write_idx, &nat_rwr);
            const nat_flags = [3]u8{
                rt.bus_read8(0x0300_4448),
                rt.bus_read8(types.addr.link_player_ready_mask),
                rt.bus_read8(types.addr.link_player_ack_mask),
            };
            const nat_212 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x212);

            seedMode();
            _ = oracle.runInterp(fn_addr, .{ 0, 0, 0, 0 });
            var int_tm: [0x20]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            var int_timer: [16]u8 = undefined;
            oracle.readBytes(types.addr.link_sio_timer_state, &int_timer);
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_rwr: [8]u8 = undefined;
            oracle.readBytes(types.addr.link_recv_write_idx, &int_rwr);
            const int_flags = [3]u8{
                rt.bus_read8(0x0300_4448),
                rt.bus_read8(types.addr.link_player_ready_mask),
                rt.bus_read8(types.addr.link_player_ack_mask),
            };
            const int_212 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x212);

            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_timer, &nat_timer);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_rwr, &nat_rwr);
            try std.testing.expectEqualSlices(u8, &int_flags, &nat_flags);
            try std.testing.expectEqual(int_212, nat_212);
        }
    }
}

test "oracle 9I.4-b2: link abort/validity, result summary, army snapshots & save sync/commit" {
    // 1. pollLinkSlotValidityNative (0x08031F38) & stepLinkAbortCheckProcNative (0x08031EE8)
    {
        for ([_]struct { phase: u32, siocnt: u16, active: u32 }{
            .{ .phase = 0, .siocnt = 0, .active = 0 },
            .{ .phase = 1, .siocnt = 0x0020, .active = 1 },
        }) |tc| {
            const seedAbort = struct {
                fn f(c: @TypeOf(tc)) void {
                    oracle.resetWram();
                    rt.bus_write32(types.addr.link_sio_phase, c.phase);
                    rt.bus_write32(types.addr.link_sio_active_flag, c.active);
                    rt.bus_write16(types.addr.reg_siocnt, c.siocnt);
                    rt.bus_write32(types.addr.link_sio_status, 5); // skip echo poll
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 0x1E, 9);
                    rt.bus_write16(tm +% 4, 2);
                }
            }.f;

            seedAbort(tc);
            const nat_valid = turn.cycle.pollLinkSlotValidityNative();
            const nat_slot = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 6);

            seedAbort(tc);
            const int_valid = oracle.runInterp(0x08031F38, .{ 0, 0, 0, 0 }) != 0;
            const int_slot = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 6);
            try std.testing.expectEqual(int_valid, nat_valid);
            try std.testing.expectEqual(int_slot, nat_slot);

            seedAbort(tc);
            turn.cycle.stepLinkAbortCheckProcNative();
            const nat_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const nat_32 = rt.bus_read8(types.addr.battle_ui_state +% 0x32);
            const nat_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            seedAbort(tc);
            _ = oracle.runInterp(0x08031EE8, .{ 0, 0, 0, 0 });
            const int_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const int_32 = rt.bus_read8(types.addr.battle_ui_state +% 0x32);
            const int_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);
            try std.testing.expectEqual(int_p4, nat_p4);
            try std.testing.expectEqual(int_32, nat_32);
            try std.testing.expectEqual(int_proc, nat_proc);
        }
    }

    // 2. sendLinkResultSummaryPacketNative (0x08031FA0), populateArmyAliveTableFromLinkNative (0x08032000), snapshotConnectedArmiesForBattleNative (0x08032054)
    {
        for ([_]u8{ 0, 15, 16 }) |tick| {
            oracle.resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 0, 2);
            rt.bus_write8(tm +% 6, 1);
            rt.bus_write8(tm +% 0x1E, tick);
            for (0..12) |i| rt.bus_write8(types.addr.result_summary_buf +% @as(u32, @intCast(i)), @truncate(0x50 + i));
            turn.cycle.sendLinkResultSummaryPacketNative();
            const nat_tick = rt.bus_read8(tm +% 0x1E);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_ring: [64]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &nat_ring);

            oracle.resetWram();
            rt.bus_write8(tm +% 0, 2);
            rt.bus_write8(tm +% 6, 1);
            rt.bus_write8(tm +% 0x1E, tick);
            for (0..12) |i| rt.bus_write8(types.addr.result_summary_buf +% @as(u32, @intCast(i)), @truncate(0x50 + i));
            _ = oracle.runInterp(0x08031FA0, .{ 0, 0, 0, 0 });
            const int_tick = rt.bus_read8(tm +% 0x1E);
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_ring: [64]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &int_ring);

            try std.testing.expectEqual(int_tick, nat_tick);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_ring, &nat_ring);
        }

        for ([_]struct { mask: u8, slot: u8 }{
            .{ .mask = 0x05, .slot = 0 },
            .{ .mask = 0x0F, .slot = 2 },
        }) |tc| {
            oracle.resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 9, tc.mask);
            rt.bus_write8(tm +% 6, tc.slot);
            rt.bus_write32(types.addr.frame_gate_mask, 0x1234_5678);
            turn.cycle.populateArmyAliveTableFromLinkNative();
            turn.cycle.snapshotConnectedArmiesForBattleNative();
            var nat_alive: [8]u8 = undefined;
            oracle.readBytes(types.addr.army_alive_table, &nat_alive);
            const nat_bui = rt.bus_read8(types.addr.battle_ui_state +% 0x39 +% tc.slot);
            var nat_snap: [8]u8 = undefined;
            oracle.readBytes(tm +% 0x1AB0, &nat_snap);

            oracle.resetWram();
            rt.bus_write8(tm +% 9, tc.mask);
            rt.bus_write8(tm +% 6, tc.slot);
            rt.bus_write32(types.addr.frame_gate_mask, 0x1234_5678);
            _ = oracle.runInterp(0x08032000, .{ 0, 0, 0, 0 });
            _ = oracle.runInterp(0x08032054, .{ 0, 0, 0, 0 });
            var int_alive: [8]u8 = undefined;
            oracle.readBytes(types.addr.army_alive_table, &int_alive);
            const int_bui = rt.bus_read8(types.addr.battle_ui_state +% 0x39 +% tc.slot);
            var int_snap: [8]u8 = undefined;
            oracle.readBytes(tm +% 0x1AB0, &int_snap);

            try std.testing.expectEqualSlices(u8, &int_alive, &nat_alive);
            try std.testing.expectEqual(int_bui, nat_bui);
            try std.testing.expectEqualSlices(u8, &int_snap, &nat_snap);
        }
    }

    // 3. packLocalSaveFlagsAndRecordsNative (0x08032D68), syncLinkLobbyStage2HostAckNative (0x08032EDC), syncLinkLobbyClientAckNative (0x08032F50), commitLinkLobbySaveFlagsAndRecordsNative (0x08032FC8)
    {
        const seedSave = struct {
            fn f() void {
                oracle.resetWram();
                for (0..32) |i| rt.bus_write8(types.addr.save_flags +% @as(u32, @intCast(i)), @truncate(0x20 + i));
                // Slot 0: active (record+0x15 != 0xFF); Slot 1: empty (record+0x15 == 0xFF); Slot 2: active
                for (0..3) |s| {
                    const base = types.addr.save_records +% (@as(u32, @intCast(s)) << 5);
                    for (0..32) |i| rt.bus_write8(base +% @as(u32, @intCast(i)), @truncate(0x60 + s * 16 + i));
                    rt.bus_write8(base +% 0x14, 0);
                    if (s == 1) rt.bus_write8(base +% 0x15, 0xFF);
                }
                // Fill destination with sentinel to verify 17-byte zeroing & exact copies
                for (0..0x100) |i| rt.bus_write8(types.addr.link_lobby_save_buf +% @as(u32, @intCast(i)), 0xAA);
            }
        }.f;

        seedSave();
        turn.cycle.packLocalSaveFlagsAndRecordsNative();
        var nat_buf: [0x100]u8 = undefined;
        oracle.readBytes(types.addr.link_lobby_save_buf, &nat_buf);

        seedSave();
        _ = oracle.runInterp(0x08032D68, .{ 0, 0, 0, 0 });
        var int_buf: [0x100]u8 = undefined;
        oracle.readBytes(types.addr.link_lobby_save_buf, &int_buf);
        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

        for ([_]u8{ 0, 1 }) |tm0| {
            const seedCommit = struct {
                fn f(m0: u8) void {
                    oracle.resetWram();
                    rt.bus_write8(rt.bus_read32(types.addr.turn_mode_ptr), m0);
                    for (0..0x200) |i| rt.bus_write8(types.addr.link_merged_save_buf +% @as(u32, @intCast(i)), @truncate(0x41 +% i));
                }
            }.f;

            seedCommit(tm0);
            turn.cycle.commitLinkLobbySaveFlagsAndRecordsNative();
            var nat_sf: [32]u8 = undefined;
            oracle.readBytes(types.addr.save_flags, &nat_sf);
            var nat_sr: [12 * 32]u8 = undefined;
            oracle.readBytes(types.addr.save_records, &nat_sr);

            seedCommit(tm0);
            _ = oracle.runInterp(0x08032FC8, .{ 0, 0, 0, 0 });
            var int_sf: [32]u8 = undefined;
            oracle.readBytes(types.addr.save_flags, &int_sf);
            var int_sr: [12 * 32]u8 = undefined;
            oracle.readBytes(types.addr.save_records, &int_sr);

            try std.testing.expectEqualSlices(u8, &int_sf, &nat_sf);
            try std.testing.expectEqualSlices(u8, &int_sr, &nat_sr);
        }

        for ([_]struct { frame: u32, conn: u8, mask: u8 }{
            .{ .frame = 0x10, .conn = 0x03, .mask = 0x01 },
            .{ .frame = 0x10, .conn = 0x03, .mask = 0x03 },
            .{ .frame = 0x13, .conn = 0x03, .mask = 0x03 },
        }) |tc| {
            const seedSync = struct {
                fn f(c: @TypeOf(tc)) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, c.conn);
                    rt.bus_write32(types.addr.frame_gate_mask, c.frame);
                    rt.bus_write8(types.addr.link_player_ack_mask, c.mask);
                    rt.bus_write8(types.addr.link_player_ready_mask, c.mask);
                    rt.bus_write16(types.addr.link_send_head_idx, 9);
                }
            }.f;

            seedSync(tc);
            const nat_h = turn.cycle.syncLinkLobbyStage2HostAckNative();
            const nat_c = turn.cycle.syncLinkLobbyClientAckNative();
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const nat_ov2 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 2);

            seedSync(tc);
            const int_h = oracle.runInterp(0x08032EDC, .{ 0, 0, 0, 0 }) != 0;
            const int_c = oracle.runInterp(0x08032F50, .{ 0, 0, 0, 0 }) != 0;
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const int_ov2 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 2);

            try std.testing.expectEqual(int_h, nat_h);
            try std.testing.expectEqual(int_c, nat_c);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqual(int_ov2, nat_ov2);
        }
    }
}

test "oracle 9I.4-b2: lobby UI, checkerboard BG, status icons, overlay stage & handshake proc" {
    // 1. initLinkLobbyCheckerboardBgNative (0x08032130)
    {
        oracle.resetWram();
        turn_init_bg: {
            ui.menus.initLinkLobbyCheckerboardBgNative(8);
            break :turn_init_bg;
        }
        var nat_bg: [2048]u8 = undefined;
        oracle.readBytes(types.addr.ai_map_overlay_buf, &nat_bg);

        oracle.resetWram();
        _ = oracle.runInterp(0x08032130, .{ 8, 0, 0, 0 });
        var int_bg: [2048]u8 = undefined;
        oracle.readBytes(types.addr.ai_map_overlay_buf, &int_bg);
        try std.testing.expectEqualSlices(u8, &int_bg, &nat_bg);
    }

    // 2. switchTurnOverlayStageNative (0x08032B34), resetLinkLobbyPlayersAndStage3Native (0x08032E78), stepLinkCancelWaitProcNative (0x08032988)
    {
        for ([_]struct { cur: u16, next: u16, param: u16 }{
            .{ .cur = 2, .next = 2, .param = 5 },
            .{ .cur = 0, .next = 1, .param = 2 },
        }) |tc| {
            oracle.resetWram();
            const nat_ret = turn.cycle.switchTurnOverlayStageNative(tc.cur, tc.next, tc.param);
            var nat_tile: [0x100]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_tile);
            var nat_anim: [0x80]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &nat_anim);

            oracle.resetWram();
            const int_ret: u16 = @truncate(oracle.runInterp(0x08032B34, .{ tc.cur, tc.next, tc.param, 0 }));
            var int_tile: [0x100]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_tile);
            var int_anim: [0x80]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqualSlices(u8, &int_tile, &nat_tile);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }

        // resetLinkLobbyPlayersAndStage3Native (0x08032E78)
        {
            const seedReset = struct {
                fn f() void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 9, 0x05);
                    for (0..4) |i| {
                        rt.bus_write8(tm +% 0xA +% @as(u32, @intCast(i)), 5);
                        rt.bus_write8(types.addr.link_player_ready_counts +% @as(u32, @intCast(i)), 9);
                    }
                    rt.bus_write8(types.addr.save_records +% 0x15, 0xFF);
                    rt.bus_write8(types.addr.save_records +% 32 +% 0x15, 0xFF);
                    rt.bus_write8(types.addr.save_records +% 64 +% 0x15, 0xFF);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr), 1);
                }
            }.f;

            seedReset();
            turn.cycle.resetLinkLobbyPlayersAndStage3Native();
            const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var nat_tm_a: [4]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr) +% 0xA, &nat_tm_a);

            seedReset();
            _ = oracle.runInterp(0x08032E78, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var int_tm_a: [4]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr) +% 0xA, &int_tm_a);

            try std.testing.expectEqual(int_ov, nat_ov);
            try std.testing.expectEqualSlices(u8, &int_tm_a, &nat_tm_a);
        }

        // stepLinkCancelWaitProcNative (0x08032988)
        for ([_]u16{ 0, 2 }) |keys| {
            const ai_input_buf: u32 = 0x0201_FE00;
            const seedCancel = struct {
                fn f(k: u16, buf: u32) void {
                    oracle.resetWram();
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, buf);
                    rt.bus_write16(buf +% 4, k);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr), 2);
                }
            }.f;

            seedCancel(keys, ai_input_buf);
            turn.cycle.stepLinkCancelWaitProcNative();
            const nat_flag = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            seedCancel(keys, ai_input_buf);
            _ = oracle.runInterp(0x08032988, .{ 0, 0, 0, 0 });
            const int_flag = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            try std.testing.expectEqual(int_flag, nat_flag);
            try std.testing.expectEqual(int_ov, nat_ov);
        }
    }

    // 3. drawLinkSyncDebugCountersNative (0x08031E70), drawLinkLobbyPlayerStatusIconsNative (0x080329F8), stepLinkLobbyStatusUiProcNative (0x0803269C)
    {
        oracle.resetWram();
        rt.bus_write16(0x0300_6724, 0x4770); // bx lr stub for hw.func_0801B888
        const tm = rt.bus_read32(types.addr.turn_mode_ptr);
        for (0..4) |i| rt.bus_write8(tm +% 0x16 +% @as(u32, @intCast(i)), @truncate(10 + i * 7));
        rt.bus_write8(tm +% 0x1B, 42);
        ui.menus.drawLinkSyncDebugCountersNative();
        var nat_oam: [64]u8 = undefined;
        oracle.readBytes(types.addr.oam_queue, &nat_oam);

        oracle.resetWram();
        rt.bus_write16(0x0300_6724, 0x4770);
        for (0..4) |i| rt.bus_write8(tm +% 0x16 +% @as(u32, @intCast(i)), @truncate(10 + i * 7));
        rt.bus_write8(tm +% 0x1B, 42);
        _ = oracle.runInterp(0x08031E70, .{ 0, 0, 0, 0 });
        var int_oam: [64]u8 = undefined;
        oracle.readBytes(types.addr.oam_queue, &int_oam);
        try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);

        for ([_]i16{ 2, 0, 1 }) |mode| {
            const seedIcons = struct {
                fn f() void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const t = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(t +% 9, 0x05);
                    rt.bus_write8(t +% 0xA, 2); // <= 4 icon
                    rt.bus_write8(t +% 0xB, 5); // > 4 name
                    rt.bus_write8(t +% 0xC, 5); // > 4 name
                    rt.bus_write8(t +% 0xD, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 0);
                    for (0..4) |s| {
                        rt.bus_write8(types.addr.link_lobby_player_names +% (@as(u32, @intCast(s)) *% 13), 'A');
                    }
                }
            }.f;

            seedIcons();
            ui.menus.drawLinkLobbyPlayerStatusIconsNative(mode);
            var nat_tile: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_tile);

            seedIcons();
            _ = oracle.runInterp(0x080329F8, .{ @bitCast(@as(i32, mode)), 0, 0, 0 });
            var int_tile: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_tile);
            try std.testing.expectEqualSlices(u8, &int_tile, &nat_tile);
        }

        // stepLinkLobbyStatusUiProcNative (0x0803269C) across overlay modes 3, 1, 0 and statuses 0..5
        for ([_]struct { ov_mode: u16, tm0: u8, y: u16 }{
            .{ .ov_mode = 3, .tm0 = 1, .y = 0x10 },
            .{ .ov_mode = 1, .tm0 = 2, .y = 0x20 },
            .{ .ov_mode = 0, .tm0 = 1, .y = 0x80 },
        }) |tc| {
            const proc_addr: u32 = types.addr.proc_table;
            const seedUiProc = struct {
                fn f(c: @TypeOf(tc), p: u32) void {
                    oracle.resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    rt.bus_write16(p +% 0x1C, c.y);
                    rt.bus_write32(types.addr.frame_gate_mask, 8);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr) +% 2, c.ov_mode);
                    const t = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(t +% 0, c.tm0);
                    rt.bus_write8(t +% 6, 0);
                    rt.bus_write8(t +% 9, 0x0F);
                    rt.bus_write8(t +% 0xA, 0);
                    rt.bus_write8(t +% 0xB, 1);
                    rt.bus_write8(t +% 0xC, 3);
                    rt.bus_write8(t +% 0xD, 4);
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x10000]))[0..0x2000], 0);
                    @memset(@as([*]u8, @ptrCast(&rt.palette.?[0]))[0..0x400], 0);
                }
            }.f;

            seedUiProc(tc, proc_addr);
            ui.menus.stepLinkLobbyStatusUiProcNative(proc_addr);
            const nat_y = rt.bus_read16(proc_addr +% 0x1C);
            var nat_pal: [512]u8 = undefined;
            oracle.readBytes(types.addr.palette_shadow_buf +% 0x200, &nat_pal);

            seedUiProc(tc, proc_addr);
            _ = oracle.runInterp(0x0803269C, .{ proc_addr, 0, 0, 0 });
            const int_y = rt.bus_read16(proc_addr +% 0x1C);
            var int_pal: [512]u8 = undefined;
            oracle.readBytes(types.addr.palette_shadow_buf +% 0x200, &int_pal);

            try std.testing.expectEqual(int_y, nat_y);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
        }

        // initLinkLobbyUiScreenNative (0x080322EC)
        {
            const seedUiScreen = struct {
                fn f() void {
                    oracle.resetWram();
                    const t = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(t +% 6, 1);
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0]))[0..0x18000], 0);
                    @memset(@as([*]u8, @ptrCast(&rt.palette.?[0]))[0..0x400], 0);
                }
            }.f;

            seedUiScreen();
            ui.menus.initLinkLobbyUiScreenNative();
            const nat_tm1e = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1E);
            const nat_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var nat_pal: [512]u8 = undefined;
            oracle.readBytes(types.addr.palette_shadow_buf, &nat_pal);
            var nat_bg: [512]u8 = undefined;
            oracle.readBytes(types.addr.link_lobby_bg_overlay_buf, &nat_bg);

            seedUiScreen();
            _ = oracle.runInterp(0x080322EC, .{ 0, 0, 0, 0 });
            const int_tm1e = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1E);
            const int_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var int_pal: [512]u8 = undefined;
            oracle.readBytes(types.addr.palette_shadow_buf, &int_pal);
            var int_bg: [512]u8 = undefined;
            oracle.readBytes(types.addr.link_lobby_bg_overlay_buf, &int_bg);

            try std.testing.expectEqual(int_tm1e, nat_tm1e);
            try std.testing.expectEqual(int_ov0, nat_ov0);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
            try std.testing.expectEqualSlices(u8, &int_bg, &nat_bg);
        }
    }

    // 4. stepLinkLobbyHandshakeProcNative (0x08032B98)
    {
        const ai_input_buf: u32 = 0x0201_FE00;
        for ([_]u8{ 0, 1, 2, 3 }) |cid| {
            const seedHs = struct {
                fn f(case_id: u8, buf: u32) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, buf);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr), 0);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write8(tm +% 0xA, 5);
                    rt.bus_write8(tm +% 0xB, 5);
                    if (case_id == 0) {
                        rt.bus_write8(tm +% 9, 0x01); // countConnectedLinkPlayers == 1 -> stage 1
                    } else if (case_id == 1) {
                        rt.bus_write8(tm +% 0x1F, 11); // watchdog fails -> phase 7 & clear proc
                    } else if (case_id == 2) {
                        rt.bus_write16(buf +% 4, 1); // host A pressed -> sends 0xFF packet & phase 6
                    } else if (case_id == 3) {
                        rt.bus_write8(tm +% 6, 1); // client slot 1 receives 0xFF packet
                        rt.bus_write16(tm +% 0x24, 0);
                        const pkt_addr: u32 = 0x0201_FD00;
                        rt.bus_write8(pkt_addr, 0x3F);
                        rt.bus_write8(pkt_addr +% 1, 0);
                        rt.bus_write16(pkt_addr +% 2, 0);
                        rt.bus_write16(pkt_addr +% 4, 20);
                        rt.bus_write8(pkt_addr +% 6, 0xFF);
                        turn.cycle.enqueueRemoteActionCommandPacketNative(pkt_addr);
                    }
                }
            }.f;

            seedHs(cid, ai_input_buf);
            turn.cycle.stepLinkLobbyHandshakeProcNative();
            const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            const nat_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const nat_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            seedHs(cid, ai_input_buf);
            _ = oracle.runInterp(0x08032B98, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            const int_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const int_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            try std.testing.expectEqual(int_ov, nat_ov);
            try std.testing.expectEqual(int_p4, nat_p4);
            try std.testing.expectEqual(int_proc, nat_proc);
        }
    }
}

test "oracle 9I.4-u1: link lobby UI, slide, fade, and cursor procs vs interpreter" {
    oracle.ensureInit();

    // 1. ui.copyFixed16NullTerminatedNative (0x08033094)
    {
        const cases = [_][]const u8{
            "ANDY",
            "0123456789ABCDEF",
            "",
        };
        const src_addr: u32 = 0x0201_FC00;
        const dst_addr: u32 = 0x0201_FC40;
        for (cases) |txt| {
            const seed = struct {
                fn f(s_addr: u32, d_addr: u32, bytes: []const u8) void {
                    oracle.resetWram();
                    var i: u32 = 0;
                    while (i < 24) : (i += 1) {
                        rt.bus_write8(s_addr +% i, 0);
                        rt.bus_write8(d_addr +% i, 0xAA);
                    }
                    for (bytes, 0..) |b, idx| {
                        rt.bus_write8(s_addr +% @as(u32, @intCast(idx)), b);
                    }
                }
            }.f;

            seed(src_addr, dst_addr, txt);
            ui.menus.copyFixed16NullTerminatedNative(dst_addr, src_addr);
            var nat_out: [16]u8 = undefined;
            for (0..16) |k| nat_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            seed(src_addr, dst_addr, txt);
            _ = oracle.runInterp(0x08033094, .{ dst_addr, src_addr, 0, 0 });
            var int_out: [16]u8 = undefined;
            for (0..16) |k| int_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 2. turn.tickLinkLobbyReadyProcNative (0x080330AC)
    {
        for ([_]u8{ 0, 1, 2 }) |cid| {
            const seed = struct {
                fn f(case_id: u8) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, if (case_id == 0) 0 else 1);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, if (case_id == 1) 0x01 else 0x03);
                    rt.bus_write8(tm +% 0x1E, if (case_id == 2) 0x03 else 0x01);
                    rt.bus_write8(tm +% 0x1F, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, if (case_id == 2) 1 else 0);
                }
            }.f;

            seed(cid);
            const nat_ret = turn.cycle.tickLinkLobbyReadyProcNative();
            const tm_n = rt.bus_read32(types.addr.turn_mode_ptr);
            var nat_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| nat_tm[k] = rt.bus_read8(tm_n +% @as(u32, @intCast(k)));

            seed(cid);
            const int_ret = @as(u8, @truncate(oracle.runInterp(0x080330AC, .{ 0, 0, 0, 0 })));
            const tm_i = rt.bus_read32(types.addr.turn_mode_ptr);
            var int_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| int_tm[k] = rt.bus_read8(tm_i +% @as(u32, @intCast(k)));

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        }
    }

    // 3. ui.tickLinkPaletteFadeOutProcNative (0x080333D0) & ui.tickLinkPaletteFadeStepProcNative (0x08033420)
    {
        for ([_]u16{ 0, 1, 2 }) |step| {
            const seed = struct {
                fn f(s: u16) void {
                    oracle.resetWram();
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write16(p +% 0x1C, s);
                    rt.bus_write32(types.addr.frame_gate_mask, 0);
                    rt.bus_write32(types.addr.palette_shadow_buf, 0x7FFF_1234);
                }
            }.f;

            const proc_ptr = types.addr.proc_table +% types.proc_slot_stride;
            seed(step);
            ui.menus.tickLinkPaletteFadeOutProcNative(proc_ptr);
            const nat_s1c = rt.bus_read16(proc_ptr +% 0x1C);
            const nat_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const nat_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            seed(step);
            _ = oracle.runInterp(0x080333D0, .{ proc_ptr, 0, 0, 0 });
            const int_s1c = rt.bus_read16(proc_ptr +% 0x1C);
            const int_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const int_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            try std.testing.expectEqual(int_s1c, nat_s1c);
            try std.testing.expectEqual(int_s12, nat_s12);
            try std.testing.expectEqual(int_pal, nat_pal);
        }

        for ([_]u16{ 0, 1, 5 }) |step| {
            const seed = struct {
                fn f(s: u16) void {
                    oracle.resetWram();
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write16(p +% 0x1E, s);
                    rt.bus_write32(types.addr.palette_shadow_buf, 0x5A5A_2108);
                }
            }.f;

            const proc_ptr = types.addr.proc_table +% types.proc_slot_stride;
            seed(step);
            ui.menus.tickLinkPaletteFadeStepProcNative(proc_ptr);
            const nat_s1e = rt.bus_read16(proc_ptr +% 0x1E);
            const nat_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const nat_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            seed(step);
            _ = oracle.runInterp(0x08033420, .{ proc_ptr, 0, 0, 0 });
            const int_s1e = rt.bus_read16(proc_ptr +% 0x1E);
            const int_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const int_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            try std.testing.expectEqual(int_s1e, nat_s1e);
            try std.testing.expectEqual(int_s12, nat_s12);
            try std.testing.expectEqual(int_pal, nat_pal);
        }
    }

    // 4. turn.countReadyLinkPlayersProcNative (0x08033510) & turn.resetLinkTurnSessionIfState7ProcNative (0x0803365C)
    {
        for ([_]u8{ 0, 1, 2 }) |cid| {
            const seed = struct {
                fn f(case_id: u8) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, if (case_id == 0) 0 else 1);
                    rt.bus_write8(tm +% 8, 0x0F);
                    rt.bus_write8(tm +% 9, if (case_id == 1) 0x07 else 0x0F);
                    rt.bus_write8(tm +% 0x1E, if (case_id == 2) 0x0F else 0x03);
                }
            }.f;

            seed(cid);
            turn.cycle.countReadyLinkPlayersProcNative();
            const tm_n = rt.bus_read32(types.addr.turn_mode_ptr);
            var nat_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| nat_tm[k] = rt.bus_read8(tm_n +% @as(u32, @intCast(k)));

            seed(cid);
            _ = oracle.runInterp(0x08033510, .{ 0, 0, 0, 0 });
            const tm_i = rt.bus_read32(types.addr.turn_mode_ptr);
            var int_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| int_tm[k] = rt.bus_read8(tm_i +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        }

        for ([_]u16{ 4, 7 }) |st| {
            const seed = struct {
                fn f(s: u16) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, s);
                    rt.bus_write8(tm +% 6, 1);
                    rt.bus_write8(tm +% 0x1E, 0x0F);
                    rt.bus_write8(tm +% 0x1F, 5);
                }
            }.f;

            seed(st);
            turn.cycle.resetLinkTurnSessionIfState7ProcNative();
            const tm_n = rt.bus_read32(types.addr.turn_mode_ptr);
            var nat_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| nat_tm[k] = rt.bus_read8(tm_n +% @as(u32, @intCast(k)));

            seed(st);
            _ = oracle.runInterp(0x0803365C, .{ 0, 0, 0, 0 });
            const tm_i = rt.bus_read32(types.addr.turn_mode_ptr);
            var int_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| int_tm[k] = rt.bus_read8(tm_i +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        }
    }

    // 5. turn.handleLinkSelectInputProcNative (0x0803375C), stepLinkLobbySlotCursorNative (0x080337A8),
    //    initLinkLobbySlotSelectionProcNative (0x08033878), updateLinkConfirmStateProcNative (0x08033A28)
    {
        const input_buf: u32 = 0x0201_FC80;
        for ([_]u16{ 0x0040, 0x0080, 0x0001, 0x0002 }) |btn| {
            const seed = struct {
                fn f(b: u16, ibuf: u32) void {
                    oracle.resetWram();
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                    rt.bus_write16(ibuf +% 8, b);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 3, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 4, 0);
                    rt.bus_write16(ov +% 6, 0);
                    rt.bus_write8(ov +% 0xA, 0);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 8, 0x0F);
                    rt.bus_write8(tm +% 9, 0x0F);
                }
            }.f;

            seed(btn, input_buf);
            turn.cycle.stepLinkLobbySlotCursorNative();
            const ov_n = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_slot = rt.bus_read16(ov_n +% 4);
            const nat_prev = rt.bus_read16(ov_n +% 6);
            const nat_par = rt.bus_read8(ov_n +% 0xA);

            seed(btn, input_buf);
            _ = oracle.runInterp(0x080337A8, .{ 0, 0, 0, 0 });
            const ov_i = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_slot = rt.bus_read16(ov_i +% 4);
            const int_prev = rt.bus_read16(ov_i +% 6);
            const int_par = rt.bus_read8(ov_i +% 0xA);
            try std.testing.expectEqual(int_slot, nat_slot);
            try std.testing.expectEqual(int_prev, nat_prev);
            try std.testing.expectEqual(int_par, nat_par);

            seed(btn, input_buf);
            turn.cycle.handleLinkSelectInputProcNative();
            const nat_ov9 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 9);
            const nat_tm4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);

            seed(btn, input_buf);
            _ = oracle.runInterp(0x0803375C, .{ 0, 0, 0, 0 });
            const int_ov9 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 9);
            const int_tm4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            try std.testing.expectEqual(int_ov9, nat_ov9);
            try std.testing.expectEqual(int_tm4, nat_tm4);
        }

        // initLinkLobbySlotSelectionProcNative (0x08033878)
        {
            const seed = struct {
                fn f() void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 1);
                    rt.bus_write8(tm +% 8, 0x07);
                    rt.bus_write8(tm +% 9, 0x07);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 1);
                }
            }.f;
            seed();
            turn.cycle.initLinkLobbySlotSelectionProcNative();
            const ov_n = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_s4 = rt.bus_read16(ov_n +% 4);
            const nat_s6 = rt.bus_read16(ov_n +% 6);
            const nat_sa = rt.bus_read16(ov_n +% 0xA);

            seed();
            _ = oracle.runInterp(0x08033878, .{ 0, 0, 0, 0 });
            const ov_i = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_s4 = rt.bus_read16(ov_i +% 4);
            const int_s6 = rt.bus_read16(ov_i +% 6);
            const int_sa = rt.bus_read16(ov_i +% 0xA);
            try std.testing.expectEqual(int_s4, nat_s4);
            try std.testing.expectEqual(int_s6, nat_s6);
            try std.testing.expectEqual(int_sa, nat_sa);
        }

        // updateLinkConfirmStateProcNative (0x08033A28)
        for ([_]u8{ 0, 1 }) |slot_match| {
            const seed = struct {
                fn f(m: u8) void {
                    oracle.resetWram();
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(ov +% 0, 2);
                    rt.bus_write8(tm +% 6, 1);
                    rt.bus_write8(ov +% 9, if (m == 1) 1 else 2);
                }
            }.f;
            seed(slot_match);
            turn.cycle.updateLinkConfirmStateProcNative();
            const nat_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0);

            seed(slot_match);
            _ = oracle.runInterp(0x08033A28, .{ 0, 0, 0, 0 });
            const int_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0);
            try std.testing.expectEqual(int_ov0, nat_ov0);
        }
    }

    // 6. ui.initLinkSlotSlideInProcNative, stepLinkSlotSlideInProcNative, initLinkSlotSlideOutProcNative,
    //    stepLinkSlotSlideOutProcNative, drawLinkPlayerNameHeaderNative, stepLinkSlotPageSwitchNative,
    //    handleLinkSlotConfirmProcNative
    {
        const seedSlide = struct {
            fn f(t: u16, dir: u8) void {
                oracle.resetWram();
                const p = types.addr.proc_table +% types.proc_slot_stride;
                const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                rt.bus_write8(types.addr.active_proc_idx, 1);
                rt.bus_write16(p +% 0x12, 1);
                rt.bus_write16(ov +% 0xA, t);
                rt.bus_write8(ov +% 0x10, dir);
                rt.bus_write16(ov +% 4, 1);
                rt.bus_write16(ov +% 6, 1);
            }
        }.f;

        seedSlide(5, 1);
        ui.menus.initLinkSlotSlideInProcNative();
        const nat_in0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        seedSlide(5, 1);
        _ = oracle.runInterp(0x08033A60, .{ 0, 0, 0, 0 });
        const int_in0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        try std.testing.expectEqual(int_in0, nat_in0);

        for ([_]u16{ 0, 4, 14 }) |t| {
            seedSlide(t, 1);
            ui.menus.stepLinkSlotSlideInProcNative();
            const nat_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_t = rt.bus_read16(nat_ov +% 0xA);
            const nat_e = rt.bus_read16(nat_ov +% 0xE);
            const nat_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);
            const nat_hx = rt.bus_read16(types.addr.bg0_hofs_shadow);

            seedSlide(t, 1);
            _ = oracle.runInterp(0x08033AB8, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_t = rt.bus_read16(int_ov +% 0xA);
            const int_e = rt.bus_read16(int_ov +% 0xE);
            const int_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);
            const int_hx = rt.bus_read16(types.addr.bg0_hofs_shadow);

            try std.testing.expectEqual(int_t, nat_t);
            try std.testing.expectEqual(int_e, nat_e);
            try std.testing.expectEqual(int_s, nat_s);
            try std.testing.expectEqual(int_hx, nat_hx);
        }

        seedSlide(5, 2);
        ui.menus.initLinkSlotSlideOutProcNative();
        const nat_out0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        seedSlide(5, 2);
        _ = oracle.runInterp(0x08033B30, .{ 0, 0, 0, 0 });
        const int_out0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        try std.testing.expectEqual(int_out0, nat_out0);

        for ([_]u16{ 0, 4, 14 }) |t| {
            seedSlide(t, 2);
            ui.menus.stepLinkSlotSlideOutProcNative();
            const nat_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_t = rt.bus_read16(nat_ov +% 0xA);
            const nat_e = rt.bus_read16(nat_ov +% 0xE);
            const nat_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            seedSlide(t, 2);
            _ = oracle.runInterp(0x08033B88, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_t = rt.bus_read16(int_ov +% 0xA);
            const int_e = rt.bus_read16(int_ov +% 0xE);
            const int_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            try std.testing.expectEqual(int_t, nat_t);
            try std.testing.expectEqual(int_e, nat_e);
            try std.testing.expectEqual(int_s, nat_s);
        }

        // drawLinkPlayerNameHeaderNative (0x08033BFC), stepLinkSlotPageSwitchNative (0x08033C90),
        // handleLinkSlotConfirmProcNative (0x0803402C)
        const seedPanel = struct {
            fn f(btn: u16) void {
                oracle.resetWram();
                const ibuf: u32 = 0x0201_FC80;
                rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                rt.bus_write16(ibuf +% 4, btn);
                rt.bus_write16(ibuf +% 8, btn);
                const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                rt.bus_write16(ov +% 4, 0);
                rt.bus_write16(ov +% 6, 0);
                rt.bus_write8(ov +% 9, 1);
                rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                rt.bus_write8(types.addr.link_player_ready_counts +% 2, 1);
                const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                rt.bus_write8(tm +% 6, 0);
                const name_ptr = types.addr.link_player_name_buf;
                rt.bus_write32(name_ptr, 0x00444E41); // "AND"
            }
        }.f;

        seedPanel(0);
        ui.menus.drawLinkPlayerNameHeaderNative();
        var nat_hdr: [32]u8 = undefined;
        for (0..32) |k| nat_hdr[k] = rt.bus_read8(types.addr.bg_overlay_tilemap_buf +% @as(u32, @intCast(k)));
        seedPanel(0);
        _ = oracle.runInterp(0x08033BFC, .{ 0, 0, 0, 0 });
        var int_hdr: [32]u8 = undefined;
        for (0..32) |k| int_hdr[k] = rt.bus_read8(types.addr.bg_overlay_tilemap_buf +% @as(u32, @intCast(k)));
        try std.testing.expectEqualSlices(u8, &int_hdr, &nat_hdr);

        for ([_]u16{ 0x0010, 0x0020 }) |btn| {
            seedPanel(btn);
            ui.menus.stepLinkSlotPageSwitchNative();
            const ov_n = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_p = rt.bus_read16(ov_n +% 4);
            const nat_d = rt.bus_read8(ov_n +% 0x10);
            seedPanel(btn);
            _ = oracle.runInterp(0x08033C90, .{ 0, 0, 0, 0 });
            const ov_i = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_p = rt.bus_read16(ov_i +% 4);
            const int_d = rt.bus_read8(ov_i +% 0x10);
            try std.testing.expectEqual(int_p, nat_p);
            try std.testing.expectEqual(int_d, nat_d);
        }

        for ([_]u16{ 0x0001, 0x0002 }) |btn| {
            seedPanel(btn);
            ui.menus.handleLinkSlotConfirmProcNative();
            const nat_ov8 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 8);
            const nat_rm = rt.bus_read8(types.addr.link_player_ready_mask);
            const nat_am = rt.bus_read8(types.addr.link_player_ack_mask);
            seedPanel(btn);
            _ = oracle.runInterp(0x0803402C, .{ 0, 0, 0, 0 });
            const int_ov8 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 8);
            const int_rm = rt.bus_read8(types.addr.link_player_ready_mask);
            const int_am = rt.bus_read8(types.addr.link_player_ack_mask);
            try std.testing.expectEqual(int_ov8, nat_ov8);
            try std.testing.expectEqual(int_rm, nat_rm);
            try std.testing.expectEqual(int_am, nat_am);
        }
    }
}

test "oracle 9I.4-u2: link transfer, nibble path unpack, AI turn dispatch, and phase state machine vs interpreter" {
    oracle.ensureInit();

    // 1. pathfinding.unpackPathNibblesToDirectionsNative (0x0803487C) + pack/unpack consistency
    {
        const packed_cases = [_][8]u8{
            .{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 },
            .{ 0x21, 0x43, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 },
            .{ 0x13, 0x24, 0x31, 0x04, 0x00, 0x00, 0x00, 0x00 },
        };
        const src_addr: u32 = 0x0201_FC00;
        const dst_addr: u32 = 0x0201_FC40;
        for (packed_cases) |pk| {
            const seed = struct {
                fn f(s_addr: u32, d_addr: u32, bytes: [8]u8) void {
                    oracle.resetWram();
                    for (bytes, 0..) |b, idx| {
                        rt.bus_write8(s_addr +% @as(u32, @intCast(idx)), b);
                    }
                    var k: u32 = 0;
                    while (k < 24) : (k += 1) {
                        rt.bus_write8(d_addr +% k, 0xAA);
                    }
                }
            }.f;

            seed(src_addr, dst_addr, pk);
            pathfinding.unpackPathNibblesToDirectionsNative(src_addr, dst_addr);
            var nat_out: [20]u8 = undefined;
            for (0..20) |k| nat_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            seed(src_addr, dst_addr, pk);
            _ = oracle.runInterp(0x0803487C, .{ src_addr, dst_addr, 0, 0 });
            var int_out: [20]u8 = undefined;
            for (0..20) |k| int_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 2. turn.tickLinkDataSendProcNative (0x08034490), initLinkDataRecvProcNative (0x08034554),
    //    stepLinkDataRecvProcNative (0x080345B0), spawnLinkTransferProcNative (0x08034678),
    //    stepLinkTransferResultProcNative (0x08034184)
    {
        // spawnLinkTransferProcNative + tickLinkDataSendProcNative + initLinkDataRecvProcNative + stepLinkDataRecvProcNative
        {
            const buf_addr: u32 = 0x0201_FB00;
            const seed = struct {
                fn f(b_addr: u32) void {
                    oracle.resetWram();
                    rt.bus_write16(types.addr.active_proc_idx, 1);
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write32(p +% 0x20, 0);
                    rt.bus_write32(p +% 0x24, b_addr);
                    rt.bus_write16(p +% 0x2A, 4);
                    rt.bus_write16(p +% 0x2C, 1);
                    rt.bus_write8(p +% 0x2E, 8);
                    rt.bus_write8(types.addr.ai_turn_flag_48c4, 0);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0x22, 4);
                    var k: u32 = 0;
                    while (k < 32) : (k += 1) {
                        rt.bus_write8(b_addr +% k, @as(u8, @truncate(k + 1)));
                    }
                }
            }.f;

            seed(buf_addr);
            const nat_pid = turn.missions.spawnLinkTransferProcNative(buf_addr, 16, 0x01, 0);
            const nat_tm12 = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x10);

            seed(buf_addr);
            const int_pid = @as(i32, @bitCast(oracle.runInterp(0x08034678, .{ buf_addr, 16, 0x01, 0 })));
            const int_tm12 = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x10);
            try std.testing.expectEqual(int_pid, nat_pid);
            try std.testing.expectEqual(int_tm12, nat_tm12);

            seed(buf_addr);
            turn.missions.tickLinkDataSendProcNative();
            var nat_send: [0x24]u8 = undefined;
            for (0..0x24) |k| nat_send[k] = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% @as(u32, @intCast(k)));
            seed(buf_addr);
            _ = oracle.runInterp(0x08034490, .{ 0, 0, 0, 0 });
            var int_send: [0x24]u8 = undefined;
            for (0..0x24) |k| int_send[k] = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_send, &nat_send);

            seed(buf_addr);
            const nat_rinit = turn.missions.initLinkDataRecvProcNative();
            seed(buf_addr);
            const int_rinit = oracle.runInterp(0x08034554, .{ 0, 0, 0, 0 });
            try std.testing.expectEqual(int_rinit, nat_rinit);

            seed(buf_addr);
            turn.missions.stepLinkDataRecvProcNative();
            const nat_recv_st = rt.bus_read8(types.addr.link_recv_staging_buf);
            seed(buf_addr);
            _ = oracle.runInterp(0x080345B0, .{ 0, 0, 0, 0 });
            const int_recv_st = rt.bus_read8(types.addr.link_recv_staging_buf);
            try std.testing.expectEqual(int_recv_st, nat_recv_st);
        }

        // stepLinkTransferResultProcNative (0x08034184) stage 0 / 1
        for ([_]u16{ 0, 1 }) |stage| {
            const seed = struct {
                fn f(s: u16) void {
                    oracle.resetWram();
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    const ibuf: u32 = 0x0201_FC80;
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, 0x0002); // B cancel safely without jumping to EWRAM multiboot stub
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write16(p +% 0x18, s);
                    rt.bus_write16(p +% 0x1A, 0);
                }
            }.f;
            const p_addr = types.addr.proc_table +% types.proc_slot_stride;

            seed(stage);
            turn.cycle.stepLinkTransferResultProcNative(p_addr);
            const nat_s12 = rt.bus_read16(p_addr +% 0x12);
            const nat_s18 = rt.bus_read16(p_addr +% 0x18);

            seed(stage);
            _ = oracle.runInterp(0x08034184, .{ p_addr, 0, 0, 0 });
            const int_s12 = rt.bus_read16(p_addr +% 0x12);
            const int_s18 = rt.bus_read16(p_addr +% 0x18);

            try std.testing.expectEqual(int_s12, nat_s12);
            try std.testing.expectEqual(int_s18, nat_s18);
        }
    }

    // 3. AI turn dispatch & packet commits:
    //    stepAiTurnUiDispatchNative (0x080347BC), pollAiActionCommandAndStartNative (0x080347EC),
    //    stepAiActionExecutionNative (0x0803482C), commitUnitMoveActionPacketNative (0x080348BC),
    //    sendWeatherActionPacketNative (0x08034940), updateAiTurnCameraAndFastForwardNative (0x080349EC)
    {
        for ([_]u8{ 0, 1 }) |has_cmd| {
            const seed = struct {
                fn f(cmd: u8) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write8(types.addr.battle_turn_counter, 0);
                    rt.bus_write16(types.addr.map_overlay_ptr, 0);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0, 0);
                    if (cmd == 1) {
                        const ibuf: u32 = 0x0201_FC80;
                        rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                        rt.bus_write16(ibuf +% 2, 0x0001); // held A -> fast forward
                    }
                }
            }.f;

            seed(has_cmd);
            turn.missions.pollAiActionCommandAndStartNative();
            const nat_tm = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            seed(has_cmd);
            _ = oracle.runInterp(0x080347EC, .{ 0, 0, 0, 0 });
            const int_tm = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            try std.testing.expectEqual(int_tm, nat_tm);

            seed(has_cmd);
            turn.missions.stepAiActionExecutionNative();
            const nat_ex = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            seed(has_cmd);
            _ = oracle.runInterp(0x0803482C, .{ 0, 0, 0, 0 });
            const int_ex = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            try std.testing.expectEqual(int_ex, nat_ex);

            seed(has_cmd);
            turn.missions.updateAiTurnCameraAndFastForwardNative();
            const nat_ff = rt.bus_read8(types.addr.battle_ui_state +% 8);
            seed(has_cmd);
            _ = oracle.runInterp(0x080349EC, .{ 0, 0, 0, 0 });
            const int_ff = rt.bus_read8(types.addr.battle_ui_state +% 8);
            try std.testing.expectEqual(int_ff, nat_ff);

            seed(has_cmd);
            turn.missions.stepAiTurnUiDispatchNative();
            const nat_ui_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            seed(has_cmd);
            _ = oracle.runInterp(0x080347BC, .{ 0, 0, 0, 0 });
            const int_ui_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            try std.testing.expectEqual(int_ui_ov, nat_ui_ov);
        }

        // commitUnitMoveActionPacketNative (0x080348BC) & sendWeatherActionPacketNative (0x08034940)
        for ([_]u8{ 0, 2 }) |warg| {
            const seed = struct {
                fn f() void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write8(types.addr.ai_turn_active_flag, 0);
                    rt.bus_write16(types.addr.unit_move_origin, 3);
                    rt.bus_write16(types.addr.unit_move_origin +% 2, 4);
                    rt.bus_write16(types.addr.unit_move_target, 5);
                    rt.bus_write16(types.addr.unit_move_target +% 2, 4);
                    rt.bus_write8(types.addr.path_step_buf, 1);
                    rt.bus_write8(types.addr.path_step_buf +% 1, 2);
                    rt.bus_write8(types.addr.path_step_buf +% 2, 0xFF);
                }
            }.f;

            seed();
            turn.missions.commitUnitMoveActionPacketNative();
            var nat_pkt: [0x14]u8 = undefined;
            for (0..0x14) |k| nat_pkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            const nat_flag = rt.bus_read8(types.addr.ai_turn_active_flag);
            seed();
            _ = oracle.runInterp(0x080348BC, .{ 0, 0, 0, 0 });
            var int_pkt: [0x14]u8 = undefined;
            for (0..0x14) |k| int_pkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            const int_flag = rt.bus_read8(types.addr.ai_turn_active_flag);
            try std.testing.expectEqualSlices(u8, &int_pkt, &nat_pkt);
            try std.testing.expectEqual(int_flag, nat_flag);

            seed();
            turn.missions.sendWeatherActionPacketNative(warg);
            var nat_wpkt: [0x14]u8 = undefined;
            for (0..0x14) |k| nat_wpkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            seed();
            _ = oracle.runInterp(0x08034940, .{ warg, 0, 0, 0 });
            var int_wpkt: [0x14]u8 = undefined;
            for (0..0x14) |k| int_wpkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_wpkt, &nat_wpkt);
        }
    }

    // 4. turn.stepTurnPhaseStateMachineNative (0x08034A1C)
    {
        const phases = [_]u16{ 0, 6, 9, 14, 16, 17 };
        for (phases) |ph| {
            for ([_]i16{ 0, 1 }) |locked| {
                const seed = struct {
                    fn f(phase: u16, lck: i16) void {
                        oracle.resetWram();
                        const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                        rt.bus_write16(types.addr.turn_phase, phase);
                        rt.bus_write16(types.addr.pending_turn_phase, phase);
                        rt.bus_write16(ov +% 0, 0);
                        rt.bus_write16(types.addr.battle_lock_a, @bitCast(lck));
                        rt.bus_write16(types.addr.battle_lock_b, 0);
                        rt.bus_write16(types.addr.battle_turn_counter, 1);
                    }
                }.f;

                seed(ph, locked);
                turn.missions.stepTurnPhaseStateMachineNative();
                const nat_ph = rt.bus_read16(types.addr.turn_phase);
                const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

                seed(ph, locked);
                _ = oracle.runInterp(0x08034A1C, .{ 0, 0, 0, 0 });
                const int_ph = rt.bus_read16(types.addr.turn_phase);
                const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

                try std.testing.expectEqual(int_ph, nat_ph);
                try std.testing.expectEqual(int_ov, nat_ov);
            }
        }
    }

    // 5. turn.initBattleUiModeAndSettingsNative (0x08034B50) & turn.resetBattleUiStateDefaultsNative (0x08034BA8)
    {
        for ([_]u8{ 0, 1, 2, 3, 4 }) |gm| {
            const seed = struct {
                fn f(mode: u8) void {
                    oracle.resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off, mode);
                    rt.bus_write16(types.addr.result_summary_buf +% 0x1A, 0x05);
                }
            }.f;

            seed(gm);
            turn.missions.initBattleUiModeAndSettingsNative();
            var nat_bui: [0x40]u8 = undefined;
            for (0..0x40) |k| nat_bui[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));

            seed(gm);
            _ = oracle.runInterp(0x08034B50, .{ 0, 0, 0, 0 });
            var int_bui: [0x40]u8 = undefined;
            for (0..0x40) |k| int_bui[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_bui, &nat_bui);

            seed(gm);
            turn.missions.resetBattleUiStateDefaultsNative();
            var nat_def: [0x40]u8 = undefined;
            for (0..0x40) |k| nat_def[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));

            seed(gm);
            _ = oracle.runInterp(0x08034BA8, .{ 0, 0, 0, 0 });
            var int_def: [0x40]u8 = undefined;
            for (0..0x40) |k| int_def[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_def, &nat_def);
        }
    }
}

test "oracle 9I.4-u3: turn phases, day limit victory, weather tiles, and rain/snow particles vs interpreter" {
    oracle.ensureInit();

    // 1. turn.checkDayLimitAndResolveVictoryNative (0x08034D68)
    {
        for ([_]struct { limit: u8, day: u8, active: u16 }{
            .{ .limit = 0, .day = 5, .active = 2 },
            .{ .limit = 10, .day = 5, .active = 2 },
            .{ .limit = 5, .day = 5, .active = 2 }, // triggers day-limit property tiebreak
        }) |tc| {
            const seed = struct {
                fn f(limit: u8, day: u8, active: u16) void {
                    oracle.resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% 0x30, limit);
                    rt.bus_write16(types.addr.day_counter, day);
                    rt.bus_write16(types.addr.active_cursor_state, active);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    // Army 1: 5 properties, Army 2: 3 properties
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x10, 5);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x26, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x10, 3);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x26, 2);
                    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
                    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
                }
            }.f;

            seed(tc.limit, tc.day, tc.active);
            turn.missions.checkDayLimitAndResolveVictoryNative();
            const nat_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const nat_def2 = rt.bus_read16(rt.bus_read32(types.addr.entity_table_ptr) +% @as(u32, types.entity_stride) * 2 +% 0x14);

            seed(tc.limit, tc.day, tc.active);
            _ = oracle.runInterp(0x08034D68, .{ 0, 0, 0, 0 });
            const int_phase = rt.bus_read16(types.addr.turn_phase);
            const int_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const int_def2 = rt.bus_read16(rt.bus_read32(types.addr.entity_table_ptr) +% @as(u32, types.entity_stride) * 2 +% 0x14);

            try std.testing.expectEqual(int_phase, nat_phase);
            try std.testing.expectEqual(int_flag, nat_flag);
            try std.testing.expectEqual(int_def2, nat_def2);
        }
    }

    // 2. turn.beginTurnStartUiTransitionNative (0x08034E1C) & turn.advanceTurnBannerAndActiveArmyNative (0x08034EE8)
    {
        for ([_]struct { ctrl2: u8, keys: u16 }{
            .{ .ctrl2 = 2, .keys = 0 }, // single human (AI army 2)
            .{ .ctrl2 = 1, .keys = 0 }, // multi human, waiting for A
            .{ .ctrl2 = 1, .keys = 1 }, // multi human, A pressed
        }) |tc| {
            const seed = struct {
                fn f(ctrl2: u8, keys: u16) void {
                    oracle.resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 1);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write16(types.addr.day_counter, 1);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1A, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1D, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x26, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1A, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, ctrl2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1D, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x26, 2);
                    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
                    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
                    const ibuf: u32 = 0x0201_FC80;
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, keys);
                    _ = oracle.seedMapDimensions(4, 4);
                }
            }.f;

            seed(tc.ctrl2, tc.keys);
            turn.missions.beginTurnStartUiTransitionNative();
            const nat_tr_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_tr_flag = rt.bus_read16(types.addr.script_flag_2f44);
            seed(tc.ctrl2, tc.keys);
            _ = oracle.runInterp(0x08034E1C, .{ 0, 0, 0, 0 });
            const int_tr_phase = rt.bus_read16(types.addr.turn_phase);
            const int_tr_flag = rt.bus_read16(types.addr.script_flag_2f44);
            try std.testing.expectEqual(int_tr_phase, nat_tr_phase);
            try std.testing.expectEqual(int_tr_flag, nat_tr_flag);

            seed(tc.ctrl2, tc.keys);
            turn.missions.advanceTurnBannerAndActiveArmyNative();
            const nat_b_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_b_army = rt.bus_read16(types.addr.active_cursor_state);
            const nat_b_day = rt.bus_read16(types.addr.day_counter);
            seed(tc.ctrl2, tc.keys);
            _ = oracle.runInterp(0x08034EE8, .{ 0, 0, 0, 0 });
            const int_b_phase = rt.bus_read16(types.addr.turn_phase);
            const int_b_army = rt.bus_read16(types.addr.active_cursor_state);
            const int_b_day = rt.bus_read16(types.addr.day_counter);
            try std.testing.expectEqual(int_b_phase, nat_b_phase);
            try std.testing.expectEqual(int_b_army, nat_b_army);
            try std.testing.expectEqual(int_b_day, nat_b_day);
        }
    }

    // 3. turn.dispatchTurnControllerPhaseNative (0x0803502C)
    {
        for ([_]struct { ctrl: u8, skip: u8, slot: u8 }{
            .{ .ctrl = 1, .skip = 0, .slot = 0 },
            .{ .ctrl = 2, .skip = 0, .slot = 0 },
            .{ .ctrl = 2, .skip = 1, .slot = 1 },
            .{ .ctrl = 3, .skip = 0, .slot = 0 },
            .{ .ctrl = 6, .skip = 0, .slot = 0 },
        }) |tc| {
            const seed = struct {
                fn f(ctrl: u8, skip: u8, slot: u8) void {
                    oracle.resetWram();
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write16(types.addr.turn_phase, 10);
                    rt.bus_write16(types.addr.ai_state_51b0, 9);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, skip);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, slot);
                    rt.bus_write8(tm +% 8, 0x03);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, ctrl);
                }
            }.f;

            seed(tc.ctrl, tc.skip, tc.slot);
            turn.missions.dispatchTurnControllerPhaseNative();
            const nat_ph = rt.bus_read16(types.addr.turn_phase);
            const nat_ai = rt.bus_read16(types.addr.ai_state_51b0);

            seed(tc.ctrl, tc.skip, tc.slot);
            _ = oracle.runInterp(0x0803502C, .{ 0, 0, 0, 0 });
            const int_ph = rt.bus_read16(types.addr.turn_phase);
            const int_ai = rt.bus_read16(types.addr.ai_state_51b0);
            try std.testing.expectEqual(int_ph, nat_ph);
            try std.testing.expectEqual(int_ai, nat_ai);
        }
    }

    // 4. waitTurnPhaseAudioAndAdvance11Native (0x080350C0), beginActiveArmyTurnPhaseNative (0x080350DC),
    //    applyDailyTurnUpkeepAndAdvancePhaseNative (0x08035170), stepTurnPhase14EventCheckNative (0x080351C8),
    //    enterTurnPhase17Native (0x080351E8), finishCoPowerProcAndAdvancePhase5Native (0x080351F4),
    //    decrementBattleTurnCounterNative (0x0803525C)
    {
        for ([_]u8{ 0, 1 }) |flag| {
            const seed = struct {
                fn f(fl: u8) void {
                    oracle.resetWram();
                    rt.bus_write16(types.addr.turn_phase, 4);
                    rt.bus_write16(types.addr.day_counter, if (fl == 0) 1 else 2);
                    rt.bus_write16(types.addr.co_power_proc_flag_31f4, fl);
                    rt.bus_write32(types.addr.script_var_31fc, 0x0300_3240);
                    rt.bus_write16(types.addr.battle_turn_counter, if (fl == 0) 0 else 5);
                    if (fl == 1) {
                        rt.bus_write32(types.addr.script_pool, 0x0828_0000);
                    }
                }
            }.f;

            seed(flag);
            turn.missions.waitTurnPhaseAudioAndAdvance11Native();
            const nat_w = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = oracle.runInterp(0x080350C0, .{ 0, 0, 0, 0 });
            const int_w = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_w, nat_w);

            seed(flag);
            turn.missions.applyDailyTurnUpkeepAndAdvancePhaseNative();
            const nat_d = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = oracle.runInterp(0x08035170, .{ 0, 0, 0, 0 });
            const int_d = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_d, nat_d);

            seed(flag);
            turn.missions.stepTurnPhase14EventCheckNative();
            const nat_e = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = oracle.runInterp(0x080351C8, .{ 0, 0, 0, 0 });
            const int_e = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_e, nat_e);

            seed(flag);
            turn.missions.enterTurnPhase17Native();
            const nat_17 = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = oracle.runInterp(0x080351E8, .{ 0, 0, 0, 0 });
            const int_17 = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_17, nat_17);

            seed(flag);
            turn.missions.finishCoPowerProcAndAdvancePhase5Native();
            const nat_p5 = rt.bus_read16(types.addr.turn_phase);
            const nat_cf = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            seed(flag);
            _ = oracle.runInterp(0x080351F4, .{ 0, 0, 0, 0 });
            const int_p5 = rt.bus_read16(types.addr.turn_phase);
            const int_cf = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            try std.testing.expectEqual(int_p5, nat_p5);
            try std.testing.expectEqual(int_cf, nat_cf);

            seed(flag);
            turn.missions.decrementBattleTurnCounterNative();
            const nat_tc = rt.bus_read16(types.addr.battle_turn_counter);
            seed(flag);
            _ = oracle.runInterp(0x0803525C, .{ 0, 0, 0, 0 });
            const int_tc = rt.bus_read16(types.addr.battle_turn_counter);
            try std.testing.expectEqual(int_tc, nat_tc);
        }

        // beginActiveArmyTurnPhaseNative (0x080350DC)
        for ([_]u8{ 0, 1 }) |wait_busy| {
            const seedBegin = struct {
                fn f(busy: u8) void {
                    oracle.resetWram();
                    _ = oracle.seedMapDimensions(20, 15);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write16(types.addr.turn_phase, 11);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.saved_cursor_x_off, 5);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.saved_cursor_y_off, 4);
                    if (busy == 1) {
                        const p = types.addr.proc_table;
                        rt.bus_write16(p +% 0x12, 1);
                        rt.bus_write32(p +% 0x0, types.addr.co_power_wait_proc_def);
                    }
                }
            }.f;

            seedBegin(wait_busy);
            turn.missions.beginActiveArmyTurnPhaseNative();
            const nat_ph = rt.bus_read16(types.addr.turn_phase);
            const nat_cx = rt.bus_read16(types.addr.cursor_tile_x);

            seedBegin(wait_busy);
            _ = oracle.runInterp(0x080350DC, .{ 0, 0, 0, 0 });
            const int_ph = rt.bus_read16(types.addr.turn_phase);
            const int_cx = rt.bus_read16(types.addr.cursor_tile_x);
            try std.testing.expectEqual(int_ph, nat_ph);
            try std.testing.expectEqual(int_cx, nat_cx);
        }
    }

    // 5. loadWeatherTilesAndPaletteNative (0x08035274), syncAndSpawnWeatherTransitionProcNative (0x08035454),
    //    initWeatherOverlayForBattleNative (0x080356EC)
    {
        for ([_]u16{ 0, 1, 2 }) |wid| {
            const seedW = struct {
                fn f() void {
                    oracle.resetWram();
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x106C0]))[0..0xE00], 0);
                    @memset(@as([*]u8, @ptrCast(&rt.palette.?[0]))[0..0x400], 0);
                    rt.bus_write8(types.addr.palette_synced_flag, 0);
                }
            }.f;

            seedW();
            turn.missions.loadWeatherTilesAndPaletteNative(wid);
            var nat_vram: [0xE00]u8 = undefined;
            var nat_pal: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.vram_weather_tiles_dst, &nat_vram);
            oracle.readBytes(types.addr.palette_shadow_buf, &nat_pal);

            seedW();
            _ = oracle.runInterp(0x08035274, .{ wid, 0, 0, 0 });
            var int_vram: [0xE00]u8 = undefined;
            var int_pal: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.vram_weather_tiles_dst, &int_vram);
            oracle.readBytes(types.addr.palette_shadow_buf, &int_pal);

            try std.testing.expectEqualSlices(u8, &int_vram, &nat_vram);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
        }

        for ([_]struct { cur: u8, pend: u8 }{
            .{ .cur = 0, .pend = 0 },
            .{ .cur = 0, .pend = 1 },
            .{ .cur = 1, .pend = 2 },
        }) |tc| {
            const seedT = struct {
                fn f(c: u8, p: u8) void {
                    oracle.resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, c);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off, p);
                    rt.bus_write8(types.addr.weather_turn_state +% 3, 2);
                }
            }.f;

            seedT(tc.cur, tc.pend);
            turn.missions.syncAndSpawnWeatherTransitionProcNative();
            var nat_procs: [0x120]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);

            seedT(tc.cur, tc.pend);
            _ = oracle.runInterp(0x08035454, .{ 0, 0, 0, 0 });
            var int_procs: [0x120]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        for ([_]u8{ 0, 1 }) |co_en| {
            const seedOv = struct {
                fn f(ce: u8) void {
                    oracle.resetWram();
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x114C0]))[0..0x100], 0);
                    rt.bus_write32(types.addr.rng_seed, 0x1357_2468);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, ce);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.co_id_off, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% types.UnitEntity.co_id_off, 2);
                }
            }.f;

            seedOv(co_en);
            turn.missions.initWeatherOverlayForBattleNative();
            var nat_wts: [8]u8 = undefined;
            oracle.readBytes(types.addr.weather_turn_state, &nat_wts);
            var nat_rain: [32 * 12]u8 = undefined;
            oracle.readBytes(types.addr.rain_particle_buf, &nat_rain);

            seedOv(co_en);
            _ = oracle.runInterp(0x080356EC, .{ 0, 0, 0, 0 });
            var int_wts: [8]u8 = undefined;
            oracle.readBytes(types.addr.weather_turn_state, &int_wts);
            var int_rain: [32 * 12]u8 = undefined;
            oracle.readBytes(types.addr.rain_particle_buf, &int_rain);

            try std.testing.expectEqualSlices(u8, &int_wts, &nat_wts);
            try std.testing.expectEqualSlices(u8, &int_rain, &nat_rain);
        }
    }

    // 6. Rain & Snow particle init/step & dispatcher:
    //    ui.initRainWeatherParticlesNative (0x08035488), ui.stepRainWeatherParticlesNative (0x08035518),
    //    ui.initSnowWeatherParticlesNative (0x080355B4), ui.stepSnowWeatherParticlesNative (0x08035648),
    //    ui.stepActiveWeatherParticlesNative (0x080357D8)
    {
        const seedP = struct {
            fn f(w: u8, fg: u32) void {
                oracle.resetWram();
                @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x114C0]))[0..0x100], 0);
                rt.bus_write32(types.addr.rng_seed, 0xCAFE_BABE);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, w);
                rt.bus_write32(types.addr.frame_gate_mask, fg);
                _ = oracle.seedMapDimensions(20, 15);
                const cam = rt.bus_read32(types.addr.camera_state_ptr);
                rt.bus_write16(cam +% 4, 16);
                rt.bus_write16(cam +% 6, 32);
            }
        }.f;

        // Rain init + step
        seedP(1, 0);
        ui.menus.initRainWeatherParticlesNative();
        var nat_rvram: [0x60]u8 = undefined;
        var nat_rbuf: [32 * 12]u8 = undefined;
        oracle.readBytes(types.addr.vram_rain_dst, &nat_rvram);
        oracle.readBytes(types.addr.rain_particle_buf, &nat_rbuf);
        seedP(1, 0);
        _ = oracle.runInterp(0x08035488, .{ 0, 0, 0, 0 });
        var int_rvram: [0x60]u8 = undefined;
        var int_rbuf: [32 * 12]u8 = undefined;
        oracle.readBytes(types.addr.vram_rain_dst, &int_rvram);
        oracle.readBytes(types.addr.rain_particle_buf, &int_rbuf);
        try std.testing.expectEqualSlices(u8, &int_rvram, &nat_rvram);
        try std.testing.expectEqualSlices(u8, &int_rbuf, &nat_rbuf);

        for ([_]u32{ 0, 1 }) |fg| {
            seedP(1, fg);
            ui.menus.initRainWeatherParticlesNative();
            ui.menus.stepActiveWeatherParticlesNative();
            var nat_oam: [0x80]u8 = undefined;
            oracle.readBytes(types.addr.oam_attr_table, &nat_oam);
            const nat_cnt = rt.bus_read16(0x0300_1D38);

            seedP(1, fg);
            _ = oracle.runInterp(0x08035488, .{ 0, 0, 0, 0 });
            _ = oracle.runInterp(0x080357D8, .{ 0, 0, 0, 0 });
            var int_oam: [0x80]u8 = undefined;
            oracle.readBytes(types.addr.oam_attr_table, &int_oam);
            const int_cnt = rt.bus_read16(0x0300_1D38);

            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);
        }

        // Snow init + step
        seedP(2, 0);
        ui.menus.initSnowWeatherParticlesNative();
        var nat_svram: [0x60]u8 = undefined;
        var nat_sbuf: [32 * 12]u8 = undefined;
        oracle.readBytes(types.addr.vram_snow_dst, &nat_svram);
        oracle.readBytes(types.addr.snow_particle_buf, &nat_sbuf);
        seedP(2, 0);
        _ = oracle.runInterp(0x080355B4, .{ 0, 0, 0, 0 });
        var int_svram: [0x60]u8 = undefined;
        var int_sbuf: [32 * 12]u8 = undefined;
        oracle.readBytes(types.addr.vram_snow_dst, &int_svram);
        oracle.readBytes(types.addr.snow_particle_buf, &int_sbuf);
        try std.testing.expectEqualSlices(u8, &int_svram, &nat_svram);
        try std.testing.expectEqualSlices(u8, &int_sbuf, &nat_sbuf);

        for ([_]u32{ 0, 1 }) |fg| {
            seedP(2, fg);
            ui.menus.initSnowWeatherParticlesNative();
            ui.menus.stepActiveWeatherParticlesNative();
            var nat_oam: [0x80]u8 = undefined;
            oracle.readBytes(types.addr.oam_attr_table, &nat_oam);
            const nat_cnt = rt.bus_read16(0x0300_1D38);

            seedP(2, fg);
            _ = oracle.runInterp(0x080355B4, .{ 0, 0, 0, 0 });
            _ = oracle.runInterp(0x080357D8, .{ 0, 0, 0, 0 });
            var int_oam: [0x80]u8 = undefined;
            oracle.readBytes(types.addr.oam_attr_table, &int_oam);
            const int_cnt = rt.bus_read16(0x0300_1D38);

            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);
        }
    }
}

test "oracle 9I.4-u4: map anim slots, camera pan, anim descriptors, move SFX, and move script VM vs interpreter" {
    oracle.ensureInit();

    // 1. ui.spawnMapAnimSlotProcNative (0x08035834)
    {
        for ([_]u8{ 0, 2, 3 }) |busy_cnt| {
            const seedS = struct {
                fn f(busy: u8) void {
                    oracle.resetWram();
                    var k: u32 = 0;
                    while (k < busy) : (k += 1) {
                        rt.bus_write8(types.addr.map_anim_slot_pool +% k *% types.map_anim_slot_stride +% 8, 2);
                    }
                }
            }.f;

            seedS(busy_cnt);
            ui.menus.spawnMapAnimSlotProcNative(5, 7, 3);
            var nat_pool: [0x60]u8 = undefined;
            oracle.readBytes(types.addr.map_anim_slot_pool, &nat_pool);
            var nat_procs: [0xC0]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);

            seedS(busy_cnt);
            _ = oracle.runInterp(0x08035834, .{ 5, 7, 3, 0 });
            var int_pool: [0x60]u8 = undefined;
            oracle.readBytes(types.addr.map_anim_slot_pool, &int_pool);
            var int_procs: [0xC0]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_pool, &nat_pool);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
    }

    // 2. ui.panCameraToPixelPosNative (0x080358C0) & ui.updateUnitAnimSlotVisibilityNative (0x08035990)
    {
        const cam_cases = [_]struct { cur_x: i16, cur_y: i16, px_x: i16, px_y: i16 }{
            .{ .cur_x = 64, .cur_y = 48, .px_x = 128, .px_y = 96 }, // inside deadzone
            .{ .cur_x = 64, .cur_y = 48, .px_x = 16, .px_y = 16 }, // clamp left/top to 0
            .{ .cur_x = 64, .cur_y = 48, .px_x = 400, .px_y = 320 }, // clamp right/bottom to (w-15)*16, (h-10)*16
            .{ .cur_x = 0, .cur_y = 0, .px_x = 200, .px_y = 120 }, // mid-map pan
        };
        for (cam_cases) |tc| {
            const seedC = struct {
                fn f(cx: i16, cy: i16) void {
                    oracle.resetWram();
                    _ = oracle.seedMapDimensions(25, 20);
                    const cam = rt.bus_read32(types.addr.camera_state_ptr);
                    rt.bus_write16(cam +% 4, @bitCast(cx));
                    rt.bus_write16(cam +% 6, @bitCast(cy));
                }
            }.f;

            seedC(tc.cur_x, tc.cur_y);
            ui.menus.panCameraToPixelPosNative(tc.px_x, tc.px_y);
            const cam = rt.bus_read32(types.addr.camera_state_ptr);
            const nat_cx = rt.bus_read16(cam +% 4);
            const nat_cy = rt.bus_read16(cam +% 6);

            seedC(tc.cur_x, tc.cur_y);
            _ = oracle.runInterp(0x080358C0, .{ @bitCast(@as(i32, tc.px_x)), @bitCast(@as(i32, tc.px_y)), 0, 0 });
            const int_cx = rt.bus_read16(cam +% 4);
            const int_cy = rt.bus_read16(cam +% 6);
            try std.testing.expectEqual(int_cx, nat_cx);
            try std.testing.expectEqual(int_cy, nat_cy);
        }

        const vis_cases = [_]struct { px_x: i16, px_y: i16, st8: u8 }{
            .{ .px_x = 64, .px_y = 240, .st8 = 2 }, // offscreen Y
            .{ .px_x = 320, .px_y = 64, .st8 = 2 }, // offscreen X
            .{ .px_x = 16, .px_y = 16, .st8 = 2 }, // onscreen with pan
            .{ .px_x = 96, .px_y = 80, .st8 = 1 }, // onscreen no pan
        };
        for (vis_cases) |vc| {
            const seedV = struct {
                fn f(px: i16, py: i16, st: u8) void {
                    oracle.resetWram();
                    _ = oracle.seedMapDimensions(25, 20);
                    const cam = rt.bus_read32(types.addr.camera_state_ptr);
                    rt.bus_write16(cam +% 4, 32);
                    rt.bus_write16(cam +% 6, 32);
                    const slot_addr: u32 = types.addr.map_anim_slot_pool;
                    rt.bus_write16(slot_addr +% 0x14, @bitCast(px));
                    rt.bus_write16(slot_addr +% 0x16, @bitCast(py));
                    rt.bus_write8(slot_addr +% 8, st);
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write32(p +% 0x18, slot_addr);
                    rt.bus_write16(p +% 0x26, 0);
                }
            }.f;

            seedV(vc.px_x, vc.px_y, vc.st8);
            ui.menus.updateUnitAnimSlotVisibilityNative(1);
            const cam = rt.bus_read32(types.addr.camera_state_ptr);
            const nat_vx = rt.bus_read16(cam +% 4);
            const nat_vy = rt.bus_read16(cam +% 6);
            var nat_anim: [types.anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &nat_anim);

            seedV(vc.px_x, vc.px_y, vc.st8);
            _ = oracle.runInterp(0x08035990, .{ 1, 0, 0, 0 });
            const int_vx = rt.bus_read16(cam +% 4);
            const int_vy = rt.bus_read16(cam +% 6);
            var int_anim: [types.anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqual(int_vx, nat_vx);
            try std.testing.expectEqual(int_vy, nat_vy);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }
    }

    // 3. Leaf anim descriptor helpers:
    //    turn.getUnitAnimSlotFlagNative (0x08035A3C), turn.getAnimDescriptorHalfwordNative (0x08035A54),
    //    turn.getAnimDescriptorScriptPtrNative (0x08035ABC), turn.isRainWeatherActiveNative (0x08035C3C)
    {
        for ([_]i16{ 0, 1, -1, 2 }) |idx| {
            oracle.resetWram();
            const nat_f = turn.missions.getUnitAnimSlotFlagNative(idx);
            const int_f: i16 = @bitCast(@as(u16, @truncate(oracle.runInterp(0x08035A3C, .{ @bitCast(@as(i32, idx)), 0, 0, 0 }))));
            try std.testing.expectEqual(int_f, nat_f);
        }
        for ([_]u8{ 0, 1 }) |m9| {
            for ([_]u16{ 0, 1, 26, 28, 29 }) |aid| {
                oracle.resetWram();
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off, m9);
                const nat_hw = turn.missions.getAnimDescriptorHalfwordNative(aid);
                const int_hw: i16 = @bitCast(@as(u16, @truncate(oracle.runInterp(0x08035A54, .{ aid, 0, 0, 0 }))));
                try std.testing.expectEqual(int_hw, nat_hw);
            }
        }
        for ([_]u16{ 0, 1, 3, 19 }) |aid| {
            oracle.resetWram();
            const nat_sp = turn.missions.getAnimDescriptorScriptPtrNative(aid);
            const int_sp = oracle.runInterp(0x08035ABC, .{ aid, 0, 0, 0 });
            try std.testing.expectEqual(int_sp, nat_sp);
        }
        for ([_]u8{ 0, 1, 2 }) |w| {
            oracle.resetWram();
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, w);
            const nat_r = turn.missions.isRainWeatherActiveNative();
            const int_r: u8 = @truncate(oracle.runInterp(0x08035C3C, .{ 0, 0, 0, 0 }));
            try std.testing.expectEqual(int_r, nat_r);
        }
    }

    // 4. ui.spawnMapEffectMarkerNative (0x08035B18)
    {
        for ([_]struct { px: i16, py: i16 }{
            .{ .px = 250, .py = 48 }, // offscreen X
            .{ .px = 48, .py = 180 }, // offscreen Y
            .{ .px = 48, .py = 64 }, // onscreen
        }) |tc| {
            const seedM = struct {
                fn f() void {
                    oracle.resetWram();
                    _ = oracle.seedMapDimensions(20, 15);
                }
            }.f;

            seedM();
            ui.menus.spawnMapEffectMarkerNative(tc.px, tc.py, 2);
            var nat_procs: [types.proc_slot_stride * 2]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            var nat_anim: [types.anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &nat_anim);

            seedM();
            _ = oracle.runInterp(0x08035B18, .{ @bitCast(@as(i32, tc.px)), @bitCast(@as(i32, tc.py)), 2, 0 });
            var int_procs: [types.proc_slot_stride * 2]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);
            var int_anim: [types.anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }
    }

    // 5. turn.isUnitAnimSlotOnSeaTileNative (0x08035BE0) & turn.selectUnitMoveSfxIdNative (0x08035C54)
    {
        const slot_ptr: u32 = types.addr.map_anim_slot_pool;
        var tid: u8 = 0;
        while (tid <= 20) : (tid += 1) {
            for ([_]u8{ 0, 1 }) |rain| {
                const seedT = struct {
                    fn f(sp: u32, t: u8, r: u8) void {
                        oracle.resetWram();
                        _ = oracle.seedMapDimensions(10, 10);
                        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, r);
                        rt.bus_write16(sp +% 0x14, 16);
                        rt.bus_write16(sp +% 0x16, 32);
                        const cam = rt.bus_read32(types.addr.camera_state_ptr);
                        const row_off = rt.bus_read16(cam +% types.MapWorkspace.row_table_off +% (2 << 1));
                        rt.bus_write8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% 1, t);
                    }
                }.f;

                seedT(slot_ptr, tid, rain);
                const nat_sea = turn.missions.isUnitAnimSlotOnSeaTileNative(slot_ptr);
                const nat_sfx = turn.missions.selectUnitMoveSfxIdNative(slot_ptr);

                seedT(slot_ptr, tid, rain);
                const int_sea: u8 = @truncate(oracle.runInterp(0x08035BE0, .{ slot_ptr, 0, 0, 0 }));
                const int_sfx: u16 = @truncate(oracle.runInterp(0x08035C54, .{ slot_ptr, 0, 0, 0 }));

                try std.testing.expectEqual(int_sea, nat_sea);
                try std.testing.expectEqual(int_sfx, nat_sfx);
            }
        }
    }

    // 6. SFX helpers: fadeUnitLoopSfxProcNative (0x08035D64), playUnitAnimSlotSfxNative (0x08035DD0),
    //    stopUnitAnimSlotSfxNative (0x08035E38), startUnitAnimSlotLoopSfxNative (0x08035E74),
    //    startUnitAnimSlotSfxOrStepNative (0x08035EE4), stepUnitAnimSlotStepSfxNative (0x08035F58)
    {
        for ([_]i16{ 0, 0x280 }) |tmr| {
            const p = types.addr.proc_table;
            const seedF = struct {
                fn f(proc_addr: u32, t: i16) void {
                    oracle.resetWram();
                    rt.bus_write16(proc_addr +% 0x1E, @bitCast(t));
                    rt.bus_write32(proc_addr +% 8, 0x0803_5D65);
                    rt.bus_write32(types.addr.m4a_player_sfx_a +% 0x34, 0x6873_6D53);
                    rt.bus_write8(types.addr.m4a_player_sfx_a +% 8, 1);
                    rt.bus_write32(types.addr.m4a_player_sfx_a +% 0x2C, 0x0300_6500);
                    rt.bus_write8(0x0300_6500, 0x80);
                }
            }.f;

            seedF(p, tmr);
            turn.missions.fadeUnitLoopSfxProcNative(p);
            const nat_idle = rt.bus_read32(p +% 8);
            const nat_t1e = rt.bus_read16(p +% 0x1E);
            const nat_vol = rt.bus_read8(0x0300_6500 +% 0xB);

            seedF(p, tmr);
            _ = oracle.runInterp(0x08035D64, .{ p, 0, 0, 0 });
            const int_idle = rt.bus_read32(p +% 8);
            const int_t1e = rt.bus_read16(p +% 0x1E);
            const int_vol = rt.bus_read8(0x0300_6500 +% 0xB);

            try std.testing.expectEqual(int_idle, nat_idle);
            try std.testing.expectEqual(int_t1e, nat_t1e);
            try std.testing.expectEqual(int_vol, nat_vol);
        }

        const slot_ptr: u32 = types.addr.map_anim_slot_pool;
        for ([_]u8{ 0, 1, 2, 3, 29 }) |stype| {
            const seedSfx = struct {
                fn f(sp: u32, st: u8) void {
                    oracle.resetWram();
                    _ = oracle.seedMapDimensions(10, 10);
                    rt.bus_write16(0x0300_00E8, 1);
                    rt.bus_write8(sp +% 9, st);
                    rt.bus_write8(sp +% 0xC, 1);
                    rt.bus_write16(sp +% 0x14, 16);
                    rt.bus_write16(sp +% 0x16, 16);
                    const cam = rt.bus_read32(types.addr.camera_state_ptr);
                    const row_off = rt.bus_read16(cam +% types.MapWorkspace.row_table_off +% (1 << 1));
                    rt.bus_write8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% 1, 1);
                }
            }.f;

            inline for (.{
                .{ .nat = turn.missions.playUnitAnimSlotSfxNative, .addr = 0x08035DD0 },
                .{ .nat = turn.missions.stopUnitAnimSlotSfxNative, .addr = 0x08035E38 },
                .{ .nat = turn.missions.startUnitAnimSlotLoopSfxNative, .addr = 0x08035E74 },
                .{ .nat = turn.missions.startUnitAnimSlotSfxOrStepNative, .addr = 0x08035EE4 },
                .{ .nat = turn.missions.stepUnitAnimSlotStepSfxNative, .addr = 0x08035F58 },
            }) |pair| {
                seedSfx(slot_ptr, stype);
                pair.nat(slot_ptr);
                var nat_procs: [0xC0]u8 = undefined;
                oracle.readBytes(types.addr.proc_table, &nat_procs);
                const nat_e8 = rt.bus_read16(0x0300_00E8);

                seedSfx(slot_ptr, stype);
                _ = oracle.runInterp(pair.addr, .{ slot_ptr, 0, 0, 0 });
                var int_procs: [0xC0]u8 = undefined;
                oracle.readBytes(types.addr.proc_table, &int_procs);
                const int_e8 = rt.bus_read16(0x0300_00E8);

                try std.testing.expectEqual(int_e8, nat_e8);
                try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
            }
        }
    }

    // 7. turn.stepUnitMoveAnimScriptNative (0x08035F80) across opcodes -1..10
    {
        const script_addr: u32 = 0x0201_FC00;
        const cases = [_]struct { script: [2]u8, prev_dir: i8 }{
            .{ .script = .{ 0xFF, 0 }, .prev_dir = 0 }, // -1: end loop / start sfx
            .{ .script = .{ 1, 0 }, .prev_dir = 0 }, // 1: step direction
            .{ .script = .{ 4, 0 }, .prev_dir = 1 }, // 4: PathDir.end
            .{ .script = .{ 6, 4 }, .prev_dir = 0 }, // 6: face dir (6-5=1), then 4 (end)
            .{ .script = .{ 9, 7 }, .prev_dir = 0 }, // 9: imm sleep 7
            .{ .script = .{ 10, 0 }, .prev_dir = 0 }, // 10: capture/supply popup + link pkt
        };
        for (cases) |tc| {
            const seedVm = struct {
                fn f(sa: u32, sc: [2]u8, pdir: i8) void {
                    oracle.resetWram();
                    _ = oracle.seedMapDimensions(15, 12);
                    rt.bus_write16(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 1);
                    rt.bus_write16(types.addr.turn_phase, 5);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.flags_1c_off, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);

                    const slot_addr: u32 = types.addr.map_anim_slot_pool;
                    const unit_ptr = rt.bus_read32(types.addr.unit_list_ptr);
                    rt.bus_write32(slot_addr +% 0x0, unit_ptr);
                    rt.bus_write32(slot_addr +% 0x4, sa);
                    rt.bus_write8(slot_addr +% 0x8, 2);
                    rt.bus_write8(slot_addr +% 0x9, 1);
                    rt.bus_write8(slot_addr +% 0xB, @bitCast(pdir));
                    rt.bus_write16(slot_addr +% 0x14, 32);
                    rt.bus_write16(slot_addr +% 0x16, 48);

                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write32(p +% 0x18, slot_addr);
                    rt.bus_write16(p +% 0x26, 0);

                    const anim = types.addr.anim_pool;
                    rt.bus_write32(anim +% 0x48, sa +% 0x10);
                    rt.bus_write32(sa +% 0x10 +% 4, 0x0828_CFD0);
                    rt.bus_write32(sa +% 0x10 +% 8, 0x0828_CFD4);

                    rt.bus_write8(sa +% 0, sc[0]);
                    rt.bus_write8(sa +% 1, sc[1]);
                    // 0x08018BA8 scans 0x03004520[i*8] until 0xFF sentinel; zeroed IWRAM would wrap u8 forever.
                    rt.bus_write8(0x0300_4520, 0xFF);
                }
            }.f;

            seedVm(script_addr, tc.script, tc.prev_dir);
            turn.missions.stepUnitMoveAnimScriptNative();
            var nat_slot: [types.map_anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.map_anim_slot_pool, &nat_slot);
            var nat_anim: [types.anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &nat_anim);

            seedVm(script_addr, tc.script, tc.prev_dir);
            _ = oracle.runInterp(0x08035F80, .{ 0, 0, 0, 0 });
            var int_slot: [types.map_anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.map_anim_slot_pool, &int_slot);
            var int_anim: [types.anim_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqualSlices(u8, &int_slot, &nat_slot);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }
    }
}

test "oracle 9I.4-reg: M2.4 remediation regressions (RX loop, 0x3B merge, UI tilemaps/procs, SFX procs, day-limit tiebreak)" {
    oracle.ensureInit();

    // 1. state.link.processLinkIncomingPacketsNative (0x08030DF8):
    //    - 2 queued 0x3F packets in slot 1 (first matches seq, second mismatches) -> tail == 5 (1 packet/slot)
    //    - 2 queued 0x2C packets in slot 1 (tm+4 == 5 -> 0x36, tm+4 == 6 -> 0x35, disconnected) -> tail == 5, full ring/scratch/names parity
    //    - 0x3B save-merge (pkt_len == 0x84) -> link_merged_save_buf & link_player_ack_mask parity
    //    - 0x3E self-sender loops to next packet in slot, remote-sender breaks
    {
        const appendToRecvSlot = struct {
            fn f(slot: u32, pkt_bytes: []const u8) void {
                const tmp: u32 = 0x0201_FE40;
                const saved_head = rt.bus_read16(types.addr.link_send_head_idx);
                const saved_tail = rt.bus_read16(types.addr.link_send_tail_idx);
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
                oracle.writeBytes(tmp, pkt_bytes);
                _ = state.link.enqueueLinkSendPacketNative(tmp, @intCast(pkt_bytes.len));
                const cnt = rt.bus_read16(types.addr.link_send_tail_idx);
                var w_idx = rt.bus_read16(types.addr.link_recv_write_idx +% (slot << 1));
                var idx: u16 = 0;
                while (idx < cnt) : (idx += 1) {
                    const w = rt.bus_read16(types.addr.link_send_ring_buf +% (@as(u32, idx) << 1));
                    rt.bus_write16(types.addr.link_recv_ring_buf +% (slot << 1) +% (@as(u32, w_idx) << 3), w);
                    w_idx = (w_idx +% 1) & 0x3FF;
                }
                rt.bus_write16(types.addr.link_recv_write_idx +% (slot << 1), w_idx);
                rt.bus_write16(types.addr.link_send_head_idx, saved_head);
                rt.bus_write16(types.addr.link_send_tail_idx, saved_tail);
            }
        }.f;

        // 1a. Two queued 0x3F packets in slot 1: first matches seq=0, second mismatches seq=99
        {
            const seed3f = struct {
                fn f(enq: *const fn (u32, []const u8) void) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0x24 +% 2, 0);

                    var pkt1 = std.mem.zeroes([26]u8);
                    pkt1[0] = 0x3F;
                    pkt1[1] = 1; // sender = 1
                    pkt1[2] = 0; // seq = 0 (match)
                    pkt1[3] = 0;
                    pkt1[4] = 0x42;
                    enq(1, &pkt1);

                    var pkt2 = std.mem.zeroes([26]u8);
                    pkt2[0] = 0x3F;
                    pkt2[1] = 1; // sender = 1
                    pkt2[2] = 99; // seq = 99 (mismatch)
                    pkt2[3] = 0;
                    pkt2[4] = 0x77;
                    enq(1, &pkt2);
                }
            }.f;

            seed3f(appendToRecvSlot);
            state.link.processLinkIncomingPacketsNative();
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const nat_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);
            var nat_tm: [0x1C0]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            var nat_send: [32]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &nat_send);

            seed3f(appendToRecvSlot);
            _ = oracle.runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const int_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);
            var int_tm: [0x1C0]u8 = undefined;
            oracle.readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            var int_send: [32]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &int_send);

            try std.testing.expectEqual(@as(u16, 5), nat_tail);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqual(int_read1, nat_read1);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_send, &nat_send);
        }

        // 1b. Two queued 0x2C packets in slot 1 with tm+4 == 5 (expects 0x36) and tm+4 == 6 (expects 0x35) -> breaks after first packet
        for ([_]u16{ 5, 6 }) |tm4_val| {
            const expected_tag: u8 = if (tm4_val <= 5) 0x36 else 0x35;
            const seed2c = struct {
                fn f(enq: *const fn (u32, []const u8) void, tm4: u16) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 0, 1);
                    rt.bus_write16(tm +% 4, tm4);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x01); // slot 1 not yet connected

                    var p1 = std.mem.zeroes([26]u8);
                    p1[0] = 0x2C;
                    p1[1] = 1;
                    p1[2] = 1;
                    p1[6] = 'F';
                    p1[7] = '1';
                    enq(1, &p1);

                    var p2 = std.mem.zeroes([26]u8);
                    p2[0] = 0x2C;
                    p2[1] = 1;
                    p2[2] = 1;
                    p2[6] = 'S';
                    p2[7] = '2';
                    enq(1, &p2);
                }
            }.f;

            seed2c(appendToRecvSlot, tm4_val);
            state.link.processLinkIncomingPacketsNative();
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_scratch: [4]u8 = undefined;
            oracle.readBytes(types.addr.link_pkt_scratch_buf, &nat_scratch);
            var nat_names: [52]u8 = undefined;
            oracle.readBytes(types.addr.link_lobby_player_names, &nat_names);
            var nat_send: [0x400]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &nat_send);

            seed2c(appendToRecvSlot, tm4_val);
            _ = oracle.runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_scratch: [4]u8 = undefined;
            oracle.readBytes(types.addr.link_pkt_scratch_buf, &int_scratch);
            var int_names: [52]u8 = undefined;
            oracle.readBytes(types.addr.link_lobby_player_names, &int_names);
            var int_send: [0x400]u8 = undefined;
            oracle.readBytes(types.addr.link_send_ring_buf, &int_send);

            try std.testing.expectEqual(@as(u16, 5), nat_tail);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqual(expected_tag, nat_scratch[0]);
            try std.testing.expectEqual(expected_tag, nat_send[6]);
            try std.testing.expectEqualSlices(u8, &int_scratch, &nat_scratch);
            try std.testing.expectEqualSlices(u8, &int_names, &nat_names);
            try std.testing.expectEqualSlices(u8, &int_send, &nat_send);
        }

        // 1c. 0x3B save-merge (pkt_len == 0x84)
        {
            const seed3b = struct {
                fn f(enq: *const fn (u32, []const u8) void) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    // Pre-seed bitmask bytes in link_merged_save_buf to verify OR merge
                    rt.bus_write8(types.addr.link_merged_save_buf +% 0, 0x01);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 3, 0x02);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 6, 0x04);

                    var pkt = std.mem.zeroes([0x84]u8);
                    pkt[0] = 0x3B;
                    pkt[1] = 1;
                    var i: usize = 4;
                    while (i < 0x84) : (i += 1) {
                        pkt[i] = @truncate(i +% 0x10);
                    }
                    enq(1, &pkt);
                }
            }.f;

            seed3b(appendToRecvSlot);
            state.link.processLinkIncomingPacketsNative();
            const nat_ack = rt.bus_read8(types.addr.link_player_ack_mask);
            var nat_save: [0x120]u8 = undefined;
            oracle.readBytes(types.addr.link_merged_save_buf, &nat_save);

            seed3b(appendToRecvSlot);
            _ = oracle.runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_ack = rt.bus_read8(types.addr.link_player_ack_mask);
            var int_save: [0x120]u8 = undefined;
            oracle.readBytes(types.addr.link_merged_save_buf, &int_save);

            try std.testing.expectEqual(@as(u8, 0x02), nat_ack);
            try std.testing.expectEqual(int_ack, nat_ack);
            try std.testing.expectEqualSlices(u8, &int_save, &nat_save);
        }

        // 1d. 0x3E self-sender loops to next packet in slot
        {
            const seed3e = struct {
                fn f(enq: *const fn (u32, []const u8) void) void {
                    oracle.resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0); // my_slot = 0
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0x22, 4);
                    rt.bus_write8(types.addr.ai_turn_flag_48c4, 1);

                    enq(1, &[_]u8{ 0x3E, 0x00, 0x05, 0x00 }); // self-sender -> continue
                    enq(1, &[_]u8{ 0x3E, 0x01, 0x05, 0x00 }); // remote sender, seq == 4+1 -> ack + break
                }
            }.f;

            seed3e(appendToRecvSlot);
            state.link.processLinkIncomingPacketsNative();
            const nat_1c = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1C);
            const nat_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);

            seed3e(appendToRecvSlot);
            _ = oracle.runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_1c = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1C);
            const int_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);

            try std.testing.expectEqual(int_1c, nat_1c);
            try std.testing.expectEqual(int_read1, nat_read1);
        }
    }

    // 2. UI link screens & progress bars (bg_tilemap_buffer, bg2_reach_tilemap_buf, proc_table)
    {
        // 2a. openLinkMapSelectConfirmScreenProcNative (0x08033918)
        for ([_]u8{ 0, 1 }) |ov_slot| {
            const seedConfirm = struct {
                fn f(oslot: u8) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0, 0);
                    rt.bus_write8(ov +% 8, 1);
                    rt.bus_write8(ov +% 9, oslot);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(types.addr.active_proc_idx, 0);
                }
            }.f;

            seedConfirm(ov_slot);
            ui.menus.openLinkMapSelectConfirmScreenProcNative();
            var nat_bg1: [0x800]u8 = undefined;
            var nat_bg2: [0x800]u8 = undefined;
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &nat_bg1);
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            const nat_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            seedConfirm(ov_slot);
            _ = oracle.runInterp(0x08033918, .{ 0, 0, 0, 0 });
            var int_bg1: [0x800]u8 = undefined;
            var int_bg2: [0x800]u8 = undefined;
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &int_bg1);
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            oracle.readBytes(types.addr.proc_table, &int_procs);
            const int_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            try std.testing.expectEqual(int_ov0, nat_ov0);
            try std.testing.expectEqualSlices(u8, &int_bg1, &nat_bg1);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // 2b. renderLinkSlotPanelNative (0x08033D38)
        for ([_]u8{ 1, 2 }) |cnt| {
            for ([_]u16{ 0, 1 }) |slot| {
                const seedRender = struct {
                    fn f(c: u8, s: u16) void {
                        oracle.resetWram();
                        rt.bus_write16(0x0300_6724, 0x4770);
                        rt.bus_write8(0x0300_2F80, 1);
                        const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                        rt.bus_write8(ov +% 0xC, c);
                        rt.bus_write16(ov +% 4, s);
                        rt.bus_write16(ov +% 0xE, 0x30);
                        rt.bus_write32(types.addr.frame_gate_mask, 8);
                        oracle.writeBytes(types.addr.link_player_name_buf, "ANDY\x00");
                        oracle.writeBytes(types.addr.link_player_name_buf +% 19, "MAX\x00");
                    }
                }.f;

                seedRender(cnt, slot);
                ui.menus.renderLinkSlotPanelNative();
                var nat_bg2: [0x800]u8 = undefined;
                var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
                oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
                oracle.readBytes(types.addr.proc_table, &nat_procs);
                const nat_hofs = rt.bus_read16(types.addr.bg0_hofs_shadow);
                const nat_vofs = rt.bus_read16(types.addr.bg0_vofs_shadow);

                seedRender(cnt, slot);
                _ = oracle.runInterp(0x08033D38, .{ 0, 0, 0, 0 });
                var int_bg2: [0x800]u8 = undefined;
                var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
                oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
                oracle.readBytes(types.addr.proc_table, &int_procs);
                const int_hofs = rt.bus_read16(types.addr.bg0_hofs_shadow);
                const int_vofs = rt.bus_read16(types.addr.bg0_vofs_shadow);

                try std.testing.expectEqual(int_hofs, nat_hofs);
                try std.testing.expectEqual(int_vofs, nat_vofs);
                try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
                try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
            }
        }

        // 2c. drawLinkPlayerNameHeaderNative (0x08033BFC) checking bg_tilemap_buffer & proc_table (ov_slot != local_slot)
        for ([_]u8{ 0, 1 }) |ov_slot| {
            const seedHdr = struct {
                fn f(oslot: u8) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 4, 0);
                    rt.bus_write8(ov +% 9, oslot);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(0x0201_F9F0 +% 0x15, 0);
                    oracle.writeBytes(types.addr.link_player_name_buf, "ANDY\x00");
                }
            }.f;

            seedHdr(ov_slot);
            ui.menus.drawLinkPlayerNameHeaderNative();
            var nat_bg1: [0x800]u8 = undefined;
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &nat_bg1);
            oracle.readBytes(types.addr.proc_table, &nat_procs);

            seedHdr(ov_slot);
            _ = oracle.runInterp(0x08033BFC, .{ 0, 0, 0, 0 });
            var int_bg1: [0x800]u8 = undefined;
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &int_bg1);
            oracle.readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_bg1, &nat_bg1);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // 2d. openLinkPlayerListScreenProcNative (0x08033EB4)
        for ([_]u8{ 0, 1 }) |ov_slot| {
            const seedList = struct {
                fn f(oslot: u8) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write8(ov +% 9, oslot);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    // Save slot 0 valid (full 16-byte name to keep stack deterministic), slot 1 empty (0xFF), slot 2 valid
                    rt.bus_write8(0x0201_F9F0 +% (0 << 6) +% 0x15, 0);
                    oracle.writeBytes(0x0201_F9F0 +% (0 << 6) +% 4, "PLAYER_ZERO_0001");
                    rt.bus_write8(0x0201_F9F0 +% (1 << 6) +% 0x15, 0xFF);
                    rt.bus_write8(0x0201_F9F0 +% (2 << 6) +% 0x15, 0);
                    oracle.writeBytes(0x0201_F9F0 +% (2 << 6) +% 4, "PLAYER_TWO_00002");
                }
            }.f;

            seedList(ov_slot);
            ui.menus.openLinkPlayerListScreenProcNative();
            var nat_bg1: [0x800]u8 = undefined;
            var nat_bg2: [0x800]u8 = undefined;
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            var nat_counts: [4]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &nat_bg1);
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            oracle.readBytes(types.addr.link_player_ready_counts, &nat_counts);

            seedList(ov_slot);
            _ = oracle.runInterp(0x08033EB4, .{ 0, 0, 0, 0 });
            var int_bg1: [0x800]u8 = undefined;
            var int_bg2: [0x800]u8 = undefined;
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            var int_counts: [4]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &int_bg1);
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            oracle.readBytes(types.addr.proc_table, &int_procs);
            oracle.readBytes(types.addr.link_player_ready_counts, &int_counts);

            try std.testing.expectEqualSlices(u8, &int_counts, &nat_counts);
            try std.testing.expectEqualSlices(u8, &int_bg1, &nat_bg1);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // 2e. drawMapLoadingProgressBarProcNative (0x08033188) & tickSaveProgressBarProcNative (0x0803329C)
        for ([_]u16{ 0, 50, 100 }) |pct| {
            const seedBar = struct {
                fn f(p: u16) void {
                    oracle.resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0xA, p);
                }
            }.f;

            seedBar(pct);
            ui.menus.drawMapLoadingProgressBarProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);

            seedBar(pct);
            _ = oracle.runInterp(0x08033188, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        for ([_]u32{ 0, 1, 8 }) |fmask| {
            const seedSaveBar = struct {
                fn f(fm: u32) void {
                    oracle.resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0xA, 20);
                    rt.bus_write32(types.addr.frame_gate_mask, fm);
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write16(p +% 0x1E, 100);
                    rt.bus_write16(p +% 0x20, 40);
                }
            }.f;

            const proc_ptr = types.addr.proc_table +% types.proc_slot_stride;
            seedSaveBar(fmask);
            ui.menus.tickSaveProgressBarProcNative(proc_ptr);
            const nat_x = rt.bus_read16(proc_ptr +% 0x1E);
            const nat_tgt = rt.bus_read16(proc_ptr +% 0x22);

            seedSaveBar(fmask);
            _ = oracle.runInterp(0x0803329C, .{ proc_ptr, 0, 0, 0 });
            const int_x = rt.bus_read16(proc_ptr +% 0x1E);
            const int_tgt = rt.bus_read16(proc_ptr +% 0x22);

            try std.testing.expectEqual(int_x, nat_x);
            try std.testing.expectEqual(int_tgt, nat_tgt);
        }
    }

    // 3. SFX proc_table parity with 0x0300_00E8 = 1 (stepLinkLobbySlotCursorNative & stepUnitMoveAnimScriptNative op 10)
    {
        const input_buf: u32 = 0x0201_FC80;
        for ([_]u16{ 0x0040, 0x0080 }) |btn| {
            const seedCur = struct {
                fn f(b: u16, ibuf: u32) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                    rt.bus_write16(ibuf +% 8, b);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 4, 0);
                    rt.bus_write16(ov +% 6, 0);
                    rt.bus_write8(ov +% 0xA, 0);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 8, 0x07);
                    rt.bus_write8(tm +% 9, 0x07);
                }
            }.f;

            seedCur(btn, input_buf);
            turn.cycle.stepLinkLobbySlotCursorNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);

            seedCur(btn, input_buf);
            _ = oracle.runInterp(0x080337A8, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // stepUnitMoveAnimScriptNative op 10 with 0x0300_00E8 = 1
        {
            const script_addr: u32 = 0x0201_FC00;
            const seedVm10 = struct {
                fn f(sa: u32) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    _ = oracle.seedMapDimensions(15, 12);
                    rt.bus_write16(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 1);
                    rt.bus_write16(types.addr.turn_phase, 5);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.flags_1c_off, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);

                    const slot_addr: u32 = types.addr.map_anim_slot_pool;
                    const unit_ptr = rt.bus_read32(types.addr.unit_list_ptr);
                    rt.bus_write32(slot_addr +% 0x0, unit_ptr);
                    rt.bus_write32(slot_addr +% 0x4, sa);
                    rt.bus_write8(slot_addr +% 0x8, 2);
                    rt.bus_write8(slot_addr +% 0x9, 1);
                    rt.bus_write16(slot_addr +% 0x14, 32);
                    rt.bus_write16(slot_addr +% 0x16, 48);

                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write32(p +% 0x18, slot_addr);
                    rt.bus_write16(p +% 0x26, 0);

                    const anim = types.addr.anim_pool;
                    rt.bus_write32(anim +% 0x48, sa +% 0x10);
                    rt.bus_write32(sa +% 0x10 +% 4, 0x0828_CFD0);
                    rt.bus_write32(sa +% 0x10 +% 8, 0x0828_CFD4);
                    rt.bus_write8(sa +% 0, 10);
                    rt.bus_write8(0x0300_4520, 0xFF);
                }
            }.f;

            seedVm10(script_addr);
            turn.missions.stepUnitMoveAnimScriptNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);

            seedVm10(script_addr);
            _ = oracle.runInterp(0x08035F80, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // Remaining 7 SFX sites with 0x0300_00E8 = 1:
        // tickLinkLobbyReadyProcNative (0x080330AC), handleLinkSelectInputProcNative (0x0803375C),
        // stepLinkSlotSlideInProcNative (0x08033AB8), stepLinkSlotPageSwitchNative (0x08033C90),
        // handleLinkSlotConfirmProcNative (0x0803402C)
        {
            const seedReady = struct {
                fn f(ibuf: u32) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, 2);
                }
            }.f;
            seedReady(input_buf);
            _ = turn.cycle.tickLinkLobbyReadyProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            seedReady(input_buf);
            _ = oracle.runInterp(0x080330AC, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        for ([_]u16{ 2, 1 }) |btn| {
            const seedSel = struct {
                fn f(b: u16, ibuf: u32) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr) +% 4, 2);
                }
            }.f;
            seedSel(btn, input_buf);
            turn.cycle.handleLinkSelectInputProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            seedSel(btn, input_buf);
            _ = oracle.runInterp(0x0803375C, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        {
            const seedSlideSfx = struct {
                fn f() void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0xA, 1);
                    rt.bus_write8(ov +% 0x10, 1);
                }
            }.f;
            seedSlideSfx();
            ui.menus.stepLinkSlotSlideInProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            seedSlideSfx();
            _ = oracle.runInterp(0x08033AB8, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        {
            const seedPageSfx = struct {
                fn f(ibuf: u32) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, 0x0010);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr) +% 4, 0);
                }
            }.f;
            seedPageSfx(input_buf);
            ui.menus.stepLinkSlotPageSwitchNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            seedPageSfx(input_buf);
            _ = oracle.runInterp(0x08033C90, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        for ([_]u16{ 2, 1 }) |btn| {
            const seedConfirmSfx = struct {
                fn f(b: u16, ibuf: u32) void {
                    oracle.resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                }
            }.f;
            seedConfirmSfx(btn, input_buf);
            ui.menus.handleLinkSlotConfirmProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_procs);
            seedConfirmSfx(btn, input_buf);
            _ = oracle.runInterp(0x0803402C, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
    }

    // 4. turn.checkDayLimitAndResolveVictoryNative (0x08034D68) tiebreak & non-wrap coverage
    {
        for ([_]struct { active: u16, p1: u8, p2: u8 }{
            .{ .active = 2, .p1 = 5, .p2 = 3 }, // wrap + non-tie (army 2 loses)
            .{ .active = 2, .p1 = 4, .p2 = 4 }, // wrap + exact tie (neither loses)
            .{ .active = 1, .p1 = 5, .p2 = 3 }, // no wrap -> turn_phase = 2
        }) |tc| {
            const seedDay = struct {
                fn f(active: u16, p1: u8, p2: u8) void {
                    oracle.resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% 0x30, 5);
                    rt.bus_write16(types.addr.day_counter, 5);
                    rt.bus_write16(types.addr.active_cursor_state, active);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x10, p1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x26, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x10, p2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x26, 2);
                    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
                    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
                }
            }.f;

            seedDay(tc.active, tc.p1, tc.p2);
            turn.missions.checkDayLimitAndResolveVictoryNative();
            const nat_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const ent_n = rt.bus_read32(types.addr.entity_table_ptr);
            const nat_def1 = rt.bus_read16(ent_n +% @as(u32, types.entity_stride) * 1 +% 0x14);
            const nat_def2 = rt.bus_read16(ent_n +% @as(u32, types.entity_stride) * 2 +% 0x14);

            seedDay(tc.active, tc.p1, tc.p2);
            _ = oracle.runInterp(0x08034D68, .{ 0, 0, 0, 0 });
            const int_phase = rt.bus_read16(types.addr.turn_phase);
            const int_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const ent_i = rt.bus_read32(types.addr.entity_table_ptr);
            const int_def1 = rt.bus_read16(ent_i +% @as(u32, types.entity_stride) * 1 +% 0x14);
            const int_def2 = rt.bus_read16(ent_i +% @as(u32, types.entity_stride) * 2 +% 0x14);

            try std.testing.expectEqual(int_phase, nat_phase);
            try std.testing.expectEqual(int_flag, nat_flag);
            try std.testing.expectEqual(int_def1, nat_def1);
            try std.testing.expectEqual(int_def2, nat_def2);
        }
    }
}

