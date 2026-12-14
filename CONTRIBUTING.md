# Contributing

## Workflow

1. Create a branch from `main`:
   - `feat/lab-02-dbt-models`
   - `fix/airflow-dag-retry`
   - `docs/architecture-adr`
2. Make focused changes.
3. Run the local checks:
   ```bash
   make test
   make lint
   ```
4. Open a pull request with context, trade-offs, and evidence.

## Commit messages

Use Conventional Commits:

```text
feat(lab-01): add S3 bucket bootstrap
fix(platform): pin AWS Emulator version
docs(adr): record control-plane and data-plane split
chore(ci): add YAML validation
```

## Pull request checklist

- [ ] The change is scoped to one lab or platform concern.
- [ ] `make test` and `make lint` pass.
- [ ] No secrets, real credentials, or production data are included.
- [ ] Documentation is updated.
- [ ] An ADR was added or updated if the change affects architecture.
- [ ] Versions are pinned where reproducibility matters.

## Decision records

Architecture decisions live in `docs/decisions/`. Create a new file using the next number:

```text
docs/decisions/0004-short-title.md
```

Use the template in `docs/decisions/README.md`.

## Definition of done

A lab is done when:

- it starts with a single documented command;
- it has a smoke test;
- it documents its acceptance criteria and known limitations;
- it does not depend on real AWS credentials;
- it cleans up its resources.
