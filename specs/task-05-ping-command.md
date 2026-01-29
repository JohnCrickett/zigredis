# Task 05: Implement PING Command

## Objective
Implement the PING command for server health checks.

## Requirements
- REQ-009: Return string "PONG" in RESP2 format when PING sent with no arguments

## Deliverables
1. Create `src/commands/ping.zig` or add to command handler
2. Parse PING command from RESP2 array
3. Validate no arguments provided
4. Return "PONG" as RESP2 simple string
5. Handle error case if arguments provided

## Command Behavior
- Input: `*1\r\n$4\r\nPING\r\n`
- Output: `+PONG\r\n`
- Error if args: `-ERR wrong number of arguments for 'ping' command\r\n`

## Success Criteria
- [ ] PING with no args returns PONG
- [ ] PING with args returns error
- [ ] Response is valid RESP2 simple string
- [ ] All tests pass

## Implementation Notes
- Case-insensitive command parsing
- Simple validation of argument count
