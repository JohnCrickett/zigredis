# ZigRedis Requirements (EARS Format)

## Server Lifecycle Requirements

**REQ-001**: The ZigRedis server shall listen on port 6379 by default and accept incoming TCP connections.

**REQ-002**: When a client connects, the ZigRedis server shall establish a connection using a thread pool to handle concurrent requests.

**REQ-003**: While a client connection is idle for 60 seconds, the ZigRedis server shall terminate the connection.

**REQ-004**: The ZigRedis server shall store all data in memory only and shall NOT persist data between server restarts.

## Protocol Requirements (RESP2)

**REQ-005**: The ZigRedis server shall communicate exclusively using the RESP2 (Redis Serialization Protocol 2) protocol for all client-server communications.

**REQ-006**: When a client sends a command, the ZigRedis server shall parse the command according to RESP2 array format.

**REQ-007**: If a client sends a malformed RESP2 command, the ZigRedis server shall return an error response in RESP2 format.

**REQ-008**: If a command is invalid or unsupported, the ZigRedis server shall return an error response in RESP2 format.

## Command: PING

**REQ-009**: When a client sends the PING command with no arguments, the ZigRedis server shall return the string "PONG" in RESP2 format.

## Command: SET

**REQ-010**: When a client sends SET key value, the ZigRedis server shall store the key-value pair in memory and return "OK" in RESP2 format.

**REQ-011**: If a key already exists, the SET command shall overwrite the existing value.

**REQ-012**: If the SET command is missing required arguments (key or value), the ZigRedis server shall return an error response in RESP2 format.

## Command: GET

**REQ-013**: When a client sends GET key, the ZigRedis server shall return the value associated with the key in RESP2 format.

**REQ-014**: If the key does not exist, the GET command shall return nil in RESP2 format.

**REQ-015**: If the GET command is missing the key argument, the ZigRedis server shall return an error response in RESP2 format.

## Command: EXISTS

**REQ-016**: When a client sends EXISTS key [key ...], the ZigRedis server shall return the count of existing keys in RESP2 format.

**REQ-017**: If no keys exist, the EXISTS command shall return 0.

**REQ-018**: If the EXISTS command is missing the key argument, the ZigRedis server shall return an error response in RESP2 format.

## Command: DEL

**REQ-019**: When a client sends DEL key [key ...], the ZigRedis server shall remove the key(s) from memory and return the count of deleted keys in RESP2 format.

**REQ-020**: If a key does not exist, the DEL command shall not count it as deleted.

**REQ-021**: If the DEL command is missing the key argument, the ZigRedis server shall return an error response in RESP2 format.

## Concurrency & Reliability

**REQ-022**: The ZigRedis server shall support unlimited concurrent client connections.

**REQ-023**: The ZigRedis server shall use a thread pool to handle concurrent client requests without blocking.

**REQ-024**: If a client sends multiple commands in sequence, the ZigRedis server shall process them in order and respond to each command.
