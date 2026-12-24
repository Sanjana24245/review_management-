# Review Desk Rails upgrade notes

## Rails 7.2 maintenance checkpoint

- Ruby: 3.4.12
- Rails: 7.2.4. The application was already using the latest available Rails 7.2 patch, so no Rails version change was needed at this checkpoint.
- Verification: `bundle exec rails test` passed (30 tests, 91 assertions, 0 failures, 0 errors).
- The test run did not print Rails deprecation warnings.

## Rollback approach

Use the last branch or commit whose tests passed. Restore its `Gemfile` and `Gemfile.lock` together, then run `bundle install` and the test suite. Before rolling back any database migration, inspect `bin/rails db:migrate:status` and review that migration's `down` behavior. Keep a database backup before rolling back any shared or production database.

## Rails 8.0 checkpoint

- Rails target resolved to 8.0.5.2 using `bundle update rails`.
- Ran `bundle exec rails app:update`. Kept the existing application and development/test configuration where it contained Review Desk settings, then set `config.load_defaults 8.0` and reviewed the generated changes.
- Rails added three Active Storage migrations; applied them in development and test databases.
- Issue fixed: the new job test could not load `minitest/mock` after the dependency update. Replaced that mock with WebMock stubs, so the Mailchimp test stays offline.
- Verification: `bundle exec rails test` passed (30 tests, 110 assertions, 0 failures, 0 errors).

## Rails 8.1 checkpoint

- Rails target resolved to 8.1.4.1. Ruby remains 3.4.12.
- Ran `bundle exec rails app:update`, reviewed generated files, preserved the development Letter Opener and test Active Job adapter, and changed `config.load_defaults` to `8.1`.
- Verification: `bundle exec rails test` passed (30 tests, 110 assertions, 0 failures, 0 errors).
- No Rails deprecation warnings appeared in the test run.
