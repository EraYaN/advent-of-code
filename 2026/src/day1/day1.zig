const std = @import("std");
const Io = std.Io;

pub fn run(alloc: std.mem.Allocator, io: Io) !void {
    const input_path = "inputs/day1/input.txt";
    std.debug.print("Running Day 1\n", .{});
    const part1_result = try part1(input_path, alloc, io);
    std.debug.print("Part 1 result: {}\n", .{part1_result});
    const part2_result = try part2(input_path, alloc, io);
    std.debug.print("Part 2 result: {}\n", .{part2_result});
}

const Frequency = struct {
    id: u64,
    freq: u64,
};

fn loadInput(input_path: []const u8, alloc: std.mem.Allocator, io: Io) ![]Frequency {
    const input = try Io.Dir.cwd().readFileAlloc(
        io,
        input_path,
        alloc,
        .limited64(1024 * 1024),
    );
    defer alloc.free(input);

    var frequencies = std.hash_map.AutoHashMap(u64, u64).init(alloc);
    defer frequencies.deinit();

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        if (line.len == 0) continue;
        const value = try std.fmt.parseInt(u64, line, 10);
        const count = frequencies.get(value);
        if (count) |c| {
            try frequencies.put(value, c + 1);
        } else {
            try frequencies.put(value, 1);
        }
    }
    var array = try alloc.alloc(Frequency, frequencies.count());
    var iter = frequencies.iterator();
    var i: usize = 0;
    while (iter.next()) |entry| {
        const idx = i;
        i += 1;
        array[idx] = Frequency{
            .id = entry.key_ptr.*,
            .freq = entry.value_ptr.*,
        };
    }
    return array;
}

fn part1(input_path: []const u8, alloc: std.mem.Allocator, io: Io) !u64 {
    std.debug.print("Running Day 1 Part 1 using input: {s}\n", .{input_path});

    const array = try loadInput(input_path, alloc, io);
    defer alloc.free(array);
    if (array.len < 3) return error.NotEnoughFrequencies;

    std.mem.sort(
        Frequency,
        array,
        {},
        struct {
            fn lessThan(_: void, a: Frequency, b: Frequency) bool {
                return a.freq > b.freq;
            }
        }.lessThan,
    );
    var result: u64 = 1;
    for (array[0..3]) |freq| {
        result *= freq.id;
    }
    return result;
}

fn part2(input_path: []const u8, alloc: std.mem.Allocator, io: Io) !u64 {
    std.debug.print("Running Day 1 Part 2 using input: {s}\n", .{input_path});

    const array = try loadInput(input_path, alloc, io);
    defer alloc.free(array);
    if (array.len < 3) return error.NotEnoughFrequencies;

    std.mem.sort(
        Frequency,
        array,
        {},
        struct {
            fn lessThan(_: void, a: Frequency, b: Frequency) bool {
                return a.freq < b.freq;
            }
        }.lessThan,
    );
    var result: u64 = 1;
    for (array[0..3]) |freq| {
        result *= freq.id;
    }
    return result;
}

test "day 1 part 1" {
    const input_path = "inputs/day1/test.txt";
    try std.testing.expect(try part1(input_path, std.testing.allocator, std.testing.io) == 186276);
}

test "day 1 part 2" {
    const input_path = "inputs/day1/test.txt";
    try std.testing.expect(try part2(input_path, std.testing.allocator, std.testing.io) == 193050);
}
