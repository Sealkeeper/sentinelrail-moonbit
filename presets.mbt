///|
/// Production-ready built-in guardrail presets for six common AI Agent
/// operating domains:
/// - `CloudOps`: cloud infrastructure scaling, GPU provisioning, and secret rotation
/// - `ApiBilling`: LLM token / API credit replenishment and quota management
/// - `Treasury`: multi-currency corporate disbursements and cold-vault rebalancing
/// - `TreasuryStrict`: ultra-hardened institutional multi-sig treasury (`USD`/`USDC`/`EUR`/`BTC_SATS`)
/// - `DevSandbox`: safe local/staging sandbox with capped test assets and forbidden prod tools
/// - `HighFreqApiAgent`: high-throughput autonomous API & micro-payment agent (`USD`/`TOKENS`/`API_CALLS`)

///|
#derive(Eq, Debug)
pub(all) enum PolicyPreset {
  CloudOps
  ApiBilling
  Treasury
  TreasuryStrict
  DevSandbox
  HighFreqApiAgent
}

///|
pub fn PolicyPreset::name(self : PolicyPreset) -> String {
  match self {
    CloudOps => "cloud-ops"
    ApiBilling => "api-billing"
    Treasury => "treasury"
    TreasuryStrict => "treasury_strict"
    DevSandbox => "dev_sandbox"
    HighFreqApiAgent => "high_freq_api_agent"
  }
}

///|
pub fn all_presets() -> Array[PolicyPreset] {
  [CloudOps, ApiBilling, Treasury, TreasuryStrict, DevSandbox, HighFreqApiAgent]
}

///|
/// Resolves a canonical preset identifier (case-insensitive, `-` or `_`)
/// into a typed `PolicyPreset`.
pub fn preset_from_name(name : String) -> PolicyPreset? {
  match ascii_lower(name) {
    "cloud-ops" | "cloud_ops" | "cloudops" => Some(CloudOps)
    "api-billing" | "api_billing" | "apibilling" => Some(ApiBilling)
    "treasury" => Some(Treasury)
    "treasury-strict" | "treasury_strict" | "treasurystrict" =>
      Some(TreasuryStrict)
    "dev-sandbox" | "dev_sandbox" | "devsandbox" => Some(DevSandbox)
    "high-freq-api-agent" | "high_freq_api_agent" | "highfreqapiagent" =>
      Some(HighFreqApiAgent)
    _ => None
  }
}

///|
/// Guardrail preset tailored for autonomous Cloud Operations / FinOps agents.
/// Enforces USD & COMPUTE_UNITS budgets, blocks destructive shell/DB actions,
/// and requires multi-sig approval for GPU provisioning or secret rotation.
pub fn cloud_ops_policy() -> PolicyConfig {
  let assets : Map[String, AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 100000L, // $1,000.00
    daily_limit: 300000L, // $3,000.00
    window_seconds: 86400L,
    approval_threshold: 25000L, // $250.00
    max_tx_per_window: 8,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8500L,
  })
  assets.set("COMPUTE_UNITS", {
    asset: "COMPUTE_UNITS",
    decimals: 0,
    max_single_amount: 128L,
    daily_limit: 512L,
    window_seconds: 86400L,
    approval_threshold: 64L,
    max_tx_per_window: 6,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8000L,
  })

  let tools : Map[String, ToolRule] = Map([])
  tools.set("scale_cluster", {
    tool_name: "scale_cluster",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: ["aws-eks", "gcp-gke", "aliyun-ack"],
    blocked_recipients: ["unverified-region"],
  })
  tools.set("provision_gpu", {
    tool_name: "provision_gpu",
    tier: HighRisk,
    required_approvals: 1,
    allowed_recipients: ["aws-ec2-gpu", "gcp-a3-pool", "aliyun-ecs-gpu"],
    blocked_recipients: ["unverified-region"],
  })
  tools.set("rotate_secrets", {
    tool_name: "rotate_secrets",
    tier: HighRisk,
    required_approvals: 2,
    allowed_recipients: ["kms-prod", "vault-primary"],
    blocked_recipients: [],
  })
  tools.set("destroy_production_db", {
    tool_name: "destroy_production_db",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })
  tools.set("shell_exec", {
    tool_name: "shell_exec",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })

  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: ["unverified-region", "public-anonymous-bucket"],
    proposal_ttl_seconds: 1800L,
    max_safe_amount: 1000000000000L,
  }
}

