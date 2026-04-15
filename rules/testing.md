# Forge — Testing Rules

---

## The Non-Negotiables

- Every new feature has tests
- Every bug fix has a test that would have caught it
- Tests run against real dependencies (Testcontainers), not in-memory fakes
- No H2 for testing Postgres behavior. No mocked Kafka for testing consumer behavior.
- Tests must be deterministic — no sleep(), no timing-dependent assertions

---

## Test Pyramid

```
         /\
        /E2E\          — Few. Happy paths only. Slow.
       /------\
      /Integration\    — Most coverage lives here. Real deps.
     /------------\
    /  Unit Tests  \   — Fast. Pure logic. No I/O.
   /--------------\
```

- **Unit tests**: Pure business logic, transformations, validations. No database, no HTTP, no filesystem.
- **Integration tests**: Test the component with real dependencies (Testcontainers for DB/Kafka/Redis). This is where most coverage lives.
- **E2E tests**: Happy path through the full system. Smoke tests. Not where edge cases live.

---

## Real Dependencies via Testcontainers

```java
// NEVER — lies about behavior
@DataJpaTest  // uses H2 by default — not your real DB

// ALWAYS — real behavior
@Testcontainers
class PatientRepositoryTest {
    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:15");
}
```

Same principle for:
- Kafka: use `embeddedKafka` or Testcontainers Kafka, never MockProducer for integration tests
- Redis: Testcontainers Redis, not `EmbeddedRedis`
- AWS: Localstack via Testcontainers, not hand-rolled mocks

---

## What to Test

For every feature, cover:

- [ ] Happy path — the expected successful flow
- [ ] Error paths — invalid input, missing data, downstream failures
- [ ] Edge cases — empty collections, nulls, boundary values, max sizes
- [ ] Idempotency — calling twice produces the same result (critical for event consumers)
- [ ] Security paths — unauthorized access returns 401/403, not 500

---

## TDD Workflow (for new features)

1. Write a failing test that describes the desired behavior
2. Run it — confirm it fails for the right reason
3. Implement the minimum code to make it pass
4. Run it — confirm it passes
5. Refactor if needed
6. Run again — confirm still passes

---

## Naming Tests

Test names should read as behavior descriptions:

```java
// Bad
void test1()
void testPatient()

// Good
void should_return_404_when_patient_not_found()
void should_reject_duplicate_event_with_same_idempotency_key()
void should_emit_visit_created_event_after_successful_insert()
```

---

## Coverage Expectations

- Business logic (services, domain objects): 80%+ line coverage
- API layer (controllers, handlers): 100% of endpoints covered by integration tests
- Data layer (repositories, DAOs): Covered by integration tests with real DB
- Utility functions: 90%+ if they contain conditional logic

Coverage numbers are a floor, not a goal. A 100% covered codebase with only happy-path tests is not well-tested.
