# Forge — Coding Style Rules

---

## Universal (All Languages)

- Meaningful names — code is read 10x more than it is written
- No magic numbers — use named constants
- No dead code — delete it, don't comment it out
- No TODO comments in committed code — file a ticket instead
- Fail fast — validate preconditions at the top of functions
- Return early — avoid deeply nested if/else chains
- One level of abstraction per function

---

## Java / Spring Boot

- Constructor injection only — never `@Autowired` on fields
- `@Transactional` belongs on service layer, not repositories or controllers
- Use `Optional<T>` for values that may be absent — never return `null` from public methods
- DTOs for API layer, entities for persistence layer — never expose JPA entities directly
- Flyway or Liquibase for all schema changes — never modify schema manually
- Use `@Valid` on controller method parameters for request validation
- HTTP status codes: 200 OK, 201 Created, 204 No Content, 400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found, 409 Conflict, 422 Unprocessable Entity, 500 Internal Server Error

```java
// Never
@Autowired
private PatientService patientService;

// Always
private final PatientService patientService;
public PatientController(PatientService patientService) {
    this.patientService = patientService;
}
```

---

## Python

- Type hints on all function signatures
- Pydantic for data validation and serialization
- `async`/`await` for I/O-bound operations in FastAPI
- Raise specific exceptions, not bare `Exception`
- Use `pathlib.Path` not string concatenation for file paths
- Environment variables via `pydantic-settings` or `python-dotenv`

---

## JavaScript / TypeScript

- TypeScript strict mode — no `any` without a comment explaining why
- Functional components in React — no class components
- Custom hooks for stateful logic — keep components presentational
- `const` by default, `let` only when reassignment is needed, never `var`
- Async/await over raw Promise chains
- `undefined` check before accessing nested object properties (optional chaining `?.`)

---

## Go

- Errors are values — always check and handle them
- Short, lowercase package names
- Accept interfaces, return structs
- `defer` for cleanup (file close, mutex unlock)
- Table-driven tests

---

## SQL

- Parameterized queries — never string concatenation with user input
- Explicit column lists in SELECT — never `SELECT *` in application code
- Indexes on foreign keys and frequently queried columns
- Migrations are additive — never modify existing migration files
- Meaningful constraint names: `fk_visit_person`, `uq_patient_mrn`, `idx_event_created_at`

---

## API Design

- Resource-oriented URLs: `/patients/{id}/visits`, not `/getPatientVisits`
- HTTP verbs convey intent: GET (read), POST (create), PUT (replace), PATCH (partial update), DELETE
- Consistent error format (RFC 7807):
```json
{
  "type": "https://forge.dev/errors/validation-failed",
  "title": "Validation Failed",
  "status": 422,
  "detail": "visit_date must be in the past",
  "instance": "/api/v1/visits"
}
```
- Pagination on all list endpoints: `?page=0&size=20`
- Version in URL path: `/api/v1/...`
