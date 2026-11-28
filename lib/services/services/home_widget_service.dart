import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:vocabhub/models/word.dart';

/// Pushes the word of the day to the native home screen widgets.
///
/// The widgets can't run Flutter, so the app writes plain strings into storage
/// shared with them (an App Group on iOS, SharedPreferences on Android) and
/// asks the OS to redraw. The widgets show whatever word the app last saw.
class HomeWidgetService {
  HomeWidgetService._();

  /// Must match the App Group in Runner.entitlements and WordOfTheDay.entitlements.
  static const appGroupId = 'group.com.wml.vocabhub';

  /// iOS widget `kind` (ios/WordOfTheDay/WordOfTheDay.swift).
  static const iOSWidgetName = 'WordOfTheDay';

  /// Android AppWidgetProvider (android/.../WordOfTheDayWidgetProvider.kt).
  static const androidWidgetName = 'com.vocabhub.app.WordOfTheDayWidgetProvider';

  // Keys read by the native widgets.
  static const kWord = 'wod_word';
  static const kMeaning = 'wod_meaning';
  static const kSynonyms = 'wod_synonyms';
  static const kExample = 'wod_example';
  static const kDate = 'wod_date';

  /// Stored words can contain stray line breaks; widgets lay text out themselves.
  static String _clean(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

  static bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  static Future<void> updateWordOfTheDay(Word word) async {
    if (!_isSupported || word.word.trim().isEmpty) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      final synonyms = (word.synonyms ?? const <String>[])
          .map(_clean)
          .where((s) => s.isNotEmpty)
          .take(3)
          .join('|');
      final example = (word.examples ?? const <String>[])
          .map(_clean)
          .firstWhere((e) => e.isNotEmpty, orElse: () => '');
      final date = (word.created_at ?? DateTime.now()).toLocal();
      await Future.wait([
        HomeWidget.saveWidgetData<String>(kWord, _clean(word.word)),
        HomeWidget.saveWidgetData<String>(kMeaning, _clean(word.meaning)),
        HomeWidget.saveWidgetData<String>(kSynonyms, synonyms),
        HomeWidget.saveWidgetData<String>(kExample, example),
        HomeWidget.saveWidgetData<String>(kDate, date.toIso8601String()),
      ]);
      await HomeWidget.updateWidget(
        iOSName: iOSWidgetName,
        qualifiedAndroidName: androidWidgetName,
      );
    } catch (e) {
      // A widget refresh must never break loading the word of the day.
      debugPrint('HomeWidgetService: failed to update widget: $e');
    }
  }
}
