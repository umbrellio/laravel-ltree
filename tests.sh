#!/usr/bin/env bash

psql postgres -U testing -tc "SELECT 1 FROM pg_database WHERE datname = 'github'" | grep -q 1 || psql testing -U testing -c "CREATE DATABASE github"
sed -e "s/\${USERNAME}/testing/" \
    -e "s/\${PASSWORD}//" \
    -e "s/\${DATABASE}/github/" \
    -e "s/\${HOST}/127.0.0.1/" \
    phpunit.xml.dist > phpunit.xml
COMPOSER_MEMORY_LIMIT=-1 composer update
composer lint
php vendor/bin/phpunit -c phpunit.xml --migrate-configuration
php -d xdebug.mode=coverage -d memory_limit=-1 vendor/bin/phpunit --coverage-html build --coverage-text
