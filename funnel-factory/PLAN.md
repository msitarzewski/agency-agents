# Funnel Agent Factory Plan

## Goal

Build a deterministic, dry-run-friendly multi-agent system that creates and
monetizes internet funnels. The implementation is split into stages so the
repository remains usable and reviewable as it grows.

## Architecture

- **Traffic**: acquisition, targeting, tracking, and paid/organic distribution.
- **Content**: offers, copy, creative, localization, and funnel assets.
- **Tech**: landing pages, integrations, automation, analytics, and reliability.
- **Sales_Analytics**: qualification, conversion, revenue, and reporting.

Each specialist reports to one of four deterministic manager IDs:
`mgr-traffic`, `mgr-content`, `mgr-tech`, and `mgr-sales-analytics`.

## Stages

### Stage 1: Role foundation

- [x] Create the project folder structure.
- [x] Add this implementation plan.
- [x] Implement `agents_factory.py`.
- [x] Generate a deterministic matrix of at least 100 unique micro-specialists.
- [x] Verify unique IDs, required fields, department coverage, and manager mapping.
- [x] Validation: 120 agents, 120 unique IDs, 30 per department, and identical SHA-256 after a repeated generation.

### Stage 2: Runtime components

- [ ] Implement department managers.
- [ ] Implement the task orchestrator.
- [ ] Implement the SQLite task bus.
- [ ] Implement the LLM client behind a dry-run-safe interface.
- [ ] Add `main.py`.

### Stage 3: Integration and validation

- [ ] Add focused runtime tests.
- [ ] Run end-to-end `DRY_RUN=True` task handoffs across all specialists.
- [ ] Document configuration and usage.
- [ ] Run repository checks applicable to the new Python project.

## Generation contract

- Default output: `data/roles_matrix.json`.
- Default role count: 120, distributed evenly across four departments.
- IDs use stable, zero-padded department slugs.
- The same inputs and seed always produce the same JSON.
- The factory refuses to emit duplicate IDs or incomplete role records.
