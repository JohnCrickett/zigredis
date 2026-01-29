const std = @import("std");

pub const RespValueError = error{ UnexpectedEof, MissingCrLf, InvalidFirstByte, OutOfMemory };

pub const RespType = enum {
    simple_string,
    error_type,
    integer,
    bulk_string,
    null,
    array,
};

pub const RespValue = union(RespType) {
    simple_string: []const u8,
    error_type: []const u8,
    integer: i64,
    bulk_string: []const u8,
    null: void,
    array: []RespValue,
};

pub const Parser = struct {
    allocator: std.mem.Allocator,
    data: []const u8,
    pos: usize = 0,

    pub fn init(allocator: std.mem.Allocator, data: []const u8) Parser {
        return Parser{
            .allocator = allocator,
            .data = data,
        };
    }

    pub fn parse(self: *Parser) RespValueError!RespValue {
        if (self.pos >= self.data.len) {
            return error.UnexpectedEof;
        }

        const first_char = self.data[self.pos];
        return switch (first_char) {
            '+' => self.parseSimpleString(),
            '-' => self.parseError(),
            ':' => self.parseInteger(),
            '$' => self.parseBulkString(),
            '*' => self.parseArray(),
            else => error.InvalidFirstByte,
        };
    }

    fn parseSimpleString(self: *Parser) !RespValue {
        self.pos += 1;
        const start = self.pos;
        while (self.pos < self.data.len and self.data[self.pos] != '\r') {
            self.pos += 1;
        }

        if (self.pos >= self.data.len or self.data[self.pos] != '\r') {
            return error.MissingCrLf;
        }

        const str = self.data[start..self.pos];
        self.pos += 2;

        if (self.pos > self.data.len) {
            return error.MissingCrLf;
        }

        return RespValue{ .simple_string = str };
    }

    fn parseError(self: *Parser) !RespValue {
        self.pos += 1;
        const start = self.pos;
        while (self.pos < self.data.len and self.data[self.pos] != '\r') {
            self.pos += 1;
        }

        if (self.pos >= self.data.len or self.data[self.pos] != '\r') {
            return error.MissingCrLf;
        }

        const str = self.data[start..self.pos];
        self.pos += 2;

        if (self.pos > self.data.len) {
            return error.MissingCrLf;
        }

        return RespValue{ .error_type = str };
    }

    fn parseInteger(self: *Parser) !RespValue {
        self.pos += 1;
        var is_negative = false;

        if (self.pos < self.data.len and self.data[self.pos] == '-') {
            is_negative = true;
            self.pos += 1;
        }

        var num: i64 = 0;
        while (self.pos < self.data.len and self.data[self.pos] >= '0' and self.data[self.pos] <= '9') {
            num = num * 10 + @as(i64, self.data[self.pos] - '0');
            self.pos += 1;
        }

        if (self.pos >= self.data.len or self.data[self.pos] != '\r') {
            return error.MissingCrLf;
        }

        self.pos += 2;

        if (self.pos > self.data.len) {
            return error.MissingCrLf;
        }

        if (is_negative) {
            num = -num;
        }

        return RespValue{ .integer = num };
    }

    fn parseBulkString(self: *Parser) !RespValue {
        self.pos += 1;

        var len: i64 = 0;
        var is_negative = false;

        if (self.pos < self.data.len and self.data[self.pos] == '-') {
            is_negative = true;
            self.pos += 1;
        }

        while (self.pos < self.data.len and self.data[self.pos] >= '0' and self.data[self.pos] <= '9') {
            len = len * 10 + @as(i64, self.data[self.pos] - '0');
            self.pos += 1;
        }

        if (self.pos >= self.data.len or self.data[self.pos] != '\r') {
            return error.MissingCrLf;
        }

        self.pos += 2;

        if (is_negative) {
            return RespValue{ .null = {} };
        }

        if (self.pos + @as(usize, @intCast(len)) + 2 > self.data.len) {
            return error.UnexpectedEof;
        }

        const str = self.data[self.pos..][0..@as(usize, @intCast(len))];
        self.pos += @as(usize, @intCast(len)) + 2;

        return RespValue{ .bulk_string = str };
    }

    fn parseArray(self: *Parser) !RespValue {
        self.pos += 1;

        var count: i64 = 0;
        while (self.pos < self.data.len and self.data[self.pos] >= '0' and self.data[self.pos] <= '9') {
            count = count * 10 + @as(i64, self.data[self.pos] - '0');
            self.pos += 1;
        }

        if (self.pos >= self.data.len or self.data[self.pos] != '\r') {
            return error.MissingCrLf;
        }

        self.pos += 2;

        if (count < 0) {
            return RespValue{ .null = {} };
        }

        var elements = try self.allocator.alloc(RespValue, @intCast(count));

        for (0..@intCast(count)) |i| {
            elements[i] = try self.parse();
        }

        return RespValue{ .array = elements };
    }

    pub fn deinit(self: *Parser, value: RespValue) void {
        switch (value) {
            .array => |arr| {
                for (arr) |item| {
                    self.deinit(item);
                }
                self.allocator.free(arr);
            },
            else => {},
        }
    }
};

