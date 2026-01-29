# Task 04: Implement TCP Server with Thread Pool

## Objective
Build TCP server accepting connections on port 6379 with thread pool for concurrency.

## Requirements
- REQ-001: Listen on port 6379 by default
- REQ-002: Establish connection using thread pool for concurrent requests
- REQ-022: Support unlimited concurrent client connections
- REQ-023: Use thread pool to handle concurrent requests without blocking
- REQ-024: Process multiple commands in sequence and respond to each

## Deliverables
1. Create `src/server.zig` module
2. TCP server listening on 0.0.0.0:6379
3. Thread pool implementation (or use Zig standard library)
4. Accept incoming connections
5. Handle each connection in separate thread
6. Process multiple commands per connection in order

## Architecture
- Main thread listens for connections
- Thread pool distributes connection handling
- Per-connection read loop processes RESP2 commands
- Sequential command processing with RESP2 responses

## Success Criteria
- [ ] Server starts and listens on port 6379
- [ ] Accepts incoming TCP connections
- [ ] Multiple clients can connect concurrently
- [ ] Each connection processes commands sequentially
- [ ] Server handles connection cleanup properly

## Implementation Notes
- Use Zig's networking API from standard library
- Thread pool should be configurable (suggest 4-8 workers)
- Handle connection errors gracefully
- Test with multiple concurrent clients
