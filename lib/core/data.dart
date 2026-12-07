import 'package:flutter/material.dart';

/// Everything personal lives here, so updating the site means editing one file.
class Profile {
  static const name = 'Mohammed Nashat';
  static const firstName = 'Mohammed';
  static const role = 'Flutter Developer';
  static const email = 'mnashat.dev@gmail.com';
  static const whatsapp = 'https://wa.me/201554547124';
  static const linkedin = 'https://www.linkedin.com/in/muhammednashat/';
  static const github = 'https://github.com/muhammednashat';
  static const gazzerPlay =
      'https://play.google.com/store/apps/details?id=com.refilex.gazzer.user';
  static const cv = 'cv.pdf';
  static const location = 'Cairo, Egypt';
}

const heroPhrases = <String>[
  'I build Flutter apps that ship.',
  'Clean Architecture. Bloc. Riverpod.',
  'From idea to App Store & Google Play.',
  '10K+ downloads and counting.',
];

class Stat {
  const Stat(this.value, this.decimals, this.suffix, this.label, this.icon);
  final double value;
  final int decimals;
  final String suffix;
  final String label;
  final IconData icon;
}

const stats = <Stat>[
  Stat(10, 0, 'K+', 'Downloads on Google Play', Icons.download_rounded),
  Stat(4.6, 1, '', 'Store rating', Icons.star_rounded),
  Stat(35, 0, '%', 'Fewer reported issues', Icons.bug_report_rounded),
  Stat(30, 0, '%', 'Faster user experience', Icons.bolt_rounded),
];

class ProjectLink {
  const ProjectLink(this.label, this.url, this.icon);
  final String label;
  final String url;
  final IconData icon;
}

class Project {
  const Project({
    required this.name,
    required this.tagline,
    required this.icon,
    required this.highlights,
    required this.stack,
    required this.links,
    this.badge,
  });

  final String name;
  final String tagline;
  final IconData icon;
  final List<String> highlights;
  final List<String> stack;
  final List<ProjectLink> links;
  final String? badge;
}

const projects = <Project>[
  Project(
    name: 'Gazzer',
    tagline: 'Food & grocery delivery — live on Google Play',
    icon: Icons.delivery_dining_rounded,
    badge: '10K+ downloads · 4.6 rating',
    highlights: [
      'Three production apps: Customer, Vendor and Delivery',
      '35% fewer reported issues after refactoring',
      '~30% faster screens and loading times',
    ],
    stack: ['Flutter', 'Clean Architecture', 'REST', 'Play Store', 'App Store'],
    links: [
      ProjectLink('Google Play', Profile.gazzerPlay, Icons.play_arrow_rounded),
    ],
  ),
  Project(
    name: 'Carz',
    tagline: 'Car rental platform — built end to end',
    icon: Icons.directions_car_filled_rounded,
    badge: 'Flutter + Django',
    highlights: [
      'Real-time rental flows and booking history',
      'Maps, geocoding and distance tracking',
      'Light/dark themes with full localization',
    ],
    stack: ['Riverpod', 'GraphQL', 'Hive', 'Django', 'go_router', 'flutter_map'],
    links: [
      ProjectLink('GitHub', 'https://github.com/muhammednashat/carz_app',
          Icons.code_rounded),
    ],
  ),
  Project(
    name: 'Shopping App',
    tagline: 'E-commerce app with its own Node.js backend',
    icon: Icons.shopping_bag_rounded,
    badge: 'Full-stack',
    highlights: [
      'Auth, product catalog and cart management',
      'Offline cart syncing with Hive',
      'REST APIs with Node.js, Express and MongoDB',
    ],
    stack: ['Provider', 'Hive', 'Node.js', 'Express', 'MongoDB'],
    links: [
      ProjectLink('GitHub',
          'https://github.com/muhammednashat/flutter_shopping_app',
          Icons.code_rounded),
    ],
  ),
];

class SkillBranch {
  const SkillBranch(this.name, this.items);
  final String name;
  final List<String> items;
}

const skillTree = <SkillBranch>[
  SkillBranch('mobile', ['Flutter', 'Dart', 'Kotlin', 'Android']),
  SkillBranch('state', ['Bloc', 'Cubit', 'Riverpod', 'Provider']),
  SkillBranch('data', ['REST', 'GraphQL', 'Firebase', 'Hive', 'SQLite']),
  SkillBranch('backend', ['Node.js', 'Express', 'Django', 'MongoDB']),
  SkillBranch('craft', ['Clean Architecture', 'SOLID', 'CI/CD', 'Code Review']),
];
