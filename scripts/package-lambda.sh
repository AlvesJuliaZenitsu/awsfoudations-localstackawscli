#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
rm -f lambda.zip
cd lambda
zip -r ../lambda.zip .
cd ..
echo "Lambda packaged to lambda.zip"
