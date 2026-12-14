///|
/// Runnable CLI demonstration of SentinelRail in MoonBit.
/// Run with: `moon run cmd/main`
fn main {
  let engine = @sr.SentinelRail::new(@sr.default_demo_policy())
  let base_ts = 1765690000L

  println("=== SentinelRail MoonBit v" + @sr.engine_version + " Demo ===")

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

  // 6. Verify SHA-256 audit hash chain integrity
  let verify = engine.verify_audit_chain()
  println(
    "[6] SHA-256 audit chain:     " +
    @sr.verify_result_to_json(verify) +
    " | head=" +
    engine.audit_chain().head_hash(),
  )
}
