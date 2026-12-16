import 'package:material_ui/material_ui.dart';

import 'pawmate_theme.dart';

const _dogPhotos = {'milo': 'assets/images/milo.png', 'nala': 'assets/images/nala.png'};
const _personPhotos = {'lea': 'assets/images/lea.png', 'maya': 'assets/images/maya.png'};

/// (background, fur, ear/patch) per vector breed.
const _breedPalette = <String, (Color, Color, Color)>{
  'corgi': (PawMateColors.peachBg, Color(0xFFE39A4F), Color(0xFFB8692A)),
  'golden': (PawMateColors.sunshineBg, Color(0xFFE5B35A), Color(0xFFC08A35)),
  'collie': (PawMateColors.iceMintBg, Color(0xFF2B2B2B), Color(0xFFFFFFFF)),
  'dachshund': (PawMateColors.peachBg, Color(0xFF8B4A24), Color(0xFF5E2F14)),
  'husky': (PawMateColors.skySoft, Color(0xFF9AA7B4), Color(0xFF55606B)),
  'poodle': (PawMateColors.lavenderBg, Color(0xFFF1E4D3), Color(0xFFD9C3A6)),
};

/// Keys a dog form can offer for its photo picker.
const kDogPhotoKeys = ['milo', 'nala', 'corgi', 'golden', 'collie', 'dachshund', 'husky', 'poodle'];

/// Dog photo: bundled PNG for Milo/Nala, vector illustration for other breed keys.
class PawMateDogImage extends StatelessWidget {
  const PawMateDogImage({
    super.key,
    required this.photoKey,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });
  final String photoKey;
  final BoxFit fit;
  final double? width, height;

  @override
  Widget build(BuildContext context) {
    final asset = _dogPhotos[photoKey];
    if (asset != null) {
      return Image.asset(asset, fit: fit, width: width, height: height);
    }
    final p = _breedPalette[photoKey] ?? _breedPalette['golden']!;
    return SizedBox(
      width: width,
      height: height,
      child: ColoredBox(
        color: p.$1,
        child: CustomPaint(
          painter: _DogFacePainter(p.$2, p.$3, floppy: photoKey != 'husky' && photoKey != 'corgi'),
        ),
      ),
    );
  }
}

class _DogFacePainter extends CustomPainter {
  _DogFacePainter(this.fur, this.ear, {required this.floppy});
  final Color fur, ear;
  final bool floppy;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide * .8;
    final c = size.center(Offset.zero);
    final ink = Paint()..color = PawMateColors.navyInk;
    for (final dx in [-1.0, 1.0]) {
      final path = Path();
      if (floppy) {
        path.addOval(Rect.fromCenter(center: c + Offset(dx * s * .36, s * .02), width: s * .26, height: s * .5));
      } else {
        path
          ..moveTo(c.dx + dx * s * .18, c.dy - s * .22)
          ..lineTo(c.dx + dx * s * .38, c.dy - s * .48)
          ..lineTo(c.dx + dx * s * .42, c.dy - s * .08)
          ..close();
      }
      canvas.drawPath(path, Paint()..color = ear);
    }
    canvas.drawOval(Rect.fromCenter(center: c, width: s * .66, height: s * .7), Paint()..color = fur);
    canvas.drawOval(
      Rect.fromCenter(center: c + Offset(0, s * .16), width: s * .36, height: s * .26),
      Paint()..color = Colors.white.withValues(alpha: .85),
    );
    for (final dx in [-1.0, 1.0]) {
      canvas.drawCircle(c + Offset(dx * s * .13, -s * .06), s * .045, ink);
    }
    canvas.drawOval(Rect.fromCenter(center: c + Offset(0, s * .1), width: s * .12, height: s * .08), ink);
  }

  @override
  bool shouldRepaint(_DogFacePainter old) => old.fur != fur || old.ear != ear || old.floppy != floppy;
}

const _avatarTints = <String, (Color, Color)>{
  'jonas': (PawMateColors.iceMintBg, PawMateColors.iceMintInk),
  'clara': (PawMateColors.peachBg, PawMateColors.peachInk),
  'sky': (PawMateColors.skySoft, PawMateColors.oceanPrimary),
  'lavender': (PawMateColors.lavenderBg, PawMateColors.lavenderInk),
  'sunshine': (PawMateColors.sunshineBg, PawMateColors.sunshineInk),
  'emerald': (PawMateColors.emeraldBg, PawMateColors.emeraldInk),
};

/// Person avatar: bundled PNG for Lea/Maya, tinted initials badge otherwise.
class PawMatePersonAvatar extends StatelessWidget {
  const PawMatePersonAvatar({super.key, required this.photoKey, required this.initials, this.radius = 24});
  final String photoKey, initials;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final asset = _personPhotos[photoKey];
    if (asset != null) {
      return CircleAvatar(radius: radius, backgroundImage: AssetImage(asset));
    }
    final t = _avatarTints[photoKey] ?? _avatarTints['sky']!;
    return CircleAvatar(
      radius: radius,
      backgroundColor: t.$1,
      child: Text(initials, style: TextStyle(color: t.$2, fontWeight: FontWeight.w800, fontSize: radius * .7)),
    );
  }
}

class HostDogIllustration extends StatelessWidget {
  const HostDogIllustration({super.key, this.height = 160});
  final double height;
  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/images/host_dog_illustration.png', height: height, fit: BoxFit.contain);
}
