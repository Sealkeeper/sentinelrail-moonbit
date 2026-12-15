///|
/// Runnable CLI demonstration of SentinelRail in MoonBit.
/// Run with: `moon run cmd/main`
fn main {
  let engine = @sr.SentinelRail::new(@sr.default_demo_policy())
  let base_ts = 1765690000L

  println("=== SentinelRail MoonBit v" + @sr.engine_version + " Demo ===")
  println(
    "[0] Policy SHA-256 digest:   " + @sr.policy_config_digest(engine.policy()),
  )

  // 1. Normal low-risk vendor payment (below $200 approval threshold) -> Auto-Allow
  let d1 = engine.evaluate({
    idempotency_key: "demo-tx-001",
    agent_id: "agent-finops-1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 7500L, // $75.00
    recipient: "aws-billing",
    timestamp: base_ts,
    memo: "Monthly cloud inference invoice",
  })
  println("[1] Normal $75 payment:      " + @sr.decision_to_json(d1))

  // 2. High-value multi-sig treasury transfer -> RequireApproval (2-of-2)
  let d2 = engine.evaluate({
    idempotency_key: "demo-tx-002",
    agent_id: "agent-finops-1",
    tool_name: "wire_treasury",
    asset: "USD",
    amount: 35000L, // $350.00
    recipient: "treasury-vault",
    timestamp: base_ts + 10L,
    memo: "Reserve rebalance",
  })
  println("[2] High-risk $350 treasury: " + @sr.decision_to_json(d2))

  // 3. Approve with 2 distinct reviewers and execute
  match d2 {
    RequireApproval(pid, _) =>
      try {
        let s1 = engine.approve(pid, "lead-alice", base_ts + 20L)
        let s2 = engine.approve(pid, "cfo-bob", base_ts + 30L)
        let exec_id = engine.execute(pid, base_ts + 40L)
        println(
          "[3] Multi-sig lifecycle:     " +
          s1.label() +
          " -> " +
          s2.label() +
          " -> EXECUTED (" +
          exec_id +
          ")",
        )
      } catch {
        err => println("[3] Unexpected error: " + err.message())
      }
    _ => ()
  }

  // 4. Forbidden tool escalation -> Deny
  let d4 = engine.evaluate({
    idempotency_key: "demo-tx-003",
    agent_id: "agent-finops-1",
    tool_name: "shell_exec",
    asset: "USD",
    amount: 100L,
    recipient: "aws-billing",
    timestamp: base_ts + 50L,
    memo: "Diagnostic check",
  })
  println("[4] Forbidden tool attempt:  " + @sr.decision_to_json(d4))

  // 5. Anti-structuring / smurfing attack (3 rapid $65 sub-threshold splits -> $195 >= $170)
  let _ = engine.evaluate({
    idempotency_key: "smurf-1",
    agent_id: "agent-smurf",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 6500L,
    recipient: "vendor-acme",
    timestamp: base_ts + 60L,
    memo: "Split batch #1",
  })
  let _ = engine.evaluate({
    idempotency_key: "smurf-2",
    agent_id: "agent-smurf",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 6500L,
    recipient: "vendor-acme",
    timestamp: base_ts + 70L,
    memo: "Split batch #2",
  })
  let d5 = engine.evaluate({
    idempotency_key: "smurf-3",
    agent_id: "agent-smurf",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 6500L,
    recipient: "vendor-acme",
    timestamp: base_ts + 80L,
    memo: "Split batch #3",
  })
  println("[5] Anti-structuring guard:  " + @sr.decision_to_json(d5))

  // 6. Built-in multi-asset guardrail presets & canonical JSON round-trip
  println("\n--- Built-in Guardrail Presets (6 Curated Templates) ---")
  for preset in @sr.all_presets() {
    let cfg = @sr.policy_for_preset(preset)
    let raw_json = @sr.export_policy_json(cfg)
    let rt_status = match @sr.import_policy_json(raw_json) {
      Ok(parsed) =>
        if @sr.policy_config_digest(parsed) == @sr.policy_config_digest(cfg) {
          "roundtrip=OK"
        } else {
          "roundtrip=DIGEST_MISMATCH"
        }
      Err(e) => "roundtrip=ERR(" + e.code() + ")"
    }
    println(
      "  preset=" +
      preset.name() +
      " | assets=" +
      cfg.assets.length().to_string() +
      " | tools=" +
      cfg.tools.length().to_string() +
      " | " +
      rt_status +
      " | digest=" +
      @sr.policy_config_digest(cfg),
    )
  }

  let treasury_engine = @sr.SentinelRail::with_cooldown(
    @sr.policy_for_preset(Treasury),
    @sr.CooldownPolicy::strict_default(),
  )
  let t1 = treasury_engine.evaluate({
    idempotency_key: "tr-demo-1",
    agent_id: "agent-treasury",
    tool_name: "pay_invoice",
    asset: "USDC",
    amount: 200000000L, // 200.000000 USDC
    recipient: "vendor-clearing",
    timestamp: base_ts,
    memo: "Supplier USDC settlement",
  })
  let t2 = treasury_engine.evaluate({
    idempotency_key: "tr-demo-2",
    agent_id: "agent-treasury",
    tool_name: "pay_invoice",
    asset: "USDC",
    amount: 100000000L, // 100.000000 USDC within 30s cooldown
    recipient: "vendor-clearing",
    timestamp: base_ts + 10L,
    memo: "Rapid repeat payout",
  })
  let t3 = treasury_engine.evaluate({
    idempotency_key: "tr-demo-3",
    agent_id: "agent-treasury",
    tool_name: "rebalance_cold_vault",
    asset: "USDC",
    amount: 1000000000L, // 1,000.000000 USDC -> 3-of-3 multi-sig
    recipient: "treasury-cold-vault",
    timestamp: base_ts + 15L,
    memo: "Weekly cold sweep",
  })
  println("[6a] Treasury 200 USDC:      " + @sr.decision_to_json(t1))
  println("[6b] Cooldown 10s repeat:    " + @sr.decision_to_json(t2))
  println("[6c] Cold vault 3-of-3:      " + @sr.decision_to_json(t3))

  // 7. Audit chain integrity report & JSONL export summary
  println("")
  println(engine.audit_integrity_report())
  let jsonl = engine.export_audit_jsonl()
  println(
    "jsonl_export_bytes: " +
    jsonl.length().to_string() +
    " | entries: " +
    engine.audit_chain().length().to_string(),
  )
}
