# Chess

A Rails playground started for a chess app: Auth0 login, a profile dashboard and a live Redis counter shared over Turbo Streams.

## Status
Paused. No chess logic was ever written; the app is a set of Rails 7 experiments (Auth0, Kredis, Turbo Streams), revived in 2026 on Ruby 3.4 and Rails 8.1.

## Quick start
Needs Ruby 3.4.13 (on Windows: RubyInstaller with the DevKit), PostgreSQL and Redis running locally.

```powershell
Copy-Item .env.example .env   # then fill in the Auth0 and database settings
bundle install
bundle exec rails db:prepare
bundle exec rails server      # http://localhost:3000
```

## Usage
- `/` (also `/articles`): placeholder page with **Login** (Auth0) and **Logout** buttons.
- `/dashboard`: after login, shows the Auth0 profile as JSON; redirects to `/` when logged out.
- `/counter`: **+** and **-** buttons change a counter stored in Redis (`mycounter` key via Kredis);
  the new value is broadcast to every open counter page over Turbo Streams.
- `/auth/failure`: shown when an Auth0 login fails, with the error message.

Auth0 setup: a Regular Web Application with callback URL `http://localhost:3000/auth/auth0/callback`
and logout URL `http://localhost:3000/`.

## Project structure
```
app/controllers/
  articles_controller.rb   home page
  auth0_controller.rb      OmniAuth callback, failure and logout
  counter_controller.rb    Kredis counter + Turbo Stream broadcast
  dashboard_controller.rb  logged-in profile page (uses concerns/secured.rb)
app/views/                 ERB views for the pages above
config/auth0.yml           Auth0 settings, read from env vars
config/initializers/auth0.rb  OmniAuth middleware setup
config/redis/shared.yml    Kredis Redis connection (REDIS_URL)
test/controllers/          integration tests for every page
.github/workflows/ci.yml   install, lint and test on GitHub Actions
```

## Development
```powershell
bundle exec rails db:test:prepare test   # tests (needs Postgres and Redis)
bundle exec rubocop                      # lint
bundle exec rubocop -A                   # lint with autocorrect
```
Tests cover every route: the home page buttons, counter show/increment/decrement and its
broadcasts, the Auth0 login request, callback, failure and logout (OmniAuth test mode), and the
dashboard login guard. CI runs the same commands against Postgres 17 and Redis 7 services.

## Notes
- Settings come from environment variables (`.env` in development and test, loaded by dotenv); see `.env.example`.
- Before the 2026 revival the app no longer installed: Ruby 3.1.3 is EOL and unavailable on current CI
  runners, and the old lock failed to build (nio4r 2.5.8 does not compile with current GCC). Rails 7.0 is
  also EOL. The only test called a route helper that did not exist, `/auth/failure` had no template, and
  the logout button used a relative URL.
- An Auth0 client secret and a local database password were committed in early history. They are no
  longer in the code, but the Auth0 secret should be rotated in the Auth0 dashboard.
- On Windows, Redis can run in WSL, Docker or Memurai.
- No deploy target is configured; production needs `SECRET_KEY_BASE` (or `config/master.key`), the
  database and Auth0 env vars and `REDIS_URL`.
