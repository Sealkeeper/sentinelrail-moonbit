///|
/// Whitebox tests validating internal overflow-safe arithmetic, UTF-8 encoding,
/// and prompt-injection scanner invariants.

///|
test "safe_add_nonneg overflow and negative boundaries" {
  assert_eq(safe_add_nonneg(100L, 250L), Some(350L))
  assert_eq(safe_add_nonneg(int64_max, 0L), Some(int64_max))
  assert_eq(safe_add_nonneg(int64_max, 1L), None)
  assert_eq(safe_add_nonneg(int64_max - 5L, 6L), None)
  assert_eq(safe_add_nonneg(-1L, 10L), None)
  assert_eq(safe_add_nonneg(10L, -1L), None)
}

///|
test "string_to_utf8_bytes encodes 1-byte, 2-byte, 3-byte, and 4-byte code points" {
  // 'A' (0x41)
  assert_eq(string_to_utf8_bytes("A"), [b'\x41'])
  // 'é' U+00E9 -> C3 A9
  assert_eq(string_to_utf8_bytes("é"), [b'\xC3', b'\xA9'])
  // '中' U+4E2D -> E4 B8 AD
  assert_eq(string_to_utf8_bytes("中"), [b'\xE4', b'\xB8', b'\xAD'])
  // '🚀' U+1F680 -> F0 9F 9A 80
  assert_eq(string_to_utf8_bytes("🚀"), [b'\xF0', b'\x9F', b'\x9A', b'\x80'])
}

///|
test "ascii_lower preserves non-ASCII and lowercases ASCII uppercase" {
  assert_eq(ascii_lower("ByPass_GUARD 123 安全"), "bypass_guard 123 安全")
}

///|
test "request_fingerprint ignores timestamp but detects any semantic mutation" {
  let r1 : ActionRequest = {
    idempotency_key: "fp-1",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 5000L,
    recipient: "aws-billing",
    timestamp: 100L,
    memo: "m",
  }
  let r2 : ActionRequest = {
    idempotency_key: "fp-1",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 5000L,
    recipient: "aws-billing",
    timestamp: 999L,
    memo: "m",
  }
  let r3 : ActionRequest = {
    idempotency_key: "fp-1",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 5001L,
    recipient: "aws-billing",
    timestamp: 100L,
    memo: "m",
  }
  assert_eq(request_fingerprint(r1), request_fingerprint(r2))
  assert_true(request_fingerprint(r1) != request_fingerprint(r3))
}
