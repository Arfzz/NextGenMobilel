import 'package:flutter/material.dart';

/// User profile + statistics card — pixel-perfect Figma match.
/// Uses Stack + Positioned for exact placement within 362×124.
class UserProfileCard extends StatelessWidget {
  const UserProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final scale = screenW / 402;

    return Center(
      child: SizedBox(
        width: 362 * scale,
        height: 124 * scale,
        child: Stack(
          children: [
            // ── Background card ──
            Positioned.fill(
              child: Container(
                decoration: ShapeDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment(0.50, -0.00),
                    end: Alignment(0.50, 1.00),
                    colors: [Colors.white, Color(0xFFF0FCFF)],
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16 * scale),
                  ),
                  shadows: [
                    BoxShadow(
                      color: const Color(0x26000000),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),

            // ── Avatar (left:16, top:16, 48×48) ──
            Positioned(
              left: 16 * scale,
              top: 16 * scale,
              child: Container(
                width: 48 * scale,
                height: 48 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade300,
                ),
                child: ClipOval(
                  child: Icon(
                    Icons.person,
                    size: 30 * scale,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // ── Name (left:72, top:23) ──
            Positioned(
              left: 72 * scale,
              top: 23 * scale,
              child: Text(
                'Arief Adhitya Ramadhan',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 12 * scale,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // ── University (left:72, top:41) ──
            Positioned(
              left: 72 * scale,
              top: 41 * scale,
              child: Text(
                'IPB University',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: 10 * scale,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            // ── Progress stat (left:242, top:16) ──
            Positioned(
              left: 242 * scale,
              top: 16 * scale,
              child: SizedBox(
                width: 52 * scale,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        'Progress',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.50),
                          fontSize: 8 * scale,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        '75%',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16 * scale,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'fase dilewati',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.50),
                          fontSize: 8 * scale,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Ditutup stat (left:306, top:16) ──
            Positioned(
              left: 306 * scale,
              top: 16 * scale,
              child: SizedBox(
                width: 40 * scale,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        'Ditutup',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.50),
                          fontSize: 8 * scale,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        '24',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16 * scale,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'hari lagi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.50),
                          fontSize: 8 * scale,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── "Progress Penugasan" label (left:16, top:73) ──
            Positioned(
              left: 16 * scale,
              top: 73 * scale,
              child: Text(
                'Progress Penugasan',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: 8 * scale,
                  fontFamily: 'Poppins',
                ),
              ),
            ),

            // ── "6/10" count (left:203, top:73) ──
            Positioned(
              left: 203 * scale,
              top: 73 * scale,
              child: Text(
                '6/10',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: 8 * scale,
                  fontFamily: 'Poppins',
                ),
              ),
            ),

            // ── Progress bar bg (left:16, top:89, 205×9) ──
            Positioned(
              left: 16 * scale,
              top: 89 * scale,
              child: Container(
                width: 205 * scale,
                height: 9 * scale,
                decoration: ShapeDecoration(
                  color: const Color(0xFF132440),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8 * scale),
                  ),
                ),
              ),
            ),

            // ── Progress bar fill (left:16, top:89, 128×9) ──
            Positioned(
              left: 16 * scale,
              top: 89 * scale,
              child: Container(
                width: 128 * scale,
                height: 9 * scale,
                decoration: ShapeDecoration(
                  color: const Color(0xFFF2BC45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8 * scale),
                      bottomLeft: Radius.circular(8 * scale),
                    ),
                  ),
                ),
              ),
            ),

            // ── Gold legend dot (left:16, top:104) ──
            Positioned(
              left: 16 * scale,
              top: 104 * scale,
              child: Container(
                width: 6 * scale,
                height: 6 * scale,
                decoration: ShapeDecoration(
                  color: const Color(0xFFF2BC45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(1 * scale),
                  ),
                ),
              ),
            ),

            // ── "Selesai" (left:25, top:102) ──
            Positioned(
              left: 25 * scale,
              top: 102 * scale,
              child: Text(
                'Selesai',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: 6 * scale,
                  fontFamily: 'Poppins',
                ),
              ),
            ),

            // ── Dark legend dot (left:57, top:104) ──
            Positioned(
              left: 57 * scale,
              top: 104 * scale,
              child: Container(
                width: 6 * scale,
                height: 6 * scale,
                decoration: ShapeDecoration(
                  color: const Color(0xFF132440),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(1 * scale),
                  ),
                ),
              ),
            ),

            // ── "Belum selesai" (left:66, top:102) ──
            Positioned(
              left: 66 * scale,
              top: 102 * scale,
              child: Text(
                'Belum selesai',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.50),
                  fontSize: 6 * scale,
                  fontFamily: 'Poppins',
                ),
              ),
            ),

            // ── Beasiswa dibuka (left:262, top:71) ──
            Positioned(
              left: 262 * scale,
              top: 71 * scale,
              child: SizedBox(
                width: 68 * scale,
                child: Column(
                  children: [
                    Text(
                      'Beasiswa dibuka',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: 8 * scale,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Text(
                      '10',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16 * scale,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
