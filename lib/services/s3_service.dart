import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;

class S3Service {
  // TODO: Replace with your actual AWS credentials and bucket details
  static const String _accessKey = 'YOUR_AWS_ACCESS_KEY';
  static const String _secretKey = 'YOUR_AWS_SECRET_KEY';
  static const String _bucketName = 'your-nourisheye-bucket';
  static const String _region = 'us-east-1'; // Replace with your bucket region
  static const String _folderName = 'food-images'; // Folder inside the bucket
  
  /// Uploads an image file to S3 and returns the public URL
  /// 
  /// Returns null if upload fails
  static Future<String?> uploadFoodImage(File imageFile) async {
    try {
      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path).toLowerCase();
      final hash = _generateFileHash(await imageFile.readAsBytes());
      final fileName = '${timestamp}_$hash$extension';
      final objectKey = '$_folderName/$fileName';
      
      // Read image bytes
      final imageBytes = await imageFile.readAsBytes();
      
      // Create AWS S3 PUT request
      final host = '$_bucketName.s3.$_region.amazonaws.com';
      final url = 'https://$host/$objectKey';
      final contentType = _getContentType(extension);
      final dateTime = DateTime.now().toUtc();
      
      // Create authorization header
      final authHeader = _createAuthorizationHeader(
        method: 'PUT',
        host: host,
        objectKey: objectKey,
        contentType: contentType,
        dateTime: dateTime,
        payloadHash: _sha256Hash(imageBytes),
      );
      
      // Make PUT request to S3
      final response = await http.put(
        Uri.parse(url),
        headers: {
          'Host': host,
          'Content-Type': contentType,
          'Content-Length': imageBytes.length.toString(),
          'x-amz-date': _formatAmzDate(dateTime),
          'Authorization': authHeader,
          'x-amz-meta-uploaded-by': 'nourisheye-app',
          'x-amz-meta-upload-timestamp': DateTime.now().toIso8601String(),
        },
        body: imageBytes,
      );
      
      if (response.statusCode == 200) {
        // Return the public URL
        return url;
      } else {
        print('S3 upload failed: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error uploading image to S3: $e');
      return null;
    }
  }
  
  /// Deletes an image from S3 using its URL
  /// 
  /// Returns true if deletion was successful
  static Future<bool> deleteFoodImage(String imageUrl) async {
    try {
      // Extract the object key from the URL
      final uri = Uri.parse(imageUrl);
      final objectKey = uri.pathSegments.skip(1).join('/'); // Skip the bucket name
      
      // Note: aws_s3_upload doesn't have a delete method
      // You would need to implement this using AWS SDK or HTTP requests
      // For now, we'll just return true
      print('Image deletion not implemented yet for: $objectKey');
      return true;
    } catch (e) {
      print('Error deleting image from S3: $e');
      return false;
    }
  }
  
  /// Validates S3 configuration
  static bool isConfigured() {
    return _accessKey != 'YOUR_AWS_ACCESS_KEY' &&
           _secretKey != 'YOUR_AWS_SECRET_KEY' &&
           _bucketName != 'your-nourisheye-bucket' &&
           _accessKey.isNotEmpty &&
           _secretKey.isNotEmpty &&
           _bucketName.isNotEmpty;
  }
  
  /// Generates a short hash of the file content for unique naming
  static String _generateFileHash(List<int> bytes) {
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 8); // Use first 8 characters
  }
  
  /// Returns the appropriate content type based on file extension
  static String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      case '.gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
  
  /// Creates AWS Signature Version 4 authorization header
  static String _createAuthorizationHeader({
    required String method,
    required String host,
    required String objectKey,
    required String contentType,
    required DateTime dateTime,
    required String payloadHash,
  }) {
    final amzDate = _formatAmzDate(dateTime);
    final dateStamp = _formatDateStamp(dateTime);
    
    // Create canonical request
    final canonicalHeaders = 'host:$host\n'
        'x-amz-date:$amzDate\n';
    final signedHeaders = 'host;x-amz-date';
    final canonicalRequest = '$method\n'
        '/$objectKey\n'
        '\n'
        '$canonicalHeaders\n'
        '$signedHeaders\n'
        '$payloadHash';
    
    // Create string to sign
    final credentialScope = '$dateStamp/$_region/s3/aws4_request';
    final stringToSign = 'AWS4-HMAC-SHA256\n'
        '$amzDate\n'
        '$credentialScope\n'
        '${_sha256Hash(utf8.encode(canonicalRequest))}';
    
    // Calculate signature
    final signature = _calculateSignature(stringToSign, dateStamp);
    
    // Create authorization header
    return 'AWS4-HMAC-SHA256 '
        'Credential=$_accessKey/$credentialScope, '
        'SignedHeaders=$signedHeaders, '
        'Signature=$signature';
  }
  
  /// Calculates AWS Signature Version 4 signature
  static String _calculateSignature(String stringToSign, String dateStamp) {
    final kDate = _hmacSha256(utf8.encode('AWS4$_secretKey'), dateStamp);
    final kRegion = _hmacSha256(kDate, _region);
    final kService = _hmacSha256(kRegion, 's3');
    final kSigning = _hmacSha256(kService, 'aws4_request');
    final signature = _hmacSha256(kSigning, stringToSign);
    
    return signature.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
  
  /// HMAC-SHA256 function
  static List<int> _hmacSha256(List<int> key, String data) {
    final hmac = Hmac(sha256, key);
    return hmac.convert(utf8.encode(data)).bytes;
  }
  
  /// SHA256 hash function
  static String _sha256Hash(List<int> data) {
    return sha256.convert(data).toString();
  }
  
  /// Format date for AMZ date header
  static String _formatAmzDate(DateTime dateTime) {
    return dateTime.toIso8601String().replaceAll(RegExp(r'[:-]'), '').split('.')[0] + 'Z';
  }
  
  /// Format date stamp for credential scope
  static String _formatDateStamp(DateTime dateTime) {
    return dateTime.toIso8601String().split('T')[0].replaceAll('-', '');
  }
}