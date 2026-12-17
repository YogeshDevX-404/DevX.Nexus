# DevX.Nexus

Inventory management and invoice application for a single company.

## Prerequisites

- Node.js 20
- npm 10
- Docker Desktop or PostgreSQL 16

## Setup

1. Copy `.env.example` to `.env`.
2. Start PostgreSQL: `docker compose up -d postgres`.
3. Install dependencies: `npm install`.
4. Apply migrations: `npm run db:up`.
5. Start development: `npm run dev`.

API: `http://localhost:4000/api/v1/health`

Frontend: `http://localhost:5173`

## Database commands

- Apply migrations: `npm run db:up`
- Roll back latest migration: `npm run db:down`
- Show migration status: `npm run db:status`

## Test

- `npm test`
- `npm run build`
- `npm run lint`
