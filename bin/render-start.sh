#!/usr/bin/env bash
set -e

# DATABASE_URL is provided by the Render PostgreSQL service
bundle exec rails db:migrate

# Render Free has no Shell access, so seed automatically on the FIRST deploy only.
# The guard prevents overwriting admin changes on later restarts.
count="$(bundle exec rails runner 'print Product.count' 2>/dev/null || echo 0)"
if [ "$count" = "0" ]; then
  echo "== database is empty, running db:seed =="
  bundle exec rails db:seed
fi

exec bundle exec rails server -e production -p "${PORT:-3000}" -b 0.0.0.0
