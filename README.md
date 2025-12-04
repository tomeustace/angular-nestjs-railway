# Angular NestJS Railway Template

A full-stack template project for building applications with NestJS (API) and Angular (Client) in an Nx monorepo, configured for deployment on Railway.

## Overview

This template provides a ready-to-use foundation for building full-stack applications with:
- **Frontend**: Angular 20
- **Backend**: NestJS with Prisma ORM
- **Database**: PostgreSQL (via Prisma)
- **Deployment**: Railway
- **Monorepo**: Nx

## Project Structure

```
angular-nestjs-railway-template/
├── apps/
│   ├── api/                    # NestJS API
│   │   ├── src/
│   │   ├── prisma/
│   │   │   ├── schema.prisma   # Database schema
│   │   │   └── seed.ts         # Database seed script
│   │   ├── deploy.sh           # Railway deployment script
│   │   └── pre-deploy.sh       # Pre-deployment tasks (migrations, seeding)
│   └── angular-nestjs-railway-template/  # Angular Client
│       ├── src/
│       └── build-railway.sh    # Railway build script
├── libs/                       # Shared libraries
│   └── shared/
│       ├── data/               # Shared data models and services
│       ├── ui/                 # Shared UI components
│       └── utils/              # Shared utility functions
├── railway.json                # Railway configuration
└── nixpacks.toml               # Railway build configuration
```

## Getting Started

### Prerequisites

- Node.js >= 22.12.0
- pnpm 9.15.0
- PostgreSQL database (for local development)

### Installation

1. Copy this template to your new project directory:
```bash
cp -r angular-nestjs-railway-template your-project-name
cd your-project-name
```

2. Update project names:
   - Replace `angular-nestjs-railway-template` with your project name in:
     - `package.json` (name field)
     - `apps/angular-nestjs-railway-template/` directory name
     - All references in configuration files

3. Install dependencies:
```bash
pnpm install
```

4. Set up environment variables:
```bash
# Create .env file or set DATABASE_URL
export DATABASE_URL="postgresql://user:password@localhost:5432/your_database?schema=public"
```

5. Run database migrations:
```bash
pnpm api:prisma:migrate
```

6. (Optional) Seed the database:
```bash
DATABASE_URL="postgresql://user:password@localhost:5432/your_database?schema=public" pnpm api:prisma:seed
```

## Running the Application

**Start the API server:**
```bash
pnpm api:serve
```
The API will be available at `http://localhost:3000/api`

**Start the Angular client:**
```bash
pnpm client:serve
```
The client will be available at `http://localhost:4200`

**Run both concurrently:**
```bash
# In separate terminals
pnpm api:serve
pnpm client:serve
```

## Available Scripts

### API Commands
- `pnpm api:serve` - Start the NestJS API development server
- `pnpm api:build` - Build the API for production
- `pnpm api:prisma:generate` - Generate Prisma Client
- `pnpm api:prisma:migrate` - Run database migrations (development)
- `pnpm api:prisma:studio` - Open Prisma Studio (database GUI)
- `pnpm api:prisma:seed` - Seed the database with sample data

### Client Commands
- `pnpm client:serve` - Start the Angular development server
- `pnpm client:build` - Build the client for production

### Railway Deployment
- `pnpm railway:api:build` - Build API for Railway
- `pnpm railway:api:deploy` - Deploy API to Railway
- `pnpm railway:client:build` - Build client for Railway
- `pnpm railway:client:serve` - Serve client on Railway

## Customizing the Template

### 1. Update Database Schema

Edit `apps/api/prisma/schema.prisma` to define your database models. The template includes an example model that you can replace with your own.

### 2. Add API Modules

Create new NestJS modules in `apps/api/src/` following the existing structure:
- Create a feature module (e.g., `apps/api/src/your-feature/`)
- Add controller, service, and DTOs
- Import the module in `apps/api/src/app/app.module.ts`

### 3. Add Shared Libraries

Use the shared libraries in `libs/shared/` to share code between client and server:
- `libs/shared/data/` - Data models and services
- `libs/shared/ui/` - UI components
- `libs/shared/utils/` - Utility functions

### 4. Update Client Environment

Update `apps/angular-nestjs-railway-template/src/environments/` files to configure your API endpoints.

## Deployment to Railway

This template is configured for deployment to Railway with separate services for API and Client.

### Environment Variables Required

**API Service:**
- `DATABASE_URL` - PostgreSQL connection string
- `SEED_DATABASE` - (Optional) Set to `true` for initial seed
- `CORS_ORIGIN` - (Optional) Frontend URL for CORS configuration

**Client Service:**
- `API_URL` - Backend API URL (e.g., `https://your-api.railway.app/api`)
- `CORS_ORIGIN` - (Optional) Frontend URL for CORS configuration

### Deployment Process

1. Create two Railway services:
   - One for the API (with PostgreSQL database)
   - One for the Client

2. For the API service:
   - Set `DATABASE_URL` environment variable
   - Railway will automatically run migrations via `pre-deploy.sh`
   - Optionally set `SEED_DATABASE=true` for initial seed

3. For the Client service:
   - Set `API_URL` environment variable to your API service URL
   - Railway will build and serve the Angular app

## Development

### Database Migrations

When you make changes to the Prisma schema:

```bash
# Create a new migration
pnpm api:prisma:migrate

# Deploy migrations (production)
DATABASE_URL="..." npx prisma migrate deploy --schema=apps/api/prisma/schema.prisma
```

### Prisma Studio

View and edit your database visually:

```bash
pnpm api:prisma:studio
```

## Next Steps

1. **Customize the database schema** - Update `apps/api/prisma/schema.prisma` with your models
2. **Add API endpoints** - Create new modules and controllers in `apps/api/src/`
3. **Build the frontend** - Add components and features in `apps/angular-nestjs-railway-template/src/`
4. **Use shared libraries** - Add shared code in `libs/shared/`
5. **Deploy** - Set up Railway services and deploy

## License

MIT

---

## Nx Resources

This project uses Nx for monorepo management. Learn more:

- [Nx Documentation](https://nx.dev)
- [Nx Console](https://nx.dev/getting-started/editor-setup) - IDE extension
- [Nx Cloud](https://nx.dev/ci/intro/why-nx-cloud) - CI/CD optimization
