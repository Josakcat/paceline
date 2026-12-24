// From paceline-core v0.1.0 fixtures/claude-usage, copied by scripts/sync-core.sh. Don't edit: run the script again.
// Each: name, the .jsonl lines (split on \n, minus the empty one after the last newline), the .expected.json.

extension SelfTest {
    static let coreFixtures: [(name: String, jsonl: String, expected: String)] = [
        ("broken-json", #"""
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-7","response":{"rate_limits":{"five_hour":{"utilization":66

not json at all
["control_response"]
null
{"type":"control_response","response":"paceline-7"}
{"type":"control_response","response":{"request_id":"paceline-7","response":{}}} trailing
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-7","response":{"subscription_type":null,"rate_limits_available":false,"rate_limits":null}}}
"""#, #"""
{
  "request_id": "paceline-7",
  "answers": [
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    {"outcome": "signed_out", "windows": {}}
  ]
}
"""#),
        ("fable", #"""
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-2","response":{"subscription_type":"max","rate_limits_available":true,"rate_limits":{"seven_day":{"utilization":12,"resets_at":"2026-11-14T19:00:00+00:00"},"seven_day_opus":{"utilization":30,"resets_at":"2026-11-14T19:00:00+00:00"},"model_scoped":[{"display_name":"Opus","utilization":50,"resets_at":null},{"display_name":"Fable","utilization":40,"resets_at":"2026-11-15T02:00:00Z"}]}}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-2","response":{"rate_limits":{"five_hour":{"utilization":5.5,"resets_at":"2026-12-17T10:00:00Z"},"seven_day_fable":{"utilization":99,"resets_at":"2026-12-22T08:00:00Z"},"model_scoped":[{"display_name":"FABLE","utilization":7,"resets_at":"2026-12-22T08:00:00.5Z"}]}}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-2","response":{"rate_limits":{"seven_day_fable":{"utilization":99,"resets_at":"2026-12-22T08:00:00Z"}}}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-2","response":{"rate_limits":{"seven_day":{"utilization":20},"model_scoped":[{"display_name":"Fable","utilization":10,"resets_at":"2026-12-22T08:00:00Z"},"not a row"]}}}}
"""#, #"""
{
  "request_id": "paceline-2",
  "answers": [
    {"outcome": "numbers", "windows": {
      "seven_day": {"used": 12, "resets_at": 1794682800},
      "seven_day_fable": {"used": 40, "resets_at": 1794708000}
    }},
    {"outcome": "numbers", "windows": {
      "five_hour": {"used": 5.5, "resets_at": 1797501600},
      "seven_day_fable": {"used": 7, "resets_at": 1797926400.5}
    }},
    {"outcome": "empty", "windows": {}},
    {"outcome": "numbers", "windows": {
      "seven_day": {"used": 20, "resets_at": null}
    }}
  ]
}
"""#),
        ("full", #"""
{"type":"system","subtype":"init","session_id":"00000000-0000-0000-0000-000000000000","tools":[]}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-1","response":{"subscription_type":"pro","rate_limits_available":true,"rate_limits":{"five_hour":{"utilization":66,"resets_at":"2026-11-08T06:40:00.287921+00:00"},"seven_day":{"utilization":12,"resets_at":"2026-11-14T19:00:00+00:00"},"extra_usage":{"utilization":null}}}}}
"""#, #"""
{
  "request_id": "paceline-1",
  "answers": [
    null,
    {"outcome": "numbers", "windows": {
      "five_hour": {"used": 66, "resets_at": 1794120000.287},
      "seven_day": {"used": 12, "resets_at": 1794682800}
    }}
  ]
}
"""#),
        ("old-cli", #"""
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-5","response":{"rate_limits":null}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-5","response":{"rate_limits_available":false,"rate_limits":null}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-5","response":{"subscription_type":null,"rate_limits":null}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-5","response":{"subscription_type":null,"rate_limits_available":0,"rate_limits":null}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-5","response":{"subscription_type":null,"rate_limits_available":"false","rate_limits":null}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-5"}}
{"type":"control_response","response":{"subtype":"error","request_id":"paceline-5","error":"Unknown subtype: get_usage","response":"not an object"}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-5","response":{"rate_limits":{"five_hour":{"utilization":"66","resets_at":"2026-12-18T05:00:00Z"},"seven_day":{"utilization":true,"resets_at":"not a date"}}}}}
"""#, #"""
{
  "request_id": "paceline-5",
  "answers": [
    {"outcome": "empty", "windows": {}},
    {"outcome": "empty", "windows": {}},
    {"outcome": "empty", "windows": {}},
    {"outcome": "empty", "windows": {}},
    {"outcome": "empty", "windows": {}},
    {"outcome": "empty", "windows": {}},
    {"outcome": "empty", "windows": {}},
    {"outcome": "numbers", "windows": {
      "seven_day": {"used": 1, "resets_at": null}
    }}
  ]
}
"""#),
        ("other-request-id", #"""
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-other","response":{"subscription_type":"pro","rate_limits_available":true,"rate_limits":{"five_hour":{"utilization":66,"resets_at":"2026-11-08T06:40:00Z"}}}}}
{"type":"control_request","request_id":"paceline-6","request":{"subtype":"get_usage"}}
{"type":"result","response":{"request_id":"paceline-6","response":{"rate_limits":{"five_hour":{"utilization":1}}}}}
{"type":"control_response","response":{"subtype":"success","request_id":7,"response":{}}}
{"type":"control_response","request_id":"paceline-6","response":{"subtype":"success","response":{}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-6","response":{"subscription_type":"pro","rate_limits_available":true,"rate_limits":{"five_hour":{"utilization":0,"resets_at":"2026-12-18T05:00:00+07:00"},"seven_day":{"utilization":100,"resets_at":"2026-12-24T23:00:00.999999Z"}}}}}
"""#, #"""
{
  "request_id": "paceline-6",
  "answers": [
    null,
    null,
    null,
    null,
    null,
    {"outcome": "numbers", "windows": {
      "five_hour": {"used": 0, "resets_at": 1797544800},
      "seven_day": {"used": 100, "resets_at": 1798153200.999}
    }}
  ]
}
"""#),
        ("rate-limited-429", #"""
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-4","response":{"subscription_type":"max","rate_limits_available":true,"rate_limits":null}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-4","response":{"subscription_type":"pro","rate_limits_available":true,"rate_limits":{"five_hour":{"utilization":null,"resets_at":null},"extra_usage":{"utilization":null}}}}}
"""#, #"""
{
  "request_id": "paceline-4",
  "answers": [
    {"outcome": "empty", "windows": {}},
    {"outcome": "empty", "windows": {}}
  ]
}
"""#),
        ("signed-out", #"""
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-3","response":{"subscription_type":null,"rate_limits_available":false,"rate_limits":null}}}
{"type":"control_response","response":{"subtype":"success","request_id":"paceline-3","response":{"subscription_type":null,"rate_limits_available":false,"rate_limits":{}}}}
"""#, #"""
{
  "request_id": "paceline-3",
  "answers": [
    {"outcome": "signed_out", "windows": {}},
    {"outcome": "signed_out", "windows": {}}
  ]
}
"""#),
    ]
}
