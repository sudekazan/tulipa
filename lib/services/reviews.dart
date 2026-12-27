import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

/// Asks for a rating in the store.
abstract interface class Reviews {
  /// The phone decides whether its question really appears.
  Future<void> ask();
}

class StoreReviews implements Reviews {
  const StoreReviews();

  @override
  Future<void> ask() async {
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) await review.requestReview();
    } catch (error) {
      debugPrint('Could not ask for a review: $error');
    }
  }
}
