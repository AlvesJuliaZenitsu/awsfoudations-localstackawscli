#!/usr/bin/env bash
set -e
source ../infra/awscli-config.sh
ENDPOINT=${LOCALSTACK_ENDPOINT:-http://localhost:4566}
S3_BUCKET="invoices-bucket"

# create a sample file
echo "conteudo da nota fiscal" > sample_invoice_001.txt

aws --endpoint-url=${ENDPOINT} s3 cp sample_invoice_001.txt s3://${S3_BUCKET}/invoices/sample_invoice_001.txt

echo "Arquivo enviado. Agora cheque o DynamoDB para ver o registro."
aws --endpoint-url=${ENDPOINT} dynamodb scan --table-name InvoicesTable
