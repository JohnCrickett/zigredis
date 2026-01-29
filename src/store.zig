const std = @import("std");

pub const Store = struct {
    map: std.StringHashMap([]const u8),
    allocator: std.mem.Allocator,
    mutex: std.Thread.Mutex = .{},

    pub fn init(allocator: std.mem.Allocator) Store {
        return Store{
            .map = std.StringHashMap([]const u8).init(allocator),
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *Store) void {
        var iter = self.map.keyIterator();
        while (iter.next()) |key| {
            self.allocator.free(key.*);
        }

        iter = self.map.keyIterator();
        while (iter.next()) |_| {}

        var val_iter = self.map.valueIterator();
        while (val_iter.next()) |val| {
            self.allocator.free(val.*);
        }

        self.map.deinit();
    }

    pub fn set(self: *Store, key: []const u8, value: []const u8) !void {
        self.mutex.lock();
        defer self.mutex.unlock();

        // Check if key already exists to free the old value
        if (self.map.get(key)) |old_value| {
            self.allocator.free(old_value);
        }

        const key_copy = try self.allocator.dupe(u8, key);
        const value_copy = try self.allocator.dupe(u8, value);

        try self.map.put(key_copy, value_copy);
    }

    pub fn get(self: *Store, key: []const u8) ?[]const u8 {
        self.mutex.lock();
        defer self.mutex.unlock();

        return self.map.get(key);
    }

    pub fn exists(self: *Store, key: []const u8) bool {
        self.mutex.lock();
        defer self.mutex.unlock();

        return self.map.contains(key);
    }

    pub fn delete(self: *Store, key: []const u8) bool {
        self.mutex.lock();
        defer self.mutex.unlock();

        if (self.map.fetchRemove(key)) |entry| {
            self.allocator.free(entry.key);
            self.allocator.free(entry.value);
            return true;
        }

        return false;
    }
};

// Tests
test "store init and deinit" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();
}

test "store set and get" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    try store.set("key1", "value1");
    const value = store.get("key1");

    try std.testing.expect(value != null);
    try std.testing.expectEqualSlices(u8, value.?, "value1");
}

test "store get nonexistent key" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    const value = store.get("nonexistent");
    try std.testing.expect(value == null);
}

test "store exists" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    try store.set("key1", "value1");

    try std.testing.expect(store.exists("key1"));
    try std.testing.expect(!store.exists("key2"));
}

test "store delete" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    try store.set("key1", "value1");
    try std.testing.expect(store.exists("key1"));

    const deleted = store.delete("key1");
    try std.testing.expect(deleted);
    try std.testing.expect(!store.exists("key1"));
}

test "store delete nonexistent key" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    const deleted = store.delete("nonexistent");
    try std.testing.expect(!deleted);
}

test "store overwrite value" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var store = Store.init(allocator);
    defer store.deinit();

    try store.set("key1", "value1");
    try store.set("key1", "value2");

    const value = store.get("key1");
    try std.testing.expect(value != null);
    try std.testing.expectEqualSlices(u8, value.?, "value2");
}
