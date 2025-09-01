import 'dart:io';
import 'package:flutter/material.dart';
import 'package:nourisheye/services/camera_service.dart';
import 'package:nourisheye/services/openai/openai_config.dart';
import 'package:nourisheye/services/storage_service.dart';
import 'package:nourisheye/models/food_item.dart';
import 'package:nourisheye/screens/food_detail_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  File? _selectedImage;
  String? _s3Url;
  bool _isAnalyzing = false;
  bool _isUploading = false;
  FoodItem? _analyzedFood;
  String? _error;

  void _selectImageSource() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    setState(() {
      _isUploading = true;
      _error = null;
    });

    try {
      final result = await CameraService.takePhotoAndUpload();
      if (result != null) {
        setState(() {
          _selectedImage = result.localFile;
          _s3Url = result.s3Url;
          _analyzedFood = null;
          _isUploading = false;
        });
        _analyzeImage();
      } else {
        setState(() {
          _isUploading = false;
          _error = 'Failed to capture photo. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
        _error = 'An error occurred while taking the photo.';
      });
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() {
      _isUploading = true;
      _error = null;
    });

    try {
      final result = await CameraService.pickFromGalleryAndUpload();
      if (result != null) {
        setState(() {
          _selectedImage = result.localFile;
          _s3Url = result.s3Url;
          _analyzedFood = null;
          _isUploading = false;
        });
        _analyzeImage();
      } else {
        setState(() {
          _isUploading = false;
          _error = 'Failed to select image from gallery. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
        _error = 'An error occurred while selecting the image.';
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _error = null;
    });

    try {
      final foodItem = await OpenAIService.analyzeFoodImage(_selectedImage!, s3Url: _s3Url);
      
      setState(() {
        _analyzedFood = foodItem;
        _isAnalyzing = false;
        if (foodItem == null) {
          _error = 'Failed to analyze the image. Please try again with a clearer photo of food.';
        }
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _error = 'An error occurred during analysis. Please check your connection and try again.';
      });
    }
  }

  Future<void> _saveFoodItem() async {
    if (_analyzedFood == null) return;

    try {
      await StorageService.saveFoodItem(_analyzedFood!);
      
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Food item saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save food item')),
        );
      }
    }
  }

  void _viewDetails() {
    if (_analyzedFood != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FoodDetailPage(foodItem: _analyzedFood!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Food'),
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_selectedImage == null) ...[
              Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.outline,
                    style: BorderStyle.solid,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.surface,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 64,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Take a photo of your food',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Our AI will analyze the nutritional content',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _selectImageSource,
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text('Select Image'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ] else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _selectedImage!,
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isUploading || _isAnalyzing ? null : _selectImageSource,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retake'),
                    ),
                  ),
                  if (_analyzedFood != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _viewDetails,
                        icon: const Icon(Icons.info_outline),
                        label: const Text('Details'),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              if (_isUploading) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Uploading image...',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Saving to cloud storage',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ] else if (_isAnalyzing) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Analyzing your food...',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'This may take a few seconds',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ] else if (_error != null) ...[
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.onErrorContainer,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Analysis Failed',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _analyzeImage,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else if (_analyzedFood != null) ...[
                AnalysisResultCard(
                  foodItem: _analyzedFood!,
                  onSave: _saveFoodItem,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class AnalysisResultCard extends StatelessWidget {
  final FoodItem foodItem;
  final VoidCallback onSave;

  const AnalysisResultCard({
    super.key,
    required this.foodItem,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Analysis Complete',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              foodItem.name,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              foodItem.servingSize,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                NutritionInfo(
                  label: 'Calories',
                  value: foodItem.calories.toStringAsFixed(0),
                  color: Colors.red,
                ),
                NutritionInfo(
                  label: 'Protein',
                  value: '${foodItem.protein.toStringAsFixed(1)}g',
                  color: Colors.blue,
                ),
                NutritionInfo(
                  label: 'Carbs',
                  value: '${foodItem.carbs.toStringAsFixed(1)}g',
                  color: Colors.green,
                ),
                NutritionInfo(
                  label: 'Fat',
                  value: '${foodItem.fat.toStringAsFixed(1)}g',
                  color: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onSave,
                icon: const Icon(Icons.save),
                label: const Text('Save to Diary'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NutritionInfo extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const NutritionInfo({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}