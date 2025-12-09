import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:safe_harbor_field_app/app/controllers/inspection_questionaire_controller.dart';
import 'package:safe_harbor_field_app/app/routes/app_routes.dart';
import 'package:safe_harbor_field_app/app/services/questionaire_service.dart';
import 'package:safe_harbor_field_app/app/utils/form_section_widget.dart';

class InspectionQuestionnaireView extends StatelessWidget {
  const InspectionQuestionnaireView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final QuestionnaireService service = Get.put(QuestionnaireService());
    final QuestionnaireController controller =
        Get.put(QuestionnaireController());

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.background,
              colorScheme.background.withOpacity(0.95),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              

              
              Obx(() {
                if (controller.isLoading) {
                  return const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (controller.error.isNotEmpty) {
                  return Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: colorScheme.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading questions',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            controller.error,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => service.loadQuestions(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

              
                
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildHeaderCard(colorScheme, theme),

                          const SizedBox(height: 20),

                          
                          ...controller.sections.map(
                            (section) => Obx(() => FormSectionWidget(
                                  title: section.title,
                                  icon: section.icon ?? Icons.quiz_outlined,
                                  isExpanded:
                                      controller.isSectionExpanded(section.id),
                                  onToggle: () =>
                                      controller.toggleSection(section.id),
                                  children: section.questions
                                      .asMap()
                                      .entries
                                      .map(
                                        (entry) => Obx(() {
                                          final question = entry.value;
                                          final questionNumber = entry.key + 1;
                                          final hasError = controller
                                                  .fieldErrors[question.id] ==
                                              true;
                                          
                                          return service.getWidgetForQuestion(
                                            question,
                                            labelPrefix: '$questionNumber. ',
                                            currentValue: controller
                                                .getFormValue(question.id)
                                                ?.toString(),
                                            onChanged: (value) =>
                                                controller.updateFormData(
                                                    question.id, value),
                                            validator: (value) =>
                                                controller.validateQuestion(
                                                    question, value),
                                            hasError: hasError, 
                                          );
                                        }),
                                      )
                                      .toList(),
                                )),
                          ),

                          const SizedBox(
                              height: 100), 
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),

      
      floatingActionButton: Obx(() => AnimatedScale(
            scale: controller.isFormValid.value ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: controller.isFormValid.value
                ? FloatingActionButton.extended(
                    onPressed: () {
                      
                      
                      
                      
                      Get.toNamed(AppRoutes.inspection_report);
                    },
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Submit Questionnaire'),
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.white,
                  )
                : const SizedBox.shrink(),
          )),

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
    );
  }

  Widget _buildHeaderCard(ColorScheme colorScheme, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.surface,
                colorScheme.surface.withOpacity(0.95),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary.withOpacity(0.15),
                      colorScheme.secondary.withOpacity(0.15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: colorScheme.primary.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.document_scanner_rounded,
                  size: 52,
                  color: colorScheme.primary,
                ),
              ),

              const SizedBox(height: 24.0),

              
              Text(
                "Inspection Questionnaire",
                style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                      fontSize: 20,
                    ) ??
                    TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12.0),

              
              Text(
                "Please answer all questions thoroughly. Your responses are saved as you go.",
                style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.7),
                      height: 1.6,
                      fontSize: 15,
                    ) ??
                    TextStyle(
                      fontSize: 15.0,
                      color: colorScheme.onSurface.withOpacity(0.7),
                      height: 1.6,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
