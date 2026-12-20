import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';

class RewardPointsScreen extends StatelessWidget {
  const RewardPointsScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        appBar: AppTopBar('Reward points'),
        body: SafeArea(
          child: EmptyView(
              title: 'Coming soon',
              message: 'You will earn points here for every donation.'),
        ),
      );
}
