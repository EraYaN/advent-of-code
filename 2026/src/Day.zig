const std = @import("std");
const Io = std.Io;

pub const RunFn = *const fn (std.mem.Allocator, Io) anyerror!void;

run: RunFn,

pub fn init(comptime Implementation: type) @This() {
    if (!@hasDecl(Implementation, "run")) {
        @compileError(@typeName(Implementation) ++ " does not implement the Day interface: missing pub fn run");
    }

    const run: RunFn = Implementation.run;
    return .{ .run = run };
}
