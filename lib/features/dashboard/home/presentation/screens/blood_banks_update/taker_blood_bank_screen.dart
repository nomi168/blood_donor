import 'package:blood_donor/common/ui/ui.dart';
import 'package:flutter/material.dart';

class TakerBloodBankScreen extends StatelessWidget {
  const TakerBloodBankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Blood banks'),
      body: EmptyView(
        title: 'Coming soon',
        message:
            'You will be able to ask blood banks for blood here. Until then, post a request and donors near you will be told.',
        actionLabel: 'Back to home',
        onAction: () => Navigator.pop(context),
      ),
    );
  }
}
