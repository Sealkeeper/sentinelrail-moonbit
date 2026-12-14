///|
/// Core domain types, policies, requests, decisions, proposals, and errors
/// for SentinelRail — deterministic AI Agent budget and policy guardrail engine.

///|
/// Risk tier assigned to a tool callable by an AI Agent.
#derive(Eq, Debug)
pub(all) enum ToolTier {
  LowRisk
  HighRisk
  Forbidden
}

///|
/// Deterministic integer minor-unit budget policy for a single asset
/// (e.g., USD in cents, CNY in fen, USDC in micro-units, LLM credits in tokens).
#derive(Eq, Debug)
pub(all) struct AssetPolicy {
  asset : String
  decimals : Int32
  max_single_amount : Int64
  daily_limit : Int64
  window_seconds : Int64
  approval_threshold : Int64
  max_tx_per_window : Int32
  velocity_window_seconds : Int64
  structuring_window_seconds : Int64
  structuring_min_count : Int32
  structuring_ratio_bps : Int64
}

///|
/// Policy rule governing a specific AI Agent tool.
#derive(Eq, Debug)
pub(all) struct ToolRule {
  tool_name : String
  tier : ToolTier
  required_approvals : Int32
  allowed_recipients : Array[String]
  blocked_recipients : Array[String]
}

///|
/// Per-recipient cooldown window and duplicate-request burst guard settings.
/// Setting any window or limit to `<= 0` disables that specific check.
#derive(Eq, Debug)
pub(all) struct CooldownPolicy {
  recipient_cooldown_seconds : Int64
  duplicate_burst_window_seconds : Int64
  max_duplicate_burst : Int32
}

///|
pub fn CooldownPolicy::disabled() -> CooldownPolicy {
  {
    recipient_cooldown_seconds: 0L,
    duplicate_burst_window_seconds: 0L,
    max_duplicate_burst: 0,
  }
}

///|
pub fn CooldownPolicy::strict_default() -> CooldownPolicy {
  {
    recipient_cooldown_seconds: 30L,
    duplicate_burst_window_seconds: 60L,
    max_duplicate_burst: 2,
  }
}

///|
/// Full guardrail configuration governing assets, tools, recipients, and TTLs.
#derive(Eq, Debug)
pub(all) struct PolicyConfig {
  assets : Map[String, AssetPolicy]
  tools : Map[String, ToolRule]
  default_allow_unlisted_tools : Bool
  global_allowed_recipients : Array[String]
  global_blocked_recipients : Array[String]
  proposal_ttl_seconds : Int64
  max_safe_amount : Int64
}

///|
/// Action request submitted by an AI Agent with deterministic caller clock.
/// `amount` MUST be expressed in integer minor units (e.g., 1000 = $10.00).
#derive(Eq, Debug)
pub(all) struct ActionRequest {
  idempotency_key : String
  agent_id : String
  tool_name : String
  asset : String
  amount : Int64
  recipient : String
  timestamp : Int64
  memo : String
}

///|
/// Exhaustive, strongly-typed reasons why SentinelRail denies an action.
#derive(Eq, Debug)
pub(all) enum GuardViolation {
  InvalidAmount(String)
  UnknownAsset(String)
  UnlistedTool(String)
  ForbiddenTool(String)
  PromptInjectionSuspected(String)
  RecipientBlocked(String)
  RecipientNotWhitelisted(String)
  SingleTxLimitExceeded(Int64, Int64)
  DailyLimitExceeded(Int64, Int64)
  VelocityLimitExceeded(Int32, Int32)
  StructuringDetected(Int32, Int64, Int64)
  RecipientCooldownActive(String, Int64)
  DuplicateBurstDetected(String, Int32, Int32)
  ReplayDetected(String)
}

///|
/// Deterministic policy verdict for an ActionRequest.
#derive(Eq, Debug)
pub(all) enum Decision {
  Allow(String)
  RequireApproval(String, Int32)
  Deny(GuardViolation)
}

///|
/// Lifecycle state of a two-phase / multi-signature approval proposal.
#derive(Eq, Debug)
pub(all) enum ProposalStatus {
  Draft
  PendingApproval
  Approved
  Rejected
  Executed
  Expired
}

///|
/// Stateful approval proposal tracking multi-sig endorsements and expiry.
#derive(Eq, Debug)
pub(all) struct Proposal {
  proposal_id : String
  idempotency_key : String
  request_fingerprint : String
  request : ActionRequest
  mut status : ProposalStatus
  required_approvals : Int32
  approvers : Array[String]
  mut rejector : String?
  mut rejection_reason : String?
  created_at : Int64
  expires_at : Int64
  mut executed_at : Int64?
}

