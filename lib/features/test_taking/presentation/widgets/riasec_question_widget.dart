import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:prolab/data/models/question_model.dart';

class RiasecQuestionWidget extends StatelessWidget {
  final QuestionModel question;
  final Function(dynamic) onOptionSelected;

  const RiasecQuestionWidget({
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
        ..._buildOptions(context),
      ],
    );
  }

  List<Widget> _buildOptions(BuildContext context) {
    final colors = [Colors.red.shade700, Colors.grey.shade700, Colors.green.shade700];
    return question.options.asMap().entries.map((entry) {
      int index = entry.key;
      var option = entry.value;

      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: ElevatedButton(
          onPressed: () => onOptionSelected(option.value),
          style: ElevatedButton.styleFrom(
            backgroundColor: colors[index % colors.length],
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(option.getLocalizedText(context.locale.languageCode)),
        ),
      );
    }).toList();
  }
}