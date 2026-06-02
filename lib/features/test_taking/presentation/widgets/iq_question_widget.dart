import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:prolab/data/models/question_model.dart';

class IqQuestionWidget extends StatelessWidget {
  final QuestionModel question;
  final Function(dynamic) onOptionSelected;

  const IqQuestionWidget({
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
    final optionLetters = ['A', 'B', 'C', 'D', 'E'];
    return question.options.asMap().entries.map((entry) {
      int index = entry.key;
      final option = entry.value;

      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: OutlinedButton(
          onPressed: () => onOptionSelected(optionLetters[index]),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.centerLeft,
          ),
          child: Text('${optionLetters[index]}) ${option.getLocalizedText(context.locale.languageCode)}'),
        ),
      );
    }).toList();
  }
}