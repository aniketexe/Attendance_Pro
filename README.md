# Attendance Pro — Attendance Management System

A full-stack attendance management system for companies with office, remote, and freelance employees. Clock in/out tracking, correction & leave workflows, payroll-ready reports, and role-based dashboards — with a clean, responsive, dark-mode-friendly UI.

## Features

**All users** — JWT login, clock in/out with live timer, office/remote location, automatic hours calculation, attendance history with CSV export, correction & leave requests.

**HR** — create/manage freelancer accounts (with expiry dates), approve corrections & leave requests, generate payroll reports.

**Admin/CEO** — everything HR can do, plus full user management (all roles), company-wide dashboard (attendance trends, today's breakdown, recent activity), audit log.

**Platform** — automatic status detection (Present/Absent/Half-Day/Late/Leave/Holiday), IP/device/location capture per clock event, dark mode, mobile-responsive.

## Tech Stack

React 18 + TypeScript + Tailwind CSS · Node.js + Express · PostgreSQL 16 · JWT auth + bcrypt · Docker + Docker Compose + Nginx

## Quick Start (Docker)

**Prerequisites:** Docker & Docker Compose

```bash
cp .env.example .env
```

Edit `.env` and set strong values for `DB_PASSWORD`, `JWT_SECRET`, and `REFRESH_SECRET` (e.g. `openssl rand -hex 32`).

```bash
docker compose up -d --build
docker compose --profile tools run --rm migrate
```

- Frontend: http://localhost:3000
- API: http://localhost:5000/api
- Health check: http://localhost:5000/health

```bash
docker compose down       # stop
docker compose down -v    # stop + wipe database
```

## Demo Accounts

All passwords: `password`

| Role | Email |
|---|---|
| Admin | admin@company.com |
| HR | hr@company.com |
| Employee | michael@company.com |
| Freelancer | raj@freelancer.com |

> Change all demo passwords and secrets before deploying to production.

## Project Structure

```
attendance-system/
├── backend/src/
│   ├── controllers/   # auth, users, attendance, reports
│   ├── middleware/     # JWT auth, role guards, validation
│   ├── routes/         # API routes
│   ├── migrations/     # DB schema (SQL)
│   └── seeds/           # demo data
├── frontend/src/
│   ├── pages/           # Login, Dashboard, Attendance, History, Corrections, Leaves, Users, Reports
│   ├── components/     # AppLayout, ProtectedRoute
│   ├── store/           # Zustand auth state
│   └── utils/           # API client, helpers
└── docker-compose.yml
```

## Database Schema

Key tables: `users` (role, department, work_type, hourly_rate/salary, expiry_date for freelancers), `attendance` (clock in/out, **auto-computed** `total_hours` and `status` via triggers), `correction_requests`, `leave_requests`, `holidays`, `audit_logs`.

Status logic (via DB trigger): **Absent** = no clock-in · **Late** = clock-in after 9:30 AM · **Half-Day** = total hours < 4 · **Present** = otherwise · **Leave** = set on approved leave request.

## API Reference

All endpoints prefixed `/api`. Authenticated routes require `Authorization: Bearer <token>`.

| Endpoint | Access | Description |
|---|---|---|
| `POST /auth/login`, `/auth/refresh`, `/auth/logout` | Public/Auth | Authentication |
| `GET /auth/profile`, `PUT /auth/change-password` | Auth | Own profile |
| `GET/POST /users`, `PUT/DELETE /users/:id` | Admin, HR* | User management (*HR limited to freelancers) |
| `GET /departments` | Auth | List departments |
| `POST /attendance/clock-in`, `/clock-out` | Auth | Clock events |
| `GET /attendance/today`, `/my`, `/user/:id` | Auth | Attendance history |
| `GET /attendance` | Admin, HR | Company-wide attendance |
| `POST /corrections`, `GET /corrections` | Auth | Correction requests |
| `PUT /corrections/:id/review` | Admin, HR | Approve/reject |
| `POST/GET /leaves`, `PUT /leaves/:id/review` | Auth / Admin, HR | Leave requests |
| `GET /dashboard` | Admin, HR | Dashboard stats |
| `GET /reports/summary`, `/payroll`, `/monthly-trend` | Admin, HR | Reports |
| `GET /reports/audit-log` | Admin | Audit trail |
| `GET/POST /holidays` | Auth / Admin | Holiday calendar |

## Roles & Permissions

| Capability | Admin | HR | Employee | Freelancer |
|---|:---:|:---:|:---:|:---:|
| Clock in/out, view own history | ✅ | ✅ | ✅ | ✅ |
| Submit corrections & leave | ✅ | ✅ | ✅ | ✅ |
| Dashboard & reports | ✅ | ✅ | ❌ | ❌ |
| Approve corrections & leave | ✅ | ✅ | ❌ | ❌ |
| Create freelancer accounts | ✅ | ✅ | ❌ | ❌ |
| Manage Admin/HR/Employee accounts | ✅ | ❌ | ❌ | ❌ |
| Audit log | ✅ | ❌ | ❌ | ❌ |

## Security

- bcrypt password hashing, JWT access (8h) + refresh (30d, rotated) tokens
- Role-based authorization middleware on every protected route
- Rate limiting (global + stricter on login), Helmet security headers, CORS restricted to `FRONTEND_URL`
- express-validator input validation on all endpoints
- Audit logging of sensitive actions (login, user changes, correction reviews)
- Freelancer accounts support `expiry_date`; expired/deactivated accounts rejected at login and token refresh

## Troubleshooting

**Migration fails / can't connect to Postgres** — wait for the `postgres` healthcheck (`docker compose ps`), then retry `docker compose --profile tools run --rm migrate`.

**"Already clocked in" errors** — one attendance record per user per day by design; use the Correction Request workflow to fix a record (HR/Admin approval updates it with a full audit trail).

**401 after token expiry** — frontend auto-refreshes using the stored refresh token; if that's also expired (30 days) or invalidated by logout, you'll be redirected to `/login`.

## License

Provided as a reference implementation — adapt and license as appropriate for your organization.
