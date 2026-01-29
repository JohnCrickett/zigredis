# Task 08: Implement EXISTS Command

## Objective
Implement the EXISTS command for checking key existence.

## Requirements
- REQ-016: Return count of existing keys in RESP2 format for EXISTS key [key ...]
- REQ-017: Return 0 if no keys exist
- REQ-018: Return error if missing key argument

## Deliverables
1. Create `src/commands/exists.zig` or add to command handler
2. Parse EXISTS key [key ...] from RESP2 array
3. Validate at least 1 argument
4. Count existing keys from data store
5. Return count as RESP2 integer
6. Handle missing argument errors

## Command Behavior
- Input (single): `*2\r\n$6\r\nEXISTS\r\n$3\r\nfoo\r\n`
- Output: `:1\r\n`
- Input (multiple): `*4\r\n$6\r\nEXISTS\r\n$3\r\nfoo\r\n$3\r\nbar\r\n$3\r\nbaz\r\n`
- Output: `:2\r\n`
- Error if no args: `-ERR wrong number of arguments for 'exists' command\r\n`

## Success Criteria
- [ ] EXISTS returns count of existing keys
- [ ] Works with single or multiple keys
- [ ] Returns 0 if no keys exist
- [ ] Rejects missing key argument
- [ ] Response is valid RESP2 integer
- [ ] All tests pass

## Implementation Notes
- Support variable number of keys
- Count only existing keys
- Use store module for existence checks
