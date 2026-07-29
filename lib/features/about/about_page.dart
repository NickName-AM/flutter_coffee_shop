import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';

/// App version shown on the About screen. Keep in step with pubspec.yaml.
const String appVersion = '1.0.0';

class AboutPage extends StatelessWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const AboutPage());

  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'About'),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 110),
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                      decoration: BoxDecoration(
                        color: AppPallete.ink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kaffe',
                            style: textTheme.headlineSmall!.copyWith(
                              color: AppPallete.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Version $appVersion',
                            style: textTheme.bodySmall!.copyWith(
                              color: AppPallete.mediumGrey,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 5,
                              horizontal: 11,
                            ),
                            decoration: BoxDecoration(
                              color: AppPallete.bgYellow,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Order ahead · Earn stars',
                              style: textTheme.labelSmall!.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppPallete.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionLabel('OUR STORY'),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppPallete.rewardsBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Kaffe started as one small counter and a stubborn '
                        'idea: a good cup, made properly, without the wait. '
                        'We roast in small batches, we know our regulars by '
                        'name, and we would rather pull one great shot than '
                        'a hundred rushed ones.\n\n'
                        '(Placeholder — swap this for the real shop story '
                        'before opening day.)',
                        style: textTheme.bodyMedium!.copyWith(
                          color: AppPallete.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionLabel('GET IN TOUCH'),
                    const _InfoCard(
                      rows: [
                        _InfoRow(
                          icon: Icons.place_outlined,
                          title: 'Kaffe Riverside',
                          subtitle: '12 Riverside Walk · open 7am – 7pm',
                        ),
                        _InfoRow(
                          icon: Icons.mail_outline_rounded,
                          title: 'hello@kaffe.shop',
                          subtitle: 'We reply within a day',
                        ),
                        _InfoRow(
                          icon: Icons.phone_outlined,
                          title: '+1 (555) 018-2231',
                          subtitle: 'Mon – Sat',
                          isLast: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _SectionLabel('MORE'),
                    const _InfoCard(
                      rows: [
                        _InfoRow(
                          icon: Icons.description_outlined,
                          title: 'Terms of service',
                        ),
                        _InfoRow(
                          icon: Icons.shield_outlined,
                          title: 'Privacy policy',
                        ),
                        _InfoRow(
                          icon: Icons.favorite_border_rounded,
                          title: 'Rate Kaffe',
                          isLast: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'Made with care in the shop.',
                        style: textTheme.bodySmall!.copyWith(
                          color: AppPallete.textMuted,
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
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          color: AppPallete.textMuted,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> rows;

  const _InfoCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppPallete.white,
        border: Border.all(color: AppPallete.hairline),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(children: rows),
    );
  }
}

/// Plain, non-functional row — no url_launcher, so tapping just explains.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isLast;

  const _InfoRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppNotice(
        context,
        'Ask us in store — we have not wired this up yet',
        icon: Icons.info_outline_rounded,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: AppPallete.hairline),
                ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppPallete.latteBeige,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: AppPallete.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall!.copyWith(
                        color: AppPallete.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppPallete.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
