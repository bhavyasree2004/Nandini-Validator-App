#!/bin/bash

# QR Scanner App Lambda Deployment Script

set -e

echo "Starting Lambda deployment of QR Scanner App backend..."

# Variables
STACK_NAME="qr-scanner-stack"
REGION="us-east-1"

# Deploy CloudFormation stack
echo "Deploying CloudFormation stack..."
aws cloudformation deploy \
    --template-file cloudformation.yaml \
    --stack-name $STACK_NAME \
    --capabilities CAPABILITY_IAM \
    --region $REGION

# Create Lambda deployment packages
echo "Creating Lambda deployment packages..."
cd lambda
zip -r ../generate-qr.zip generate-qr.js
zip -r ../validate-qr.zip validate-qr.js
cd ..

# Update Lambda function code
echo "Updating Lambda function code..."
aws lambda update-function-code \
    --function-name generate-qr \
    --zip-file fileb://generate-qr.zip \
    --region $REGION

aws lambda update-function-code \
    --function-name validate-qr \
    --zip-file fileb://validate-qr.zip \
    --region $REGION

# Get API Gateway URL
API_URL=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --query 'Stacks[0].Outputs[?OutputKey==`APIGatewayURL`].OutputValue' \
    --output text \
    --region $REGION)

echo "Deployment completed successfully!"
echo "API Gateway URL: $API_URL"
echo ""
echo "Update your Flutter app's ApiService baseUrl to: $API_URL"

# Clean up
rm -f generate-qr.zip validate-qr.zip