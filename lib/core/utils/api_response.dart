import 'dart:async';
import 'package:blood_donor/common/ui/feedback.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Helper {
  static void handleError(dynamic e, String errorMessage) {
    final String message = switch (e) {
      final FirebaseException error => error.message ?? errorMessage,
      TimeoutException() => 'This is taking too long. Please try again.',
      final String text => text,
      _ => errorMessage,
    };
    AppSnack.error(message, title: 'Something went wrong');

    logError(e.toString());
  }
}
