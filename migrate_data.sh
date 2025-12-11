#!/bin/bash
set -e

# Configuration (Matches deploy.sh)
PROJECT_ID="abbadabba-tech"
REGION="us-east4" 
INSTANCE="pawnexpert-dev" # Instance name only, not full connection string
DB_NAME="pawnshop_db"
BUCKET_NAME="${PROJECT_ID}-sql-migration-$(date +%s)"
DUMP_FILE="pawnshop_dump.sql"

# Local DB Config (Matches docker-compose.yml)
LOCAL_CONTAINER="pawn_postgres"
LOCAL_USER="admin"

echo "=========================================="
echo "   PawnExpert Data Migration Tool"
echo "   Local -> Cloud SQL ($INSTANCE)"
echo "=========================================="

# 1. Check for running local DB
echo "[1/6] Checking local database..."
if [ ! "$(docker ps -q -f name=$LOCAL_CONTAINER)" ]; then
    echo "Error: Local container '$LOCAL_CONTAINER' is not running."
    exit 1
fi

# 2. Dump Local Data
echo "[2/6] Dumping local database..."
# -Fc = Custom format (compressed), best for pg_restore/Cloud SQL
# --clean = Include DROP commands
# --no-owner = Skip owner setting (cloud user might be different)
docker exec -t $LOCAL_CONTAINER pg_dump -U $LOCAL_USER -d $DB_NAME --clean --if-exists --no-owner --format=plain > $DUMP_FILE

if [ ! -f "$DUMP_FILE" ]; then
    echo "Error: Dump failed."
    exit 1
fi
echo "      Database dumped to $DUMP_FILE"

# 3. Create Temp Bucket
echo "[3/6] Creating temporary GCS bucket..."
if ! gcloud storage buckets describe gs://$BUCKET_NAME > /dev/null 2>&1; then
  gcloud storage buckets create gs://$BUCKET_NAME --project=$PROJECT_ID --location=$REGION
else
  echo "      Bucket exists."
fi

# 4. Upload Dump
echo "[4/6] Uploading dump to Google Cloud Storage..."
gcloud storage cp $DUMP_FILE gs://$BUCKET_NAME/

# 5. Import to Cloud SQL
echo "[5/6] Importing into Cloud SQL (This may take a minute)..."
# Using 'postgres' user for import usually requires ensuring cloudsqladmin role or allowing it.
# We explicitly import to the specific database.
gcloud sql import sql $INSTANCE gs://$BUCKET_NAME/$DUMP_FILE \
    --database=$DB_NAME \
    --project=$PROJECT_ID \
    --quiet

# 6. Cleanup
echo "[6/6] Cleaning up..."
gcloud storage rm gs://$BUCKET_NAME/$DUMP_FILE
gcloud storage buckets delete gs://$BUCKET_NAME
rm $DUMP_FILE

echo "=========================================="
echo "   MIGRATION COMPLETE SUCCESSFULY!"
echo "=========================================="