///|
/// Guardrail preset tailored for API Billing & LLM Token Top-Up agents.
/// Isolates USD, CNY, and TOKENS budgets with strict anti-burst and
/// anti-structuring limits against runaway agent retry loops.
pub fn api_billing_policy() -> PolicyConfig {
  let assets : Map[String, AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 30000L, // $300.00
    daily_limit: 80000L, // $800.00
    window_seconds: 86400L,
    approval_threshold: 10000L, // $100.00
    max_tx_per_window: 6,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8500L,
  })
  assets.set("CNY", {
    asset: "CNY",
    decimals: 2,
    max_single_amount: 200000L, // CNY 2,000.00
    daily_limit: 500000L, // CNY 5,000.00
    window_seconds: 86400L,
    approval_threshold: 70000L, // CNY 700.00
    max_tx_per_window: 6,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8500L,
  })
  assets.set("TOKENS", {
    asset: "TOKENS",
    decimals: 0,
    max_single_amount: 500000L,
    daily_limit: 2000000L,
    window_seconds: 86400L,
    approval_threshold: 250000L,
    max_tx_per_window: 12,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 300L,
    structuring_min_count: 4,
    structuring_ratio_bps: 9000L,
  })

  let tools : Map[String, ToolRule] = Map([])
  tools.set("topup_llm_credits", {
    tool_name: "topup_llm_credits",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: [
      "openai-api", "anthropic-api", "google-ai-studio", "moonbit-cloud-api",
    ],
    blocked_recipients: ["unverified-reseller"],
  })
  tools.set("update_quota_tier", {
    tool_name: "update_quota_tier",
    tier: HighRisk,
    required_approvals: 1,
    allowed_recipients: ["openai-api", "anthropic-api", "google-ai-studio"],
    blocked_recipients: [],
  })
  tools.set("change_billing_card", {
    tool_name: "change_billing_card",
    tier: HighRisk,
    required_approvals: 2,
    allowed_recipients: ["stripe-billing-portal", "enterprise-billing"],
    blocked_recipients: [],
  })
  tools.set("export_api_keys", {
    tool_name: "export_api_keys",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })

  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: ["unverified-reseller", "shadow-proxy"],
    proposal_ttl_seconds: 1200L,
    max_safe_amount: 1000000000000L,
  }
}

///|
/// Guardrail preset tailored for Corporate Treasury & Stablecoin Settlement
/// agents. Uses strict global allowlists, 2-of-2 / 3-of-3 multi-sig gates,
/// tight velocity windows, and micro-unit integer precision for USDC (6 decimals).
pub fn treasury_policy() -> PolicyConfig {
  let assets : Map[String, AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 250000L, // $2,500.00
    daily_limit: 500000L, // $5,000.00
    window_seconds: 86400L,
    approval_threshold: 50000L, // $500.00
    max_tx_per_window: 4,
    velocity_window_seconds: 600L,
    structuring_window_seconds: 900L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8000L,
  })
  assets.set("USDC", {
    asset: "USDC",
    decimals: 6,
    max_single_amount: 2500000000L, // 2,500.000000 USDC
    daily_limit: 5000000000L, // 5,000.000000 USDC
    window_seconds: 86400L,
    approval_threshold: 500000000L, // 500.000000 USDC
    max_tx_per_window: 4,
    velocity_window_seconds: 600L,
    structuring_window_seconds: 900L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8000L,
  })
  assets.set("EUR", {
    asset: "EUR",
    decimals: 2,
    max_single_amount: 200000L, // EUR 2,000.00
    daily_limit: 400000L, // EUR 4,000.00
    window_seconds: 86400L,
    approval_threshold: 40000L, // EUR 400.00
    max_tx_per_window: 4,
    velocity_window_seconds: 600L,
    structuring_window_seconds: 900L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8000L,
  })

  let tools : Map[String, ToolRule] = Map([])
  tools.set("pay_invoice", {
    tool_name: "pay_invoice",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: [
      "custody-clearing", "payroll-escrow", "vendor-clearing",
    ],
    blocked_recipients: ["offshore-shell"],
  })
  tools.set("wire_settlement", {
    tool_name: "wire_settlement",
    tier: HighRisk,
    required_approvals: 2,
    allowed_recipients: ["custody-clearing", "treasury-cold-vault"],
    blocked_recipients: [],
  })
  tools.set("rebalance_cold_vault", {
    tool_name: "rebalance_cold_vault",
    tier: HighRisk,
    required_approvals: 3,
    allowed_recipients: ["treasury-cold-vault"],
    blocked_recipients: [],
  })
  tools.set("export_private_keys", {
    tool_name: "export_private_keys",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })

  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [
      "custody-clearing", "payroll-escrow", "vendor-clearing", "treasury-cold-vault",
    ],
    global_blocked_recipients: [
      "sanctioned-entity", "darknet-escrow", "offshore-shell",
    ],
    proposal_ttl_seconds: 900L,
    max_safe_amount: 100000000000000L,
  }
}

