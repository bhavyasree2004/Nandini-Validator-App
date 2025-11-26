# QR Scanner App

A Flutter mobile application with AWS backend for QR code generation, scanning, and validation.

## Features

### Mobile App
- Generate QR codes with product information
- Scan QR codes using device camera
- Validate scanned QR codes against backend database
- Display product information from validation results

### Backend APIs
- **QR Code Generation API**: Creates unique QR codes with product details
- **QR Code Validation API**: Validates scanned QR codes and returns product information
- **DynamoDB Storage**: Stores QR code data with manufacturer, dates, and facility info

## Architecture

```
Flutter App ↔ API Gateway ↔ Lambda Functions ↔ DynamoDB
```

## Setup Instructions

### Prerequisites
- Flutter SDK (3.9.2+)
- AWS CLI configured with appropriate permissions
- Node.js (for Lambda functions)
- Android Studio/Xcode for mobile development

### Backend Deployment

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```

2. Install Lambda dependencies:
   ```bash
   cd lambda
   npm install
   cd ..
   ```

3. Deploy the AWS infrastructure:
   ```bash
   ./deploy.sh
   ```

4. Note the API Gateway URL from the deployment output

### Mobile App Setup

1. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```

2. Update the API base URL in `lib/services/api_service.dart`:
   ```dart
   static const String baseUrl = 'YOUR_API_GATEWAY_URL';
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Usage

### Generating QR Codes
1. Open the app and tap "Generate QR Code"
2. Fill in the product information:
   - Manufacturer
   - Manufacturing Date (YYYY-MM-DD)
   - Expiry Date (YYYY-MM-DD)
   - Facility
3. Tap "Generate QR Code" to create and display the QR code

### Scanning QR Codes
1. Tap "Scan QR Code" from the home screen
2. Point the camera at a QR code
3. The app will automatically scan and validate the code
4. View detailed product information if the QR code is valid

## API Endpoints

### Generate QR Code
```
POST /generate-qr
Content-Type: application/json

{
  "manufacturer": "string",
  "manufacturingDate": "YYYY-MM-DD",
  "expiryDate": "YYYY-MM-DD",
  "facility": "string"
}
```

### Validate QR Code
```
GET /validate-qr/{id}
```

## AWS Resources

- **DynamoDB Table**: `qr-codes` - Stores QR code data
- **Lambda Functions**:
  - `generate-qr` - Creates new QR codes
  - `validate-qr` - Validates existing QR codes
- **API Gateway**: RESTful API endpoints
- **IAM Roles**: Appropriate permissions for Lambda functions

## Development

### Project Structure
```
lib/
├── main.dart              # App entry point
├── models/
│   └── qr_data.dart       # Data models
├── screens/
│   ├── home_screen.dart   # Main navigation
│   ├── qr_generator_screen.dart
│   └── qr_scanner_screen.dart
└── services/
    └── api_service.dart   # Backend API calls

backend/
├── lambda/
│   ├── generate-qr.js     # QR generation Lambda
│   ├── validate-qr.js     # QR validation Lambda
│   └── package.json       # Dependencies
├── cloudformation-template.yaml
└── deploy.sh              # Deployment script
```

### Dependencies

#### Flutter
- `qr_flutter`: QR code generation
- `qr_code_scanner`: QR code scanning
- `http`: API communication
- `uuid`: Unique identifier generation

#### Backend
- `aws-sdk`: AWS service integration
- `uuid`: Unique identifier generation

## Security Considerations

- API Gateway endpoints are public but can be secured with API keys
- Lambda functions have minimal IAM permissions
- DynamoDB access is restricted to Lambda functions
- Consider adding authentication for production use

## Troubleshooting

### Common Issues

1. **Camera Permission Denied**
   - Ensure camera permissions are granted in device settings

2. **API Connection Failed**
   - Verify the API base URL is correct
   - Check AWS resources are deployed successfully

3. **QR Code Not Scanning**
   - Ensure good lighting conditions
   - Hold device steady and at appropriate distance

### Logs
- Flutter: Use `flutter logs` for app debugging
- AWS: Check CloudWatch logs for Lambda function errors