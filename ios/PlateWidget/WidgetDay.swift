import Foundation
import Security

/// One day as the iPhone widget shows it: the JSON that WidgetService writes
/// (lib/services/widget_service.dart).
///
/// The app and the widget exchange it through a small keychain group. An App
/// Group would do the same, but has to be registered with Apple first; the App
/// Store profiles already allow this.
struct WidgetDay: Codable, Equatable {
  struct Macro: Codable, Equatable {
    var eaten: Int
    var goal: Int
  }

  var day: String // 2026-12-25
  var net: Int
  var goal: Int
  var protein: Macro
  var carbs: Macro
  var fat: Macro

  /// The numbers for `date`: on any other day nothing has been logged yet.
  func on(_ date: Date) -> WidgetDay {
    let c = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
    let key = String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    guard key != day else { return self }
    return WidgetDay(
      day: key, net: 0, goal: goal,
      protein: .init(eaten: 0, goal: protein.goal),
      carbs: .init(eaten: 0, goal: carbs.goal),
      fat: .init(eaten: 0, goal: fat.goal))
  }
}

extension WidgetDay {
  private static let item: [CFString: Any] = [
    kSecClass: kSecClassGenericPassword,
    kSecAttrAccessGroup: "AZ999RDQ84.com.zibaentertainment.simplePlate.shared",
    kSecAttrService: "platesimple.widget",
    kSecAttrAccount: "day",
  ]

  /// `json` as the app wrote it; the widget is the one that reads it.
  static func save(_ json: String) -> OSStatus {
    let data = Data(json.utf8)
    let status = SecItemUpdate(item as CFDictionary, [kSecValueData: data] as CFDictionary)
    guard status == errSecItemNotFound else { return status }
    var new = item
    new[kSecValueData] = data
    // The lock screen widget reads it while the phone is locked.
    new[kSecAttrAccessible] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    return SecItemAdd(new as CFDictionary, nil)
  }

  enum Saved {
    case day(WidgetDay)
    /// The app has not been opened yet.
    case nothing
    /// The phone has been restarted and not unlocked since: the day is there,
    /// but nobody can read it yet.
    case locked
  }

  static func load() -> Saved {
    var query = item
    query[kSecReturnData] = true
    var found: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &found)
    if status == errSecInteractionNotAllowed { return .locked }
    guard status == errSecSuccess, let data = found as? Data,
      let day = try? JSONDecoder().decode(WidgetDay.self, from: data)
    else { return .nothing }
    return .day(day)
  }
}
