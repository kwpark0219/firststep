import 'package:flutter/material.dart';

class ChildClassSchedule {
  const ChildClassSchedule({required this.subject, required this.schedule});

  final String subject;
  final String schedule;
}

class Child {
  const Child({
    required this.name,
    required this.initials,
    required this.ageYears,
    required this.birthYear,
    this.traits = const [],
    this.interestIcons = const [],
    this.classes = const [],
  });

  final String name;
  final String initials;
  final int ageYears;
  final int birthYear;
  final List<String> traits;
  final List<IconData> interestIcons;
  final List<ChildClassSchedule> classes;

  String get ageLabel {
    final years = ageYears == 1 ? 'year' : 'years';
    return '$ageYears $years old ($birthYear)';
  }
}
