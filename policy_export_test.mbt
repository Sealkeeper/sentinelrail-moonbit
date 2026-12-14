///|
/// Unit tests for deterministic JSON policy export and configuration snapshot
/// serialization.

///|
test "asset_policy_to_json and tool_rule_to_json serialize all fields accurately" {
  let ap : @sentinelrail.AssetPolicy = {
    asset: "USD",
    decimals: 2,
    max_single_amount: 50000L,
    daily_limit: 100000L,
    window_seconds: 86400L,
    approval_threshold: 20000L,
    max_tx_per_window: 5,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8500L,
  }
  let ap_json = @sentinelrail.asset_policy_to_json(ap)
  assert_true(ap_json.contains("\"asset\":\"USD\""))
  assert_true(ap_json.contains("\"decimals\":2"))
  assert_true(ap_json.contains("\"max_single_amount\":50000"))
  assert_true(ap_json.contains("\"daily_limit\":100000"))
  assert_true(ap_json.contains("\"structuring_ratio_bps\":8500"))

  let rule : @sentinelrail.ToolRule = {
    tool_name: "wire_treasury",
    tier: HighRisk,
    required_approvals: 2,
    allowed_recipients: ["treasury-vault", "vendor-\"quoted\""],
    blocked_recipients: ["offshore-shell"],
  }
  let rule_json = @sentinelrail.tool_rule_to_json(rule)
  assert_true(rule_json.contains("\"tool_name\":\"wire_treasury\""))
  assert_true(rule_json.contains("\"tier\":\"HIGH_RISK\""))
  assert_true(rule_json.contains("\"required_approvals\":2"))
  assert_true(rule_json.contains("vendor-\\\"quoted\\\""))
  assert_true(rule_json.contains("\"blocked_recipients\":[\"offshore-shell\"]"))
}

///|
test "policy_config_to_json and policy_config_digest are canonical regardless of map insertion order" {
  let usd : @sentinelrail.AssetPolicy = {
    asset: "USD",
    decimals: 2,
    max_single_amount: 10000L,
    daily_limit: 50000L,
    window_seconds: 86400L,
    approval_threshold: 5000L,
    max_tx_per_window: 4,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8000L,
  }
  let eur : @sentinelrail.AssetPolicy = {
    asset: "EUR",
    decimals: 2,
    max_single_amount: 8000L,
    daily_limit: 40000L,
    window_seconds: 86400L,
    approval_threshold: 4000L,
    max_tx_per_window: 4,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8000L,
  }
  let t_pay : @sentinelrail.ToolRule = {
    tool_name: "pay_vendor",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: ["aws"],
    blocked_recipients: [],
  }
  let t_exec : @sentinelrail.ToolRule = {
    tool_name: "shell_exec",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  }

  // Config A inserts USD then EUR, pay_vendor then shell_exec
  let assets_a : Map[String, @sentinelrail.AssetPolicy] = Map([])
  assets_a.set("USD", usd)
  assets_a.set("EUR", eur)
  let tools_a : Map[String, @sentinelrail.ToolRule] = Map([])
  tools_a.set("pay_vendor", t_pay)
  tools_a.set("shell_exec", t_exec)
  let cfg_a : @sentinelrail.PolicyConfig = {
    assets: assets_a,
    tools: tools_a,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: ["sanctioned"],
    proposal_ttl_seconds: 1800L,
    max_safe_amount: 100000000L,
  }

  // Config B inserts in reverse order
  let assets_b : Map[String, @sentinelrail.AssetPolicy] = Map([])
  assets_b.set("EUR", eur)
  assets_b.set("USD", usd)
  let tools_b : Map[String, @sentinelrail.ToolRule] = Map([])
  tools_b.set("shell_exec", t_exec)
  tools_b.set("pay_vendor", t_pay)
  let cfg_b : @sentinelrail.PolicyConfig = {
    assets: assets_b,
    tools: tools_b,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: ["sanctioned"],
    proposal_ttl_seconds: 1800L,
    max_safe_amount: 100000000L,
  }

  let json_a = @sentinelrail.policy_config_to_json(cfg_a)
  let json_b = @sentinelrail.policy_config_to_json(cfg_b)
  assert_eq(json_a, json_b)
  // Sorted order guarantees EUR appears before USD
  assert_true(json_a.contains("\"assets\":{\"EUR\":"))
  let digest_a = @sentinelrail.policy_config_digest(cfg_a)
  let digest_b = @sentinelrail.policy_config_digest(cfg_b)
  assert_eq(digest_a.length(), 64)
  assert_eq(digest_a, digest_b)
}

///|
test "SentinelRail::policy_snapshot_json embeds engine version, digest, and policy" {
  let cfg = @sentinelrail.default_demo_policy()
  let sr = @sentinelrail.SentinelRail::new(cfg)
  let snap = sr.policy_snapshot_json()
  let expected_digest = @sentinelrail.policy_config_digest(cfg)
  assert_true(
    snap.contains("\"engine_version\":\"" + @sentinelrail.engine_version + "\""),
  )
  assert_true(snap.contains("\"policy_digest\":\"" + expected_digest + "\""))
  assert_true(snap.contains("\"CNY\":"))
  assert_true(snap.contains("\"TOKENS\":"))
  assert_true(snap.contains("\"USD\":"))
  assert_true(snap.contains("\"wire_treasury\":"))
}
