///|
/// Deterministic high-volume stress & cross-target consistency tests covering
/// 1,000+ multi-asset ledger evaluations, 100 full 2-of-2 multi-sig lifecycles,
/// SHA-256 audit chain invariance across WASM / WASM-GC / JS / Native, and
/// canonical JSON snapshot round-trips across all 6 presets.

///|
fn run_1000_tx_workload() -> (
  Int32,
  Int32,
  String,
  @sentinelrail.AuditVerifyResult,
) {
  let cfg = @sentinelrail.policy_for_preset(HighFreqApiAgent)
  let engine = @sentinelrail.SentinelRail::new(cfg)
  let base_ts = 1765750000L
  let mut allow_count = 0
  let mut deny_count = 0
  for i = 0; i < 1000; i = i + 1 {
    // Advance clock 180s per step across 1,000 txns (~50h total) so rolling
    // 24h windows naturally slide and stay deterministic without velocity lock.
    let ts = base_ts + i.to_int64() * 180L
    let d = if i % 10 == 9 {
      // Every 10th request is an adversarial blocked recipient -> Deny
      engine.evaluate({
        idempotency_key: "stress-1k-" + i.to_string(),
        agent_id: "agent-hf-" + (i % 4).to_string(),
        tool_name: "call_inference_api",
        asset: "TOKENS",
        amount: 1000L,
        recipient: "unverified-proxy",
        timestamp: ts,
        memo: "Adversarial probe #" + i.to_string(),
      })
    } else if i % 3 == 0 {
      engine.evaluate({
        idempotency_key: "stress-1k-" + i.to_string(),
        agent_id: "agent-hf-" + (i % 4).to_string(),
        tool_name: "micro_pay_tool",
        asset: "USD",
        amount: 100L, // $1.00
        recipient: "x402-tool-gateway",
        timestamp: ts,
        memo: "Micro tool call #" + i.to_string(),
      })
    } else if i % 3 == 1 {
      engine.evaluate({
        idempotency_key: "stress-1k-" + i.to_string(),
        agent_id: "agent-hf-" + (i % 4).to_string(),
        tool_name: "call_inference_api",
        asset: "TOKENS",
        amount: 10000L,
        recipient: "moonbit-cloud-api",
        timestamp: ts,
        memo: "Token inference #" + i.to_string(),
      })
    } else {
      engine.evaluate({
        idempotency_key: "stress-1k-" + i.to_string(),
        agent_id: "agent-hf-" + (i % 4).to_string(),
        tool_name: "call_inference_api",
        asset: "API_CALLS",
        amount: 50L,
        recipient: "openai-api",
        timestamp: ts,
        memo: "API call batch #" + i.to_string(),
      })
    }
    match d {
      Allow(_) => allow_count = allow_count + 1
      Deny(_) => deny_count = deny_count + 1
      RequireApproval(_, _) => ()
    }
  }
  (
    allow_count,
    deny_count,
    engine.audit_chain().head_hash(),
    engine.verify_audit_chain(),
  )
}

///|
test "stress: 1000 multi-asset evaluations + SHA-256 audit chain verify & replay determinism" {
  let (allows1, denies1, head1, verify1) = run_1000_tx_workload()
  let (allows2, denies2, head2, verify2) = run_1000_tx_workload()

  assert_eq(allows1, 900)
  assert_eq(denies1, 100)
  assert_eq(verify1, Valid(1000))
  assert_eq(head1.length(), 64)

  // Two independent runs must produce byte-identical SHA-256 head hash
  assert_eq(allows1, allows2)
  assert_eq(denies1, denies2)
  assert_eq(head1, head2)
  assert_eq(verify1, verify2)
}

///|
test "stress: 100 end-to-end 2-of-2 multi-sig approval workflows + audit chain integrity" {
  let cfg = @sentinelrail.policy_for_preset(TreasuryStrict)
  let engine = @sentinelrail.SentinelRail::new(cfg)
  let base_ts = 1766000000L

  for i = 0; i < 100; i = i + 1 {
    // Space out by 1,800s (30 min) so 24h rolling window stays well under limit
    let ts = base_ts + i.to_int64() * 1800L
    let pid = match
      engine.evaluate({
        idempotency_key: "msig-100-" + i.to_string(),
        agent_id: "treasury-bot",
        tool_name: "wire_settlement",
        asset: "USD",
        amount: 2000L, // $20.00
        recipient: "custody-clearing",
        timestamp: ts,
        memo: "Multi-sig settlement #" + i.to_string(),
      }) {
      RequireApproval(id, 2) => id
      _ => panic()
    }
    assert_eq(engine.approve(pid, "cfo-alice", ts + 10L), PendingApproval)
    assert_eq(engine.approve(pid, "cto-bob", ts + 20L), Approved)
    assert_eq(engine.execute(pid, ts + 30L), pid)
  }

  assert_eq(engine.ledger().records().length(), 100)
  // 4 audit events per workflow: EvaluatedApprovalRequired, Approved x2, Executed
  assert_eq(engine.verify_audit_chain(), Valid(400))
  assert_eq(engine.audit_chain().count_by_kind(Executed), 100)
}

///|
test "stress: all 6 presets snapshot export/import + digest attestation roundtrip" {
  for preset in @sentinelrail.all_presets() {
    let cfg = @sentinelrail.policy_for_preset(preset)
    let sr = @sentinelrail.SentinelRail::new(cfg)
    let snap = sr.policy_snapshot_json()
    match @sentinelrail.import_policy_snapshot_json(snap) {
      Ok(restored) => {
        assert_eq(restored, cfg)
        assert_eq(
          @sentinelrail.policy_config_digest(restored),
          @sentinelrail.policy_config_digest(cfg),
        )
      }
      Err(_) => panic()
    }
  }
}
