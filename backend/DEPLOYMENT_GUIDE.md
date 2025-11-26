# Lambda Backend Deployment Guide

## Prerequisites
1. **AWS CLI**: Install and configure
2. **AWS Account**: With appropriate permissions

## Quick Deployment

### 1. Install AWS CLI
```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

### 2. Configure AWS Credentials
```bash
aws configure
```
Enter:
- **Access Key ID**: Your AWS access key
- **Secret Access Key**: Your AWS secret key  
- **Region**: `us-east-1`
- **Output format**: `json`

### 3. Deploy Backend
```bash
cd backend
./deploy.sh
```

### 4. Get API URL
After deployment, copy the **API Gateway URL** from output and update Flutter app:

In `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'YOUR_API_GATEWAY_URL';
```

## Manual Deployment Steps

### 1. Deploy Infrastructure
```bash
aws cloudformation deploy \
    --template-file cloudformation.yaml \
    --stack-name qr-scanner-stack \
    --capabilities CAPABILITY_IAM \
    --region us-east-1
```

### 2. Package Lambda Functions
```bash
cd lambda
zip -r ../generate-qr.zip generate-qr.js
zip -r ../validate-qr.zip validate-qr.js
cd ..
```

### 3. Update Lambda Code
```bash
aws lambda update-function-code \
    --function-name generate-qr \
    --zip-file fileb://generate-qr.zip \
    --region us-east-1

aws lambda update-function-code \
    --function-name validate-qr \
    --zip-file fileb://validate-qr.zip \
    --region us-east-1
```

### 4. Get API Gateway URL
```bash
aws cloudformation describe-stacks \
    --stack-name qr-scanner-stack \
    --query 'Stacks[0].Outputs[?OutputKey==`APIGatewayURL`].OutputValue' \
    --output text \
    --region us-east-1
```

## Architecture

### Serverless Stack:
- **Lambda Functions**: generate-qr, validate-qr
- **API Gateway**: REST API with CORS
- **DynamoDB**: qr-codes table
- **Encryption**: AES-256-CBC for QR codes

### API Endpoints:
- `POST /generate-qr`: Create encrypted QR code
- `GET /validate-qr/{id}`: Validate encrypted QR code

### Cost (Free Tier):
- **Lambda**: 1M requests/month FREE
- **API Gateway**: 1M calls/month FREE  
- **DynamoDB**: 25GB + 25 RCU/WCU FREE
- **Total**: $0/month for development

## AWS Console Deployment (Alternative)

### 1. Deploy CloudFormation Stack
1. Go to [AWS CloudFormation Console](https://console.aws.amazon.com/cloudformation)
2. Click **Create Stack** → **With new resources**
3. Choose **Upload a template file**
4. Upload `cloudformation.yaml`
5. Stack name: `qr-scanner-stack`
6. Click **Next** → **Next** → **Create Stack**

### 2. Upload Lambda Code
1. Go to [AWS Lambda Console](https://console.aws.amazon.com/lambda)
2. Find function `generate-qr`
3. Click **Upload from** → **.zip file**
4. Upload `generate-qr.zip` (create by zipping `generate-qr.js`)
5. Repeat for `validate-qr` function

### 3. Get API Gateway URL
1. Go to CloudFormation Console
2. Click your stack `qr-scanner-stack`
3. Go to **Outputs** tab
4. Copy **APIGatewayURL** value

### 4. Test API
- Test URL: `https://your-api-id.execute-api.us-east-1.amazonaws.com/prod`
- Health check: Add `/health` to URL

## Troubleshooting

### Common Issues:
1. **Permission Denied**: Use AWS Console instead of CLI
2. **Stack Already Exists**: Delete existing stack or use different name
3. **Region Mismatch**: Ensure consistent region usage

### Delete Stack:
```bash
aws cloudformation delete-stack --stack-name qr-scanner-stack --region us-east-1
```