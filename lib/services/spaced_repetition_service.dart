import '../domain/models/learning_models.dart';

/// SpacedRepetitionService implements the Leitner Box system
/// for scheduling review intervals based on correctness.
class SpacedRepetitionService {
  /// Map of box number to interval duration in days
  int getIntervalDays(int box) {
    switch (box) {
      case 1:
        return 1;
      case 2:
        return 3;
      case 3:
        return 7;
      case 4:
        return 14;
      case 5:
        return 30;
      default:
        return 1;
    }
  }

  /// Filters and returns items in the queue that are currently due for review
  List<ReviewItem> getDueItems(List<ReviewItem> queue) {
    final now = DateTime.now();
    return queue.where((item) {
      // Return true if the scheduled date has passed (or is today)
      return item.nextReviewDate.isBefore(now) ||
          item.nextReviewDate.year == now.year &&
              item.nextReviewDate.month == now.month &&
              item.nextReviewDate.day == now.day;
    }).toList();
  }

  /// Processes a review attempt and returns the updated ReviewItem
  ReviewItem recordAttempt(ReviewItem item, bool isCorrect) {
    final now = DateTime.now();
    int newBox;

    if (isCorrect) {
      // Move up to next box, capped at 5
      newBox = (item.box + 1).clamp(1, 5);
    } else {
      // Revert back to Box 1 on failure
      newBox = 1;
    }

    final intervalDays = getIntervalDays(newBox);
    final newNextReviewDate = now.add(Duration(days: intervalDays));

    return item.copyWith(
      box: newBox,
      nextReviewDate: newNextReviewDate,
      lastReviewedDate: now,
    );
  }

  /// Adds a new concept to the review queue if it doesn't already exist
  List<ReviewItem> addConceptToQueue(List<ReviewItem> currentQueue, String concept) {
    // Check if it already exists
    final exists = currentQueue.any((item) => item.concept == concept);
    if (exists) return currentQueue;

    final now = DateTime.now();
    final newItem = ReviewItem(
      concept: concept,
      box: 1,
      // Review is due in 1 day by default for new items
      nextReviewDate: now.add(const Duration(days: 1)),
      lastReviewedDate: now,
    );

    return List<ReviewItem>.from(currentQueue)..add(newItem);
  }
}
