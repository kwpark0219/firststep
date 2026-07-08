-- Seed data for public reference/listing tables — run once after schema.sql.
-- Mirrors lib/data/fake_data.dart so the app can switch from fake data to
-- real Supabase queries without the content changing.
-- Does NOT seed children/bookings/conversations — those are per-user and
-- get created through the app once someone signs up.

insert into public.categories (name, icon_name, sort_order) values
  ('Swimming', 'pool', 0),
  ('English', 'menu_book', 1),
  ('Art', 'palette', 2),
  ('Music', 'music_note', 3),
  ('Ballet', 'sports_gymnastics', 4),
  ('Sports', 'sports_soccer', 5),
  ('Montessori', 'extension', 6),
  ('Gym', 'fitness_center', 7),
  ('Development', 'psychology', 8),
  ('Therapy', 'favorite', 9);

with new_teachers as (
  insert into public.teachers
    (name, initials, subject, category_id, location_type, distance_label, price_per_session, rating, review_count, age_range, bio, verified)
  select
    t.name, t.initials, t.subject, c.id, t.location_type, t.distance_label, t.price_per_session, t.rating, t.review_count, t.age_range, t.bio, true
  from (values
    ('Emily', 'E', 'English Play', 'English', 'home_visit', '5 mins away', 250000, 4.9, 128, '3-6 years',
      'Passionate early childhood educator with 5+ years experience in play-based English learning. I create fun and engaging lessons tailored to your child''s personality and pace, mixing songs, storytelling, and games so every session feels like playtime rather than a lesson.'),
    ('Rachel', 'R', 'Swimming', 'Swimming', 'home_visit', '10 mins away', 250000, 4.9, 96, '4-6 years',
      'Certified swim instructor focused on water confidence and safety for young beginners. Lessons are gentle, encouraging, and paced to each child so they build comfort in the water before moving on to strokes.'),
    ('Lina', 'L', 'Montessori Play', 'Montessori', 'home_visit', '15 mins away', 220000, 4.8, 74, '3-5 years',
      'Montessori-trained educator who builds independence through hands-on, child-led activities. Every session is designed around your child''s current interests and developmental stage.')
  ) as t(name, initials, subject, category_name, location_type, distance_label, price_per_session, rating, review_count, age_range, bio)
  join public.categories c on c.name = t.category_name
  returning id, name
)
insert into public.reviews (teacher_id, reviewer_name, rating, comment, created_at)
select nt.id, r.reviewer_name, r.rating, r.comment, now() - r.age
from new_teachers nt
join (values
  ('Emily', 'Mom of Olivia (4)', 5.0, 'Emily has been teaching Olivia for 8 months. Olivia loves the class and has improved so much!', interval '2 weeks'),
  ('Emily', 'Mom of Aiden (5)', 4.8, 'Very patient and structured. Aiden looks forward to every session with Emily.', interval '1 month'),
  ('Rachel', 'Mom of Kenzo (4)', 5.0, 'Kenzo was scared of water and now swims across the pool confidently. Rachel is amazing with kids.', interval '3 days'),
  ('Lina', 'Mom of Sophie (3)', 4.9, 'Lina is so calm and intentional with every activity. Sophie asks for her by name now!', interval '1 week')
) as r(teacher_name, reviewer_name, rating, comment, age) on r.teacher_name = nt.name;
