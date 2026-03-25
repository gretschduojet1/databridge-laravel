#!/bin/bash
set -e

# ── Bootstrap ────────────────────────────────────────────────────────────────
# On first run, composer.json won't exist yet. We use a temporary Docker
# container (no local PHP needed) to scaffold a fresh Laravel project into
# a temp directory, then merge it into the repo root — keeping any files
# we've already committed (our .gitignore, .env.example, etc.).

if [ ! -f composer.json ]; then
  echo "First run: bootstrapping Laravel project (this takes a minute)..."
  BOOTSTRAP_DIR=$(mktemp -d)

  docker run --rm \
    -v "$BOOTSTRAP_DIR:/app" \
    -u "$(id -u):$(id -g)" \
    composer:2 \
    composer create-project laravel/laravel /app --prefer-dist --no-interaction

  # Copy Laravel scaffold into our directory, skipping files that already exist
  # (preserves our .gitignore, .env.example, Dockerfile, docker-compose.yml, etc.)
  cp -rn "$BOOTSTRAP_DIR/." .
  rm -rf "$BOOTSTRAP_DIR"

  # Remove the .env the bootstrap created — we'll build ours from .env.example next
  rm -f .env

  echo "Laravel project created."
fi

# ── Environment ───────────────────────────────────────────────────────────────
if [ ! -f .env ]; then
  cp .env.example .env
  echo ".env created from .env.example"
else
  # Add any keys present in .env.example that are missing from .env
  while IFS= read -r line; do
    [[ "$line" =~ ^#.*$ || -z "$line" ]] && continue
    key="${line%%=*}"
    if ! grep -q "^${key}=" .env; then
      echo "$line" >> .env
      echo "  Added missing key to .env: $key"
    fi
  done < .env.example
fi

# ── Git hooks ─────────────────────────────────────────────────────────────────
git config core.hooksPath .githooks 2>/dev/null || true

# ── Start ─────────────────────────────────────────────────────────────────────
docker compose up --build --wait "$@"
