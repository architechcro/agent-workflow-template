---
description: "Development best practices and coding standards — applied to all TypeScript files"
applyTo: "**/*.{ts,tsx}"
---

# Development Practices

## Code Quality

### TypeScript
- Strict mode always enabled
- No `any` — use `unknown` + type narrowing
- Prefer `const` over `let`; never `var`
- Export types separately from runtime values
- Use discriminated unions over optional fields for state

### Naming
- camelCase for variables, functions, parameters
- PascalCase for types, interfaces, classes, components
- UPPER_SNAKE_CASE for constants
- Prefix interfaces with context, not `I` (e.g., `UserProfile`, not `IUserProfile`)

### Functions
- Max 30 lines per function (excluding types)
- Single responsibility
- Early returns over nested conditionals
- Named params (object destructuring) for 3+ parameters

## Security Principles (OWASP)

1. **Input Validation** — Validate all external input at system boundaries
2. **Output Encoding** — Sanitize before rendering in UI
3. **Authentication** — Token-based, short-lived, refresh rotation
4. **Authorization** — Check on every request, deny by default
5. **Data Protection** — Encrypt at rest and in transit
6. **Logging** — Never log credentials, tokens, or PII
7. **Error Handling** — Generic messages to client, detailed to logs

## Testing

- Unit test coverage: >80%
- Integration test coverage: >60%
- Test file co-located: `*.spec.ts` or `*.test.ts`
- Mock at boundary (HTTP, DB), not internal modules
- No `test.skip` or `test.todo` in main branch

## Git Conventions

- Branch: `feature/{{PROJECT_KEY}}-xxx-short-description`
- Commit: `{{PROJECT_KEY}}-xxx: description of change`
- Every PR must reference a Jira issue
- Squash merge to main

## API Design

- RESTful with consistent naming
- Versioned endpoints (`/api/v1/`)
- Pagination on all list endpoints
- Consistent error response shape
- DTOs for request/response (not raw entities)

## Performance

- Lazy load routes and heavy components
- Database indexes for all query patterns
- Redis caching for repeated reads
- Pagination limits enforced server-side
- No N+1 queries — use relations/joins
