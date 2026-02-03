# ZigRedis Implementation Learnings

## Architecture Overview

The project is a Redis-like server implemented in Zig with the following architecture:

### Core Modules

1. **src/main.zig** - Entry point
   - Initializes GPA allocator
   - Creates Store instance
   - Creates and runs Server
   - PORT: 6379

2. **src/resp2.zig** - RESP2 Protocol Implementation
   - Parser: Parses RESP2 format from byte buffers
   - Serializer: Converts values to RESP2 format
   - Supported types: SimpleString, Error, Integer, BulkString, Null, Array
   - Error set: UnexpectedEof, MissingCrLf, InvalidFirstByte, OutOfMemory
   - Note: Enum member "error" conflicts with keyword; use "error_type" instead

3. **src/store.zig** - In-Memory Data Store
   - Thread-safe StringHashMap wrapper
   - Uses std.Thread.Mutex for synchronization
   - Operations: set(), get(), exists(), delete()
   - Memory management: dupes keys and values
   - Proper cleanup on delete and deinit

4. **src/server.zig** - TCP Server with Thread Pool
   - Listens on 0.0.0.0:6379
   - Thread pool with 8 workers
   - Per-connection handler with:
     - RESP2 parsing
     - Command dispatch
     - Idle timeout (60 seconds)
   - ClientContext struct holds stream and server reference

5. **src/commands.zig** - Command Dispatcher
   - CommandHandler routes commands to implementations
   - Supports: PING, SET, GET, EXISTS, DEL
   - Case-insensitive command matching
   - Proper argument count validation
   - Error handling with RESP2 error messages

### Testing

- Each module has comprehensive unit tests
- Tests use GeneralPurposeAllocator
- All tests must pass before tasks are marked complete
- Command tests validate both success and error cases

### Build System

- **build.zig** for Zig 0.15.2
- Root source file: src/main.zig
- Commands:
  - `zig build` - compile
  - `zig build test` - run tests
  - `zig build run` - run server
  - `zig fmt --check src/*.zig build.zig` - lint

### Key Implementation Notes

1. **Error Set Handling**: RESP2 parser errors include OutOfMemory since parseArray calls allocator.alloc()
2. **Thread Safety**: Store uses mutex around all operations
3. **Memory Management**: Proper cleanup with defer statements and deinit methods
4. **Command Validation**: Argument count checked per command with descriptive error messages
5. **Idle Timeout**: Uses std.time.nanoTimestamp() to track connection activity, closes after 60s

### Status

All 12 tasks completed:
- ✅ Task 01-04: Project setup, protocols, storage, server
- ✅ Task 05-09: Commands (PING, SET, GET, EXISTS, DEL)
- ✅ Task 10-12: Routing, timeout, tests

The server is fully functional and ready for testing with Redis clients.
