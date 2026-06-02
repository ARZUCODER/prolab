import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:prolab/core/services/audio_service.dart';
import 'package:prolab/data/models/option_model.dart';
import 'package:prolab/data/models/question_model.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';

class DynamicQuestionWidget extends StatelessWidget {
  final QuestionModel question;
  final Function(dynamic) onOptionSelected;

  const DynamicQuestionWidget({
    super.key,
    required this.question,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final questionTextStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        height: 1.3,
        shadows: [
          Shadow(color: Colors.cyanAccent.withOpacity(0.3), blurRadius: 10, offset: Offset.zero)
        ]
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassmorphicCard(
          backgroundGradient: LinearGradient(
            colors: [
              const Color(0xFF0A1A2F).withOpacity(0.9),
              const Color(0xFF0A1A2F).withOpacity(0.7)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderGradient: LinearGradient(
            colors: [
              Colors.cyanAccent.withOpacity(0.3),
              Colors.transparent
            ],
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 140),
            alignment: Alignment.center,
            child: Text(
              question.getLocalizedText(context.locale.languageCode),
              textAlign: TextAlign.center,
              style: questionTextStyle,
            ),
          ),
        ),
        const SizedBox(height: 40),
        _buildOptionsWidget(context),
      ],
    );
  }

  Widget _buildOptionsWidget(BuildContext context) {
    if (question.options.length == 3 || question.options.any((o) => o.style != null)) {
      return _StyledVerticalButtonList(
        options: question.options,
        onSelected: onOptionSelected,
      );
    }

    return _VerticalButtonList(
      options: question.options,
      onSelected: onOptionSelected,
    );
  }
}

class _StyledVerticalButtonList extends StatelessWidget {
  final List<OptionModel> options;
  final Function(dynamic) onSelected;

  const _StyledVerticalButtonList({required this.options, required this.onSelected});

  Color _parseColor(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final optionLetters = ['A', 'B', 'C', 'D', 'E'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: options.asMap().entries.map((entry) {
        int index = entry.key;
        OptionModel option = entry.value;

        BoxDecoration decoration;
        Color textColor = Colors.white;
        Color circleColor = Colors.white.withOpacity(0.2);

        if (option.style != null && option.style!.isNotEmpty && option.style!.startsWith('#')) {
          Color baseColor = _parseColor(option.style!);
          decoration = BoxDecoration(
              gradient: LinearGradient(
                  colors: [baseColor, baseColor.withOpacity(0.6)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: baseColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
              ]
          );
        } else {
          if (index == 0) {
            decoration = BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0052D4),
                    Color(0xFF4364F7),
                    Color(0xFF6FB1FC),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFF4364F7).withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4)
                  )
                ]
            );
          } else if (index == 1) {
            decoration = BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF16222A),
                  Color(0xFF3A6073),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
            );
          } else {
            decoration = BoxDecoration(
                color: const Color(0xFF0A1A2F).withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF4364F7).withOpacity(0.6),
                    width: 1.5
                ),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF4364F7).withOpacity(0.05), blurRadius: 5)
                ]
            );
            textColor = const Color(0xFF6FB1FC);
            circleColor = const Color(0xFF4364F7).withOpacity(0.2);
          }
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                AudioService.play(SoundEffect.optionSelect);
                onSelected(option.value);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: decoration,
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        optionLetters[index % optionLetters.length],
                        style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        option.getLocalizedText(context.locale.languageCode),
                        style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 32),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _VerticalButtonList extends StatelessWidget {
  final List<OptionModel> options;
  final Function(dynamic) onSelected;

  const _VerticalButtonList({required this.options, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final optionLetters = ['A', 'B', 'C', 'D', 'E', 'F'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: options.asMap().entries.map((entry) {
        int index = entry.key;
        OptionModel option = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: GestureDetector(
            onTap: () {
              AudioService.play(SoundEffect.optionSelect);
              onSelected(option.value);
            },
            child: GlassmorphicCard(
              borderRadius: BorderRadius.circular(16),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              backgroundGradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.cyanAccent, width: 1),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      optionLetters[index % optionLetters.length],
                      style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      option.getLocalizedText(context.locale.languageCode),
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}