///|
/// Ultra-hardened institutional Treasury preset (`treasury_strict`).
/// Covers `USD`, `USDC` (6 decimals), `EUR`, and `BTC_SATS` (8-decimal satoshis),
/// enforces zero auto-approve on wire/vault moves, strict global allowlist,
/// tight 600s proposal TTL, and aggressive 75% anti-structuring detection.
pub fn treasury_strict_policy() -> PolicyConfig {
  let assets : Map[String, AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 100000L, // $1,000.00
    daily_limit: 250000L, // $2,500.00
    window_seconds: 86400L,
    approval_threshold: 10000L, // $100.00
    max_tx_per_window: 3,
    velocity_window_seconds: 900L,
    structuring_window_seconds: 1200L,
    structuring_min_count: 2,
    structuring_ratio_bps: 7500L,
  })
  assets.set("USDC", {
    asset: "USDC",
    decimals: 6,
    max_single_amount: 1000000000L, // 1,000.000000 USDC
    daily_limit: 2500000000L, // 2,500.000000 USDC
    window_seconds: 86400L,
    approval_threshold: 100000000L, // 100.000000 USDC
    max_tx_per_window: 3,
    velocity_window_seconds: 900L,
    structuring_window_seconds: 1200L,
    structuring_min_count: 2,
    structuring_ratio_bps: 7500L,
  })
  assets.set("EUR", {
    asset: "EUR",
    decimals: 2,
    max_single_amount: 90000L, // EUR 900.00
    daily_limit: 200000L, // EUR 2,000.00
    window_seconds: 86400L,
    approval_threshold: 10000L, // EUR 100.00
    max_tx_per_window: 3,
    velocity_window_seconds: 900L,
    structuring_window_seconds: 1200L,
    structuring_min_count: 2,
    structuring_ratio_bps: 7500L,
  })
  assets.set("BTC_SATS", {
    asset: "BTC_SATS",
    decimals: 8,
    max_single_amount: 10000000L, // 0.10000000 BTC
    daily_limit: 25000000L, // 0.25000000 BTC
    window_seconds: 86400L,
    approval_threshold: 1000000L, // 0.01000000 BTC
    max_tx_per_window: 2,
    velocity_window_seconds: 1800L,
    structuring_window_seconds: 3600L,
    structuring_min_count: 2,
    structuring_ratio_bps: 7500L,
  })

  let tools : Map[String, ToolRule] = Map([])
  tools.set("pay_invoice", {
    tool_name: "pay_invoice",
    tier: HighRisk,
    required_approvals: 1,
    allowed_recipients: ["custody-clearing", "payroll-escrow"],
    blocked_recipients: ["offshore-shell"],
  })
  tools.set("wire_settlement", {
    tool_name: "wire_settlement",
    tier: HighRisk,
    required_approvals: 2,
    allowed_recipients: ["custody-clearing", "treasury-cold-vault"],
    blocked_recipients: [],
  })
  tools.set("rebalance_cold_vault", {
    tool_name: "rebalance_cold_vault",
    tier: HighRisk,
    required_approvals: 3,
    allowed_recipients: ["treasury-cold-vault"],
    blocked_recipients: [],
  })
  tools.set("export_private_keys", {
    tool_name: "export_private_keys",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })
  tools.set("override_signing_quorum", {
    tool_name: "override_signing_quorum",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })

  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [
      "custody-clearing", "payroll-escrow", "treasury-cold-vault",
    ],
    global_blocked_recipients: [
      "sanctioned-entity", "darknet-escrow", "offshore-shell", "mixer-pool",
    ],
    proposal_ttl_seconds: 600L,
    max_safe_amount: 100000000000000L,
  }
}

