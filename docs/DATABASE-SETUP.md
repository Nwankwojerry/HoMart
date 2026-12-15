# HoMart database setup

## Current state

HoMart uses Prisma ORM 7 with PostgreSQL and the Neon serverless driver adapter. The initial Phase 2 database foundation is implemented: the Prisma schema contains 27 application tables and 12 PostgreSQL enums, with three versioned migrations and reviewed PostgreSQL integrity safeguards.

The Prisma CLI deployment was verified on the dedicated isolated Neon branch `phase-2-prisma-deploy-verify-20261201`. A separate isolated branch, `phase-2-final-migration-seed-verify-20261201`, was used for the 41-check SQL integrity harness and synthetic seed/idempotency verification. These are separate evidence targets and must not be conflated.

The parent development Neon `main` branch was independently checked after the CLI deployment and remained without application tables or a Prisma migration ledger. No production database was touched. Do not apply migrations to the parent development branch or production merely because isolated verification passed. Formal Phase 2 owner sign-off remains pending; see `PHASE-2-DATABASE-VERIFICATION-REPORT.md` before any further database action.

## Required environment variables

Create a local `.env` or `.env.local` file using `.env.example` as a template.

- `DATABASE_URL`: Neon pooled connection string. Its hostname contains `-pooler`. Used by the application at runtime.
- `DIRECT_URL`: Neon direct connection string. Its hostname does not contain `-pooler`. Used by Prisma CLI schema and migration commands.

Use a dedicated development database/branch. Do not point development migrations at production. Keep the actual URLs in local environment files or the hosting provider's encrypted environment-variable settings, never in Git.

## Prisma commands

Install project dependencies first, then:

```bash
npm run db:format
npm run db:validate
npm run db:generate
```

For a future schema change, create a migration only on an explicitly approved isolated development branch, after reviewing the schema diff and target connection:

```bash
npm run db:migrate:dev -- --name <descriptive_name>
```

For an already reviewed and approved migration set, apply the versioned migrations only after independently confirming the exact target branch/database and obtaining the required owner authorization:

```bash
npm run db:migrate:deploy
```

The `migrate deploy` command has been verified on the dedicated isolated Phase 2 verification branch. That evidence does not authorize running it against the parent development `main` branch or a production database. Do not run either migration command as part of routine setup until the target and approval gate are clear.

Do not use `prisma db push` as a substitute for the project's migration history. If Prisma Migrate proposes resetting a database or dropping existing data, stop and review the proposed change before accepting it.

## Runtime client

Import the shared server-only client from `lib/db.ts`:

```ts
import { prisma } from "@/lib/db";
```

The client uses Neon's pooled URL through `@prisma/adapter-neon` and is cached during local development to avoid creating a new client on every hot reload. It must only be imported from server-side code.

## CI and reproducible installation

The repository commits `package-lock.json` and pins the npm toolchain to `11.21.3` in its CI workflow. GitHub Actions uses `npm ci`, runs `npm audit`, validates the Prisma schema, generates Prisma Client, runs typecheck/lint/tests/seed-safety tests and builds the production application.

GitHub Actions CI run #68 passed on remediation commit `4cef93f1a6e3d112775d887a226209f2144001d6`: [view run](https://github.com/Nwankwojerry/HoMart/actions/runs/49497804741).

The dependency remediation keeps Prisma and `@prisma/client` at 7.10.1 and overrides `effect` to 3.22.1 under `@prisma/config`. Version-pinned script approvals are recorded for `prisma@7.10.1` and `@prisma/engines@7.10.1`. A fresh Codespaces install using `npm ci --strict-allow-scripts --foreground-scripts` passed locally; the two reviewed Prisma scripts executed and no unreviewed install scripts remained. The CI workflow currently runs standard `npm ci`; strict-mode success is local evidence, not a claim about the CI command.

The CI-only placeholder `DIRECT_URL` satisfies Prisma configuration parsing and does not establish a database connection or apply migrations. Real database connectivity and migration operations must use the explicitly approved isolated target and remain separate from CI.