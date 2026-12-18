# Review Desk

Review Desk is a small customer-feedback app built for the five-day Rails assignment. Day 1 sets up the Rails app, PostgreSQL data model, sample data, model validations, tests, and this setup guide.

## Versions used

- Ruby 3.4.12 (assignment accepts Ruby 3.2 or newer)
- Rails 7.2.4
- PostgreSQL adapter gem `pg` 1.7.0
- Bundler 2.6.9
- PostgreSQL server: configure the local PostgreSQL version available to your team

## Prerequisites

1. Ruby 3.2 or newer and Bundler.
2. PostgreSQL server running locally.
3. The PostgreSQL role/password that can create databases.

## Install and configure

Open Command Prompt:

```cmd
cd /d D:\RubyOnRails\review_desk
bundle install
set DATABASE_HOST=127.0.0.1
set DATABASE_PORT=5432
set DATABASE_USER=postgres
set DATABASE_PASSWORD=YOUR_LOCAL_POSTGRES_PASSWORD
```

Replace the password with your local PostgreSQL password. It is read from the terminal environment and is not stored in the repository.

## Create and seed the database

In the same Command Prompt window:

```cmd
bin\rails db:create
bin\rails db:migrate
bin\rails db:seed
```

The seed command creates 5 fictional businesses and 50 fictional feedback records. It clears existing businesses and feedback in the selected development database first, so use it only for this local training app.

## Run the app

```cmd
bin\rails server
```

Open `http://localhost:3000`. The home page displays the sample business directory and latest feedback entries. If port 3000 is already in use, start Review Desk on port 3002 with `bin\rails server -p 3002` and open `http://localhost:3002`.

## Run tests

```cmd
bin\rails test
```

The built-in Rails Minitest suite includes model tests for required fields, normalization, associations, rating bounds, email format, consent, status, and safe business deletion.

## Day 1 data model

### Business

- `name`, `city`, `phone`: required, trimmed before validation.
- A Business has many Feedback records.
- A Business with feedback cannot be deleted.

### Feedback

- Belongs to one Business using a foreign key.
- Stores customer name, normalized customer email, marketing consent, rating, comment, and status.
- Rating is limited to 1–5; status is limited to `new`, `replied`, or `closed`.
- Marketing consent is required and stored as a boolean.

The database has foreign keys, indexes for common lookups, and database check constraints for valid ratings and statuses. Model validations provide readable errors; database constraints protect stored rows.

## Environment variables

| Variable | Purpose | Default |
| --- | --- | --- |
| `DATABASE_HOST` | PostgreSQL host | `127.0.0.1` |
| `DATABASE_PORT` | PostgreSQL port | `5432` |
| `DATABASE_USER` | PostgreSQL role | `postgres` |
| `DATABASE_PASSWORD` | PostgreSQL role password | Empty |

Never commit database passwords or real customer data. This project uses made-up `.example.test` customer addresses in seed data.

## Current scope

Day 1 does not yet include login, customer mailing-list integration, feedback web pages, or follow-up workflows; those are later project work. The app has a local Git repository initialized. A private GitHub repository and credentials were not provided, so no remote repository was created or pushed.
