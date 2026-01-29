# Task 10: Implement Command Routing and Validation

## Objective
Create command dispatcher that routes commands to handlers and validates arguments.

## Requirements
- REQ-008: Return error for invalid or unsupported commands in RESP2 format
- REQ-012, REQ-015, REQ-018, REQ-021: Return errors for invalid argument counts

## Deliverables
1. Create `src/commands.zig` with command dispatcher
2. Parse command name from RESP2 array
3. Implement case-insensitive command matching
4. Route to appropriate command handler
5. Centralized error handling
6. Return proper RESP2 error responses

## Command Dispatcher Logic
1. Parse RESP2 array
2. Extract command name (first element)
3. Look up command handler
4. Pass remaining arguments
5. Return response or error

## Error Cases
- Unknown command: `-ERR unknown command 'xxx'\r\n`
- Wrong argument count: `-ERR wrong number of arguments for 'cmd' command\r\n`
- Malformed RESP2: `-ERR Protocol error\r\n`

## Success Criteria
- [ ] Routes all commands (PING, SET, GET, EXISTS, DEL)
- [ ] Returns error for unknown commands
- [ ] Error messages match RESP2 format
- [ ] Case-insensitive command matching
- [ ] All tests pass

## Implementation Notes
- Use a command table/registry pattern
- Centralize error messages
- Handle edge cases in argument parsing
