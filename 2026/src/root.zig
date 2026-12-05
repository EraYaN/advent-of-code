//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

pub const Day = @import("Day.zig");
pub const days = .{
    .day1 = Day.init(@import("day1/day1.zig")),
    .day2 = Day.init(@import("day2/day2.zig")),
    .day3 = Day.init(@import("day3/day3.zig")),
};

test {
    for (days) |day| {
        std.testing.refAllDecls(day);
    }
}

/// This is a documentation comment to explain the `printAnotherMessage` function below.
///
/// Accepting an `Io.Writer` instance is a handy way to write reusable code.
pub fn printAnotherMessage(writer: *Io.Writer) Io.Writer.Error!void {
    try writer.print("Run `zig build test` to run the tests.\n", .{});
}

pub fn add(a: i32, b: i32) i32 {
    return a + b;
}

test "basic add functionality" {
    try std.testing.expect(add(3, 7) == 10);
}
