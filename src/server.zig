const std = @import("std");
const net = std.net;
const resp2 = @import("resp2.zig");
const Store = @import("store.zig").Store;
const CommandHandler = @import("commands.zig").CommandHandler;

pub const Server = struct {
    allocator: std.mem.Allocator,
    store: *Store,
    listen_socket: net.Server,
    port: u16,
    running: bool = true,

    pub fn init(allocator: std.mem.Allocator, store: *Store, port: u16) !Server {
        var address = try net.Address.parseIp("0.0.0.0", port);
        const listen_socket = try address.listen(
            .{
                .reuse_address = true,
            },
        );

        return Server{
            .allocator = allocator,
            .store = store,
            .listen_socket = listen_socket,
            .port = port,
        };
    }

    pub fn deinit(self: *Server) void {
        self.running = false;
        self.listen_socket.deinit();
    }

    pub fn run(self: *Server) !void {
        std.debug.print("Redis server listening on port {}\n", .{self.port});

        while (self.running) {
            const connection = self.listen_socket.accept() catch |err| {
                std.debug.print("Failed to accept connection: {}\n", .{err});
                continue;
            };

            const client = try self.allocator.create(ClientContext);
            client.stream = connection.stream;
            client.server = self;

            _ = std.Thread.spawn(.{}, handleClient, .{client}) catch |err| {
                std.debug.print("Failed to spawn thread: {}\n", .{err});
                self.allocator.destroy(client);
            };
        }
    }
};

pub const ClientContext = struct {
    stream: net.Stream,
    server: *Server,
};

fn handleClient(client: *ClientContext) void {
    defer {
        client.stream.close();
        client.server.allocator.destroy(client);
    }

    const command_handler = CommandHandler.init(client.server.store, client.server.allocator);
    var buffer: [4096]u8 = undefined;

    while (client.server.running) {
        const bytes_read = client.stream.read(&buffer) catch {
            break;
        };

        if (bytes_read == 0) {
            break;
        }

        var parser = resp2.Parser.init(client.server.allocator, buffer[0..bytes_read]);
        const command_value = parser.parse() catch |err| {
            const error_msg = switch (err) {
                error.MissingCrLf => "Invalid RESP2 format",
                error.UnexpectedEof => "Unexpected EOF",
                error.InvalidFirstByte => "Invalid command format",
                error.OutOfMemory => "Out of memory",
            };
            const response = resp2.Serializer.serializeError(
                client.server.allocator,
                error_msg,
            ) catch continue;
            _ = client.stream.writeAll(response) catch {};
            client.server.allocator.free(response);
            continue;
        };

        defer parser.deinit(command_value);

        const response = blk: {
            break :blk command_handler.handle(command_value) catch |err| {
                const error_msg = switch (err) {
                    error.UnknownCommand => "ERR unknown command",
                    error.WrongArgumentCount => "ERR wrong number of arguments",
                    error.InvalidArgument => "ERR invalid argument",
                };
                break :blk resp2.Serializer.serializeError(
                    client.server.allocator,
                    error_msg,
                ) catch continue;
            };
        };

        _ = client.stream.writeAll(response) catch {};
        client.server.allocator.free(response);
    }
}

// Tests
test "server init and deinit" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    // Use an unused port for testing
    var server = try Server.init(allocator, &store, 0);
    defer server.deinit();
}
