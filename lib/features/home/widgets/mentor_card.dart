import 'package:flutter/material.dart';

/// Mentor card for "Mentor NextGen" horizontal scroll.
/// Shows avatar placeholder, name, title, and star rating.
class MentorCard extends StatelessWidget {
  final String name;
  final String title;
  final int stars;

  const MentorCard({
    super.key,
    required this.name,
    required this.title,
    this.stars = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 131,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF132440).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar placeholder with gold ring
        Container(
  width: 48,
  height: 48,
  padding: const EdgeInsets.all(2), // 🔥 ini kunci biar ring rapi
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    border: Border.all(
      color: const Color(0xFFF2BC45),
      width: 1.5,
    ),
  ),
  child: CircleAvatar(
    backgroundColor: const Color(0xFFE0E0E0),
    child: const Icon(
      Icons.person,
      size: 32, // 🔥 proporsional
      color: Color(0xFF9E9E9E),
    ),
  ),
),
          const SizedBox(height: 8),
          // Name
          Text(
            name,
            style: const TextStyle(
              fontSize: 10,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              color: Color(0xFF132440),
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 8,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              color: Color(0xFF016178),
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Star rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => Icon(
                i < stars ? Icons.star : Icons.star_border,
                size: 9,
                color: const Color(0xFFF2BC45),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
