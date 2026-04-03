# Dead API Detection & Deprecation Manager

Middleware that silently tracks which API routes receive zero traffic over 30/60/90-day windows and automatically generates deprecation reports for engineering teams.

## Architecture

| Service | Language | Responsibility |
|---------|----------|----------------|
| API Gateway | Node.js | Routes, rate-limits, logs all traffic to Kafka |
| Traffic Tracker | Node.js | Consumes Kafka events, upserts route hits to PostgreSQL |
| Dead API Analyzer | Java/Spring Boot | 30/60/90-day zombie detection (nightly batch) |
| Report Generator | Java/Spring Boot | PDF & JSON deprecation reports |
| Notification Service | Node.js | Email & Slack alerts |
| Admin Dashboard | Next.js/React | Visualizes route health |

## Quick Start

### 1. Start Infrastructure

```bash
docker-compose up -d
```

### 2. Install Dependencies

```bash
npm run install:all
```

### 3. Configure Environment

```bash
cp api-gateway/.env.example api-gateway/.env
cp traffic-tracker/.env.example traffic-tracker/.env
```

### 4. Run Services

```bash
npm run gateway:dev
npm run tracker:dev
```

## Testing

```bash
npm test
```