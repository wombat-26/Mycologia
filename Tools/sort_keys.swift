// Reads one key per line (JSON-escaped strings) and prints them in the order Xcode uses
// for String Catalogs (Foundation's localizedCompare).
import Foundation
var keys: [String] = []
while let line = readLine(strippingNewline: true) { keys.append(line) }
for k in keys.sorted(by: { $0.localizedCompare($1) == .orderedAscending }) { print(k) }
