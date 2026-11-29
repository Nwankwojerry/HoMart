# HoMart development setup

## Requirements

- Node.js 22 LTS (the version is recorded in `.nvmrc`).
- npm (included with Node.js).
- Git.

## Get the project

Clone the repository and switch to the active development branch:

```bash
git clone https://github.com/Nwankwojerry/HoMart.git
cd HoMart
git switch phase-1/project-foundation
```

If you already cloned the repository, fetch the latest work before switching:

```bash
git fetch origin
git switch phase-1/project-foundation
git pull
```

## Install and run

```bash
npm install
cp .env.example .env.local
npm run dev
```

Open `http://localhost:3000`.

The initial application shell does not require a database connection. Do not add database credentials yet.

## Quality checks

Run these before submitting changes:

```bash
npm run typecheck
npm run lint
npm test
npm run build
```

GitHub Actions runs the same checks for pull requests and pushes to the active Phase 1 branch.

## Environment and database safety

- Keep local values in `.env.local`; never commit it.
- The committed `.env.example` contains no credentials.
- No database connection is required for this initial application shell.
- Database provider configuration, Prisma schema and migrations belong to Phase 2 and must use an isolated development database, not production.

## Current limitations

This is an initial foundation scaffold. It has not yet been installed, run, built or browser-tested in a real development environment. A successful GitHub commit is not evidence that those checks passed. Do not deploy it to production or connect live payment services.

The dependency lockfile will be generated and committed during the first local installation so the exact dependency graph can be reviewed and CI can move to reproducible `npm ci` installs.
