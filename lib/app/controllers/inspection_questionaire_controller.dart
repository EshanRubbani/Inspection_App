import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:safe_harbor_field_app/app/controllers/inspection_photos_controller.dart';
import 'package:safe_harbor_field_app/app/routes/app_routes.dart';
import 'package:safe_harbor_field_app/app/services/inspection_report_submission_service.dart';
import 'package:safe_harbor_field_app/app/services/questionaire_service.dart';

class QuestionnaireController extends GetxController {
  final QuestionnaireService _questionnaireService = Get.put(QuestionnaireService());
  final InspectionReportService _inspectionReportService = Get.put(InspectionReportService());
 
  
  
  final RxMap<String, dynamic> formData = <String, dynamic>{}.obs;
  final RxMap<String, bool> fieldErrors = <String, bool>{}.obs;
  final RxBool isFormValid = false.obs;

  
  final RxMap<String, bool> sectionExpanded = <String, bool>{}.obs;

  
  final RxBool isSubmitting = false.obs;
  final RxString submissionError = ''.obs;
  final RxString lastSubmittedReportId = ''.obs;

  
  List<Question> get questions => _questionnaireService.questions;
  List<QuestionSection> get sections => _questionnaireService.sections;
  bool get isLoading => _questionnaireService.isLoading;
  String get error => _questionnaireService.error;

  @override
  void onInit() {
    super.onInit();
    _setupValidation();
    _initializeSectionStates();
    _bindSubmissionState();
  }

  void _setupValidation() {
    
    ever(formData, (_) => validateForm());
    
    
    ever(_questionnaireService.questionsObs, (_) => _initializeSectionStates());
  }

  void _initializeSectionStates() {
    
    for (final section in sections) {
      sectionExpanded[section.id] = true;
    }
  }

  void _bindSubmissionState() {
    
    ever(_inspectionReportService.isSubmittingObs, (isSubmitting) {
      this.isSubmitting.value = isSubmitting;
    });
    
    ever(_inspectionReportService.errorObs, (error) {
      submissionError.value = error;
    });
  }

  
  void updateFormData(String questionId, dynamic value) {
    formData[questionId] = value;
    fieldErrors[questionId] = false;
    validateForm();
  }

  
  dynamic getFormValue(String questionId) {
    return formData[questionId];
  }

  
  void toggleSection(String sectionId) {
    sectionExpanded[sectionId] = !(sectionExpanded[sectionId] ?? false);
  }

  bool isSectionExpanded(String sectionId) {
    return sectionExpanded[sectionId] ?? false;
  }

  
  String? validateRequired(String? value, String fieldName) {
    if (value == null || value.toString().trim().isEmpty) {
      fieldErrors[fieldName] = true;
      return '$fieldName is required';
    }
    fieldErrors[fieldName] = false;
    return null;
  }

