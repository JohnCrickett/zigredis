# Project Spec: Redis Like Server

## Objective
- Build a Redis like server in Rust. 
- It must support multiple concurrent clients.
- I must use the RESP2 protocol.
- It mist support the commands: ECHO, SET, GET, EXISTS, DEL.

## Tech Stack
- zig

## Commands
- Build: `zig build` ({BUILD COMMAND DETAILS})
- Test: `zig test` (runs the tests. Tests must pass before a task is consider complete)
- Run: `zig run` (runs the code)

## Project Structure
- `src` – folder containing all source code.

## Boundaries
- ✅ Always: Run tests before commits, follow naming conventions
- ⚠️ Ask first: Adding dependencies, changing requirements
- 🚫 Never: Modify CI config
