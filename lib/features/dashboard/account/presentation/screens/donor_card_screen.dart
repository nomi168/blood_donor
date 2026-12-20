import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';

class DonorCardScreen extends StatelessWidget {
  const DonorCardScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        appBar: AppTopBar('Donor card'),
        body: SafeArea(
          child: EmptyView(
              title: 'Coming soon',
              message: 'Your donor card will be shown here.'),
        ),
      );
}
