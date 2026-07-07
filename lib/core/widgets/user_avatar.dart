import 'package:chat_app/core/constants/app_assets.dart';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final double radius;
  final Widget? badge;

  const UserAvatar({
    super.key,
    required this.photoUrl,
    this.radius = 25,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: Colors.transparent,
      backgroundImage: (photoUrl == null || photoUrl!.isEmpty)
          ? const AssetImage(AppAssets.defaultAvatar) as ImageProvider
          : NetworkImage(photoUrl!),
    );

    if (badge == null) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(right: -1, bottom: -1, child: badge!),
      ],
    );
  }
}

class OnlineBadge extends StatelessWidget {
  const OnlineBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      width: 14,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        shape: BoxShape.circle,
        border: Border.all(
          width: 2,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
      ),
    );
  }
}
