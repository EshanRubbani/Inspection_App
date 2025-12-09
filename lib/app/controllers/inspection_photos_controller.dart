import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class InspectionPhotosController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  
  
  final RxList<File> primaryRiskPhotos = <File>[].obs;
  final RxList<File> frontElevationPhotos = <File>[].obs;
  final RxList<File> rightElevationPhotos = <File>[].obs;
  final RxList<File> rearElevationPhotos = <File>[].obs;
  final RxList<File> roofPhotos = <File>[].obs;
  final RxList<File> additionalPhotos = <File>[].obs;
  
  
  final RxBool isLoading = false.obs;
  
  
  final RxBool hasPrimaryRiskError = false.obs;
  final RxString primaryRiskErrorMessage = ''.obs;
  
  @override
  void onInit() {
    super.onInit();
    _checkValidation();
  }
  
  
  void _checkValidation() {
    if (primaryRiskPhotos.isEmpty) {
      hasPrimaryRiskError.value = true;
      primaryRiskErrorMessage.value = 'Primary Risk Photo is required.';
    } else {
      hasPrimaryRiskError.value = false;
      primaryRiskErrorMessage.value = '';
    }
  }
  
  
  Future<void> showPhotoSourceDialog(String photoType) async {
    Get.dialog(
      AlertDialog(
        title: Text('Select Photo Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('Camera'),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.camera, photoType);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Gallery'),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.gallery, photoType);
              },
            ),
          ],
        ),
      ),
    );
  }
  
  
  Future<void> _pickImage(ImageSource source, String photoType) async {
    try {
      isLoading.value = true;
      
      
      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.request();
        if (!cameraStatus.isGranted) {
          Get.snackbar('Permission Denied', 'Camera permission is required to take photos');
          return;
        }
      }
      
      if (source == ImageSource.gallery) {
        
        final List<XFile>? images = await _picker.pickMultiImage(
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 85,
        );
        if (images != null && images.isNotEmpty) {
          for (final image in images) {
            final File imageFile = File(image.path);
            _addPhotoToCategory(imageFile, photoType);
          }
          _checkValidation();
          Get.snackbar('Success', 'Photo(s) added successfully', 
                      snackPosition: SnackPosition.TOP);
        }
      } else {
        final XFile? image = await _picker.pickImage(
          source: source,
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 85,
        );
        if (image != null) {
          final File imageFile = File(image.path);
          _addPhotoToCategory(imageFile, photoType);
          _checkValidation();
          Get.snackbar('Success', 'Photo added successfully', 
                      snackPosition: SnackPosition.TOP);
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image: $e', 
                  snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }
  
  
  void _addPhotoToCategory(File photo, String photoType) {
    switch (photoType) {
      case 'primary_risk':
        if (primaryRiskPhotos.length < 1) {
          primaryRiskPhotos.add(photo);
        } else {
          Get.snackbar('Limit Reached', 'Only 1 primary risk photo allowed');
        }
        break;
      case 'front_elevation':
        frontElevationPhotos.add(photo);
        break;
      case 'right_elevation':
        rightElevationPhotos.add(photo);
        break;
      case 'rear_elevation':
        rearElevationPhotos.add(photo);
        break;
      case 'roof':
        roofPhotos.add(photo);
        break;
      case 'additional':
        additionalPhotos.add(photo);
        break;
    }
  }
  
  
  void removePhoto(String photoType, int index) {
    switch (photoType) {
      case 'primary_risk':
        if (index < primaryRiskPhotos.length) {
          primaryRiskPhotos.removeAt(index);
        }
        break;
      case 'front_elevation':
        if (index < frontElevationPhotos.length) {
          frontElevationPhotos.removeAt(index);
        }
        break;
      case 'right_elevation':
        if (index < rightElevationPhotos.length) {
          rightElevationPhotos.removeAt(index);
        }
        break;
      case 'rear_elevation':
        if (index < rearElevationPhotos.length) {
          rearElevationPhotos.removeAt(index);
        }
        break;
      case 'roof':
        if (index < roofPhotos.length) {
          roofPhotos.removeAt(index);
        }
        break;
      case 'additional':
        if (index < additionalPhotos.length) {
          additionalPhotos.removeAt(index);
        }
        break;
    }
    _checkValidation();
  }
  
  
  List<File> getPhotosForCategory(String photoType) {
    switch (photoType) {
      case 'primary_risk':
        return primaryRiskPhotos;
      case 'front_elevation':
        return frontElevationPhotos;
      case 'right_elevation':
        return rightElevationPhotos;
      case 'rear_elevation':
        return rearElevationPhotos;
      case 'roof':
        return roofPhotos;
      case 'additional':
        return additionalPhotos;
      default:
        return [];
    }
  }
  
  
  String getPhotoCountText(String photoType) {
    List<File> photos = getPhotosForCategory(photoType);
    switch (photoType) {
      case 'primary_risk':
        return '${photos.length} / 1 photo';
      default:
        return '${photos.length} photo(s)';
    }
  }
  
  
  bool canAddMorePhotos(String photoType) {
    List<File> photos = getPhotosForCategory(photoType);
    switch (photoType) {
      case 'primary_risk':
        return photos.length < 1;
      default:
        return true;
    }
  }
  
  
  bool validateForm() {
    _checkValidation();
    return !hasPrimaryRiskError.value;
  }
  
  
  int get totalPhotoCount =>
      primaryRiskPhotos.length +
      frontElevationPhotos.length +
      rightElevationPhotos.length +
      rearElevationPhotos.length +
      roofPhotos.length +
      additionalPhotos.length;
  
  
  void clearData() {
    primaryRiskPhotos.clear();
    frontElevationPhotos.clear();
    rightElevationPhotos.clear();
    rearElevationPhotos.clear();
    roofPhotos.clear();
    additionalPhotos.clear();
    isLoading.value = false;
    hasPrimaryRiskError.value = false;
    primaryRiskErrorMessage.value = '';
  }
}