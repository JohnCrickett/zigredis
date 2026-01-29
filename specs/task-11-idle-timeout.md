# Task 11: Implement Idle Connection Timeout

## Objective
Implement 60-second idle timeout for client connections.

## Requirements
- REQ-003: Terminate connection if idle for 60 seconds

## Deliverables
1. Add idle timeout tracking to connection handler
2. Track last activity timestamp
3. Implement timeout check in read loop
4. Close connection on timeout
5. Reset timestamp on command received
6. Graceful connection cleanup

## Implementation Approach
- Track last activity timestamp per connection
- Check elapsed time on each read attempt
- Close socket if timeout exceeded
- Reset timestamp on successful command processing

## Timeout Behavior
- Connection active: reset timer on each command
- No activity for 60s: close connection gracefully
- Partial command (incomplete RESP2): still counts as activity

## Success Criteria
- [ ] Idle connections closed after 60 seconds
- [ ] Active connections keep alive
- [ ] Timestamp resets on command receipt
- [ ] Graceful socket closure
- [ ] Tests verify timeout behavior

## Implementation Notes
- Use system clock for timeout tracking
- Handle partial reads carefully
- Ensure proper resource cleanup
