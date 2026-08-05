# Ziipline

A Rails-based internal operations platform for managing clients, projects, employee assignments, timesheets, and finance reporting.

Built for Ziipline, a consultancy client, as a University of Sheffield Software Hut industry project — a team of 6–8 developers working to real client requirements with regular stakeholder demos over a six-month delivery.

**Status:** delivered to the client, June 2025

**My contributions:** role-based access control, dynamic project assignment forms, and the automated test suite. Other team members worked on authentication, UI, project planning and client demos.

## Why

Managing project delivery, staffing, and reporting was previously too fragmented for a growing team. The app was built to replace scattered spreadsheets and manual admin work with a single system for tracking who was assigned to what, how time was logged, and what the business needed to report.

## Design decisions

**Decision:** Build the product as a Rails monolith.

**Why:** The core workflows were tightly connected and benefited from shared models, authentication, and permissions rather than a split frontend/backend architecture.

**Trade-off:** The app was simpler to evolve as a single codebase, but it was also less flexible for independent frontend or API development.

**Decision:** Model all three user types (Admin, Executive, Employee) on a single `User` model with a role attribute, rather than separate models or duplicated controller paths.

**Why:** Separate paths per user type means the same functionality is written three times and every future change has to be made in three places. A single model with role-based rules keeps permission logic in one place and makes adding a fourth role a configuration change rather than a rewrite.

**Trade-off:** Permissions must be enforced at both the controller and the view layer — the view alone isn't sufficient, since a user could otherwise reach a restricted action by hitting the endpoint directly. That means the rules live in two places and both need testing.

**Decision:** Use Rails nested attributes for project assignment forms.

**Why:** Assigning employees and workloads to a project previously required several separate form submissions. Nested attributes let the whole assignment happen in one submission, which matches how the work is actually done.

**Trade-off:** Nested attributes make validation and data integrity considerably harder — several combinations of input would either fail silently or persist inconsistent state. Resolving these meant refactoring the form logic and tightening model validations rather than patching each failure as it surfaced.

**Decision:** Cover permissions and assignment flows with RSpec and Capybara feature tests.

**Why:** The validation edge cases in the nested forms kept reappearing in different guises, and access control is exactly the kind of logic where a regression is invisible until it matters.

**Trade-off:** Feature tests are slow, and the permission matrix means a fair amount of near-duplicate test setup.

**Decision:** Keep finance reporting as structured CSV export logic rather than a fully interactive dashboard.

**Why:** The reporting workflow is repeatable and business-focused, so a dedicated export service is easier to maintain than an overbuilt analytics UI.

**Trade-off:** The reporting experience is practical but less dynamic than a richer BI-style interface.

## Architecture

The application is organised around a Rails web layer sitting on top of PostgreSQL data models for users, clients, projects, timesheets, and related join records. The UI uses Rails views with packaged JavaScript/CSS via Shakapacker, while background tasks and scheduled jobs are handled through Delayed Job and Whenever.

```text
Browser -> Rails app -> PostgreSQL
           -> Delayed Job / Whenever
           -> Sentry for error reporting
```

| Layer            | Choice                 | Reason                                                         |
| ---------------- | ---------------------- | -------------------------------------------------------------- |
| Web framework    | Ruby on Rails 7        | Fast delivery for CRUD-heavy internal tooling                  |
| Database         | PostgreSQL             | Strong relational support for projects, users, and assignments |
| Authentication   | Devise                 | Familiar and reliable session-based auth                       |
| Authorisation    | CanCanCan              | Clear role-based access rules                                  |
| Front-end assets | Shakapacker + Webpack  | Supports richer forms and packaged JavaScript/CSS              |
| Background jobs  | Delayed Job + Whenever | Handles scheduled work and async processing                    |
| Monitoring       | Sentry                 | Helps catch issues in non-local environments                   |

## Running locally

Prerequisites:

- Ruby 3.3.4
- PostgreSQL
- Node.js 18+ and Yarn 1.x

```bash
git clone https://github.com/Abumonye/ziipline.git
cd ziipline
bundle install
yarn install
cp config/database-sample.yml config/database.yml
# Update config/database.yml with your local PostgreSQL credentials
bin/rails db:create db:schema:load
bin/rails server
```

If you want the JavaScript assets to be watched during development, run the following in a second terminal:

```bash
bin/shakapacker-dev-server
```

## What I'd do differently

I would simplify some of the older domain naming and relationships around projects and assignments, add broader automated coverage around permissions and reporting, and split out more of the reporting and admin logic into smaller services or modules as the app grows.
