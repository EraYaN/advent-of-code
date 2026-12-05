const std = @import("std");
const Io = std.Io;

const aoc_2026 = @import("aoc_2026");
const argsParser = @import("args");

const Options = struct {
    help: bool = false,

    // This declares short-hand options for single hyphen
    pub const shorthands = .{
        .h = "help",
    };
    pub const meta = .{
        .summary = "[-h] <day>",
        .full_text = "Run the specified day's code for AOC 2026.",
        .option_docs = .{
            .help = "Prints this help.",
        },
    };
};

fn day_meta(comptime day_number: comptime_int) type {
    return struct {
        pub const meta = .{
            .summary = std.fmt.comptimePrint("day{d}", .{day_number}),
            .full_text = std.fmt.comptimePrint("Run day {d}.", .{day_number}),
        };
    };
}

const Verbs = union(enum) {
    day1: day_meta(1),
    day2: day_meta(2),
    day3: day_meta(3),
};

pub fn main(init: std.process.Init) !void {
    const options = argsParser.parseWithVerbForCurrentProcess(Options, Verbs, init, .print) catch return error.InvalidArguments;
    defer options.deinit();

    const io = init.io;
    if (options.options.help) {
        var stderr_buffer: [1024]u8 = undefined;
        var stderr_file_writer: Io.File.Writer = .init(.stderr(), io, &stderr_buffer);
        const stderr_writer = &stderr_file_writer.interface;

        try argsParser.printHelpWithVerb(Options, Verbs, "aoc_2026", stderr_writer);
        try stderr_writer.writeByte('\n');
        try stderr_writer.flush();
        return;
    }

    const gpa = init.gpa;

    switch (options.verb orelse return error.InvalidArguments) {
        .day1 => try aoc_2026.days.day1.run(gpa, io),
        .day2 => try aoc_2026.days.day2.run(gpa, io),
        .day3 => try aoc_2026.days.day3.run(gpa, io),
    }

    // This is appropriate for anything that lives as long as the process.
    //const arena: std.mem.Allocator = init.arena.allocator();

    // Stdout is for the actual output of your application, for example if you
    // are implementing gzip, then only the compressed bytes should be sent to
    // stdout, not any debugging messages.
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    try aoc_2026.printAnotherMessage(stdout_writer);

    try stdout_writer.flush(); // Don't forget to flush!
}

test "simple test" {
    const gpa = std.testing.allocator;
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa); // Try commenting this out and see if zig detects the memory leak!
    try list.append(gpa, 42);
    try std.testing.expectEqual(@as(i32, 42), list.pop());
}

test "fuzz example" {
    try std.testing.fuzz({}, testOne, .{});
}

fn testOne(context: void, smith: *std.testing.Smith) !void {
    _ = context;
    // Try command `zig build test --fuzz -Doptimize=ReleaseFast` to see if it manages to fail this test case!

    const gpa = std.testing.allocator;
    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(gpa);
    while (!smith.eos()) switch (smith.value(enum { add_data, dup_data })) {
        .add_data => {
            const slice = try list.addManyAsSlice(gpa, smith.value(u4));
            smith.bytes(slice);
        },
        .dup_data => {
            if (list.items.len == 0) continue;
            if (list.items.len > std.math.maxInt(u32)) return error.SkipZigTest;
            const len = smith.valueRangeAtMost(u32, 1, @min(32, list.items.len));
            const off = smith.valueRangeAtMost(u32, 0, @intCast(list.items.len - len));
            try list.appendSlice(gpa, list.items[off..][0..len]);
            try std.testing.expectEqualSlices(
                u8,
                list.items[off..][0..len],
                list.items[list.items.len - len ..],
            );
        },
    };
}
