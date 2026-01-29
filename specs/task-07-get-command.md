# Task 07: Implement GET Command

## Objective
Implement the GET command for retrieving key values.

## Requirements
- REQ-013: Return value associated with key in RESP2 format
- REQ-014: Return nil in RESP2 format if key does not exist
- REQ-015: Return error if missing key argument

## Deliverables
1. Create `src/commands/get.zig` or add to command handler
2. Parse GET key from RESP2 array
3. Validate exactly 1 argument (key)
4. Retrieve from data store
5. Return bulk string with value or null
6. Handle missing argument errors

## Command Behavior
- Input (exists): `*2\r\n$3\r\nGET\r\n$3\r\nfoo\r\n`
- Output (exists): `$3\r\nbar\r\n`
- Output (not exists): `$-1\r\n`
- Error if wrong args: `-ERR wrong number of arguments for 'get' command\r\n`

## Success Criteria
- [ ] GET key returns value as bulk string
- [ ] GET non-existent key returns nil
- [ ] Rejects missing key argument
- [ ] Response is valid RESP2 format
- [ ] All tests pass

## Implementation Notes
- Validate argument count strictly
- Use store module for data retrieval
- Handle nil/null responses correctly
