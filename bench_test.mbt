///|
/// Real `moon bench` performance benchmark suite for SentinelRail across
/// WASM, WASM-GC, JS, and Native backends.
/// Run with:
///   `moon bench --target wasm --release`
///   `moon bench --target wasm-gc --release`
///   `moon bench --target js --release`
///   `moon bench --target native --release`

///|
fn build_stress_policy() -> @sentinelrail.PolicyConfig {
  let assets : Map[String, @sentinelrail.AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 10000L,
    daily_limit: 50000000L,
    window_seconds: 86400L,
    approval_threshold: 5000L,
    max_tx_per_window: 5000,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 0L,
    structuring_min_count: 0,
    structuring_ratio_bps: 0L,
  })
  assets.set("TOKENS", {
    asset: "TOKENS",
    decimals: 0,
    max_single_amount: 100000L,
    daily_limit: 500000000L,
    window_seconds: 86400L,
    approval_threshold: 50000L,
    max_tx_per_window: 5000,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 0L,
    structuring_min_count: 0,
    structuring_ratio_bps: 0L,
  })
  let tools : Map[String, @sentinelrail.ToolRule] = Map([])
  tools.set("call_inference_api", {
    tool_name: "call_inference_api",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: ["moonbit-cloud-api", "openai-api"],
    blocked_recipients: ["unverified-proxy"],
  })
  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: ["unverified-proxy"],
    proposal_ttl_seconds: 900L,
    max_safe_amount: 1000000000000L,
  }
}

///|
test "bench: sha256_hex 1KB payload" (b : @bench.T) {
  let buf = StringBuilder()
  for i = 0; i < 64; i = i + 1 {
    buf.write_string("SentinelRail0123")
  }
  let payload = buf.to_string()
  b.bench(fn() { b.keep(@sentinelrail.sha256_hex(payload)) })
}

///|
test "bench: export_policy_json + import_policy_json roundtrip (TreasuryStrict)" (
  b : @bench.T,
) {
  let cfg = @sentinelrail.policy_for_preset(TreasuryStrict)
  b.bench(fn() {
    let raw = @sentinelrail.export_policy_json(cfg)
    b.keep(@sentinelrail.import_policy_json(raw))
  })
}

///|
test "bench: evaluate single low-risk action (fresh engine)" (b : @bench.T) {
  let cfg = build_stress_policy()
  let req : @sentinelrail.ActionRequest = {
    idempotency_key: "single-1",
    agent_id: "bench-agent",
    tool_name: "call_inference_api",
    asset: "TOKENS",
    amount: 100L,
    recipient: "moonbit-cloud-api",
    timestamp: 1765720000L,
    memo: "bench call",
  }
  b.bench(fn() {
    let engine = @sentinelrail.SentinelRail::new(cfg)
    b.keep(engine.evaluate(req))
  })
}

///|
test "bench: 1000 multi-asset evaluations + SHA-256 audit chain verify" (
  b : @bench.T,
) {
  let cfg = build_stress_policy()
  let base_ts = 1765730000L
  b.bench(fn() {
    let engine = @sentinelrail.SentinelRail::new(cfg)
    for i = 0; i < 1000; i = i + 1 {
      let asset = if i % 2 == 0 { "TOKENS" } else { "USD" }
      let amt = if i % 2 == 0 { 250L } else { 15L }
      ignore(
        engine.evaluate({
          idempotency_key: "b1k-" + i.to_string(),
          agent_id: "bench-agent",
          tool_name: "call_inference_api",
          asset,
          amount: amt,
          recipient: "moonbit-cloud-api",
          timestamp: base_ts + i.to_int64() * 90L,
          memo: "batch-" + i.to_string(),
        }),
      )
    }
    b.keep(engine.verify_audit_chain())
  })
}

///|
test "bench: verify_audit_chain (1000 entries)" (b : @bench.T) {
  let cfg = build_stress_policy()
  let engine = @sentinelrail.SentinelRail::new(cfg)
  let base_ts = 1765740000L
  for i = 0; i < 1000; i = i + 1 {
    ignore(
      engine.evaluate({
        idempotency_key: "v1k-" + i.to_string(),
        agent_id: "bench-agent",
        tool_name: "call_inference_api",
        asset: "TOKENS",
        amount: 100L,
        recipient: "moonbit-cloud-api",
        timestamp: base_ts + i.to_int64() * 90L,
        memo: "verify-" + i.to_string(),
      }),
    )
  }
  b.bench(fn() { b.keep(engine.verify_audit_chain()) })
}
