# AWS S3 Integration Setup

This guide will help you configure AWS S3 integration for storing food images in the NourishEye app.

## Step 1: Set up AWS S3 Bucket

1. **Create an AWS Account** (if you don't have one)
   - Go to https://aws.amazon.com/
   - Sign up for a free account

2. **Create an S3 Bucket**
   - Go to the AWS S3 Console
   - Click "Create bucket"
   - Choose a unique bucket name (e.g., `your-name-nourisheye-bucket`)
   - Select your preferred region (e.g., `us-east-1`)
   - Configure public access settings if needed
   - Create the bucket

3. **Create IAM User with S3 Access**
   - Go to AWS IAM Console
   - Create a new user with programmatic access
   - Attach the `AmazonS3FullAccess` policy (or create a custom policy for your bucket)
   - Save the Access Key ID and Secret Access Key

## Step 2: Configure the App

1. **Update S3 Service Configuration**
   - Open `/lib/services/s3_service.dart`
   - Replace the placeholder values:

```dart
// Replace these with your actual AWS credentials and bucket details
static const String _accessKey = 'YOUR_ACTUAL_ACCESS_KEY';
static const String _secretKey = 'YOUR_ACTUAL_SECRET_KEY';
static const String _bucketName = 'your-actual-bucket-name';
static const String _region = 'your-bucket-region'; // e.g., 'us-east-1'
```

2. **Update Bucket Permissions (if needed)**
   - Configure your S3 bucket policy to allow public read access for images
   - Or set up CloudFront distribution for better performance

## Step 3: Test the Integration

1. **Run the App**
   - Take a photo or select from gallery
   - The app will now upload images to your S3 bucket
   - Check your AWS S3 console to verify uploads

## Security Best Practices

1. **Use Environment Variables** (Recommended)
   - Instead of hardcoding credentials, use environment variables
   - Add credentials to your CI/CD pipeline or deployment environment

2. **Create Minimal IAM Policy**
   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Action": [
           "s3:PutObject",
           "s3:GetObject",
           "s3:DeleteObject"
         ],
         "Resource": "arn:aws:s3:::your-bucket-name/food-images/*"
       }
     ]
   }
   ```

3. **Enable S3 Bucket Versioning**
   - Protects against accidental deletion
   - Allows recovery of overwritten files

4. **Set up Lifecycle Policies**
   - Automatically delete old images after a certain period
   - Move infrequently accessed images to cheaper storage classes

## Troubleshooting

1. **Upload Failures**
   - Check AWS credentials are correct
   - Verify bucket name and region
   - Ensure IAM user has proper permissions

2. **Images Not Loading**
   - Check bucket public access settings
   - Verify image URLs are correctly formatted
   - Check network connectivity

3. **Cost Optimization**
   - Monitor S3 usage in AWS billing
   - Set up billing alerts
   - Consider image compression to reduce storage costs

## Alternative Solutions

If you prefer not to use AWS S3, you can:

1. **Use Firebase Storage** - Google's cloud storage solution
2. **Use Supabase Storage** - Open source alternative
3. **Keep Images Local** - Comment out S3 upload code in `camera_service.dart`

## Support

For issues with AWS S3 setup, consult:
- AWS S3 Documentation: https://docs.aws.amazon.com/s3/
- AWS Support Forums: https://forums.aws.amazon.com/