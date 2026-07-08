import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/category.dart';
import '../models/child.dart';
import '../models/message.dart';
import '../models/review.dart';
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
    ageRange: '3-6 years',
    bio:
        'Passionate early childhood educator with 5+ years experience in '
        'play-based English learning. I create fun and engaging lessons '
        'tailored to your child\'s personality and pace, mixing songs, '
        'storytelling, and games so every session feels like playtime '
        'rather than a lesson.',
    reviews: [
      Review(
        reviewerName: 'Mom of Olivia (4)',
        rating: 5,
        comment:
            'Emily has been teaching Olivia for 8 months. Olivia loves the '
            'class and has improved so much!',
        timeLabel: '2 weeks ago',
      ),
      Review(
        reviewerName: 'Mom of Aiden (5)',
        rating: 4.8,
        comment:
            'Very patient and structured. Aiden looks forward to every '
            'session with Emily.',
        timeLabel: '1 month ago',
      ),
    ],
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
    ageRange: '4-6 years',
    bio:
        'Certified swim instructor focused on water confidence and safety '
        'for young beginners. Lessons are gentle, encouraging, and paced '
        'to each child so they build comfort in the water before moving '
        'on to strokes.',
    reviews: [
      Review(
        reviewerName: 'Mom of Kenzo (4)',
        rating: 5,
        comment:
            'Kenzo was scared of water and now swims across the pool '
            'confidently. Rachel is amazing with kids.',
        timeLabel: '3 days ago',
      ),
    ],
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
    ageRange: '3-5 years',
    bio:
        'Montessori-trained educator who builds independence through '
        'hands-on, child-led activities. Every session is designed around '
        'your child\'s current interests and developmental stage.',
    reviews: [
      Review(
        reviewerName: 'Mom of Sophie (3)',
        rating: 4.9,
        comment:
            'Lina is so calm and intentional with every activity. Sophie '
            'asks for her by name now!',
        timeLabel: '1 week ago',
      ),
    ],
  ),
];

DateTime _daysFromToday(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day).add(Duration(days: days));
}

/// Mutable so the Booking flow can append to it — stands in for a Supabase
/// `bookings` table read until that's wired up.
final List<Booking> userBookings = [
  Booking(
    teacher: recommendedTeachers[0],
    date: _daysFromToday(2),
    time: '10:00 AM',
    status: BookingStatus.confirmed,
  ),
  Booking(
    teacher: recommendedTeachers[1],
    date: _daysFromToday(4),
    time: '04:00 PM',
    status: BookingStatus.confirmed,
  ),
  Booking(
    teacher: recommendedTeachers[2],
    date: _daysFromToday(9),
    time: '10:00 AM',
    status: BookingStatus.pending,
  ),
  Booking(
    teacher: recommendedTeachers[0],
    date: _daysFromToday(-14),
    time: '10:00 AM',
    status: BookingStatus.completed,
  ),
  Booking(
    teacher: recommendedTeachers[1],
    date: _daysFromToday(-30),
    time: '04:00 PM',
    status: BookingStatus.completed,
  ),
];

final List<Conversation> conversations = [
  Conversation(
    name: 'Emily',
    initials: 'E',
    timeLabel: '10:30 AM',
    unreadCount: 1,
    messages: [
      ChatMessage(
        text: 'Hi! Just confirming our session this week.',
        isMe: true,
        time: 'Mon 6:12 PM',
      ),
      ChatMessage(
        text: "Yes, that works great! I'll bring some new picture books too.",
        isMe: false,
        time: 'Mon 6:20 PM',
      ),
      ChatMessage(
        text: 'See you tomorrow at 10 AM!',
        isMe: false,
        time: '10:30 AM',
      ),
    ],
  ),
  Conversation(
    name: 'Rachel',
    initials: 'R',
    timeLabel: 'Yesterday',
    messages: [
      ChatMessage(
        text: 'Thank you so much for today, she loved it!',
        isMe: true,
        time: 'Yesterday 5:02 PM',
      ),
      ChatMessage(
        text: 'Thank you! See you soon',
        isMe: false,
        time: 'Yesterday 5:10 PM',
      ),
    ],
  ),
  Conversation(
    name: 'Lina',
    initials: 'L',
    timeLabel: 'Yesterday',
    messages: [
      ChatMessage(
        text: 'How did Sophie do with the sorting activity?',
        isMe: true,
        time: 'Yesterday 3:40 PM',
      ),
      ChatMessage(
        text: 'She did wonderfully! Here is the homework for today.',
        isMe: false,
        time: 'Yesterday 4:00 PM',
      ),
    ],
  ),
  Conversation(
    name: 'LittleSteps Team',
    initials: 'LS',
    timeLabel: '2 days ago',
    messages: [
      ChatMessage(
        text: 'Your booking for May 22 is confirmed.',
        isMe: false,
        time: '2 days ago',
      ),
    ],
  ),
  Conversation(
    name: 'Sophie (Mom of Liam)',
    initials: 'S',
    timeLabel: '3 days ago',
    messages: [
      ChatMessage(
        text: 'Emily has been amazing with my son, highly recommend her!',
        isMe: false,
        time: '3 days ago',
      ),
      ChatMessage(
        text: 'Thank you for the recommendation!',
        isMe: true,
        time: '3 days ago',
      ),
    ],
  ),
];

const children = [
  Child(
    name: 'Mia',
    initials: 'M',
    ageYears: 3,
    birthYear: 2023,
    traits: ['Curious', 'Active', 'Social'],
    interestIcons: [
      Icons.pool_rounded,
      Icons.palette_rounded,
      Icons.music_note_rounded,
    ],
    classes: [
      ChildClassSchedule(
        subject: 'Swimming',
        schedule: 'Every Tue & Thu, 4:00 PM',
      ),
      ChildClassSchedule(
        subject: 'English Play',
        schedule: 'Every Sat, 10:00 AM',
      ),
    ],
  ),
  Child(name: 'Noah', initials: 'N', ageYears: 1, birthYear: 2025),
];
