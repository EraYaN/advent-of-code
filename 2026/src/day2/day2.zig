const std = @import("std");
const Io = std.Io;

pub fn run(alloc: std.mem.Allocator, io: Io) !void {
    const input_path = "inputs/day2/input.txt";
    std.debug.print("Running Day 2\n", .{});
    const part1_result = try part1(input_path, alloc, io);
    std.debug.print("Part 1 result: {}\n", .{part1_result});
    const part2_result = try part2(input_path, alloc, io);
    std.debug.print("Part 2 result: {}\n", .{part2_result});
}

const field = "roygbv";

fn loadInput(input_path: []const u8, alloc: std.mem.Allocator, io: Io) ![]u8 {
    const input = try Io.Dir.cwd().readFileAlloc(
        io,
        input_path,
        alloc,
        .limited64(1024 * 1024),
    );

    return input;
}

const Frequency = struct {
    id: u64,
    freq: u64,
};

fn countInstructions(program: []u8, alloc: std.mem.Allocator) ![]u64 {
    var freq = try alloc.alloc(usize, field.len);
    @memset(freq, 0);
    for (program) |instr| {
        const pos_in_field = std.mem.find(u8, field, &.{instr});
        if (pos_in_field) |pos| {
            freq[pos] += 1;
        }
    }
    return freq;
}

fn runProgram(program: []u8) usize {
    var totalDistance: usize = 0;
    var currentPos: usize = 0;

    for (program) |instr| {
        const pos_in_field = std.mem.find(u8, field, &.{instr});
        if (pos_in_field) |pos| {
            if (pos > currentPos) {
                totalDistance += pos - currentPos;
            } else {
                totalDistance += field.len - currentPos + pos;
            }
            currentPos = pos;
        }
    }
    return totalDistance;
}

fn part1(input_path: []const u8, alloc: std.mem.Allocator, io: Io) !u64 {
    std.debug.print("Running Day 2 Part 1 using input: {s}\n", .{input_path});

    const program = try loadInput(input_path, alloc, io);
    defer alloc.free(program);

    return runProgram(program);
}

fn part2(input_path: []const u8, alloc: std.mem.Allocator, io: Io) !u64 {
    std.debug.print("Running Day 2 Part 2 using input: {s}\n", .{input_path});

    const program = try loadInput(input_path, alloc, io);
    defer alloc.free(program);

    var freqs = try countInstructions(program, alloc);
    var newProgram = try alloc.alloc(u8, program.len);
    defer alloc.free(newProgram);
    defer alloc.free(freqs);
    // std.debug.print("Running with program: {s}\n", .{program});
    var currentPos: usize = 0;
    for (0..program.len) |idx| {
        while (freqs[currentPos] == 0) {
            if (currentPos == 0) {
                currentPos = field.len - 1;
            } else {
                currentPos -= 1;
            }
        }

        freqs[currentPos] -= 1;
        // std.debug.print("New frequency for {c} is {d}\n", .{ field[currentPos], freqs[currentPos] });
        // std.debug.print("Adding {c} to the program at pos {d}\n", .{ field[currentPos], idx });
        newProgram[idx] = field[currentPos];
    }
    // std.debug.print("Rearranged program {s}\n", .{newProgram});
    const result = runProgram(newProgram);
    // std.debug.print("Result: {d}\n", .{result});
    return result;
}

test "day 2 part 1" {
    try std.testing.expect(try part1("inputs/day2/test1.txt", std.testing.allocator, std.testing.io) == 16);
    try std.testing.expect(try part1("inputs/day2/test2.txt", std.testing.allocator, std.testing.io) == 11);
    try std.testing.expect(try part1("inputs/day2/test3.txt", std.testing.allocator, std.testing.io) == 30);
    try std.testing.expect(try part1("inputs/day2/test4.txt", std.testing.allocator, std.testing.io) == 35);
}

test "day 2 part 2" {
    try std.testing.expect(try part2("inputs/day2/test5.txt", std.testing.allocator, std.testing.io) == 33);
    try std.testing.expect(try part2("inputs/day2/test6.txt", std.testing.allocator, std.testing.io) == 55);
    try std.testing.expect(try part2("inputs/day2/test7.txt", std.testing.allocator, std.testing.io) == 103);
}
