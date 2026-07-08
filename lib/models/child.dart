import 'package:flutter/material.dart';

import 'category.dart';

class ChildClassSchedule {
  const ChildClassSchedule({required this.subject, required this.schedule});

  factory ChildClassSchedule.fromJson(Map<String, dynamic> json) {
    return ChildClassSchedule(
      subject: json['subject'] as String,
      schedule: json['schedule'] as String,
    );
  }

  final String subject;
  final String schedule;
}

class Child {
  const Child({
    required this.id,
    required this.name,
    required this.initials,
    required this.birthYear,
    this.traits = const [],
    this.interests = const [],
    this.classes = const [],
  });

  factory Child.fromJson(Map<String, dynamic> json) {
    final classesJson = json['child_classes'] as List<dynamic>? ?? const [];
    return Child(
      id: json['id'] as String,
      name: json['name'] as String,
      initials: json['initials'] as String,
      birthYear: json['birth_year'] as int,
      traits: (json['traits'] as List<dynamic>? ?? const []).cast<String>(),
      interests: (json['interests'] as List<dynamic>? ?? const [])
          .cast<String>(),
      classes: classesJson
          .map((c) => ChildClassSchedule.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final String name;
  final String initials;
  final int birthYear;
  final List<String> traits;
  final List<String> interests;
  final List<ChildClassSchedule> classes;

  List<IconData> get interestIcons => interests.map(iconForName).toList();

  int get ageYears => DateTime.now().year - birthYear;

  String get ageLabel {
    final years = ageYears == 1 ? 'year' : 'years';
    return '$ageYears $years old ($birthYear)';
  }
}
