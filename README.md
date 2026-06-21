# TradePilot

TradePilot is an automated crypto trading bot built on Laravel 13. It connects to the
CoinEx exchange for market data and order execution, using a trend following strategy.

> Status: early scaffold. The trading logic is not implemented yet. See the strategy in
> [`docs/trading-strategy.md`](docs/trading-strategy.md).

## Strategy (summary)

Long only trend following with four entry conditions on 1h candles:

1. Price above EMA 200 (trend filter)
2. RSI recovering from below 45 and moving up
3. MACD bullish crossover
4. Volume above the 20 period average

Risk control: 1% capital risk per trade, +3% take profit, -1.5% stop loss (1:2 ratio).
Full details and the recommended algorithm are in [`docs/trading-strategy.md`](docs/trading-strategy.md).

## Tech Stack

- PHP 8.5 (container runtime), Laravel 13
- MySQL 8.0, Redis 7.2
- nginx + php-fpm + supervisor, all in one container
- Laravel Boost (AI tooling), Pest, Pint, PHPStan (Larastan)

## Requirements

- Docker and Docker Compose

## Local Setup

1. Copy the environment file and set your values:

```bash
cp .env.example .env
```

2. Create the shared Docker network (one time):

```bash
docker network create trade_network
```

3. Build and start the stack:

```bash
docker compose up -d --build
```

The app is available at http://127.0.0.1:6680

| Service | Container | Host port |
| --- | --- | --- |
| Web (nginx + php-fpm) | tradepilot_web | 6680 |
| MySQL | tradepilot_mysql | 6681 |
| Redis | tradepilot_redis | 6679 |

The entrypoint runs migrations and installs PHP dependencies automatically if `vendor/`
is missing.

## Running Commands

Run app commands inside the web container as `www-data`:

```bash
docker exec -u www-data tradepilot_web php artisan migrate
docker exec -u www-data tradepilot_web composer install
```

## Quality Checks

Run the full check before finishing any change:

```bash
docker exec -u www-data tradepilot_web composer test-dev
```

This runs:

- Pest tests
- Pint formatting (`--bail`)
- 100% type coverage
- PHPStan analysis

## Project Layout

- `app/` application code
- `docs/trading-strategy.md` trading algorithm spec
- `deployment/` nginx, php, supervisor, and entrypoint configs
- `docker-compose.yml`, `Dockerfile.local` local Docker stack
- `AGENTS.md` guidelines for AI agents working in this repo

## License

MIT
