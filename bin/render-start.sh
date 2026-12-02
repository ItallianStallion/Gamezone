#!/usr/bin/env bash
set -e

# DATABASE_URL is provided by the Render PostgreSQL service
bundle exec rails db:migrate

exec bundle exec rails server -e production -p "${PORT:-3000}" -b 0.0.0.0
