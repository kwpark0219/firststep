import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/teacher.dart';

/// Fake data standing in for Supabase until the backend is wired up
/// (see CLAUDE.md — screens are built with placeholder data first).
const currentParentName = 'Soo Ah';

const categories = [
  Category(name: 'Swimming', icon: Icons.pool_rounded),
  Category(name: 'English', icon: Icons.menu_book_rounded),
  Category(name: 'Art', icon: Icons.palette_rounded),
  Category(name: 'Music', icon: Icons.music_note_rounded),
  Category(name: 'Ballet', icon: Icons.sports_gymnastics_rounded),
  Category(name: 'Sports', icon: Icons.sports_soccer_rounded),
  Category(name: 'Montessori', icon: Icons.extension_rounded),
  Category(name: 'Gym', icon: Icons.fitness_center_rounded),
  Category(name: 'Development', icon: Icons.psychology_rounded),
  Category(name: 'Therapy', icon: Icons.favorite_rounded),
];

const recommendedTeachers = [
  Teacher(
    name: 'Emily',
    initials: 'E',
    subject: 'English Play',
    locationType: LocationType.homeVisit,
    distanceLabel: '5 mins away',
    pricePerSession: 250000,
    rating: 4.9,
    reviewCount: 128,
  ),
  Teacher(
    name: 'Rachel',
    initials: 'R',
    subject: 'Swimming',
    locationType: LocationType.homeVisit,
    distanceLabel: '10 mins away',
    pricePerSession: 250000,
    rating: 4.9,
    reviewCount: 96,
  ),
  Teacher(
    name: 'Lina',
    initials: 'L',
    subject: 'Montessori Play',
    locationType: LocationType.homeVisit,
    distanceLabel: '15 mins away',
    pricePerSession: 220000,
    rating: 4.8,
    reviewCount: 74,
  ),
];
