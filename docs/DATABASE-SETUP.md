# HoMart database setup

## Current state

HoMart uses Prisma ORM 7 with PostgreSQL and the Neon serverless driver adapter. The project has not yet been connected to a live Neon database. No database credentials belong in this repository.

The initial Prisma schema intentionally contains no temporary business tables. The actual models will be added from the approved HoMart database design in the next schema milestone.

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

After the first approved migration has been authored and a development database is connected:

```bash
npm run db:migrate:dev -- --name init
```

For a previously reviewed migration in a deployment environment:

```bash
npm run db:migrate:deploy
```

Do not use `prisma db push` as a substitute for the project's migration history. If Prisma Migrate proposes resetting a database or dropping existing data, stop and review the proposed change before accepting it.

## Runtime client

Import the shared server-only client from `lib/db.ts`:

```ts
import { prisma } from "@/lib/db";
```

The client uses Neon's pooled URL through `@prisma/adapter-neon` and is cached during local development to avoid creating a new client on every hot reload. It must only be imported from server-side code.

## CI

GitHub Actions validates the schema and generates the Prisma Client using a CI-only placeholder `DIRECT_URL`. This does not establish a database connection or apply migrations. Real database connectivity and migration tests will be added after the isolated development database is selected.
