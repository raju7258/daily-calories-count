import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:nourisheye/services/s3_service.dart';

class CameraService {
  static final ImagePicker _picker = ImagePicker();

  static Future<File?> takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error taking photo: $e');
      return null;
    }
  }

  static Future<File?> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking from gallery: $e');
      return null;
    }
  }

  /// Uploads an image file to S3 and returns the public URL
  /// 
  /// Returns the S3 URL if successful, null otherwise
  static Future<String?> uploadImageToS3(File imageFile) async {
    try {
      if (!S3Service.isConfigured()) {
        print('S3 service is not properly configured');
        return null;
      }
      
      return await S3Service.uploadFoodImage(imageFile);
    } catch (e) {
      print('Error uploading image to S3: $e');
      return null;
    }
  }

  /// Takes a photo and uploads it to S3
  /// 
  /// Returns both the local file and S3 URL if successful
  static Future<ImageUploadResult?> takePhotoAndUpload() async {
    try {
      final localImage = await takePhoto();
      if (localImage == null) return null;

      final s3Url = await uploadImageToS3(localImage);
      
      return ImageUploadResult(
        localFile: localImage,
        s3Url: s3Url,
      );
    } catch (e) {
      print('Error in takePhotoAndUpload: $e');
      return null;
    }
  }

  /// Picks from gallery and uploads it to S3
  /// 
  /// Returns both the local file and S3 URL if successful
  static Future<ImageUploadResult?> pickFromGalleryAndUpload() async {
    try {
      final localImage = await pickFromGallery();
      if (localImage == null) return null;

      final s3Url = await uploadImageToS3(localImage);
      
      return ImageUploadResult(
        localFile: localImage,
        s3Url: s3Url,
      );
    } catch (e) {
      print('Error in pickFromGalleryAndUpload: $e');
      return null;
    }
  }
}

/// Result class for image operations that include S3 upload
class ImageUploadResult {
  final File localFile;
  final String? s3Url;

  ImageUploadResult({
    required this.localFile,
    this.s3Url,
  });

  /// Returns true if the S3 upload was successful
  bool get hasS3Url => s3Url != null && s3Url!.isNotEmpty;
}