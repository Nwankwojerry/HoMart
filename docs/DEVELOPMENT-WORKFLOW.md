# HoMart — Development Workflow

**Status:** Initial workflow proposal for Phase 1  
**Applies to:** GitHub repository `Nwankwojerry/HoMart`  
**Default branch:** `main`

## 1. Branch policy

- Keep `main` as the stable integration branch.
- Do implementation work on short-lived branches named by purpose, for example `phase-1/project-foundation` or `feat/catalogue-search`.
- Do not force-push or rewrite shared branch history.
- Merge reviewed pull requests into `main` only after the relevant checks pass.
- Do not commit secrets, real customer data, production database dumps, or local environment files.

## 2. Change sequence

1. Confirm the current branch and working-tree state before starting.
2. Read the relevant approved specification and decision-register entries.
3. Make one coherent, reviewable change at a time.
4. Run the checks applicable to the change (format/lint, typecheck, tests, build, and migration validation as relevant).
5. Record the commands and outcomes in the pull request.
6. Update the relevant project documentation when an approved decision or implementation behaviour changes.

## 3. Pull request checklist

- [ ] Scope matches an approved plan or an explicitly approved decision.
- [ ] No unresolved business decision has been silently assumed.
- [ ] Server-side validation and authorization are included where relevant.
- [ ] Database changes are migration-based and safe to apply.
- [ ] Tests cover the changed behaviour and important failure cases.
- [ ] Typecheck, lint, and production build pass where applicable.
- [ ] No secrets, personal data, or production records are included.
- [ ] Documentation and decision register are updated where needed.
- [ ] Known limitations and follow-up work are recorded.

## 4. Environment separation

- Local development, preview, staging, and production must use separate environment configuration.
- Commit only a safe `.env.example` containing variable names and non-secret placeholders.
- Keep `.env.local` and all secret-bearing files out of Git.
- Do not connect early development work to the production database.
- Use a dedicated development database/branch and synthetic seed data.
- Use payment-provider sandbox credentials only until a separately approved production launch gate.

## 5. Phase 1 verification expectations

The project foundation is not complete until the application can be installed and started locally, the database connection is verified against an isolated development environment, and automated checks pass in CI. Creating configuration files in GitHub alone is not evidence that these checks pass.

## 6. Remote preparation note

Some repository preparation can be performed through GitHub while the project owner is away from the development computer. Local installation, runtime verification, database connectivity checks, and browser/device testing must still be completed in a local development environment before Phase 1 is marked complete.
