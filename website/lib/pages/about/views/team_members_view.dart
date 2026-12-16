import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../../../core/models/team_member.dart';
import '../../../core/utils/app_constants.dart';
import '../components/team_member_card.dart';

class TeamMembersView extends StatelessComponent {
  final List<TeamMember>? members;
  final HomeHeading? heading;

  const TeamMembersView({this.members, this.heading});

  @override
  Component build(BuildContext context) {
    return section(
      classes: 'relative w-full max-w-7xl mx-auto px-6 sm:px-8 py-16 sm:py-24',
      [
        div(classes: 'max-w-3xl mb-14 sm:mb-16', [
          div(
            classes:
                'flex items-center gap-2 font-label-mono text-label-mono text-secondary uppercase tracking-widest mb-3',
            [
              span([.text('04')]),
              span(classes: 'w-8 h-[1px] bg-secondary/40', []),
              span([.text(_headingLabel(heading?.eyebrow, 'Engineers & Designers'))]),
            ],
          ),
          h2(classes: 'font-headline-lg text-headline-lg text-on-surface tracking-tight', [
            .text(' ${heading?.title ?? 'Small by design. Driven by craft.'} '),
          ]),
          p(classes: 'font-body-lg text-body-lg text-on-surface-variant mt-3', [
            .text(
              ' ${heading?.description ?? 'We keep the team lean so every project gets direct attention from experienced practitioners. No junior delegates, no outsourced accounts.'} ',
            ),
          ]),
        ]),
        div(
          classes: 'grid grid-cols-1 md:grid-cols-3 gap-8',
          members == null
              ? AppConstants.teamMembers
              : [
                  for (var index = 0; index < members!.length; index++)
                    TeamMemberCard(
                      name: members![index].name,
                      roleTag: members![index].roleTitle,
                      roleSubtitle: members![index].roleTitle,
                      bio: members![index].bio,
                      imageSrc: members![index].photo!.url,
                      imageAlt: 'Portrait of ${members![index].name}',
                      badgeColorClass: index.isEven ? 'text-secondary' : 'text-primary',
                      socialLinks: [
                        for (final link in members![index].links) (label: link.label, url: link.url),
                      ],
                    ),
                ],
        ),
      ],
    );
  }
}

String _headingLabel(String? value, String fallback) {
  if (value == null || value.trim().isEmpty) return fallback;
  final parts = value.split('·');
  return (parts.length > 1 ? parts.last : value).trim();
}
