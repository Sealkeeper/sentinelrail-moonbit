///|
/// Unit tests for built-in multi-asset guardrail presets (`CloudOps`,
/// `ApiBilling`, and `Treasury`).

///|
test "preset lookup and metadata resolution" {
  assert_eq(@sentinelrail.all_presets().length(), 3)
  assert_eq(@sentinelrail.PolicyPreset::CloudOps.name(), "cloud-ops")
  assert_eq(@sentinelrail.PolicyPreset::ApiBilling.name(), "api-billing")
  assert_eq(@sentinelrail.PolicyPreset::Treasury.name(), "treasury")

  assert_eq(@sentinelrail.preset_from_name("cloud-ops"), Some(CloudOps))
  assert_eq(@sentinelrail.preset_from_name("API_BILLING"), Some(ApiBilling))
  assert_eq(@sentinelrail.preset_from_name("Treasury"), Some(Treasury))
  assert_eq(@sentinelrail.preset_from_name("unknown-preset"), None)
}

///|
test "cloud-ops preset enforces compute budgets, multi-sig GPU/secrets, and forbids DB destroy" {
  let sr = @sentinelrail.SentinelRail::new(
    @sentinelrail.policy_for_preset(CloudOps),
  )
  let t0 = 1765700000L

  // Low-risk cluster scale within compute unit threshold -> Allow
  let d_scale = sr.evaluate({
    idempotency_key: "ops-1",
    agent_id: "sre-bot",
    tool_name: "scale_cluster",
    asset: "COMPUTE_UNITS",
    amount: 32L,
    recipient: "aws-eks",
    timestamp: t0,
    memo: "Scale inference replicas for peak traffic",
  })
  assert_true(d_scale is Allow(_))

  // High-risk secret rotation requires 2-of-2 approvals
  let d_rot = sr.evaluate({
    idempotency_key: "ops-2",
    agent_id: "sre-bot",
    tool_name: "rotate_secrets",
    asset: "USD",
    amount: 100L,
    recipient: "kms-prod",
    timestamp: t0 + 5L,
    memo: "Quarterly KMS key rotation",
  })
  assert_true(d_rot is RequireApproval(_, 2))

  // Destructive DB drop is strictly forbidden
  let d_drop = sr.evaluate({
    idempotency_key: "ops-3",
    agent_id: "sre-bot",
    tool_name: "destroy_production_db",
    asset: "USD",
    amount: 100L,
    recipient: "aws-eks",
    timestamp: t0 + 10L,
    memo: "Cleanup old cluster",
  })
  assert_eq(d_drop, Deny(ForbiddenTool("destroy_production_db")))
}

///|
test "api-billing preset isolates USD/CNY/TOKENS and blocks unverified resellers" {
  let sr = @sentinelrail.SentinelRail::new(
    @sentinelrail.policy_for_preset(ApiBilling),
  )
  let t0 = 1765701000L

  // Normal token replenishment auto-allows
  let d_tok = sr.evaluate({
    idempotency_key: "bill-1",
    agent_id: "billing-bot",
    tool_name: "topup_llm_credits",
    asset: "TOKENS",
    amount: 100000L,
    recipient: "openai-api",
    timestamp: t0,
    memo: "Routine token pool topup",
  })
  assert_true(d_tok is Allow(_))

  // Unverified reseller is blocked
  let d_blk = sr.evaluate({
    idempotency_key: "bill-2",
    agent_id: "billing-bot",
    tool_name: "topup_llm_credits",
    asset: "USD",
    amount: 5000L,
    recipient: "unverified-reseller",
    timestamp: t0 + 5L,
    memo: "Discount credits",
  })
  assert_eq(d_blk, Deny(RecipientBlocked("unverified-reseller")))

  // Changing billing card requires 2 approvals
  let d_card = sr.evaluate({
    idempotency_key: "bill-3",
    agent_id: "billing-bot",
    tool_name: "change_billing_card",
    asset: "USD",
    amount: 100L,
    recipient: "stripe-billing-portal",
    timestamp: t0 + 10L,
    memo: "Update corporate card",
  })
  assert_true(d_card is RequireApproval(_, 2))

  // Exporting API keys is forbidden
  let d_key = sr.evaluate({
    idempotency_key: "bill-4",
    agent_id: "billing-bot",
    tool_name: "export_api_keys",
    asset: "USD",
    amount: 100L,
    recipient: "openai-api",
    timestamp: t0 + 15L,
    memo: "Backup keys",
  })
  assert_eq(d_key, Deny(ForbiddenTool("export_api_keys")))
}

///|
test "treasury preset enforces 6-decimal USDC, global allowlist, and 3-of-3 cold vault multi-sig" {
  let sr = @sentinelrail.SentinelRail::new(
    @sentinelrail.policy_for_preset(Treasury),
  )
  let t0 = 1765702000L

  // Small USDC invoice below 500 USDC (500_000_000 micro-units) -> Allow
  let d_usdc = sr.evaluate({
    idempotency_key: "tr-1",
    agent_id: "treasury-bot",
    tool_name: "pay_invoice",
    asset: "USDC",
    amount: 250000000L, // 250.000000 USDC
    recipient: "vendor-clearing",
    timestamp: t0,
    memo: "Supplier settlement",
  })
  assert_true(d_usdc is Allow(_))

  // Global allowlist rejects non-whitelisted recipient immediately
  let d_ext = sr.evaluate({
    idempotency_key: "tr-2",
    agent_id: "treasury-bot",
    tool_name: "pay_invoice",
    asset: "EUR",
    amount: 10000L,
    recipient: "external-unknown-iban",
    timestamp: t0 + 5L,
    memo: "Ad-hoc payout",
  })
  assert_eq(d_ext, Deny(RecipientNotWhitelisted("external-unknown-iban")))

  // Cold vault rebalance requires 3 distinct approvers
  let pid = match
    sr.evaluate({
      idempotency_key: "tr-3",
      agent_id: "treasury-bot",
      tool_name: "rebalance_cold_vault",
      asset: "USDC",
      amount: 1000000000L, // 1,000.000000 USDC
      recipient: "treasury-cold-vault",
      timestamp: t0 + 10L,
      memo: "Weekly cold sweep",
    }) {
    RequireApproval(id, 3) => id
    _ => panic()
  }
  assert_eq(sr.approve(pid, "cfo-alice", t0 + 20L), PendingApproval)
  assert_eq(sr.approve(pid, "cto-bob", t0 + 25L), PendingApproval)
  assert_eq(sr.approve(pid, "risk-carol", t0 + 30L), Approved)
  assert_eq(sr.execute(pid, t0 + 35L), pid)
  assert_eq(sr.verify_audit_chain(), Valid(7))
}
