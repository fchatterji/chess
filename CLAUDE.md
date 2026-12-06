# Chess

Rails playground (no chess logic yet): Auth0 login via OmniAuth, a profile dashboard, and a Kredis
counter broadcast over Turbo Streams. Ruby 3.4.13, Rails 8.1, PostgreSQL, Redis, importmap + Sprockets.

## Commands
- Install: `bundle install` then `bundle exec rails db:prepare` (needs Postgres and Redis; settings in `.env`, see `.env.example`)
- Run / dev server: `bundle exec rails server` (port 3000; it does not open a browser)
- Test: `bundle exec rails db:test:prepare test`
- Lint: `bundle exec rubocop` (autocorrect: `bundle exec rubocop -A`)

## Architecture
- `config/routes.rb`: `/` and `/articles` (ArticlesController), `/counter` + `POST /increment|/decrement`
  (CounterController), `/dashboard` (DashboardController), `/auth/auth0/callback`, `/auth/failure`,
  `/auth/logout` (Auth0Controller). `POST /auth/auth0` is handled by the OmniAuth middleware.
- Auth: `config/initializers/auth0.rb` builds the OmniAuth Auth0 provider from `config/auth0.yml`
  (`AUTH0_CONFIG`, values from env vars; fixed placeholders in test). The callback stores the id_token
  claims in `session[:userinfo]`; `Secured` concern redirects to `/` without it.
- Counter: `Kredis.counter('mycounter')` (Redis from `config/redis/shared.yml`); each change is pushed with
  `Turbo::StreamsChannel.broadcast_update_to('counter_stream', target: 'counter')`; the page subscribes
  with `turbo_stream_from 'counter_stream'`. Action Cable uses async in dev, test adapter in test, Redis in prod.
- No models; `db/schema.rb` is empty.

## Conventions
- RuboCop defaults + rubocop-rails (`.rubocop.yml`): single quotes, frozen string literal comments.
- Integration tests in `test/controllers/`; OmniAuth runs in test mode (`log_in_as` helper in
  `test/test_helper.rb`) and Kredis keys are namespaced per test run.
- Keep `config.load_defaults 7.0` unless deliberately adopting newer framework defaults.

## Rules
- Repo is public: never commit `.env`, `config/master.key` or real Auth0/database credentials.
- Keep the pages' look and behaviour unless asked to change them.
- Commit on main and push.
