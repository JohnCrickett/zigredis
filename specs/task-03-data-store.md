# Task 03: Create In-Memory Data Store

## Objective
Implement thread-safe in-memory storage for key-value pairs.

## Requirements
- REQ-004: Store all data in memory only, no persistence
- REQ-010: Store key-value pair from SET command
- REQ-013: Return value associated with key from GET command

## Deliverables
1. Create `src/store.zig` module
2. Implement HashMap/HashTable for key-value storage
3. Thread-safe operations with mutex/lock
4. Operations: set(key, value), get(key), exists(key), delete(key)
5. Memory management with proper cleanup

## Data Structure
- Hash table with string keys and string values
- Support for arbitrary key and value strings
- O(1) average lookup time

## Success Criteria
- [ ] HashMap created successfully
- [ ] `set()` stores key-value pairs
- [ ] `get()` retrieves values correctly
- [ ] `exists()` checks key presence
- [ ] `delete()` removes keys
- [ ] Thread-safe access patterns
- [ ] Tests verify all operations

## Implementation Notes
- Use Zig's built-in HashMap if available
- Implement mutual exclusion for concurrent access
- Handle key/value lifecycle properly