///|
/// Errors raised by invalid approval state-machine transitions.
#derive(Eq, Debug)
pub suberror StateError {
  ProposalNotFound(String)
  InvalidTransition(String, String)
  DuplicateApprover(String)
  ProposalExpired(String)
  BudgetRevalidationFailed(String)
  EmptyApprover
}

///|
pub fn ToolTier::label(self : ToolTier) -> String {
  match self {
    LowRisk => "LOW_RISK"
    HighRisk => "HIGH_RISK"
    Forbidden => "FORBIDDEN"
  }
}

///|
pub fn ProposalStatus::label(self : ProposalStatus) -> String {
  match self {
    Draft => "DRAFT"
    PendingApproval => "PENDING_APPROVAL"
    Approved => "APPROVED"
    Rejected => "REJECTED"
    Executed => "EXECUTED"
    Expired => "EXPIRED"
  }
}

///|
pub fn GuardViolation::code(self : GuardViolation) -> String {
  match self {
    InvalidAmount(_) => "INVALID_AMOUNT"
    UnknownAsset(_) => "UNKNOWN_ASSET"
    UnlistedTool(_) => "UNLISTED_TOOL"
    ForbiddenTool(_) => "FORBIDDEN_TOOL"
    PromptInjectionSuspected(_) => "PROMPT_INJECTION_SUSPECTED"
    RecipientBlocked(_) => "RECIPIENT_BLOCKED"
    RecipientNotWhitelisted(_) => "RECIPIENT_NOT_WHITELISTED"
    SingleTxLimitExceeded(_, _) => "SINGLE_TX_LIMIT_EXCEEDED"
    DailyLimitExceeded(_, _) => "DAILY_LIMIT_EXCEEDED"
    VelocityLimitExceeded(_, _) => "VELOCITY_LIMIT_EXCEEDED"
    StructuringDetected(_, _, _) => "STRUCTURING_DETECTED"
    RecipientCooldownActive(_, _) => "RECIPIENT_COOLDOWN_ACTIVE"
    DuplicateBurstDetected(_, _, _) => "DUPLICATE_BURST_DETECTED"
    ReplayDetected(_) => "REPLAY_DETECTED"
  }
}

///|
pub fn GuardViolation::message(self : GuardViolation) -> String {
  match self {
    InvalidAmount(reason) => "Invalid amount: " + reason
    UnknownAsset(asset) => "Unknown asset policy: " + asset
    UnlistedTool(tool) => "Tool is not allowlisted: " + tool
    ForbiddenTool(tool) => "Tool is strictly forbidden: " + tool
    PromptInjectionSuspected(reason) =>
      "Prompt injection / escalation pattern blocked: " + reason
    RecipientBlocked(r) => "Recipient is on blocklist: " + r
    RecipientNotWhitelisted(r) => "Recipient is not on allowlist: " + r
    SingleTxLimitExceeded(req, max) =>
      "Single tx limit exceeded: requested " +
      req.to_string() +
      " > max " +
      max.to_string()
    DailyLimitExceeded(projected, limit) =>
      "Rolling daily limit exceeded: projected " +
      projected.to_string() +
      " > limit " +
      limit.to_string()
    VelocityLimitExceeded(count, max) =>
      "Velocity rate limit exceeded: " +
      count.to_string() +
      " txns in window (max " +
      max.to_string() +
      ")"
    StructuringDetected(count, total, threshold) =>
      "Anti-structuring guard triggered: " +
      count.to_string() +
      " rapid txns totaling " +
      total.to_string() +
      " >= structuring threshold " +
      threshold.to_string()
    RecipientCooldownActive(recipient, remaining) =>
      "Per-recipient cooldown active for " +
      recipient +
      ": retry after " +
      remaining.to_string() +
      "s"
    DuplicateBurstDetected(sig, seen, max_allowed) =>
      "Duplicate request burst blocked (" +
      sig +
      "): " +
      seen.to_string() +
      " matching requests in window (max " +
      max_allowed.to_string() +
      ")"
    ReplayDetected(reason) => "Idempotency / replay violation: " + reason
  }
}

///|
pub fn StateError::message(self : StateError) -> String {
  match self {
    ProposalNotFound(id) => "Proposal not found: " + id
    InvalidTransition(from, to) =>
      "Invalid state transition from " + from + " to " + to
    DuplicateApprover(actor) => "Duplicate approver rejected: " + actor
    ProposalExpired(id) => "Proposal has expired: " + id
    BudgetRevalidationFailed(reason) =>
      "Execution-time budget revalidation failed: " + reason
    EmptyApprover => "Approver identity cannot be empty"
  }
}
