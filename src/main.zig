const std = @import("std");
const net = std.net;
const resp2 = @import("resp2.zig");
const Store = @import("store.zig").Store;
const server_module = @import("server.zig");
const Server = server_module.Server;
const commands = @import("commands.zig");

const PORT = 6379;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    var redis_server = try Server.init(allocator, &store, PORT);
    defer redis_server.deinit();

    try redis_server.run();
}

test "port constant" {
    try std.testing.expect(PORT == 6379);
}
