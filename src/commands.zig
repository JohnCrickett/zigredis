const std = @import("std");
const resp2 = @import("resp2.zig");
const Store = @import("store.zig").Store;

pub const CommandError = error{
    UnknownCommand,
    WrongArgumentCount,
    InvalidArgument,
};

pub const CommandHandler = struct {
    store: *Store,
    allocator: std.mem.Allocator,

    pub fn init(store: *Store, allocator: std.mem.Allocator) CommandHandler {
        return CommandHandler{
            .store = store,
            .allocator = allocator,
        };
    }

    pub fn handle(self: CommandHandler, command: resp2.RespValue) CommandError![]u8 {
        if (command != .array or command.array.len == 0) {
            return error.InvalidArgument;
        }

        const cmd_array = command.array;
        if (cmd_array[0] != .bulk_string) {
            return error.InvalidArgument;
        }

        if (std.ascii.eqlIgnoreCase(cmd_array[0].bulk_string, "PING")) {
            return self.ping(cmd_array);
        } else if (std.ascii.eqlIgnoreCase(cmd_array[0].bulk_string, "SET")) {
            return self.set(cmd_array);
        } else if (std.ascii.eqlIgnoreCase(cmd_array[0].bulk_string, "GET")) {
            return self.get(cmd_array);
        } else if (std.ascii.eqlIgnoreCase(cmd_array[0].bulk_string, "EXISTS")) {
            return self.exists(cmd_array);
        } else if (std.ascii.eqlIgnoreCase(cmd_array[0].bulk_string, "DEL")) {
            return self.del(cmd_array);
        } else if (std.ascii.eqlIgnoreCase(cmd_array[0].bulk_string, "INFO")) {
            return self.info(cmd_array);
        } else {
            return error.UnknownCommand;
        }
    }

    fn ping(self: CommandHandler, args: []resp2.RespValue) CommandError![]u8 {
        if (args.len != 1) {
            return resp2.Serializer.serializeError(
                self.allocator,
                "ERR wrong number of arguments for 'ping' command",
            ) catch return error.InvalidArgument;
        }

        return resp2.Serializer.serializeSimpleString(
            self.allocator,
            "PONG",
        ) catch return error.InvalidArgument;
    }

    fn set(self: CommandHandler, args: []resp2.RespValue) CommandError![]u8 {
        if (args.len != 3) {
            return resp2.Serializer.serializeError(
                self.allocator,
                "ERR wrong number of arguments for 'set' command",
            ) catch return error.InvalidArgument;
        }

        if (args[1] != .bulk_string or args[2] != .bulk_string) {
            return error.InvalidArgument;
        }

        self.store.set(args[1].bulk_string, args[2].bulk_string) catch return error.InvalidArgument;

        return resp2.Serializer.serializeSimpleString(
            self.allocator,
            "OK",
        ) catch return error.InvalidArgument;
    }

    fn get(self: CommandHandler, args: []resp2.RespValue) CommandError![]u8 {
        if (args.len != 2) {
            return resp2.Serializer.serializeError(
                self.allocator,
                "ERR wrong number of arguments for 'get' command",
            ) catch return error.InvalidArgument;
        }

        if (args[1] != .bulk_string) {
            return error.InvalidArgument;
        }

        if (self.store.get(args[1].bulk_string)) |value| {
            return resp2.Serializer.serializeBulkString(
                self.allocator,
                value,
            ) catch return error.InvalidArgument;
        } else {
            return resp2.Serializer.serializeNull(
                self.allocator,
            ) catch return error.InvalidArgument;
        }
    }

    fn exists(self: CommandHandler, args: []resp2.RespValue) CommandError![]u8 {
        if (args.len != 2) {
            return resp2.Serializer.serializeError(
                self.allocator,
                "ERR wrong number of arguments for 'exists' command",
            ) catch return error.InvalidArgument;
        }

        if (args[1] != .bulk_string) {
            return error.InvalidArgument;
        }

        const key_exists = self.store.exists(args[1].bulk_string);
        return resp2.Serializer.serializeInteger(
            self.allocator,
            if (key_exists) 1 else 0,
        ) catch return error.InvalidArgument;
    }

    fn del(self: CommandHandler, args: []resp2.RespValue) CommandError![]u8 {
        if (args.len != 2) {
            return resp2.Serializer.serializeError(
                self.allocator,
                "ERR wrong number of arguments for 'del' command",
            ) catch return error.InvalidArgument;
        }

        if (args[1] != .bulk_string) {
            return error.InvalidArgument;
        }

        const deleted = self.store.delete(args[1].bulk_string);
        return resp2.Serializer.serializeInteger(
            self.allocator,
            if (deleted) 1 else 0,
        ) catch return error.InvalidArgument;
    }

    fn info(self: CommandHandler, _: []resp2.RespValue) CommandError![]u8 {
        const info_str = "# Server\nzigredis:1.0.0\nredis_mode:standalone\n";
        return resp2.Serializer.serializeBulkString(
            self.allocator,
            info_str,
        ) catch return error.InvalidArgument;
    }
};

// Tests
test "ping command no args" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = @import("store.zig").Store.init(allocator);
    defer store.deinit();

    const handler = CommandHandler.init(&store, allocator);

    var cmd_array = try allocator.alloc(resp2.RespValue, 1);
    defer allocator.free(cmd_array);

    cmd_array[0] = resp2.RespValue{ .bulk_string = "PING" };

    const response = try handler.handle(.{ .array = cmd_array });
    defer allocator.free(response);

    try std.testing.expectEqualSlices(u8, response, "+PONG\r\n");
}

test "ping command with args error" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = @import("store.zig").Store.init(allocator);
    defer store.deinit();

    const handler = CommandHandler.init(&store, allocator);

    var cmd_array = try allocator.alloc(resp2.RespValue, 2);
    defer allocator.free(cmd_array);

    cmd_array[0] = resp2.RespValue{ .bulk_string = "PING" };
    cmd_array[1] = resp2.RespValue{ .bulk_string = "arg" };

    const response = try handler.handle(.{ .array = cmd_array });
    defer allocator.free(response);

    try std.testing.expect(std.mem.startsWith(u8, response, "-ERR"));
}

test "unknown command" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = @import("store.zig").Store.init(allocator);
    defer store.deinit();

    const handler = CommandHandler.init(&store, allocator);

    var cmd_array = try allocator.alloc(resp2.RespValue, 1);
    defer allocator.free(cmd_array);

    cmd_array[0] = resp2.RespValue{ .bulk_string = "UNKNOWN" };

    const result = handler.handle(.{ .array = cmd_array });
    try std.testing.expectError(error.UnknownCommand, result);
}
