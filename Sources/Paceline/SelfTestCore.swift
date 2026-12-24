import Foundation
import PacelineCore

extension SelfTest {
    /// The shared Rust core reads every paceline-core fixture line the same as
    /// the old Swift reader and as its .expected.json says, in the shape `ask` saves.
    static func coreTests() -> Int {
        var failures = 0
        func check(_ ok: Bool, _ what: String) {
            if !ok { failures += 1 }
            print("\(ok ? "PASS" : "FAIL")  rust core: \(what)")
        }

        /// outcome + windows, sorted, with exact numbers: what `ask` would save.
        func text(_ answer: FreshLimits.UsageAnswer?) -> String {
            guard let answer else { return "nil" }
            let windows = (answer.windows ?? [:]).keys.sorted().map { key in
                let entry = answer.windows?[key] as? [String: Any] ?? [:]
                let resets = (entry["resets_at"] as? Double).map { "\($0)" } ?? "-"
                return "\(key)=\(entry["used"] as? Double ?? .nan)@\(resets)"
            }
            return "\(answer.outcome) " + windows.joined(separator: ",")
        }
        func expected(_ json: Any) -> String {
            guard let answer = json as? [String: Any], let outcome = answer["outcome"] as? String else { return "nil" }
            let windows = answer["windows"] as? [String: [String: Any]] ?? [:]
            let parts = windows.keys.sorted().map { key in
                let entry = windows[key] ?? [:]
                let resets = (entry["resets_at"] as? NSNumber).map { "\($0.doubleValue)" } ?? "-"
                return "\(key)=\((entry["used"] as? NSNumber)?.doubleValue ?? .nan)@\(resets)"
            }
            let name = ["numbers": "saved", "empty": "empty", "signed_out": "signedOut"][outcome] ?? outcome
            return "\(name) " + parts.joined(separator: ",")
        }

        var lines = 0, rustErrors = 0
        for fixture in coreFixtures {
            guard let spec = (try? JSONSerialization.jsonObject(with: Data(fixture.expected.utf8))) as? [String: Any],
                  let id = spec["request_id"] as? String, let answers = spec["answers"] as? [Any] else {
                check(false, "\(fixture.name): expected.json reads"); continue
            }
            let fixtureLines = fixture.jsonl.components(separatedBy: "\n")
            var ok = fixtureLines.count == answers.count
            for (i, line) in fixtureLines.enumerated() where i < answers.count {
                lines += 1
                let data = Data(line.utf8)
                let direct = (try? parseClaudeUsageLine(line: line, requestId: id)).map { $0.map(FreshLimits.UsageAnswer.init(core:)) }
                let app = FreshLimits.answer(inLine: data, id: id) { rustErrors += 1 }
                let swift = FreshLimits.swiftAnswer(inLine: data, id: id)
                let want = expected(answers[i])
                let rust = direct.map(text) ?? "threw"
                if rust != want || text(app) != want || text(swift) != want {
                    ok = false
                    print("      \(fixture.name) line \(i + 1): rust \(rust) | app \(text(app)) | swift \(text(swift)) | expected \(want)")
                }
            }
            check(ok, "\(fixture.name) (\(fixtureLines.count) lines): Rust = old Swift = expected")
        }
        check(coreFixtures.count == 7 && lines > 0, "all 7 fixtures read (\(lines) lines)")
        check(rustErrors == 0, "no line fell back to Swift")
        var called = false
        let notUTF8 = FreshLimits.answer(inLine: Data([0x7B, 0xFF, 0xFE, 0x7D]), id: "p") { called = true }
        check(notUTF8 == nil && !called, "a line that isn't UTF-8 goes to the Swift reader, which skips it")
        return failures
    }
}
