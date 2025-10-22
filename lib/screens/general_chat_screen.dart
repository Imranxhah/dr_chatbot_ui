import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../models/question_model.dart';
import '../widgets/question_widget.dart';
import 'results_screen.dart';

class GeneralChatScreen extends StatefulWidget {
  final String initialSymptom;

  const GeneralChatScreen({super.key, required this.initialSymptom});

  @override
  State<GeneralChatScreen> createState() => _GeneralChatScreenState();
}

class _GeneralChatScreenState extends State<GeneralChatScreen> {
  List<QuestionModel> currentQuestions = [];
  Map<String, TextEditingController> controllers = {};
  Map<String, String?> selectedOptions = {};
  bool isLoading = false;
  int questionCount = 0;

  @override
  void initState() {
    super.initState();
    _generateDummyQuestions();
  }

  void _generateDummyQuestions() {
    setState(() {
      isLoading = true;
    });

    _disposeControllers();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _loadDummyQuestions();
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  void _loadDummyQuestions() {
    List<QuestionModel> questions = [
      QuestionModel(
        id: 'q1',
        type: 'MCQ',
        question: 'How long have you been experiencing these symptoms?',
        options: ['1-2 days', '3-5 days', '1 week', 'More than a week'],
      ),
      QuestionModel(
        id: 'q2',
        type: 'Input',
        question: 'Do you have any other symptoms?',
        options: [],
      ),
    ];

    for (var question in questions) {
      if (question.isInput) {
        controllers[question.id] = TextEditingController();
      } else if (question.isMCQ) {
        selectedOptions[question.id] = null;
      }
    }

    setState(() {
      currentQuestions = questions;
    });
  }

  void _disposeControllers() {
    controllers.forEach((key, controller) => controller.dispose());
    controllers.clear();
    selectedOptions.clear();
  }

  void _submitAnswers() {
    bool answered = false;

    for (var question in currentQuestions) {
      String? answer;
      if (question.isMCQ) {
        answer = selectedOptions[question.id];
      } else {
        answer = controllers[question.id]?.text;
      }
      if (answer != null && answer.isNotEmpty) {
        answered = true;
      }
    }

    if (!answered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppConstants.errorAnswerRequired),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    questionCount++;

    if (questionCount >= 2) {
      _showDiagnosis();
    } else {
      setState(() {
        currentQuestions = [];
      });
      _generateDummyQuestions();
    }
  }

  void _showDiagnosis() {
    String dummyDiagnosis = '''DIAGNOSIS: Sample Health Condition
DESCRIPTION: This is a placeholder diagnosis for general health symptoms. Your implementation will provide real analysis.
TREATMENT: Placeholder treatment recommendations. Please consult a doctor.
URGENCY: Seek medical attention for proper diagnosis and treatment.''';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultsScreen(diagnosis: dummyDiagnosis),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'General Health Consultation',
          style: TextStyle(fontSize: 19),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? _buildLoadingWidget()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppColors.spacingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInstructionHeader(),
                  const SizedBox(height: AppColors.spacingLarge),
                  ...currentQuestions.asMap().entries.map((entry) {
                    return QuestionWidget(
                      index: entry.key,
                      question: entry.value,
                      controller: controllers[entry.value.id],
                      selectedOption: selectedOptions[entry.value.id],
                      onOptionSelected: (option) {
                        setState(() {
                          selectedOptions[entry.value.id] = option;
                        });
                      },
                    );
                  }),
                  const SizedBox(height: AppColors.spacingSmall),
                  _buildSubmitButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildLoadingWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: AppColors.spacingMedium),
          Text(
            AppConstants.loadingMessage,
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionHeader() {
    return Container(
      padding: const EdgeInsets.all(AppColors.spacingMedium),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppColors.borderRadiusMedium),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppColors.spacingMedium - 4),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy,
              color: AppColors.textLight,
              size: AppColors.iconSizeLarge - 4,
            ),
          ),
          const SizedBox(width: AppColors.spacingMedium),
          const Expanded(
            child: Text(
              'Please answer the following questions to help me diagnose your condition.',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: currentQuestions.isEmpty ? null : _submitAnswers,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(vertical: AppColors.spacingMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.borderRadiusMedium),
        ),
        minimumSize: const Size(double.infinity, 50),
      ),
      child: Text(
        AppConstants.submitAnswers,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.textLight,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }
}
