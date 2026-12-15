///|
/// Tests for the JS/WASM JSON bridge ensuring strict integer parsing (no floats)
/// and end-to-end stateful JSON responses.

///|
test "bridge reset, evaluate, approve, execute, tamper, verify roundtrip" {
  let init = reset_demo()
  assert_true(init.contains("\"ledger_count\":0"))
  assert_true(init.contains("\"valid\":true"))

  // Reject floating-point string amount strictly
  let bad = evaluate_action(
    "b-float", "agent-1", "pay_vendor", "USD", "12.50", "aws-billing", "1765690000",
    "float not allowed",
  )
  assert_true(bad.contains("\"ok\":false"))

  // Allow small payment
  let ok1 = evaluate_action(
    "b-1", "agent-1", "pay_vendor", "USD", "5000", "aws-billing", "1765690000", "cloud bill",
  )
  assert_true(ok1.contains("\"decision\":\"ALLOW\""))

  // Require approval for wire_treasury
  let ok2 = evaluate_action(
    "b-2", "agent-1", "wire_treasury", "USD", "30000", "treasury-vault", "1765690010",
    "treasury move",
  )
  assert_true(ok2.contains("\"decision\":\"REQUIRE_APPROVAL\""))
  assert_true(ok2.contains("\"proposal_id\":\"prop-2\""))

  let a1 = approve_proposal("prop-2", "alice", "1765690020")
  assert_true(a1.contains("\"status\":\"PENDING_APPROVAL\""))
  let a2 = approve_proposal("prop-2", "bob", "1765690030")
  assert_true(a2.contains("\"status\":\"APPROVED\""))
  let ex = execute_proposal("prop-2", "1765690040")
  assert_true(ex.contains("\"ok\":true"))

  // Verify audit valid, then tamper and detect break
  assert_true(verify_audit().contains("\"valid\":true"))
  let tamp = tamper_audit(0, "FORGED SUMMARY", "1765690050")
  assert_true(tamp.contains("\"ok\":true"))
  assert_true(verify_audit().contains("\"valid\":false"))
  assert_true(verify_audit().contains("\"broken_at\":1"))

  // Exposed SHA-256 matches NIST vector
  assert_eq(
    sha256_digest("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
}

///|
test "bridge policy export/import and preset loader roundtrip" {
  let presets_json = list_presets()
  assert_true(presets_json.contains("\"treasury_strict\""))
  assert_true(presets_json.contains("\"dev_sandbox\""))
  assert_true(presets_json.contains("\"high_freq_api_agent\""))

  let loaded = load_preset("dev_sandbox", "1765700000")
  assert_true(loaded.contains("\"ok\":true"))
  assert_true(loaded.contains("\"preset\":\"dev_sandbox\""))

  let exported = export_policy_json()
  assert_true(exported.contains("\"TEST_USD\""))

  // Reject malformed policy JSON cleanly without crashing
  let bad_import = import_policy_json("{\"broken\":", "1765700000")
  assert_true(bad_import.contains("\"ok\":false"))
  assert_true(bad_import.contains("\"SYNTAX_ERROR\""))

  // Re-import valid canonical policy JSON cleanly
  let good_import = import_policy_json(exported, "1765700000")
  assert_true(good_import.contains("\"ok\":true"))
  assert_true(good_import.contains("\"policy_digest\""))

  // Unknown preset returns ok:false
  let bad_preset = load_preset("nonexistent", "1765700000")
  assert_true(bad_preset.contains("\"ok\":false"))
}
