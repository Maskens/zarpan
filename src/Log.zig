const std = @import("std");
const rl = @import("raylib");

pub fn log(comptime message: [:0]const u8, arg: anytype) void {
    rl.traceLog(rl.TraceLogLevel.info, message, arg);
}
