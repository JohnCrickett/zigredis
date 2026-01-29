# Task 06: Implement SET Command

## Objective
Implement the SET command for storing key-value pairs.

## Requirements
- REQ-010: Store key-value pair and return "OK" in RESP2 format
- REQ-011: Overwrite existing value if key exists
- REQ-012: Return error if missing key or value arguments

## Deliverables
1. Create `src/commands/set.zig` or add to command handler
2. Parse SET key value from RESP2 array
3. Validate exactly 2 arguments (key, value)
4. Store in data store (overwrite if exists)
5. Return "OK" as RESP2 simple string
6. Handle missing argument errors

## Command Behavior
- Input: `*3\r\n$3\r\nSET\r\n$3\r\nfoo\r\n$3\r\nbar\r\n`
- Output: `+OK\r\n`
- Error if wrong args: `-ERR wrong number of arguments for 'set' command\r\n`

## Success Criteria
- [ ] SET key value stores pair
- [ ] Returns "OK" in RESP2 format
- [ ] Overwrites existing values
- [ ] Rejects missing arguments
- [ ] All tests pass

## Implementation Notes
- Validate argument count strictly
- Use store module for data persistence
- Handle string allocation/cleanup
