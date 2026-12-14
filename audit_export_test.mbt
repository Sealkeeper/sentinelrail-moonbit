///|
/// Unit tests for JSONL (NDJSON) audit trail exporter and human-readable
/// chain integrity report formatter.

///|
fn count_lines(s : String) -> Int32 {
  if s.length() == 0 {
    return 0
  }
  let mut lines = 1
  for ch in s {
    if ch == '\n' {
      lines = lines + 1
    }
  }
  lines
}

///|
test "empty audit chain exports empty JSONL and VALID zero-entry integrity report" {
  let chain = @sentinelrail.AuditChain::new()
  assert_eq(chain.to_jsonl(), "")
  let report = chain.integrity_report()
  assert_true(report.contains("status: VALID"))
  assert_true(report.contains("total_entries: 0"))
  assert_true(report.contains("verified_entries: 0"))
  assert_true(report.contains("head_hash: " + @sentinelrail.genesis_hash))
}

///|
test "SentinelRail::export_audit_jsonl produces one valid JSON object per event with escaping" {
  let sr = @sentinelrail.SentinelRail::new(@sentinelrail.default_demo_policy())
  let t0 = 1765730000L

  // 1. Auto-allow
  ignore(
    sr.evaluate({
      idempotency_key: "jl-1",
      agent_id: "agent-jsonl",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 5000L,
      recipient: "aws-billing",
      timestamp: t0,
      memo: "Line 1\nwith \"quotes\"",
    }),
  )
  // 2. Deny forbidden tool
  ignore(
    sr.evaluate({
      idempotency_key: "jl-2",
      agent_id: "agent-jsonl",
      tool_name: "shell_exec",
      asset: "USD",
      amount: 100L,
      recipient: "aws-billing",
      timestamp: t0 + 5L,
      memo: "probe",
    }),
  )
  // 3. RequireApproval -> Approve -> Execute
  let pid = match
    sr.evaluate({
      idempotency_key: "jl-3",
      agent_id: "agent-jsonl",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 25000L,
      recipient: "aws-billing",
      timestamp: t0 + 10L,
      memo: "large invoice",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }
  ignore(sr.approve(pid, "approver-alice", t0 + 15L))
  ignore(sr.execute(pid, t0 + 20L))

  let jsonl = sr.export_audit_jsonl()
  assert_eq(count_lines(jsonl), 5)
  assert_true(jsonl.contains("\"seq\":1"))
  assert_true(jsonl.contains("\"seq\":5"))
  assert_true(jsonl.contains("\"kind\":\"EVALUATED_ALLOW\""))
  assert_true(jsonl.contains("\"kind\":\"EVALUATED_DENY\""))
  assert_true(jsonl.contains("\"kind\":\"EXECUTED\""))
  assert_true(jsonl.contains(sr.audit_chain().head_hash()))

  // Integrity report summarizes exact counts
  let report = sr.audit_integrity_report()
  assert_true(report.contains("status: VALID"))
  assert_true(report.contains("total_entries: 5"))
  assert_true(report.contains("verified_entries: 5"))
  assert_true(
    report.contains(
      "allow=1 approval_required=1 deny=1 approved=1 rejected=0 executed=1 expired=0",
    ),
  )
}

///|
test "integrity_report pinpoints exact broken sequence after retroactive tamper" {
  let sr = @sentinelrail.SentinelRail::new(@sentinelrail.default_demo_policy())
  let t0 = 1765731000L

  ignore(
    sr.evaluate({
      idempotency_key: "tp-1",
      agent_id: "agent-a",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 3000L,
      recipient: "aws-billing",
      timestamp: t0,
      memo: "m1",
    }),
  )
  ignore(
    sr.evaluate({
      idempotency_key: "tp-2",
      agent_id: "agent-a",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 4000L,
      recipient: "stripe-cloud",
      timestamp: t0 + 10L,
      memo: "m2",
    }),
  )
  ignore(
    sr.evaluate({
      idempotency_key: "tp-3",
      agent_id: "agent-a",
      tool_name: "shell_exec",
      asset: "USD",
      amount: 100L,
      recipient: "aws-billing",
      timestamp: t0 + 20L,
      memo: "m3",
    }),
  )

  assert_true(
    sr.audit_chain().tamper_summary_for_test(1, "FORGED: reduced to $0"),
  )
  let report = sr.audit_integrity_report()
  assert_true(report.contains("status: BROKEN"))
  assert_true(report.contains("verified_entries: 1"))
  assert_true(report.contains("broken_at_seq: 2"))
  assert_true(report.contains("Digest mismatch"))
}
