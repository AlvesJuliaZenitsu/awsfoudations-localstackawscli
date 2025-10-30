#!/usr/bin/env bash
set -e
ROOT_DIR=$(cd "$(dirname "$0")/.."; pwd)
source "${ROOT_DIR}/infra/awscli-config.sh"
ENDPOINT=${LOCALSTACK_ENDPOINT:-http://localhost:4566}

S3_BUCKET="invoices-bucket"
DDB_TABLE="InvoicesTable"
LAMBDA_NAME="ProcessS3Invoice"

echo "Deleting S3 objects and bucket..."
aws --endpoint-url=${ENDPOINT} s3 rm s3://${S3_BUCKET} --recursive || true
aws --endpoint-url=${ENDPOINT} s3 rb s3://${S3_BUCKET} || true

echo "Deleting Lambda..."
aws --endpoint-url=${ENDPOINT} lambda delete-function --function-name ${LAMBDA_NAME} || true

echo "Deleting DynamoDB table..."
aws --endpoint-url=${ENDPOINT} dynamodb delete-table --table-name ${DDB_TABLE} || true

echo "Cleanup done."
