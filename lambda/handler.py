import json
import boto3
import os
from urllib.parse import unquote_plus

DDB_TABLE = os.environ.get("DDB_TABLE", "InvoicesTable")
REGION = os.environ.get("AWS_REGION", "us-east-1")
# Use a client with the endpoint set by AWS CLI -- endpoint in CLI commands below
dynamodb = boto3.resource('dynamodb', region_name=REGION, endpoint_url=os.environ.get("LOCALSTACK_ENDPOINT"))
table = dynamodb.Table(DDB_TABLE)

def lambda_handler(event, context):
    # S3 event expected
    records = event.get("Records", [])
    results = []
    for r in records:
        s3 = r.get("s3", {})
        bucket = s3.get("bucket", {}).get("name")
        key = unquote_plus(s3.get("object", {}).get("key", ""))
        item = {
            "id": key,
            "bucket": bucket,
            "key": key,
            "raw_event": json.dumps(r)
        }
        # Write metadata to DynamoDB
        table.put_item(Item=item)
        results.append(item)
    return {
        "statusCode": 200,
        "body": json.dumps({"processed": len(results)})
    }
