import 'package:material_ui/material_ui.dart';

class _HealthTip {
  const _HealthTip({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _DrinkReference {
  const _DrinkReference({
    required this.name,
    required this.serving,
    required this.caffeineRange,
  });

  final String name;
  final String serving;
  final String caffeineRange;
}

class _HealthFaq {
  const _HealthFaq({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;
}

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const _responsibleTips = <_HealthTip>[
    _HealthTip(
      icon: Icons.track_changes_rounded,
      title: 'Track your daily total',
      description:
          'Small servings of tea, soda, and chocolate add up across the day. '
          'Logging each drink helps you stay aware of your total intake.',
    ),
    _HealthTip(
      icon: Icons.bedtime_outlined,
      title: 'Set an afternoon cutoff',
      description:
          'Caffeine typically stays active for several hours. Avoiding it '
          '6–8 hours before bedtime helps support more restful sleep.',
    ),
    _HealthTip(
      icon: Icons.water_drop_outlined,
      title: 'Pair with water and food',
      description:
          'Drinking water alongside coffee or tea and avoiding large amounts '
          'on an empty stomach can help reduce mild stomach discomfort.',
    ),
    _HealthTip(
      icon: Icons.trending_down_rounded,
      title: 'Adjust gradually',
      description:
          'If you want to cut back, reducing intake slowly over several days '
          'can help minimize temporary fatigue or headaches.',
    ),
  ];

  static const _drinkReferences = <_DrinkReference>[
    _DrinkReference(name: 'Green Tea', serving: '1 cup (240 ml)', caffeineRange: '20–45 mg'),
    _DrinkReference(name: 'Cola / Soft Drink', serving: '1 can (355 ml)', caffeineRange: '30–50 mg'),
    _DrinkReference(name: 'Black Tea', serving: '1 cup (240 ml)', caffeineRange: '40–60 mg'),
    _DrinkReference(name: 'Espresso', serving: '1 shot (30 ml)', caffeineRange: '60–75 mg'),
    _DrinkReference(name: 'Brewed Coffee', serving: '1 cup (240 ml)', caffeineRange: '80–120 mg'),
    _DrinkReference(name: 'Cold Brew', serving: '1 cup (240 ml)', caffeineRange: '120–200 mg'),
    _DrinkReference(name: 'Energy Drink', serving: '1 can (250–475 ml)', caffeineRange: '80–200 mg'),
  ];

  static const _faqs = <_HealthFaq>[
    _HealthFaq(
      question: 'When should I stop having caffeine before bed?',
      answer:
          'Caffeine has a typical half-life of around 5–6 hours for many adults. '
          'Stopping 6 to 8 hours before sleep is a common rule of thumb, though '
          'people who are more sensitive may prefer an earlier cutoff.',
    ),
    _HealthFaq(
      question: 'Why does caffeine affect people differently?',
      answer:
          'Genetics, body size, regular consumption habits, sleep quality, and '
          'certain medications all influence how quickly your body processes '
          'caffeine and how strongly you feel its effects.',
    ),
    _HealthFaq(
      question: 'Does decaf coffee have zero caffeine?',
      answer:
          'No. Decaffeinated coffee removes most—not all—caffeine. A standard '
          'cup usually contains a small amount (around 2–7 mg), depending on '
          'the bean and brewing method.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Health Information')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.primary, colors.tertiary],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CAFFEINE EDUCATION',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Responsible Consumption',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Learn how caffeine works, typical amounts in everyday '
                        'drinks, and simple habits for balanced energy and '
                        'better sleep.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.health_and_safety_outlined,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'General Daily Guideline',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'For most healthy adults, up to 400 mg of caffeine '
                          'per day is commonly cited as a general upper '
                          'reference—roughly 3 to 4 standard cups of brewed '
                          'coffee.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Lower limits are often recommended for adolescents, '
                          'individuals who are pregnant or breastfeeding, and '
                          'anyone sensitive to caffeine or managing a health '
                          'condition.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips for Responsible Intake',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0; i < _responsibleTips.length; i++) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _responsibleTips[i].icon,
                                  size: 20,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _responsibleTips[i].title,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _responsibleTips[i].description,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (i < _responsibleTips.length - 1)
                            const SizedBox(height: 14),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Typical Caffeine Estimates',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Actual amounts vary by brand, roast, and brew time.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < _drinkReferences.length; i++) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _drinkReferences[i].name,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      _drinkReferences[i].serving,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _drinkReferences[i].caffeineRange,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          if (i < _drinkReferences.length - 1)
                            const Divider(height: 18),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
                        child: Text(
                          'Common Questions',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (final faq in _faqs)
                        ExpansionTile(
                          title: Text(
                            faq.question,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(18, 0, 18, 14),
                          children: [
                            Text(
                              faq.answer,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: colors.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Educational information only — not medical advice. '
                          'For personalized recommendations, please consult a '
                          'qualified healthcare professional.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSecondaryContainer,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
