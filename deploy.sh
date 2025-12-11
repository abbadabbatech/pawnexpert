#!/bin/bash
set -e

# Configuration
PROJECT_ID="abbadabba-tech"
REGION="us-east4" # Updated to match DB region
INSTANCE_CONNECTION_NAME="abbadabba-tech:us-east4:pawnexpert-dev"
DB_USER="postgres"
DB_PASS="pepelapew1"
DB_NAME="pawnshop_db" # Ensure this DB exists in the Cloud SQL instance
BACKEND_NAME="pawn-backend"
FRONTEND_NAME="pawn-frontend"

echo "Deploying to Project: $PROJECT_ID in Region: $REGION"

# 1. Backend Deployment (Connects to Cloud SQL)
echo "--- Deploying Backend ---"
# Note: The Service Account used by Cloud Run must have 'Cloud SQL Client' role.
# DATABASE_URL uses the unix socket path.
gcloud run deploy $BACKEND_NAME \
  --source backend \
  --platform managed \
  --region $REGION \
  --allow-unauthenticated \
  --add-cloudsql-instances $INSTANCE_CONNECTION_NAME \
  --set-env-vars DATABASE_URL="postgres://$DB_USER:$DB_PASS@/$DB_NAME?host=/cloudsql/$INSTANCE_CONNECTION_NAME" \
  --set-env-vars JWT_SECRET="dev-secret-do-not-use-prod"

BACKEND_URL=$(gcloud run services describe $BACKEND_NAME --region $REGION --format 'value(status.url)')
echo "Backend URL: $BACKEND_URL"

# 2. Frontend Deployment
echo "--- Deploying Frontend ---"
# We need to build the container first to pass the build argument (API_URL)
# which injects the backend URL into the Flutter Web build.
FRONTEND_IMAGE="gcr.io/$PROJECT_ID/$FRONTEND_NAME"

echo "Building Frontend Image with API_URL=$BACKEND_URL..."
gcloud builds submit --tag $FRONTEND_IMAGE --build-arg API_URL=$BACKEND_URL frontend

echo "Deploying Frontend Service..."
gcloud run deploy $FRONTEND_NAME \
  --image $FRONTEND_IMAGE \
  --platform managed \
  --region $REGION \
  --allow-unauthenticated

FRONTEND_URL=$(gcloud run services describe $FRONTEND_NAME --region $REGION --format 'value(status.url)')

echo "--- Deployment Complete ---"
echo "Frontend: $FRONTEND_URL"
echo "Backend:  $BACKEND_URL"
echo "Database: Cloud SQL ($INSTANCE_CONNECTION_NAME)"
