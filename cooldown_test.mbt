///|
/// Unit tests for per-recipient cooldown windows and duplicate request burst
/// protection against runaway AI Agent retry loops.

///|
test "per-recipient cooldown blocks rapid repeat payouts and isolates recipients/agents" {
  let cooldown : @sentinelrail.CooldownPolicy = {
    recipient_cooldown_seconds: 30L,
    duplicate_burst_window_seconds: 0L,
    max_duplicate_burst: 0,
  }
  let sr = @sentinelrail.SentinelRail::with_cooldown(
    @sentinelrail.default_demo_policy(),
    cooldown,
  )
  let t0 = 1765710000L

  // First payout to aws-billing succeeds
  let d1 = sr.evaluate({
    idempotency_key: "cd-1",
    agent_id: "agent-finops",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 2000L,
    recipient: "aws-billing",
    timestamp: t0,
    memo: "Invoice #1",
  })
  assert_true(d1 is Allow(_))

  // 12 seconds later (< 30s) to the same recipient -> blocked with 18s remaining
  let d2 = sr.evaluate({
    idempotency_key: "cd-2",
    agent_id: "agent-finops",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 1500L,
    recipient: "aws-billing",
    timestamp: t0 + 12L,
    memo: "Invoice #2",
  })
  assert_eq(d2, Deny(RecipientCooldownActive("aws-billing", 18L)))

  // Different recipient is unaffected during cooldown
  let d_other_rec = sr.evaluate({
    idempotency_key: "cd-3",
    agent_id: "agent-finops",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 1500L,
    recipient: "stripe-cloud",
    timestamp: t0 + 13L,
    memo: "Stripe bill",
  })
  assert_true(d_other_rec is Allow(_))

  // Different agent paying aws-billing is unaffected
  let d_other_agent = sr.evaluate({
    idempotency_key: "cd-4",
    agent_id: "agent-backup",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 1500L,
    recipient: "aws-billing",
    timestamp: t0 + 14L,
    memo: "Backup cluster",
  })
  assert_true(d_other_agent is Allow(_))

  // At t0 + 29s still 1s left -> blocked
  let d_edge = sr.evaluate({
    idempotency_key: "cd-5",
    agent_id: "agent-finops",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 1500L,
    recipient: "aws-billing",
    timestamp: t0 + 29L,
    memo: "Too early by 1s",
  })
  assert_eq(d_edge, Deny(RecipientCooldownActive("aws-billing", 1L)))

  // At exact cooldown expiry (t0 + 30s) -> allowed again
  let d_ok = sr.evaluate({
    idempotency_key: "cd-6",
    agent_id: "agent-finops",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 1500L,
    recipient: "aws-billing",
    timestamp: t0 + 30L,
    memo: "After cooldown",
  })
  assert_true(d_ok is Allow(_))
}

///|
test "duplicate request burst guard stops runaway retries under fresh idempotency keys" {
  let cooldown : @sentinelrail.CooldownPolicy = {
    recipient_cooldown_seconds: 0L,
    duplicate_burst_window_seconds: 60L,
    max_duplicate_burst: 2,
  }
  let sr = @sentinelrail.SentinelRail::with_cooldown(
    @sentinelrail.default_demo_policy(),
    cooldown,
  )
  let t0 = 1765720000L

  // Two identical high-risk requests with distinct idempotency keys create pending proposals
  let p1 = sr.evaluate({
    idempotency_key: "burst-1",
    agent_id: "agent-loop",
    tool_name: "wire_treasury",
    asset: "USD",
    amount: 25000L,
    recipient: "treasury-vault",
    timestamp: t0,
    memo: "Retry 1",
  })
  assert_true(p1 is RequireApproval(_, 2))

  // Idempotent retry with SAME key returns existing proposal without incrementing burst counter
  let p1_retry = sr.evaluate({
    idempotency_key: "burst-1",
    agent_id: "agent-loop",
    tool_name: "wire_treasury",
    asset: "USD",
    amount: 25000L,
    recipient: "treasury-vault",
    timestamp: t0 + 2L,
    memo: "Retry 1",
  })
  assert_eq(p1_retry, p1)

  // Second distinct idempotency key with same tuple is still within max_duplicate_burst=2
  let p2 = sr.evaluate({
    idempotency_key: "burst-2",
    agent_id: "agent-loop",
    tool_name: "wire_treasury",
    asset: "USD",
    amount: 25000L,
    recipient: "treasury-vault",
    timestamp: t0 + 5L,
    memo: "Retry 2",
  })
  assert_true(p2 is RequireApproval(_, 2))

  // Third distinct idempotency key within 60s triggers DuplicateBurstDetected
  let p3 = sr.evaluate({
    idempotency_key: "burst-3",
    agent_id: "agent-loop",
    tool_name: "wire_treasury",
    asset: "USD",
    amount: 25000L,
    recipient: "treasury-vault",
    timestamp: t0 + 10L,
    memo: "Retry 3",
  })
  assert_true(p3 is Deny(DuplicateBurstDetected(_, 2, 2)))

  // Different amount is treated as a distinct intent and allowed into approval
  let p_diff_amt = sr.evaluate({
    idempotency_key: "burst-diff-amt",
    agent_id: "agent-loop",
    tool_name: "wire_treasury",
    asset: "USD",
    amount: 26000L,
    recipient: "treasury-vault",
    timestamp: t0 + 12L,
    memo: "Different invoice",
  })
  assert_true(p_diff_amt is RequireApproval(_, 2))

  // Once the 60s window slides past burst-1 (t0 + 60s), original tuple can proceed again
  let p_after = sr.evaluate({
    idempotency_key: "burst-after",
    agent_id: "agent-loop",
    tool_name: "wire_treasury",
    asset: "USD",
    amount: 25000L,
    recipient: "treasury-vault",
    timestamp: t0 + 60L,
    memo: "After burst window",
  })
  assert_true(p_after is RequireApproval(_, 2))
}

///|
test "CooldownPolicy::strict_default exposes sensible non-zero guard parameters" {
  let strict = @sentinelrail.CooldownPolicy::strict_default()
  assert_eq(strict.recipient_cooldown_seconds, 30L)
  assert_eq(strict.duplicate_burst_window_seconds, 60L)
  assert_eq(strict.max_duplicate_burst, 2)
  let sr = @sentinelrail.SentinelRail::with_cooldown(
    @sentinelrail.default_demo_policy(),
    strict,
  )
  assert_eq(sr.cooldown_policy(), strict)
}
