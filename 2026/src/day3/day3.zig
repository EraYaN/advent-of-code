const std = @import("std");
const Io = std.Io;

pub fn run(alloc: std.mem.Allocator, io: Io) !void {
    const input_path = "inputs/day3/input.txt";
    std.debug.print("Running Day 2\n", .{});
    const part1_result = try part1(input_path, alloc, io);
    std.debug.print("Part 1 result: {}\n", .{part1_result});
    const part2_result = try part2(input_path, alloc, io);
    std.debug.print("Part 2 result: {}\n", .{part2_result});
}

const Field = struct {
    width: usize,
    height: usize,
    map: []const u8,

    pub fn total(self: *const Field) usize {
        return self.width * self.height;
    }

    pub fn getCell(self: *const Field, x: usize, y: usize) u8 {
        const idx = x + y * (self.width + 1);
        return self.map[idx];
    }

    pub fn isTree(self: *const Field, x: usize, y: usize) bool {
        return self.getCell(x, y) == '#';
    }

    pub fn findTreesX(self: *const Field, alloc: std.mem.Allocator, startx: usize, y: usize) ![]usize {
        var list = try std.ArrayList(usize).initCapacity(alloc, self.width - startx);
        for (startx + 1..self.width) |x| {
            if (self.isTree(x, y)) {
                try list.append(alloc, x);
            }
        }
        const slice = try list.toOwnedSlice(alloc);
        //defer alloc.free(slice);

        return slice;
    }

    pub fn findTreesY(self: *const Field, alloc: std.mem.Allocator, x: usize, starty: usize) ![]usize {
        var list = try std.ArrayList(usize).initCapacity(alloc, self.height - starty);
        defer list.deinit(alloc);
        for (starty + 1..self.height) |y| {
            if (self.isTree(x, y)) {
                try list.append(alloc, y);
            }
        }
        const slice = try list.toOwnedSlice(alloc);
        //defer alloc.free(slice);

        return slice;
    }

    pub fn drawField(self: *const Field, x1: usize, y1: usize, x2: usize, y2: usize) void {
        for (0..self.width) |x| {
            for (0..self.height) |y| {
                var cell = self.getCell(x, y);
                if ((x == x1 and y == y1) or (x == x2 and y == y2) or (x == x2 and y == y1) or (x == x1 and y == y2)) {
                    if (cell == '#') {
                        cell = 'X';
                    } else {
                        cell = 'O';
                    }
                }
                std.debug.print("{c}", .{cell});
            }
            std.debug.print("\n", .{});
        }
        std.debug.print("\n", .{});
    }
};

fn loadInput(input_path: []const u8, alloc: std.mem.Allocator, io: Io) !Field {
    const input = try Io.Dir.cwd().readFileAlloc(
        io,
        input_path,
        alloc,
        .limited64(1024 * 1024),
    );

    const width = std.mem.find(u8, input, "\n").?;
    const len = input.len + 1; // Add final newline
    const height = len / (width + 1);
    std.debug.print("Read field with width {d} and height {d}\n", .{ width, height });
    return .{ .height = height, .width = width, .map = input };
}

fn part1(input_path: []const u8, alloc: std.mem.Allocator, io: Io) !u64 {
    std.debug.print("Running Day 2 Part 1 using input: {s}\n", .{input_path});

    const field = try loadInput(input_path, alloc, io);
    defer alloc.free(field.map);

    var squares: usize = 0;

    for (0..field.height) |y| {
        for (0..field.width) |x| {
            if (!field.isTree(x, y)) {
                continue;
            }
            //std.debug.print("Found tree at {d}x{d}\n", .{ x, y });
            const treesX = try field.findTreesX(alloc, x, y);
            defer alloc.free(treesX);
            //std.debug.print("More trees at X: {any}\n", .{treesX});
            const treesY = try field.findTreesY(alloc, x, y);
            defer alloc.free(treesY);
            //std.debug.print("More trees at Y: {any}\n", .{treesY});

            for (treesX) |treeX| {
                for (treesY) |treeY| {
                    if (treeX - x == treeY - y and field.isTree(treeX, treeY)) {
                        squares += 1;
                        //std.debug.print("Found square {d}x{d} {d}x{d}\n", .{ x, y, treeX, treeY });
                        //field.drawField(x, y, treeX, treeY);
                    }
                }
            }
        }
    }

    return squares;
}

fn part2(input_path: []const u8, alloc: std.mem.Allocator, io: Io) !u64 {
    std.debug.print("Running Day 3 Part 2 using input: {s}\n", .{input_path});

    const field = try loadInput(input_path, alloc, io);
    defer alloc.free(field.map);

    var squares: u64 = 0;

    // Each square has a unique canonical top-most (then left-most) vertex (x1, y1)
    // and clockwise side vector (dx, dy) with dx > 0, dy >= 0.
    for (0..field.height) |y1| {
        for (0..field.width) |x1| {
            if (!field.isTree(x1, y1)) {
                continue;
            }
            const max_dy = @min(x1, field.height - 1 - y1);
            for (0..max_dy + 1) |dy| {
                const max_dx = @min(field.width - 1 - x1, field.height - 1 - y1 - dy);
                for (1..max_dx + 1) |dx| {
                    if (field.isTree(x1 + dx, y1 + dy) and
                        field.isTree(x1 - dy, y1 + dx) and
                        field.isTree(x1 + dx - dy, y1 + dy + dx))
                    {
                        squares += 1;
                    }
                }
            }
        }
    }

    return squares;
}

test "day 3 part 1" {
    inline for (1..4) |day_number| {
        try std.testing.expect(try part1(std.fmt.comptimePrint("inputs/day3/test{d}.txt", .{day_number}), std.testing.allocator, std.testing.io) == 1);
    }
    inline for (5..9) |day_number| {
        try std.testing.expect(try part1(std.fmt.comptimePrint("inputs/day3/test{d}.txt", .{day_number}), std.testing.allocator, std.testing.io) == 2);
    }

    try std.testing.expect(try part1("inputs/day3/test9.txt", std.testing.allocator, std.testing.io) == 5);
    try std.testing.expect(try part1("inputs/day3/test10.txt", std.testing.allocator, std.testing.io) == 30);
}

test "day 3 part 2" {
    inline for (11..15) |test_number| {
        try std.testing.expect(try part2(std.fmt.comptimePrint("inputs/day3/test{d}.txt", .{test_number}), std.testing.allocator, std.testing.io) == 1);
    }
    inline for (15..17) |test_number| {
        try std.testing.expect(try part2(std.fmt.comptimePrint("inputs/day3/test{d}.txt", .{test_number}), std.testing.allocator, std.testing.io) == 6);
    }

    try std.testing.expect(try part2("inputs/day3/test17.txt", std.testing.allocator, std.testing.io) == 5);
    try std.testing.expect(try part2("inputs/day3/test18.txt", std.testing.allocator, std.testing.io) == 196);
}
