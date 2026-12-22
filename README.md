# rsolv-v5-rails-pg-demo

A deliberately vulnerable Rails 8.1 app on PostgreSQL, used to test RSOLV v5's service-backed (Postgres sidecar) verification. Do not deploy it.

- `app/controllers/users_controller.rb` builds a SQL query by string interpolation (CWE-89).
- CI (`.github/workflows/ci.yml`) runs RSpec in a `ruby` container job against a `postgres:16` service.
