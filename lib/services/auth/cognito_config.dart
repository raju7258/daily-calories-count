/// AWS Cognito Configuration
/// 
/// Configuration for AWS Cognito User Pool and Identity Pool.
/// Update these values with your actual AWS Cognito configuration.
class CognitoConfig {
  // AWS Cognito User Pool Configuration
  static const String userPoolId = 'YOUR_USER_POOL_ID'; // e.g. 'us-east-1_xxxxxxxxx'
  static const String appClientId = 'YOUR_APP_CLIENT_ID'; // e.g. '1example23456789'
  static const String region = 'YOUR_AWS_REGION'; // e.g. 'us-east-1'
  
  // Optional: Identity Pool ID for federated identities (if needed)
  static const String identityPoolId = 'YOUR_IDENTITY_POOL_ID'; // e.g. 'us-east-1:12345678-1234-1234-1234-123456789012'
  
  // OAuth Configuration (optional, for social login)
  static const String domain = 'YOUR_COGNITO_DOMAIN'; // e.g. 'nourisheye.auth.us-east-1.amazoncognito.com'
  
  // Get Amplify configuration JSON
  static const String amplifyConfig = '''
{
  "auth": {
    "plugins": {
      "awsCognitoAuthPlugin": {
        "UserAgent": "aws-amplify-cli/0.1.0",
        "Version": "0.1.0",
        "IdentityManager": {
          "Default": {}
        },
        "CredentialsProvider": {
          "CognitoIdentity": {
            "Default": {
              "PoolId": "$identityPoolId",
              "Region": "$region"
            }
          }
        },
        "CognitoUserPool": {
          "Default": {
            "PoolId": "$userPoolId",
            "AppClientId": "$appClientId",
            "Region": "$region"
          }
        },
        "Auth": {
          "Default": {
            "authenticationFlowType": "USER_SRP_AUTH"
          }
        }
      }
    }
  }
}
''';
  
  // Instructions for setup
  static const String setupInstructions = '''
SETUP INSTRUCTIONS:

1. Create AWS Cognito User Pool:
   - Go to AWS Console > Cognito > User pools
   - Click "Create user pool"
   - Configure sign-in options (email/username)
   - Set password policy and MFA requirements
   - Configure message delivery (email/SMS)
   - Create the pool and note the Pool ID

2. Create App Client:
   - In your User Pool, go to "App integration" tab
   - Click "Create app client"
   - Choose "Public client" type
   - Configure authentication flows (enable USER_SRP_AUTH)
   - Note the App client ID

3. Update Configuration:
   - Replace YOUR_USER_POOL_ID with your actual User Pool ID
   - Replace YOUR_APP_CLIENT_ID with your App Client ID  
   - Replace YOUR_AWS_REGION with your AWS region (e.g., 'us-east-1')
   - Optionally configure Identity Pool for additional AWS services access

4. Test Configuration:
   - Build and run the app
   - Try signing up with a new user
   - Check AWS Cognito console to verify user creation
''';
}