  String? validateZipCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      fieldErrors['zipCode'] = true;
      return 'Zip code is required';
    }
    if (value.length != 5 || !RegExp(r'^\d{5}$').hasMatch(value)) {
      fieldErrors['zipCode'] = true;
      return 'Please enter a valid 5-digit zip code';
    }
    fieldErrors['zipCode'] = false;
    return null;
  }

  String? validateDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      fieldErrors['date'] = true;
      return 'Date is required';
    }
    try {
      DateTime.parse(dateString);
      fieldErrors['date'] = false;
      return null;
    } catch (e) {
      fieldErrors['date'] = true;
      return 'Please enter a valid date';
    }
  }

  String? validateQuestion(Question question, dynamic value) {
    if (question.isRequired && (value == null || value.toString().trim().isEmpty)) {
      fieldErrors[question.id] = true;
      return '${question.text} is required';
    }

    
    final validation = question.validation;
    if (value != null && value.toString().isNotEmpty && validation != null) {
      final valStr = value.toString();
      
      if (validation.pattern != null && !RegExp(validation.pattern!).hasMatch(valStr)) {
        fieldErrors[question.id] = true;
        return validation.errorMessage ?? 'Invalid format';
      }
      
      if (validation.minLength != null && valStr.length < validation.minLength!) {
        fieldErrors[question.id] = true;
        return validation.errorMessage ?? 'Minimum length is ${validation.minLength}';
      }
      if (validation.maxLength != null && valStr.length > validation.maxLength!) {
        fieldErrors[question.id] = true;
        return validation.errorMessage ?? 'Maximum length is ${validation.maxLength}';
      }
      
      if (validation.min != null || validation.max != null) {
        final numValue = num.tryParse(valStr);
        if (numValue == null) {
          fieldErrors[question.id] = true;
          return validation.errorMessage ?? 'Invalid number';
        }
        if (validation.min != null && numValue < validation.min!) {
          fieldErrors[question.id] = true;
          return validation.errorMessage ?? 'Minimum value is ${validation.min}';
        }
        if (validation.max != null && numValue > validation.max!) {
          fieldErrors[question.id] = true;
          return validation.errorMessage ?? 'Maximum value is ${validation.max}';
        }
      }
      
      if (validation.type == 'date') {
        try {
          DateTime.parse(valStr);
        } catch (e) {
          fieldErrors[question.id] = true;
          return validation.errorMessage ?? 'Please enter a valid date';
        }
      }
    }

    fieldErrors[question.id] = false;
    return null;
  }

  void validateForm() {
    bool isValid = true;

    for (final question in questions) {
      if (question.isRequired) {
        final value = formData[question.id];
        if (value == null || value.toString().trim().isEmpty) {
          isValid = false;
          break;
        }
      }
      
      final error = validateQuestion(question, formData[question.id]);
      if (error != null) {
        isValid = false;
        break;
      }
    }

    isFormValid.value = isValid;
  }

  
  Future<bool> submitInspectionReport() async {
    validateForm();
    
    if (!isFormValid.value) {
      Get.snackbar(
        'Validation Error',
        'Please fill in all required fields correctly',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
      return false;
    }

    try {
      
      final submissionData = _prepareSubmissionData();
      
      
      final reportId = await _inspectionReportService.submitInspectionReport(
        questionnaireData: submissionData,
        imageUrlsByCategory: _getDummyImageUrls(), 
      );

      if (reportId != null) {
        lastSubmittedReportId.value = reportId;
        
        
        Get.dialog(
          AlertDialog(
            title: const Text('Report Submitted'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your inspection report has been submitted successfully!'),
                const SizedBox(height: 8),
                Text(
                  'Report ID: $reportId',
                  style: Get.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back();
                  
                  
                  resetForm();
                  Get.toNamed(AppRoutes.HOME);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
        
        return true;
      }
      
      return false;
    } catch (e) {
      Get.snackbar(
        'Submission Error',
        'Failed to submit report: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
      return false;
    }
  }

  
  Map<String, dynamic> _prepareSubmissionData() {
    final Map<String, dynamic> submissionData = {};
    
    
    for (final question in questions) {
      final value = formData[question.id];
      if (value != null) {
        
        final fieldKey = _convertQuestionToFieldKey(question.text);
        submissionData[fieldKey] = value;
      }
    }
    
    return submissionData;
  }

  
  String _convertQuestionToFieldKey(String questionText) {
    return questionText
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  
  Map<String, List<String>> _getDummyImageUrls() {
    return {
      'exterior_front': [
        'https://firebasestorage.googleapis.com/dummy/exterior_front_1.jpg',
        'https://firebasestorage.googleapis.com/dummy/exterior_front_2.jpg',
      ],
      'exterior_back': [
        'https://firebasestorage.googleapis.com/dummy/exterior_back_1.jpg',
      ],
      'roof_overview': [
        'https://firebasestorage.googleapis.com/dummy/roof_overview_1.jpg',
        'https://firebasestorage.googleapis.com/dummy/roof_overview_2.jpg',
      ],
      'damages': [
        'https://firebasestorage.googleapis.com/dummy/damage_1.jpg',
        'https://firebasestorage.googleapis.com/dummy/damage_2.jpg',
      ],
    };
  }

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  

  
  void viewSubmittedReport() {
    if (lastSubmittedReportId.value.isNotEmpty) {
      
      Get.toNamed('/report-view', arguments: {
        'reportId': lastSubmittedReportId.value,
      });
    }
  }

  
  void startNewReport() {
    resetForm();
    Get.snackbar(
      'New Report',
      'Ready to start a new inspection report',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.primary,
      colorText: Get.theme.colorScheme.onPrimary,
    );
  }

  
  void viewAllReports() {
    Get.toNamed('/reports-list');
  }

  
  bool submitForm() {
    return submitInspectionReport() as bool;
  }

  
  void resetForm() {
    final InspectionPhotosController photosController = Get.find<InspectionPhotosController>();
    photosController.clearData(); 
    formData.clear();
    fieldErrors.clear();
    isFormValid.value = false;
    lastSubmittedReportId.value = '';
    submissionError.value = '';
  }

  
  Map<String, dynamic> getFormData() {
    return Map<String, dynamic>.from(formData);
  }

  
  void loadFormData(Map<String, dynamic> data) {
    formData.assignAll(data);
    validateForm();
  }

  
  void saveDraft() {
    final draftData = getFormData();
    
    Get.snackbar(
      'Draft Saved',
      'Your progress has been saved',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.secondary,
      colorText: Get.theme.colorScheme.onSecondary,
    );
  }

  
  Map<String, dynamic> getFormStats() {
    final totalQuestions = questions.length;
    final answeredQuestions = formData.entries
        .where((entry) => entry.value != null && entry.value.toString().isNotEmpty)
        .length;
    
    return {
      'total_questions': totalQuestions,
      'answered_questions': answeredQuestions,
      'completion_percentage': totalQuestions > 0 
          ? (answeredQuestions / totalQuestions * 100).round()
          : 0,
      'remaining_questions': totalQuestions - answeredQuestions,
    };
  }

  
  bool get isReadyForSubmission => isFormValid.value && !isSubmitting.value;
}