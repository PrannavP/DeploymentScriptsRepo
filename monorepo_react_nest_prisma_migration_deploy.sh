
#!/bin/bash

set -Eeuo pipefail

# ==========================================
# Production Deployment
# ==========================================

APP_DIR="/home/username/projects/DemoProject"
BRANCH="main"

API_DIR="$APP_DIR/api"
FRONTEND_DIR="$APP_DIR/ui"
MIGRATION_DIR="$APP_DIR/migration"

LOG_FILE="/home/username/project-deploy.log"

# Log everything
exec > >(tee -a "$LOG_FILE") 2>&1

echo ""
echo "=========================================="
echo " Deployment Started"
echo " $(date)"
echo "=========================================="

# 1. Pull latest code
echo ""
echo "[1/6] Pulling latest code..."

cd "$APP_DIR"

git fetch origin "$BRANCH"
git checkout "$BRANCH"
git pull --ff-only origin "$BRANCH"

# 2. Install API dependencies
echo ""
echo "[2/6] Installing API dependencies..."

cd "$API_DIR"

npm ci

# 3. Generate Prisma Client and build API
echo ""
echo "[3/6] Generating Prisma Client and building API..."

npx prisma generate
npm run build

# 4. Install frontend dependencies and build
echo ""
echo "[4/6] Installing frontend dependencies and building..."

cd "$FRONTEND_DIR"

npm ci
npm run build

# 5. Run database migrations
echo ""
echo "[5/6] Running database migrations..."

cd "$MIGRATION_DIR"

node migrate.js

# 6. Restart DemoProject PM2 applications
echo ""
echo "[6/6] Restarting DemoProject PM2 processes..."

pm2 restart API
pm2 restart UI

pm2 save

echo ""
echo "=========================================="
echo "Deployment Successful!"
echo " $(date)"
echo "=========================================="

pm2 status
