///|
/// Boundary and invariant tests covering Int64 saturation / overflow arithmetic,
/// zero-limit and disabled-gate configurations, clock-skew / rolling-window
/// cutoffs, and multi-state TTL sweeping.

///|
fn mk_custom_policy(
  ap : @sentinelrail.AssetPolicy,
  ttl~ : Int64 = 3600L,
  max_safe~ : Int64 = @sentinelrail.int64_max,
) -> @sentinelrail.PolicyConfig {
  let assets : Map[String, @sentinelrail.AssetPolicy] = Map([])
  assets.set(ap.asset, ap)
  let tools : Map[String, @sentinelrail.ToolRule] = Map([])
  tools.set("pay_vendor", {
    tool_name: "pay_vendor",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: ["aws-billing"],
    blocked_recipients: [],
  })
  tools.set("wire_high", {
    tool_name: "wire_high",
    tier: HighRisk,
    required_approvals: 1,
    allowed_recipients: ["aws-billing"],
    blocked_recipients: [],
  })
  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: [],
    proposal_ttl_seconds: ttl,
    max_safe_amount: max_safe,
  }
}

///|
test "Int64 saturation and projected daily total overflow guard" {
  let ap : @sentinelrail.AssetPolicy = {
    asset: "SAT",
    decimals: 0,
    max_single_amount: @sentinelrail.int64_max,
    daily_limit: @sentinelrail.int64_max,
    window_seconds: 86400L,
    approval_threshold: 0L,
    max_tx_per_window: 0,
    velocity_window_seconds: 0L,
    structuring_window_seconds: 0L,
    structuring_min_count: 0,
    structuring_ratio_bps: 0L,
  }
  let sr = @sentinelrail.SentinelRail::new(mk_custom_policy(ap))
  let t0 = 1765740000L

  // Spend int64_max - 10L -> allowed
  let d1 = sr.evaluate({
    idempotency_key: "sat-1",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "SAT",
    amount: @sentinelrail.int64_max - 10L,
    recipient: "aws-billing",
    timestamp: t0,
    memo: "near-max",
  })
  assert_true(d1 is Allow(_))
  assert_eq(sr.ledger().remaining_budget(ap, t0), 10L)

  // Spend exact remaining 10L -> allowed, remaining becomes 0L
  let d2 = sr.evaluate({
    idempotency_key: "sat-2",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "SAT",
    amount: 10L,
    recipient: "aws-billing",
    timestamp: t0 + 1L,
    memo: "exact-cap",
  })
  assert_true(d2 is Allow(_))
  assert_eq(sr.ledger().remaining_budget(ap, t0 + 1L), 0L)

  // Any additional 1L would overflow Int64 -> caught cleanly as InvalidAmount
  let d3 = sr.evaluate({
    idempotency_key: "sat-3",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "SAT",
    amount: 1L,
    recipient: "aws-billing",
    timestamp: t0 + 2L,
    memo: "overflow-attempt",
  })
  assert_true(d3 is Deny(InvalidAmount(_)))

  // TOCTOU execution-time overflow protection
  let sr2 = @sentinelrail.SentinelRail::new(mk_custom_policy(ap))
  let p1 = match
    sr2.evaluate({
      idempotency_key: "toctou-sat-1",
      agent_id: "a1",
      tool_name: "wire_high",
      asset: "SAT",
      amount: @sentinelrail.int64_max - 5L,
      recipient: "aws-billing",
      timestamp: t0,
      memo: "big-1",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }
  let p2 = match
    sr2.evaluate({
      idempotency_key: "toctou-sat-2",
      agent_id: "a1",
      tool_name: "wire_high",
      asset: "SAT",
      amount: 100L,
      recipient: "aws-billing",
      timestamp: t0 + 1L,
      memo: "big-2",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }
  ignore(sr2.approve(p1, "alice", t0 + 2L))
  ignore(sr2.approve(p2, "alice", t0 + 3L))
  ignore(sr2.execute(p1, t0 + 4L))
  let overflow_reval = try {
    ignore(sr2.execute(p2, t0 + 5L))
    false
  } catch {
    BudgetRevalidationFailed(_) => true
    _ => false
  }
  assert_true(overflow_reval)
}

///|
test "zero-limit, disabled-gate, and zero-TTL policies enforce strict boundaries" {
  // 1. Zero daily limit rejects even 1 minor unit
  let zero_daily : @sentinelrail.AssetPolicy = {
    asset: "USD",
    decimals: 2,
    max_single_amount: 1000L,
    daily_limit: 0L,
    window_seconds: 86400L,
    approval_threshold: 0L,
    max_tx_per_window: 0,
    velocity_window_seconds: 0L,
    structuring_window_seconds: 0L,
    structuring_min_count: 0,
    structuring_ratio_bps: 0L,
  }
  let sr_zd = @sentinelrail.SentinelRail::new(mk_custom_policy(zero_daily))
  let d_zd = sr_zd.evaluate({
    idempotency_key: "zd-1",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 1L,
    recipient: "aws-billing",
    timestamp: 1000L,
    memo: "1 cent",
  })
  assert_eq(d_zd, Deny(DailyLimitExceeded(1L, 0L)))

  // 2. Zero max_single_amount rejects 1 minor unit before daily check
  let zero_single : @sentinelrail.AssetPolicy = {
    asset: "USD",
    decimals: 2,
    max_single_amount: 0L,
    daily_limit: 10000L,
    window_seconds: 86400L,
    approval_threshold: 0L,
    max_tx_per_window: 0,
    velocity_window_seconds: 0L,
    structuring_window_seconds: 0L,
    structuring_min_count: 0,
    structuring_ratio_bps: 0L,
  }
  let sr_zs = @sentinelrail.SentinelRail::new(mk_custom_policy(zero_single))
  let d_zs = sr_zs.evaluate({
    idempotency_key: "zs-1",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 1L,
    recipient: "aws-billing",
    timestamp: 1000L,
    memo: "1 cent",
  })
  assert_eq(d_zs, Deny(SingleTxLimitExceeded(1L, 0L)))

  // 3. Disabled approval_threshold / velocity / structuring allows rapid sub-limit txns
  let open_gates : @sentinelrail.AssetPolicy = {
    asset: "USD",
    decimals: 2,
    max_single_amount: 10000L,
    daily_limit: 100000L,
    window_seconds: 86400L,
    approval_threshold: 0L,
    max_tx_per_window: 0,
    velocity_window_seconds: 0L,
    structuring_window_seconds: 0L,
    structuring_min_count: 0,
    structuring_ratio_bps: 0L,
  }
  let sr_open = @sentinelrail.SentinelRail::new(
    mk_custom_policy(open_gates, ttl=0L),
  )
  for i = 0; i < 8; i = i + 1 {
    let d = sr_open.evaluate({
      idempotency_key: "open-" + i.to_string(),
      agent_id: "a1",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 9000L,
      recipient: "aws-billing",
      timestamp: 2000L + i.to_int64(),
      memo: "batch",
    })
    assert_true(d is Allow(_))
  }

  // 4. Zero TTL: expires_at == created_at; approving at created_at succeeds, +1s expires
  let p_same = match
    sr_open.evaluate({
      idempotency_key: "ttl-0-ok",
      agent_id: "a1",
      tool_name: "wire_high",
      asset: "USD",
      amount: 1000L,
      recipient: "aws-billing",
      timestamp: 3000L,
      memo: "same-sec",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }
  assert_eq(sr_open.approve(p_same, "alice", 3000L), Approved)

  let p_late = match
    sr_open.evaluate({
      idempotency_key: "ttl-0-exp",
      agent_id: "a1",
      tool_name: "wire_high",
      asset: "USD",
      amount: 1000L,
      recipient: "aws-billing",
      timestamp: 3000L,
      memo: "late-sec",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }
  let expired_1s = try {
    ignore(sr_open.approve(p_late, "alice", 3001L))
    false
  } catch {
    ProposalExpired(_) => true
    _ => false
  }
  assert_true(expired_1s)
}

///|
test "clock-skew ignores future timestamps and rolling window cutoff is strictly exclusive" {
  let ap : @sentinelrail.AssetPolicy = {
    asset: "USD",
    decimals: 2,
    max_single_amount: 10000L,
    daily_limit: 10000L,
    window_seconds: 100L,
    approval_threshold: 0L,
    max_tx_per_window: 0,
    velocity_window_seconds: 0L,
    structuring_window_seconds: 0L,
    structuring_min_count: 0,
    structuring_ratio_bps: 0L,
  }
  let cooldown : @sentinelrail.CooldownPolicy = {
    recipient_cooldown_seconds: 20L,
    duplicate_burst_window_seconds: 0L,
    max_duplicate_burst: 0,
  }
  let sr = @sentinelrail.SentinelRail::with_cooldown(
    mk_custom_policy(ap),
    cooldown,
  )

  // Record a transaction at t = 1500
  let d_future = sr.evaluate({
    idempotency_key: "skew-future",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 8000L,
    recipient: "aws-billing",
    timestamp: 1500L,
    memo: "clock ahead",
  })
  assert_true(d_future is Allow(_))

  // Under clock rollback to t = 1100, the future record (t=1500) is NOT counted in (1000, 1100]
  assert_eq(sr.ledger().spent_in_window("USD", 1100L, 100L), Some(0L))
  assert_eq(
    sr.ledger().last_recipient_spend_ts("a1", "USD", "aws-billing", 1100L),
    None,
  )
  let d_past = sr.evaluate({
    idempotency_key: "skew-past",
    agent_id: "a1",
    tool_name: "pay_vendor",
    asset: "USD",
    amount: 7000L,
    recipient: "aws-billing",
    timestamp: 1100L,
    memo: "backfilled event",
  })
  assert_true(d_past is Allow(_))

  // Window boundary check for t=1500 with window_seconds=100:
  // At now = 1599 -> cutoff = 1499 < 1500 -> included (8000 spent)
  assert_eq(sr.ledger().spent_in_window("USD", 1599L, 100L), Some(8000L))
  // At now = 1600 -> cutoff = 1500, strict (cutoff, now] excludes t=1500 -> 0 spent
  assert_eq(sr.ledger().spent_in_window("USD", 1600L, 100L), Some(0L))
}

///|
test "expire_stale sweeps Draft, PendingApproval, and Approved while keeping terminal states" {
  let sr = @sentinelrail.SentinelRail::new(@sentinelrail.default_demo_policy())
  let t0 = 1765750000L

  // 1. Draft (non-terminal -> should expire)
  let id_draft = match
    sr.create_draft({
      idempotency_key: "sw-draft",
      agent_id: "a1",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 5000L,
      recipient: "aws-billing",
      timestamp: t0,
      memo: "draft",
    }) {
    Ok(id) => id
    Err(_) => panic()
  }

  // 2. PendingApproval (non-terminal -> should expire)
  let id_pending = match
    sr.evaluate({
      idempotency_key: "sw-pend",
      agent_id: "a1",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 25000L,
      recipient: "aws-billing",
      timestamp: t0 + 1L,
      memo: "pending",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }

  // 3. Approved (non-terminal -> should expire if not executed before TTL)
  let id_approved = match
    sr.evaluate({
      idempotency_key: "sw-appr",
      agent_id: "a1",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 25000L,
      recipient: "aws-billing",
      timestamp: t0 + 2L,
      memo: "approved",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }
  ignore(sr.approve(id_approved, "alice", t0 + 5L))

  // 4. Rejected (terminal -> must stay Rejected)
  let id_rejected = match
    sr.evaluate({
      idempotency_key: "sw-rej",
      agent_id: "a1",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 25000L,
      recipient: "aws-billing",
      timestamp: t0 + 3L,
      memo: "rejected",
    }) {
    RequireApproval(id, _) => id
    _ => panic()
  }
  ignore(sr.reject(id_rejected, "risk-bot", "not needed", t0 + 6L))

  // 5. Executed (terminal -> must stay Executed)
  let id_executed = match
    sr.evaluate({
      idempotency_key: "sw-exec",
      agent_id: "a1",
      tool_name: "pay_vendor",
      asset: "USD",
      amount: 5000L,
      recipient: "aws-billing",
      timestamp: t0 + 4L,
      memo: "executed",
    }) {
    Allow(id) => id
    _ => panic()
  }

  // Sweep past TTL (3600s)
  let swept = sr.expire_stale(t0 + 4000L)
  assert_eq(swept, 3)
  assert_eq(sr.get_proposal(id_draft).unwrap().status, Expired)
  assert_eq(sr.get_proposal(id_pending).unwrap().status, Expired)
  assert_eq(sr.get_proposal(id_approved).unwrap().status, Expired)
  assert_eq(sr.get_proposal(id_rejected).unwrap().status, Rejected)
  assert_eq(sr.get_proposal(id_executed).unwrap().status, Executed)
  assert_true(sr.verify_audit_chain() is Valid(_))
}