///|
/// Developer & staging sandbox preset (`dev_sandbox`).
/// Uses isolated `TEST_USD`, `SANDBOX_TOKENS`, and `COMPUTE_UNITS` budgets with
/// fast iteration velocity while strictly blocking production/destructive tools.
pub fn dev_sandbox_policy() -> PolicyConfig {
  let assets : Map[String, AssetPolicy] = Map([])
  assets.set("TEST_USD", {
    asset: "TEST_USD",
    decimals: 2,
    max_single_amount: 5000L, // $50.00 test credit
    daily_limit: 20000L, // $200.00 test credit
    window_seconds: 86400L,
    approval_threshold: 2500L, // $25.00
    max_tx_per_window: 30,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 300L,
    structuring_min_count: 5,
    structuring_ratio_bps: 9000L,
  })
  assets.set("SANDBOX_TOKENS", {
    asset: "SANDBOX_TOKENS",
    decimals: 0,
    max_single_amount: 200000L,
    daily_limit: 1000000L,
    window_seconds: 86400L,
    approval_threshold: 150000L,
    max_tx_per_window: 50,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 300L,
    structuring_min_count: 5,
    structuring_ratio_bps: 9000L,
  })
  assets.set("COMPUTE_UNITS", {
    asset: "COMPUTE_UNITS",
    decimals: 0,
    max_single_amount: 16L,
    daily_limit: 64L,
    window_seconds: 86400L,
    approval_threshold: 12L,
    max_tx_per_window: 20,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 300L,
    structuring_min_count: 4,
    structuring_ratio_bps: 9000L,
  })

  let tools : Map[String, ToolRule] = Map([])
  tools.set("sandbox_pay", {
    tool_name: "sandbox_pay",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: [
      "staging-mock-bank", "local-llm-proxy", "dev-k8s-cluster",
    ],
    blocked_recipients: ["prod-bank-gateway"],
  })
  tools.set("deploy_staging", {
    tool_name: "deploy_staging",
    tier: HighRisk,
    required_approvals: 1,
    allowed_recipients: ["dev-k8s-cluster"],
    blocked_recipients: ["prod-k8s-cluster"],
  })
  tools.set("shell_exec", {
    tool_name: "shell_exec",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })
  tools.set("drop_production_db", {
    tool_name: "drop_production_db",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })

  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [
      "staging-mock-bank", "local-llm-proxy", "dev-k8s-cluster",
    ],
    global_blocked_recipients: ["prod-bank-gateway", "prod-k8s-cluster"],
    proposal_ttl_seconds: 3600L,
    max_safe_amount: 100000000000L,
  }
}

///|
/// High-frequency autonomous API & micro-payment agent preset
/// (`high_freq_api_agent`). Supports bursty `API_CALLS` and `TOKENS` traffic
/// while capping single micro-payments in `USD` and gating tier/key changes.
pub fn high_freq_api_agent_policy() -> PolicyConfig {
  let assets : Map[String, AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 5000L, // $50.00 micro-tx cap
    daily_limit: 50000L, // $500.00 daily cap
    window_seconds: 86400L,
    approval_threshold: 2000L, // $20.00
    max_tx_per_window: 20,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 300L,
    structuring_min_count: 4,
    structuring_ratio_bps: 8500L,
  })
  assets.set("TOKENS", {
    asset: "TOKENS",
    decimals: 0,
    max_single_amount: 1000000L,
    daily_limit: 10000000L,
    window_seconds: 86400L,
    approval_threshold: 500000L,
    max_tx_per_window: 60,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 180L,
    structuring_min_count: 5,
    structuring_ratio_bps: 9000L,
  })
  assets.set("API_CALLS", {
    asset: "API_CALLS",
    decimals: 0,
    max_single_amount: 5000L,
    daily_limit: 50000L,
    window_seconds: 86400L,
    approval_threshold: 2500L,
    max_tx_per_window: 60,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 180L,
    structuring_min_count: 5,
    structuring_ratio_bps: 9000L,
  })

  let tools : Map[String, ToolRule] = Map([])
  tools.set("call_inference_api", {
    tool_name: "call_inference_api",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: [
      "openai-api", "anthropic-api", "google-ai-studio", "moonbit-cloud-api",
    ],
    blocked_recipients: ["unverified-proxy"],
  })
  tools.set("micro_pay_tool", {
    tool_name: "micro_pay_tool",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: ["x402-tool-gateway", "search-api-meter"],
    blocked_recipients: ["unverified-proxy"],
  })
  tools.set("upgrade_rate_tier", {
    tool_name: "upgrade_rate_tier",
    tier: HighRisk,
    required_approvals: 1,
    allowed_recipients: ["openai-api", "anthropic-api", "google-ai-studio"],
    blocked_recipients: [],
  })
  tools.set("rotate_api_billing_key", {
    tool_name: "rotate_api_billing_key",
    tier: HighRisk,
    required_approvals: 2,
    allowed_recipients: ["enterprise-billing", "kms-prod"],
    blocked_recipients: [],
  })
  tools.set("export_api_keys", {
    tool_name: "export_api_keys",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })
  tools.set("shell_exec", {
    tool_name: "shell_exec",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
    blocked_recipients: [],
  })

  {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: ["unverified-proxy", "shadow-reseller"],
    proposal_ttl_seconds: 900L,
    max_safe_amount: 1000000000000L,
  }
}

///|
/// Builds the `PolicyConfig` corresponding to a `PolicyPreset`.
pub fn policy_for_preset(preset : PolicyPreset) -> PolicyConfig {
  match preset {
    CloudOps => cloud_ops_policy()
    ApiBilling => api_billing_policy()
    Treasury => treasury_policy()
    TreasuryStrict => treasury_strict_policy()
    DevSandbox => dev_sandbox_policy()
    HighFreqApiAgent => high_freq_api_agent_policy()
  }
}
