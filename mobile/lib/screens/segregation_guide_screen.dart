import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';

class SegregationGuideScreen extends StatelessWidget {
  const SegregationGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isMl = app.lang == 'ml';

    final accepted = isMl
        ? const [
            ('പ്ലാസ്റ്റിക് കുപ്പികൾ', 'കഴുകി ഉണക്കി അമർത്തി വെക്കുക'),
            ('പാൽ / കറി കവറുകൾ', 'എണ്ണയില്ലാതെ കഴുകി ഉണക്കിയവ'),
            ('ഉണങ്ങിയ പ്ലാസ്റ്റിക് കണ്ടെയ്നറുകൾ', 'സോപ്പ്, ഷാംപൂ, ക്രീം ഡബ്ബകൾ'),
            ('കടലാസ് / കാർഡ്ബോർഡ്', 'നനവില്ലാത്ത പേപ്പറും പെട്ടികളും'),
            ('വൃത്തിയുള്ള ഗ്ലാസ് & മെറ്റൽ', 'മൂടിയും പൊട്ടലുമില്ലാത്തവ'),
          ]
        : const [
            ('PET / Water Bottles', 'Rinsed, dried, and flattened with caps off'),
            ('Milk & Grocery Covers', 'Washed clean and oil-free before drying'),
            ('Hard Plastic Containers', 'Shampoo, detergent, and clean food jars'),
            ('Paper & Cardboard', 'Dry newspapers, boxes, and cartons'),
            ('Clean Glass & Metal Cans', 'Intact bottles and rinsed aluminum/tin cans'),
          ];

    final rejected = isMl
        ? const [
            ('ഭക്ഷണാവശിഷ്ടം / ജൈവമാലിന്യം', 'വീട്ടിൽ കമ്പോസ്റ്റ് ചെയ്യുക'),
            ('ഡയപ്പറുകൾ / സാനിറ്ററി പാഡുകൾ', 'അപകടകരമായ മാലിന്യമായി പ്രത്യേകം കൈകാര്യം ചെയ്യുക'),
            ('ബൾബുകൾ / ബാറ്ററികൾ / ഇ-വേസ്റ്റ്', 'പ്രത്യേക ഇ-വേസ്റ്റ് ശേഖരണ കേന്ദ്രത്തിലേക്ക് നൽകുക'),
            ('എണ്ണ പുരണ്ടതും നനഞ്ഞതുമായ കവറുകൾ', 'വീണ്ടും വൃത്തിയാക്കാതെ നൽകരുത്'),
            ('പൊട്ടിയ ഗ്ലാസ് / മൂർച്ചയുള്ള വസ്തുക്കൾ', 'പരിക്കേൽക്കാതിരിക്കാൻ പ്രത്യേകം പൊതിയുക'),
          ]
        : const [
            ('Food & Wet Organic Waste', 'Compost at home — never mix with plastic'),
            ('Diapers & Sanitary Waste', 'Dispose separately as hazardous sanitary waste'),
            ('Bulbs, Batteries & E-Waste', 'Hand over during dedicated e-waste drives'),
            ('Oil-Soaked / Dirty Covers', 'Wash clean first; soiled film is rejected'),
            ('Broken Glass & Sharps', 'Wrap safely and mark clearly to protect workers'),
          ];

    final tips = isMl
        ? const ['കഴുകുക', 'ഉണക്കുക', 'അമർത്തുക', 'വേർതിരിക്കുക']
        : const ['Rinse', 'Dry', 'Flatten', 'Tie Clean'];

    return Scaffold(
      appBar: AppBar(title: Text(app.s.segregationGuide)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF28823A), Color(0xFF145322)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMl
                      ? 'ഹരിത കർമ്മ സേനയ്ക്ക് കൈമാറും മുൻപ്'
                      : '4 Quick Steps Before Pickup',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tips.asMap().entries.map((entry) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${entry.key + 1}. ${entry.value}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionTitle(
            icon: Icons.check_circle_rounded,
            color: PachColors.primary,
            title: isMl ? 'സ്വീകരിക്കുന്ന മാലിന്യങ്ങൾ (വൃത്തിയുള്ളതും ഉണങ്ങിയതും)' : 'Accepted Clean & Dry Waste',
          ),
          const SizedBox(height: 8),
          ...accepted.map((item) => _GuideCard(
                title: item.$1,
                subtitle: item.$2,
                bg: PachColors.primarySoft,
                icon: Icons.recycling_rounded,
                iconColor: PachColors.primaryDark,
              )),
          const SizedBox(height: 16),
          _SectionTitle(
            icon: Icons.cancel_rounded,
            color: PachColors.alertText,
            title: isMl ? 'സ്വീകരിക്കാത്തവ / അപകടകരമായവ' : 'Not Accepted / Separate Disposal',
          ),
          const SizedBox(height: 8),
          ...rejected.map((item) => _GuideCard(
                title: item.$1,
                subtitle: item.$2,
                bg: PachColors.alertBg,
                icon: Icons.block_rounded,
                iconColor: PachColors.alertText,
              )),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  const _SectionTitle({required this.icon, required this.color, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color),
          ),
        ),
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color bg;
  final IconData icon;
  final Color iconColor;

  const _GuideCard({
    required this.title,
    required this.subtitle,
    required this.bg,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(fontSize: 12.5, color: PachColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
