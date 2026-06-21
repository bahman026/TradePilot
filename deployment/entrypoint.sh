#!/bin/bash
set -e

cd /var/www/html

# Install PHP dependencies if the bind-mounted code has no vendor/ yet
if [ ! -f vendor/autoload.php ]; then
    composer install --optimize-autoloader --no-interaction
fi

sleep 5

php "/var/www/html/artisan" migrate --force

# Fix permissions for storage and cache (writable by www-data)
chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
chmod -R ug+rwx /var/www/html/storage /var/www/html/bootstrap/cache

php "/var/www/html/artisan" optimize:clear
php "/var/www/html/artisan" optimize
php "/var/www/html/artisan" storage:link

exec supervisord -c /etc/supervisor/supervisord.conf
