///|
/// Production-ready built-in guardrail presets for three common AI Agent
/// operating domains:
/// - `CloudOps`: cloud infrastructure scaling, GPU provisioning, and secret rotation
/// - `ApiBilling`: LLM token / API credit replenishment and quota management
/// - `Treasury`: multi-currency corporate disbursements and cold-vault rebalancing

///|
#derive(Eq, Debug)
pub(all) enum PolicyPreset {
  CloudOps
  ApiBilling
  Treasury
}

///|
pub fn PolicyPreset::name(self : PolicyPreset) -> String {
  match self {
    CloudOps => "cloud-ops"
    ApiBilling => "api-billing"
    Treasury => "treasury"
  }
}

///|
pub fn all_presets() -> Array[PolicyPreset] {
  [CloudOps, ApiBilling, Treasury]
}

///|
/// Resolves a canonical preset identifier (`"cloud-ops"`, `"api-billing"`,
/// `"treasury"`, case-insensitive) into a typed `PolicyPreset`.
pub fn preset_from_name(name : String) -> PolicyPreset? {
  match ascii_lower(name) {
    "cloud-ops" | "cloud_ops" | "cloudops" => Some(CloudOps)
    "api-billing" | "api_billing" | "apibilling" => Some(ApiBilling)
    "treasury" => Some(Treasury)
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
/// Builds the `PolicyConfig` corresponding to a `PolicyPreset`.
pub fn policy_for_preset(preset : PolicyPreset) -> PolicyConfig {
  match preset {
    CloudOps => cloud_ops_policy()
    ApiBilling => api_billing_policy()
    Treasury => treasury_policy()
  }
}
