import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:prolab/data/models/question_model.dart';

class EysenckQuestionWidget extends StatelessWidget {
  final QuestionModel question;
  final Function(dynamic) onOptionSelected;

  const EysenckQuestionWidget({
    super.key,
    required this.question,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          question.getLocalizedText(locale),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 48),
        Row(
          children: [
            Expanded(
              child: _buildOptionButton(context, 'test_exit_dialog_yes'.tr(), 'Yes'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildOptionButton(context, 'test_exit_dialog_no'.tr(), 'No'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOptionButton(BuildContext context, String text, String value) {
    return ElevatedButton(
      onPressed: () => onOptionSelected(value),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}