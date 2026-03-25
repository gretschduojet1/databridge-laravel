#!/bin/bash
set -e

# Install PHP dependencies into the vendor volume if not already installed
if [ ! -f vendor/autoload.php ]; then
    echo "Installing PHP dependencies..."
    composer install --no-interaction --prefer-dist --optimize-autoloader
fi

# Generate APP_KEY if it is not set (needs vendor/ to be present first)
if ! grep -qE "^APP_KEY=.+$" .env 2>/dev/null; then
    echo "Generating application key..."
    php artisan key:generate --force
fi

# Install Node dependencies if not already installed
if [ ! -f node_modules/.package-lock.json ] && [ ! -f node_modules/.yarn-integrity ]; then
    echo "Installing Node dependencies..."
    npm install
fi

# Wait for the database to be ready before running migrations
echo "Waiting for database..."
until php -r "
    \$dsn = 'pgsql:host=' . getenv('DB_HOST') . ';port=' . (getenv('DB_PORT') ?: '5432') . ';dbname=' . getenv('DB_DATABASE');
    new PDO(\$dsn, getenv('DB_USERNAME'), getenv('DB_PASSWORD'));
" 2>/dev/null; do
    echo "  database not ready, retrying..."
    sleep 2
done

echo "Running migrations..."
php artisan migrate --force

# Execute the command passed to this container (e.g. artisan serve, artisan horizon)
exec "$@"
