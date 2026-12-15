const std = @import("std");

// a "pair": an ID and its count, kept together
const Pair = struct {
    id: u32,
    count: u32,
};

// how the sort compares two pairs: bigger count goes first
fn byCountDesc(_: void, a: Pair, b: Pair) bool {
    return a.count > b.count;
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const args = try std.process.argsAlloc(allocator);
    const path = if (args.len > 1) args[1] else "example.txt";

    // 1. read input, one ID per line
    const data = try std.fs.cwd().readFileAlloc(allocator, path, 1024 * 1024);
    var lines = std.mem.tokenizeScalar(u8, data, '\n');

    // 2. count each ID (ID -> count)
    var counts = std.AutoHashMap(u32, u32).init(allocator);
    while (lines.next()) |line| {
        const id = try std.fmt.parseInt(u32, std.mem.trim(u8, line, " \r"), 10);
        const entry = try counts.getOrPutValue(id, 0);
        entry.value_ptr.* += 1;
    }

    // 3. make a list of (ID, count) pairs
    var pairs: std.ArrayList(Pair) = .empty;
    var it = counts.iterator();
    while (it.next()) |entry| {
        try pairs.append(allocator, .{ .id = entry.key_ptr.*, .count = entry.value_ptr.* });
    }

    // 4. sort pairs by count, biggest first
    std.mem.sort(Pair, pairs.items, {}, byCountDesc);

    // 5. multiply top 3 IDs, print
    const answer: u64 = @as(u64, pairs.items[0].id) * pairs.items[1].id * pairs.items[2].id;
    std.debug.print("{d}\n", .{answer});
}
