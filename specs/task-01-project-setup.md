# Task 01: Setup Zig Project Structure and Build Config

## Objective
Initialize Zig project structure with proper build configuration.

## Requirements
- REQ-001: Server shall listen on port 6379

## Deliverables
1. Create `build.zig` with proper build configuration
2. Create project directory structure: `src/`, `tests/`
3. Create `src/main.zig` with basic server skeleton
4. Ensure `zig build` command works
5. Project compiles without errors

## Success Criteria
- [ ] `zig build` executes successfully
- [ ] `src/main.zig` exists and contains main entry point
- [ ] Port 6379 is hardcoded as the default listen port
- [ ] All tests pass: `zig test`

## Implementation Notes
- Use Zig's standard library networking capabilities
- Keep build configuration simple for minimal Redis server
