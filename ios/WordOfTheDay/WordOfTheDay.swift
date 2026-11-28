import SwiftUI
import WidgetKit

// The Flutter app writes these into the shared App Group through home_widget
// (lib/services/services/home_widget_service.dart). Keep the two in sync.
private let appGroupId = "group.com.wml.vocabhub"

struct WordEntry: TimelineEntry {
  let date: Date
  let word: String
  let meaning: String
  let synonyms: [String]
  let example: String
  let wordDate: Date?

  var isEmpty: Bool { word.isEmpty }

  static let placeholder = WordEntry(
    date: Date(),
    word: "Insular",
    meaning: "Ignorant of or uninterested in cultures, ideas, or peoples outside one's own experience.",
    synonyms: ["parochial", "provincial", "narrow-minded"],
    example: "A tight-knit, insular community wary of outsiders.",
    wordDate: Date()
  )

  static func load() -> WordEntry {
    let defaults = UserDefaults(suiteName: appGroupId)
    // Collapse stray line breaks/spaces from the database; the widget wraps text itself.
    func value(_ key: String) -> String {
      (defaults?.string(forKey: key) ?? "")
        .split(whereSeparator: { $0.isWhitespace })
        .joined(separator: " ")
    }
    let synonyms = value("wod_synonyms")
      .split(separator: "|")
      .map { $0.trimmingCharacters(in: .whitespaces) }
      .filter { !$0.isEmpty }
    return WordEntry(
      date: Date(),
      word: value("wod_word"),
      meaning: value("wod_meaning"),
      synonyms: Array(synonyms.prefix(3)),
      example: value("wod_example"),
      wordDate: parseDartDate(value("wod_date"))
    )
  }

  /// Dart's toIso8601String() on a local DateTime, e.g. 2026-11-28T09:15:00.000
  private static func parseDartDate(_ s: String) -> Date? {
    guard s.count >= 19 else { return nil }
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
    return f.date(from: String(s.prefix(19)))
  }
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> WordEntry { .placeholder }

  func getSnapshot(in context: Context, completion: @escaping (WordEntry) -> Void) {
    let entry = WordEntry.load()
    // The widget gallery shows a sample until the app has saved a word.
    completion(context.isPreview && entry.isEmpty ? .placeholder : entry)
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<WordEntry>) -> Void) {
    // The app reloads the timeline whenever it gets a new word; the midnight
    // refresh just picks up anything it saved in the background.
    let midnight = Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400))
    completion(Timeline(entries: [WordEntry.load()], policy: .after(midnight)))
  }
}

// MARK: - Views

private enum Palette {
  static let top = Color(red: 0x2E / 255, green: 0x7D / 255, blue: 0x5B / 255)
  static let bottom = Color(red: 0x14 / 255, green: 0x38 / 255, blue: 0x2A / 255)
  static let gradient = LinearGradient(colors: [top, bottom], startPoint: .topLeading, endPoint: .bottomTrailing)
}

private extension WordEntry {
  var displayWord: String { isEmpty ? "VOCABHUB" : word.uppercased() }
  var displayMeaning: String { isEmpty ? "Open the app to get today's word." : meaning }
  var displayDate: String {
    guard let wordDate else { return "" }
    let f = DateFormatter()
    f.setLocalizedDateFormatFromTemplate("EEEMMMd")
    return f.string(from: wordDate)
  }
}

private struct WidgetLabel: View {
  let text: String
  var body: some View {
    Text(text)
      .font(.system(size: 11, weight: .bold, design: .rounded))
      .tracking(1.6)
      .foregroundStyle(.white.opacity(0.75))
  }
}

private struct WordText: View {
  let text: String
  let size: CGFloat
  var body: some View {
    Text(text)
      .font(.system(size: size, weight: .bold, design: .rounded))
      .foregroundStyle(.white)
      .lineLimit(1)
      .minimumScaleFactor(0.55)
  }
}

