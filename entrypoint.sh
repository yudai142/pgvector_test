#!/bin/bash
set -e

export PATH="/usr/local/bundle/bin:$PATH"

# Initialize Rails app if needed
if [ ! -f "config/database.yml" ]; then
  echo "Initializing Rails application..."
  rails new . --database=postgresql --skip-test --force --skip-bundle
fi

# Install gems
bundle install

# Wait for PostgreSQL to be ready
until pg_isready -h db -U postgres; do
  echo "Waiting for PostgreSQL..."
  sleep 1
done

# Create database if not exists
bundle exec rails db:create 2>/dev/null || true

# Run migrations
bundle exec rails db:migrate

# Seed database if needed
bundle exec rails db:seed

# Execute the main command
exec bundle exec "$@"
