import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';

/// A profile photo on its own page, pinch to zoom.
class HeroScreen extends StatelessWidget {
  final String image;
  final String name;
  const HeroScreen({super.key, required this.image, this.name = ''});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(name),
      body: SafeArea(
        child: Center(
          child: InteractiveViewer(
            child: Hero(
              tag: 'profile-image',
              child: DropAvatar(
                url: image,
                name: name,
                size: MediaQuery.sizeOf(context).shortestSide - 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
