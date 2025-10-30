#!/usr/bin/env bash
set -e
ROOT_DIR=$(cd "$(dirname "$0")/.."; pwd)
source "${ROOT_DIR}/infra/awscli-config.sh"

ENDPOINT=${LOCALSTACK_ENDPOINT:-http://localhost:4566}

# Variables
S3_BUCKET="invoices-bucket"
DDB_TABLE="InvoicesTable"
LAMBDA_NAME="ProcessS3Invoice"
LAMBDA_HANDLER="handler.lambda_handler"
ROLE_ARN="arn:aws:iam::000000000000:role/lambda-ex" # LocalStack ignores but AWS CLI needs it

echo "Creating S3 bucket..."
aws --endpoint-url=${ENDPOINT} s3 mb "s3://${S3_BUCKET}"

echo "Creating DynamoDB table..."
aws --endpoint-url=${ENDPOINT} dynamodb create-table \
  --table-name ${DDB_TABLE} \
  --attribute-definitions AttributeName=id,AttributeType=S \
  --key-schema AttributeName=id,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ${AWS_DEFAULT_REGION}

echo "Packaging lambda..."
bash ${ROOT_DIR}/scripts/package-lambda.sh

echo "Creating Lambda function (if not exists)..."
aws --endpoint-url=${ENDPOINT} lambda create-function \
  --function-name ${LAMBDA_NAME} \
  --runtime python3.11 \
  --handler ${LAMBDA_HANDLER} \
  --zip-file fileb://lambda.zip \
  --role ${ROLE_ARN} \
  --environment "Variables={DDB_TABLE=${DDB_TABLE},LOCALSTACK_ENDPOINT=${ENDPOINT}}" \
  --region ${AWS_DEFAULT_REGION} || echo "Lambda may already exist, updating..."

# If already exists, update code
aws --endpoint-url=${ENDPOINT} lambda update-function-code \
  --function-name ${LAMBDA_NAME} \
  --zip-file fileb://lambda.zip \
  --region ${AWS_DEFAULT_REGION} || true

# Create S3 event notification to Lambda
echo "Setting S3 notification to trigger lambda on object created..."
# LocalStack supports direct S3 notification via awscli put-bucket-notification-configuration
cat > /tmp/notification.json <<EOF
{
  "LambdaFunctionConfigurations": [
    {
      "LambdaFunctionArn": "arn:aws:lambda:${AWS_DEFAULT_REGION}:000000000000:function:${LAMBDA_NAME}",
      "Events": ["s3:ObjectCreated:*"]
    }
  ]
}
EOF

aws --endpoint-url=${ENDPOINT} s3api put-bucket-notification-configuration \
  --bucket ${S3_BUCKET} \
  --notification-configuration file:///tmp/notification.json

# Give permission for S3 to invoke Lambda (required)
aws --endpoint-url=${ENDPOINT} lambda add-permission \
  --function-name ${LAMBDA_NAME} \
  --statement-id s3invoke \
  --action "lambda:InvokeFunction" \
  --principal s3.amazonaws.com \
  --source-arn "arn:aws:s3:::${S3_BUCKET}" || true

echo "Resources created:"
echo "- S3 Bucket: ${S3_BUCKET}"
echo "- DynamoDB Table: ${DDB_TABLE}"
echo "- Lambda: ${LAMBDA_NAME}"
