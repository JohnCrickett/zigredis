# Task 09: Implement DEL Command

## Objective
Implement the DEL command for deleting key-value pairs.

## Requirements
- REQ-019: Remove key(s) and return count of deleted keys in RESP2 format
- REQ-020: Do not count non-existent keys as deleted
- REQ-021: Return error if missing key argument

## Deliverables
1. Create `src/commands/del.zig` or add to command handler
2. Parse DEL key [key ...] from RESP2 array
3. Validate at least 1 argument
4. Delete from data store (if exists)
5. Return count of actually deleted keys as RESP2 integer
6. Handle missing argument errors

## Command Behavior
- Input (single): `*2\r\n$3\r\nDEL\r\n$3\r\nfoo\r\n`
- Output (deleted): `:1\r\n`
- Output (not found): `:0\r\n`
- Input (multiple): `*4\r\n$3\r\nDEL\r\n$3\r\nfoo\r\n$3\r\nbar\r\n$3\r\nbaz\r\n`
- Output: `:2\r\n` (if foo and baz existed)
- Error if no args: `-ERR wrong number of arguments for 'del' command\r\n`

## Success Criteria
- [ ] DEL removes existing keys
- [ ] Works with single or multiple keys
- [ ] Returns count of deleted keys only
- [ ] Non-existent keys not counted
- [ ] Rejects missing key argument
- [ ] Response is valid RESP2 integer
- [ ] All tests pass

## Implementation Notes
- Support variable number of keys
- Only count successfully deleted keys
- Use store module for deletion
