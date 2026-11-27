import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class CampusLogo extends StatelessWidget {
  const CampusLogo({super.key, required this.size});
  final double size;
  @override
  Widget build(BuildContext c) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .15),
    decoration: BoxDecoration(
      color: Palette(c).blueBg,
      borderRadius: BorderRadius.circular(size * .23),
    ),
    child: Image.asset('assets/logo.png', fit: BoxFit.contain),
  );
}
