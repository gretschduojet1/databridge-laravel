FROM php:8.4-cli

# Install system libraries needed by PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    zip \
    unzip \
    libpq-dev \
    libzip-dev \
    libonig-dev \
    libxml2-dev \
    && rm -rf /var/lib/apt/lists/*

# Install PHP extensions required by Laravel + PostgreSQL + Horizon
RUN docker-php-ext-install \
    pdo \
    pdo_pgsql \
    pgsql \
    zip \
    pcntl \
    bcmath \
    mbstring \
    xml \
    && pecl install redis \
    && docker-php-ext-enable redis

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Install Node.js 20 (LTS) for Vite
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www

# The entrypoint installs deps on first run, then migrates and starts the server.
# Source is mounted as a volume in development so no COPY is needed here.
COPY docker/entrypoint.sh /entrypoint.sh
COPY docker/vite-entrypoint.sh /vite-entrypoint.sh
RUN chmod +x /entrypoint.sh /vite-entrypoint.sh

EXPOSE 8000 5173

ENTRYPOINT ["/entrypoint.sh"]