private struct SmallView: View {
  let entry: WordEntry
  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      WidgetLabel(text: "TODAY")
      WordText(text: entry.displayWord, size: 22)
      Text(entry.displayMeaning)
        .font(.system(size: 12, design: .rounded))
        .foregroundStyle(.white.opacity(0.85))
        .lineLimit(3)
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

private struct MediumView: View {
  let entry: WordEntry
  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        WidgetLabel(text: "WORD OF THE DAY")
        Spacer()
        Text(entry.displayDate)
          .font(.system(size: 11, weight: .medium, design: .rounded))
          .foregroundStyle(.white.opacity(0.65))
      }
      WordText(text: entry.displayWord, size: 28)
        .padding(.top, 2)
      Text(entry.displayMeaning)
        .font(.system(size: 13, design: .rounded))
        .foregroundStyle(.white.opacity(0.85))
        .lineLimit(2)
      Spacer(minLength: 0)
    }
  }
}

private struct LargeView: View {
  let entry: WordEntry
  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        WidgetLabel(text: "WORD OF THE DAY")
        Spacer()
        Image(systemName: "arrow.up.right")
          .font(.system(size: 14, weight: .semibold))
          .foregroundStyle(.white.opacity(0.75))
      }
      WordText(text: entry.displayWord, size: 32)
        .padding(.top, 4)
      Text(entry.displayMeaning)
        .font(.system(size: 14, design: .rounded))
        .foregroundStyle(.white.opacity(0.85))
        .lineLimit(4)
      if !entry.synonyms.isEmpty {
        HStack(spacing: 6) {
          ForEach(entry.synonyms, id: \.self) { synonym in
            Text(synonym)
              .font(.system(size: 12, weight: .medium, design: .rounded))
              .foregroundStyle(.white)
              .lineLimit(1)
              .padding(.horizontal, 10)
              .padding(.vertical, 4)
              .background(Capsule().fill(.white.opacity(0.15)))
          }
        }
        .padding(.top, 4)
      }
      if !entry.example.isEmpty {
        Text("\u{201C}\(entry.example)\u{201D}")
          .font(.system(size: 13, design: .rounded))
          .italic()
          .foregroundStyle(.white.opacity(0.75))
          .lineLimit(3)
          .padding(.top, 4)
      }
      Spacer(minLength: 0)
      Text(entry.displayDate)
        .font(.system(size: 11, weight: .medium, design: .rounded))
        .foregroundStyle(.white.opacity(0.65))
    }
  }
}

/// Lock screen: iOS tints it, so no colours of our own.
private struct RectangularView: View {
  let entry: WordEntry
  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      Text(entry.isEmpty ? "VocabHub" : entry.word.capitalized)
        .font(.system(size: 15, weight: .bold, design: .rounded))
        .widgetAccentable()
        .lineLimit(1)
      Text(entry.displayMeaning)
        .font(.system(size: 13, design: .rounded))
        .lineLimit(2)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

struct WordOfTheDayView: View {
  @Environment(\.widgetFamily) private var family
  let entry: WordEntry

  var body: some View {
    switch family {
    case .accessoryRectangular:
      RectangularView(entry: entry)
        .widgetBackground(Color.clear, padded: false)
    case .systemSmall:
      SmallView(entry: entry).homeScreenStyle()
    case .systemLarge:
      LargeView(entry: entry).homeScreenStyle()
    default:
      MediumView(entry: entry).homeScreenStyle()
    }
  }
}

private extension View {
  func homeScreenStyle() -> some View {
    environment(\.colorScheme, .dark).widgetBackground(Palette.gradient)
  }

  /// iOS 17 requires containerBackground; earlier versions draw it behind.
  @ViewBuilder
  func widgetBackground<S: ShapeStyle>(_ style: S, padded: Bool = true) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(style, for: .widget)
    } else if padded {
      padding().background(Rectangle().fill(style))
    } else {
      self
    }
  }
}

// MARK: - Widget

struct WordOfTheDay: Widget {
  // Must match HomeWidgetService.iOSWidgetName.
  let kind = "WordOfTheDay"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: Provider()) { entry in
      WordOfTheDayView(entry: entry)
    }
    .configurationDisplayName("Word of the Day")
    .description("Today's word, its meaning and an example.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
  }
}

@main
struct WordOfTheDayBundle: WidgetBundle {
  var body: some Widget {
    WordOfTheDay()
  }
}
