#!/usr/bin/env bash
set -e
ROOT_DIR=$(cd "$(dirname "$0")/.."; pwd)
source "${ROOT_DIR}/infra/awscli-config.sh"
ENDPOINT=${LOCALSTACK_ENDPOINT:-http://localhost:4566}
LAMBDA_NAME="ProcessS3Invoice"

bash ${ROOT_DIR}/scripts/package-lambda.sh

aws --endpoint-url=${ENDPOINT} lambda update-function-code \
  --function-name ${LAMBDA_NAME} \
  --zip-file fileb://lambda.zip \
  --region ${AWS_DEFAULT_REGION}
echo "Lambda updated."
