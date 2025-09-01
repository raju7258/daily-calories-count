# AWS Cognito Setup Instructions

This guide will help you set up AWS Cognito authentication for your NourishEye app.

## Prerequisites

1. AWS Account
2. AWS CLI configured (optional but recommended)
3. Access to AWS Console

## Step 1: Create AWS Cognito User Pool

1. **Log in to AWS Console**
   - Go to https://console.aws.amazon.com/
   - Search for "Cognito" and select it

2. **Create User Pool**
   - Click "Create user pool"
   - Choose "Cognito User Pool" as the user directory

3. **Configure Sign-in Experience**
   - Select sign-in options: **Email** (recommended)
   - Choose user name requirements as needed

4. **Configure Security Requirements**
   - **Password Policy**: Set minimum requirements (default is fine)
   - **Multi-factor authentication**: Optional (recommended for production)
   - **User account recovery**: Enable email recovery

5. **Configure Sign-up Experience**
   - **Self-service sign-up**: Enable
   - **Cognito-assisted verification**: Enable
   - **Required attributes**: Name, Email
   - **Optional attributes**: Add any additional fields you need

6. **Configure Message Delivery**
   - **Email provider**: Use Cognito default (for development)
   - For production, configure SES for better deliverability

7. **Integrate Your App**
   - **User pool name**: `nourisheye-user-pool`
   - **App client name**: `nourisheye-app-client`
   - **App client settings**:
     - ✅ Enable sign-in API for server-based authentication (USER_SRP_AUTH)
     - ❌ Don't generate client secret (for mobile apps)

8. **Review and Create**
   - Review all settings
   - Click "Create user pool"

## Step 2: Configure Your App

After creating the user pool, you'll get:

1. **User Pool ID** (e.g., `us-east-1_xxxxxxxxx`)
2. **App Client ID** (e.g., `1example23456789`)
3. **Region** (e.g., `us-east-1`)

## Step 3: Update Configuration

1. **Open `lib/services/auth/cognito_config.dart`**

2. **Replace the placeholder values**:
   ```dart
   static const String userPoolId = 'us-east-1_xxxxxxxxx'; // Your User Pool ID
   static const String appClientId = '1example23456789'; // Your App Client ID
   static const String region = 'us-east-1'; // Your AWS Region
   ```

3. **Optional: Configure Identity Pool** (if you need additional AWS services access)
   - Create Cognito Identity Pool
   - Link it with your User Pool
   - Update `identityPoolId` in the config

## Step 4: Test Your Setup

1. **Build and run your app**
   ```bash
   flutter run
   ```

2. **Test the authentication flow**:
   - Try signing up with a new email
   - Check your email for verification code
   - Complete email verification
   - Try signing in with your credentials
   - Test password reset functionality

3. **Verify in AWS Console**:
   - Go to your User Pool
   - Check "Users" tab to see registered users
   - View "App integration" for client settings

## Production Considerations

### Security Best Practices

1. **Enable MFA** for production users
2. **Configure proper password policies**
3. **Set up CloudWatch monitoring**
4. **Enable AWS CloudTrail** for audit logging

### Email Configuration

1. **Configure Amazon SES** for production email delivery
2. **Set up custom email templates**
3. **Configure custom domain** for email sender

### Advanced Features

1. **Social Sign-in**: Configure Google, Facebook, Apple authentication
2. **SAML/OIDC**: Enterprise identity provider integration
3. **Lambda Triggers**: Custom authentication flows
4. **Custom Attributes**: Additional user profile fields

## Troubleshooting

### Common Issues

1. **"Network Error"**
   - Check your AWS region configuration
   - Verify internet connectivity
   - Ensure AWS services are accessible

2. **"Invalid Configuration"**
   - Double-check User Pool ID and App Client ID
   - Verify region matches your User Pool location
   - Ensure App Client has correct authentication flows enabled

3. **"Email Not Delivered"**
   - Check spam/junk folder
   - For production, configure SES with verified domains
   - Check AWS quotas and limits

4. **"User Already Exists"**
   - Use the sign-in flow instead of sign-up
   - Or handle existing user scenario in your app

### Debug Mode

Enable debug logging by setting breakpoints in:
- `lib/services/auth/auth_service.dart`
- Check console logs for detailed error messages

## Support

For additional help:
1. AWS Cognito Documentation: https://docs.aws.amazon.com/cognito/
2. Amplify Flutter Documentation: https://docs.amplify.aws/flutter/
3. AWS Support Center (for AWS account issues)

## Cost Considerations

- AWS Cognito Free Tier: 50,000 MAUs (Monthly Active Users)
- Additional users: Check current AWS Cognito pricing
- SES costs for email delivery (if configured)

Remember to monitor your usage through AWS billing dashboard.