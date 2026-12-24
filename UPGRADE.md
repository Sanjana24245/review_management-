# Review Desk Rails upgrade notes

## Rails 7.2 maintenance checkpoint

- Ruby: 3.4.12
- Rails: 7.2.4. The application was already using the latest available Rails 7.2 patch, so no Rails version change was needed at this checkpoint.
- Verification: `bundle exec rails test` passed (30 tests, 91 assertions, 0 failures, 0 errors).
- The test run did not print Rails deprecation warnings.

## Rollback approach

Use the last branch or commit whose tests passed. Restore its `Gemfile` and `Gemfile.lock` together, then run `bundle install` and the test suite. Before rolling back any database migration, inspect `bin/rails db:migrate:status` and review that migration's `down` behavior. Keep a database backup before rolling back any shared or production database.