pub const Serializer = struct {
    pub fn serializeSimpleString(allocator: std.mem.Allocator, str: []const u8) ![]u8 {
        var result = try allocator.alloc(u8, str.len + 3);
        result[0] = '+';
        @memcpy(result[1..][0..str.len], str);
        result[str.len + 1] = '\r';
        result[str.len + 2] = '\n';
        return result;
    }

    pub fn serializeError(allocator: std.mem.Allocator, str: []const u8) ![]u8 {
        var result = try allocator.alloc(u8, str.len + 3);
        result[0] = '-';
        @memcpy(result[1..][0..str.len], str);
        result[str.len + 1] = '\r';
        result[str.len + 2] = '\n';
        return result;
    }

    pub fn serializeInteger(allocator: std.mem.Allocator, num: i64) ![]u8 {
        var buffer: [32]u8 = undefined;
        const str = try std.fmt.bufPrint(&buffer, ":{}\r\n", .{num});
        return try allocator.dupe(u8, str);
    }

    pub fn serializeBulkString(allocator: std.mem.Allocator, str: []const u8) ![]u8 {
        var buffer: [32]u8 = undefined;
        const len_str = try std.fmt.bufPrint(&buffer, "${}\r\n", .{str.len});

        var result = try allocator.alloc(u8, len_str.len + str.len + 2);
        @memcpy(result[0..len_str.len], len_str);
        @memcpy(result[len_str.len..][0..str.len], str);
        result[len_str.len + str.len] = '\r';
        result[len_str.len + str.len + 1] = '\n';
        return result;
    }

    pub fn serializeNull(allocator: std.mem.Allocator) ![]u8 {
        return try allocator.dupe(u8, "$-1\r\n");
    }

    pub fn serializeArray(allocator: std.mem.Allocator, elements: []const []const u8) ![]u8 {
        var buffer: [32]u8 = undefined;
        const header = try std.fmt.bufPrint(&buffer, "*{}\r\n", .{elements.len});

        var total_len = header.len;
        for (elements) |elem| {
            total_len += 4 + 2 + elem.len;
        }

        var result = try allocator.alloc(u8, total_len);
        @memcpy(result[0..header.len], header);
        var pos = header.len;

        for (elements) |elem| {
            const elem_len_str = try std.fmt.bufPrint(&buffer, "${}\r\n", .{elem.len});
            @memcpy(result[pos..][0..elem_len_str.len], elem_len_str);
            pos += elem_len_str.len;
            @memcpy(result[pos..][0..elem.len], elem);
            pos += elem.len;
            result[pos] = '\r';
            result[pos + 1] = '\n';
            pos += 2;
        }

        return result;
    }
};

// Tests
test "parse simple string" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var parser = Parser.init(allocator, "+OK\r\n");
    const value = try parser.parse();
    defer parser.deinit(value);

    try std.testing.expectEqual(value, RespValue{ .simple_string = "OK" });
}

test "parse error" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var parser = Parser.init(allocator, "-ERR unknown command\r\n");
    const value = try parser.parse();
    defer parser.deinit(value);

    try std.testing.expectEqualSlices(u8, value.error_type, "ERR unknown command");
}

test "parse integer" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var parser = Parser.init(allocator, ":42\r\n");
    const value = try parser.parse();
    defer parser.deinit(value);

    try std.testing.expectEqual(value.integer, 42);
}

test "parse negative integer" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var parser = Parser.init(allocator, ":-5\r\n");
    const value = try parser.parse();
    defer parser.deinit(value);

    try std.testing.expectEqual(value.integer, -5);
}

test "parse bulk string" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var parser = Parser.init(allocator, "$3\r\nfoo\r\n");
    const value = try parser.parse();
    defer parser.deinit(value);

    try std.testing.expectEqualSlices(u8, value.bulk_string, "foo");
}

test "parse null bulk string" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var parser = Parser.init(allocator, "$-1\r\n");
    const value = try parser.parse();
    defer parser.deinit(value);

    try std.testing.expectEqual(std.meta.activeTag(value), RespType.null);
}

test "parse array" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const data = "*2\r\n$3\r\nfoo\r\n$3\r\nbar\r\n";
    var parser = Parser.init(allocator, data);
    const value = try parser.parse();
    defer parser.deinit(value);

    try std.testing.expectEqual(value.array.len, 2);
    try std.testing.expectEqualSlices(u8, value.array[0].bulk_string, "foo");
    try std.testing.expectEqualSlices(u8, value.array[1].bulk_string, "bar");
}

test "serialize simple string" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const result = try Serializer.serializeSimpleString(allocator, "OK");
    defer allocator.free(result);

    try std.testing.expectEqualSlices(u8, result, "+OK\r\n");
}

test "serialize error" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const result = try Serializer.serializeError(allocator, "ERR unknown command");
    defer allocator.free(result);

    try std.testing.expectEqualSlices(u8, result, "-ERR unknown command\r\n");
}

test "serialize integer" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const result = try Serializer.serializeInteger(allocator, 42);
    defer allocator.free(result);

    try std.testing.expectEqualSlices(u8, result, ":42\r\n");
}

test "serialize bulk string" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const result = try Serializer.serializeBulkString(allocator, "hello");
    defer allocator.free(result);

    try std.testing.expectEqualSlices(u8, result, "$5\r\nhello\r\n");
}

test "serialize null" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const result = try Serializer.serializeNull(allocator);
    defer allocator.free(result);

    try std.testing.expectEqualSlices(u8, result, "$-1\r\n");
}
