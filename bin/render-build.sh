#!/usr/bin/env bash
set -e

echo "== bundle install =="
bundle install

echo "== yarn install =="
yarn install --frozen-lockfile

echo "== assets:precompile =="
bundle exec rails assets:precompile
