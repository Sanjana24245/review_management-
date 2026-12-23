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

Day 1 did not include login, customer mailing-list integration, feedback web pages, or follow-up workflows; those features were added in later project days. This project is tracked in Git and can be pushed to the configured GitHub remote.
# Day 2: Login, businesses, and public feedback

The app now uses Devise for email/password registration, login, logout, and password reset. Signed-in users can create, view, edit, and delete only their own businesses. Businesses with feedback cannot be deleted.

## Start locally

```powershell
cd /d D:\RubyOnRails\review_desk
bundle install
bundle exec rails db:prepare
bundle exec rails server -p 3002
```

Open `http://localhost:3002/users/sign_up` to create an account. Then add a business from the workspace. Its public customer form is linked from the business details page; the route format is `/public/feedback/BUSINESS_ID`.

Customers can submit feedback without logging in. Marketing consent is optional and unchecked by default. Signed-in business owners can filter feedback by rating and status; results are shown ten per page.

## Verify

```powershell
bundle exec rails test
```

The integration tests cover public feedback submission without consent, rating/status filters, and preventing one user from opening another user's business. Development mail links use `localhost:3002`.

Existing businesses created before account ownership was added stay in the database but are not shown in a new user's private workspace. Businesses created after signing in are owned by that account.

The top navigation includes **Leave a review**, a public business directory. Each business has its own public review URL, which customers can open without signing in. Business profiles include a full address, a profile photo, and a gallery. Signed-in owners can see feedback for all their businesses from the **Feedback** navbar tab.

Business images use Active Storage local disk storage in development. Profile and gallery uploads accept JPG, PNG, or WebP images up to 10 MB each; the gallery allows up to eight images.

# Day 3: Mailchimp contact sync

Mailchimp settings are read only from environment variables:

| Variable | Purpose |
| --- | --- |
| `MAILCHIMP_API_KEY` | Private Marketing API key, including its data-center suffix |
| `MAILCHIMP_AUDIENCE_ID` | Mailchimp audience/list ID |

In Windows Command Prompt, set them in the same terminal used to start Rails:

```cmd
set "MAILCHIMP_API_KEY=your-new-private-key-us8"
set "MAILCHIMP_AUDIENCE_ID=your-audience-id"
bundle exec rails runner "puts MailchimpService.new.ping.message"
bundle exec rails server -p 3002
```

The service in `app/services/mailchimp_service.rb` checks the audience, upserts consenting contacts with `status_if_new: subscribed`, and adds the business name as a tag. The app saves feedback even when Mailchimp fails and stores a `synced`, `skipped`, or `failed` result. Owners can retry failed consenting contacts from the Feedback page.

Tests use WebMock and block outgoing network calls. They cover ping, success, no consent, invalid key, missing audience, rejected email, and timeout. Never send the seed contacts to Mailchimp. Use a real test address that you control and stay on the Free plan.
