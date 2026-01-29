# Task 02: Implement RESP2 Protocol Parser and Serializer

## Objective
Implement full RESP2 (Redis Serialization Protocol 2) parsing and serialization.

## Requirements
- REQ-005: Communicate exclusively using RESP2 protocol
- REQ-006: Parse commands according to RESP2 array format
- REQ-007: Return error response in RESP2 format for malformed commands

## Deliverables
1. Create `src/resp2.zig` module with parser
2. Create `src/resp2.zig` module with serializer
3. Parse RESP2 array format (command arrays)
4. Serialize responses: Simple Strings, Errors, Integers, Bulk Strings, Null
5. Error handling for malformed RESP2 data

## Data Types to Support
- Simple Strings: `+OK\r\n`
- Errors: `-ERR message\r\n`
- Integers: `:0\r\n`
- Bulk Strings: `$3\r\nfoo\r\n`
- Null: `$-1\r\n`
- Arrays: `*2\r\n$3\r\nfoo\r\n$3\r\nbar\r\n`

## Success Criteria
- [ ] Parser correctly handles valid RESP2 arrays
- [ ] Parser returns error for malformed RESP2 input
- [ ] Serializer produces valid RESP2 output
- [ ] All protocol tests pass

## Implementation Notes
- Focus on array format for command parsing
- Handle streaming/buffered input correctly
- Memory-safe parsing without buffer overflows
