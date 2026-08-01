#!/bin/bash
set -e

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
rails db:create 2>/dev/null || true

# Run migrations
rails db:migrate

# Seed database if needed
rails db:seed

# Execute the main command
exec "$@"
