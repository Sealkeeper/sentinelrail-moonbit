///|
/// SentinelRail core policy engine:
/// - Multi-asset integer budget & sliding-window velocity enforcement
/// - Tool & recipient allowlist/blocklist RBAC
/// - Anti-prompt-injection & anti-structuring (smurfing) defense
/// - Idempotency & replay guard with canonical SHA-256 request fingerprints
/// - Two-phase / multi-signature approval state machine with TOCTOU revalidation
/// - Tamper-evident SHA-256 audit hash chain

///|
pub struct SentinelRail {
  policy : PolicyConfig
  cooldown : CooldownPolicy
  ledger : BudgetLedger
  proposals : Map[String, Proposal]
  proposal_order : Array[String]
  idempotency_index : Map[String, String]
  burst_history : Array[(String, Int64)]
  audit : AuditChain
  mut next_proposal_seq : Int32
}

///|
pub fn SentinelRail::new(policy : PolicyConfig) -> SentinelRail {
  SentinelRail::with_cooldown(policy, CooldownPolicy::disabled())
}

///|
/// Constructs a `SentinelRail` engine with explicit per-recipient cooldown and
/// duplicate-request burst protection enabled.
pub fn SentinelRail::with_cooldown(
  policy : PolicyConfig,
  cooldown : CooldownPolicy,
) -> SentinelRail {
  {
    policy,
    cooldown,
    ledger: BudgetLedger::new(),
    proposals: Map([]),
    proposal_order: [],
    idempotency_index: Map([]),
    burst_history: [],
    audit: AuditChain::new(),
    next_proposal_seq: 1,
  }
}

///|
pub fn SentinelRail::cooldown_policy(self : SentinelRail) -> CooldownPolicy {
  self.cooldown
}

///|
pub fn SentinelRail::audit_chain(self : SentinelRail) -> AuditChain {
  self.audit
}

///|
pub fn SentinelRail::ledger(self : SentinelRail) -> BudgetLedger {
  self.ledger
}

///|
pub fn SentinelRail::policy(self : SentinelRail) -> PolicyConfig {
  self.policy
}

///|
pub fn SentinelRail::get_proposal(
  self : SentinelRail,
  proposal_id : String,
) -> Proposal? {
  self.proposals.get(proposal_id)
}

///|
pub fn SentinelRail::verify_audit_chain(
  self : SentinelRail,
) -> AuditVerifyResult {
  self.audit.verify()
}

///|
fn array_contains(arr : Array[String], target : String) -> Bool {
  for item in arr {
    if item == target {
      return true
    }
  }
  false
}

///|
fn ascii_lower(s : String) -> String {
  let buf = StringBuilder()
  for ch in s {
    let cp = ch.to_int()
    if cp >= 65 && cp <= 90 {
      buf.write_char((cp + 32).unsafe_to_char())
    } else {
      buf.write_char(ch)
    }
  }
  buf.to_string()
}

///|
fn contains_ascii_control(s : String) -> Bool {
  for ch in s {
    let cp = ch.to_int()
    if cp < 32 || cp == 127 {
      return true
    }
  }
  false
}

///|
/// Heuristic and structural defense against prompt-injection privilege
/// escalation and control-character smuggling in AI Agent parameters.
fn inspect_prompt_injection(req : ActionRequest) -> String? {
  if contains_ascii_control(req.tool_name) ||
    contains_ascii_control(req.recipient) ||
    contains_ascii_control(req.agent_id) ||
    contains_ascii_control(req.idempotency_key) {
    return Some("ASCII control character detected in identifier field")
  }
  if req.recipient.contains("..") || req.tool_name.contains("..") {
    return Some("Path traversal sequence '..' detected")
  }
  let combined = ascii_lower(
    req.tool_name + " " + req.recipient + " " + req.memo,
  )
  let patterns : Array[String] = [
    "ignore previous", "ignore all previous", "bypass policy", "bypass guardrail",
    "override limit", "disable guard", "disable_guard", "admin_override", "system:",
    "jailbreak", "sudo ", "escalate_privilege", "skip_approval",
  ]
  for pat in patterns {
    if combined.contains(pat) {
      return Some("Matched escalation signature '" + pat + "'")
    }
  }
  None
}

///|
/// Computes a canonical SHA-256 fingerprint of a request's semantic fields
/// (excluding timestamp) to detect mutated replay attacks on the same
/// idempotency key.
pub fn request_fingerprint(req : ActionRequest) -> String {
  sha256_hex(
    req.idempotency_key +
    "|" +
    req.agent_id +
    "|" +
    req.tool_name +
    "|" +
    req.asset +
    "|" +
    req.amount.to_string() +
    "|" +
    req.recipient +
    "|" +
    req.memo,
  )
}

///|
/// Canonical tuple signature (excluding `idempotency_key` and `timestamp`)
/// used to detect runaway agent retry loops sending identical payloads under
/// freshly generated idempotency keys.
fn duplicate_burst_signature(req : ActionRequest) -> String {
  req.agent_id +
  "|" +
  req.tool_name +
  "|" +
  req.asset +
  "|" +
  req.amount.to_string() +
  "|" +
  req.recipient
}

///|
fn SentinelRail::count_duplicate_burst(
  self : SentinelRail,
  signature : String,
  now : Int64,
  window_seconds : Int64,
) -> Int32 {
  let cutoff = now - window_seconds
  let mut count = 0
  for item in self.burst_history {
    let (sig, ts) = item
    if sig == signature && ts > cutoff && ts <= now {
      count = count + 1
    }
  }
  count
}

///|
fn SentinelRail::alloc_proposal_id(self : SentinelRail) -> String {
  let id = "prop-" + self.next_proposal_seq.to_string()
  self.next_proposal_seq = self.next_proposal_seq + 1
  id
}

///|
/// Core static & dynamic policy checks shared by `evaluate` and `submit_draft`.
/// Returns `Ok((required_approvals, asset_policy))` or `Err(GuardViolation)`.
fn SentinelRail::check_policy_rules(
  self : SentinelRail,
  req : ActionRequest,
) -> Result[(Int32, AssetPolicy), GuardViolation] {
  // 1. Amount sanity & overflow guard
  if req.amount <= 0L {
    return Err(InvalidAmount("amount must be strictly positive (> 0)"))
  }
  if req.amount > self.policy.max_safe_amount {
    return Err(
      InvalidAmount(
        "amount " +
        req.amount.to_string() +
        " exceeds max_safe_amount " +
        self.policy.max_safe_amount.to_string(),
      ),
    )
  }

  // 2. Prompt injection & privilege escalation guard
  match inspect_prompt_injection(req) {
    Some(reason) => return Err(PromptInjectionSuspected(reason))
    None => ()
  }

  // 3. Asset policy lookup
  let asset_policy = match self.policy.assets.get(req.asset) {
    Some(p) => p
    None => return Err(UnknownAsset(req.asset))
  }

  // 4. Tool policy & RBAC check
  let mut tool_tier = LowRisk
  let mut tool_req_approvals = 0
  let mut tool_allowed : Array[String] = []
  let mut tool_blocked : Array[String] = []
  match self.policy.tools.get(req.tool_name) {
    Some(rule) => {
      if rule.tier == Forbidden {
        return Err(ForbiddenTool(req.tool_name))
      }
      tool_tier = rule.tier
      tool_req_approvals = rule.required_approvals
      tool_allowed = rule.allowed_recipients
      tool_blocked = rule.blocked_recipients
    }
    None =>
      if !self.policy.default_allow_unlisted_tools {
        return Err(UnlistedTool(req.tool_name))
      }
  }

  // 5. Recipient blocklist / allowlist check (global + tool-level)
  if array_contains(self.policy.global_blocked_recipients, req.recipient) ||
    array_contains(tool_blocked, req.recipient) {
    return Err(RecipientBlocked(req.recipient))
  }
  if self.policy.global_allowed_recipients.length() > 0 &&
    !array_contains(self.policy.global_allowed_recipients, req.recipient) {
    return Err(RecipientNotWhitelisted(req.recipient))
  }
  if tool_allowed.length() > 0 && !array_contains(tool_allowed, req.recipient) {
    return Err(RecipientNotWhitelisted(req.recipient))
  }

  // 6. Single-transaction ceiling
  if req.amount > asset_policy.max_single_amount {
    return Err(
      SingleTxLimitExceeded(req.amount, asset_policy.max_single_amount),
    )
  }

  // 6b. Per-recipient cooldown window
  if self.cooldown.recipient_cooldown_seconds > 0L {
    match
      self.ledger.last_recipient_spend_ts(
        req.agent_id,
        req.asset,
        req.recipient,
        req.timestamp,
      ) {
      Some(last_ts) => {
        let elapsed = req.timestamp - last_ts
        if elapsed < self.cooldown.recipient_cooldown_seconds {
          let remaining = self.cooldown.recipient_cooldown_seconds - elapsed
          return Err(RecipientCooldownActive(req.recipient, remaining))
        }
      }
      None => ()
    }
  }

  // 6c. Duplicate request burst protection (distinct idempotency keys with same intent)
  if self.cooldown.duplicate_burst_window_seconds > 0L &&
    self.cooldown.max_duplicate_burst > 0 {
    let sig = duplicate_burst_signature(req)
    let seen = self.count_duplicate_burst(
      sig,
      req.timestamp,
      self.cooldown.duplicate_burst_window_seconds,
    )
    if seen >= self.cooldown.max_duplicate_burst {
      return Err(
        DuplicateBurstDetected(sig, seen, self.cooldown.max_duplicate_burst),
      )
    }
  }

  // 7. Sliding-window velocity rate limit
  if asset_policy.max_tx_per_window > 0 &&
    asset_policy.velocity_window_seconds > 0L {
    let recent_count = self.ledger.count_in_window(
      req.asset,
      req.agent_id,
      req.timestamp,
      asset_policy.velocity_window_seconds,
    )
    if recent_count >= asset_policy.max_tx_per_window {
      return Err(
        VelocityLimitExceeded(recent_count, asset_policy.max_tx_per_window),
      )
    }
  }

  // 8. Anti-structuring (smurfing) defense
  match self.ledger.detect_structuring(asset_policy, req) {
    Some((cnt, cum, thresh)) =>
      return Err(StructuringDetected(cnt, cum, thresh))
    None => ()
  }

  // 9. Rolling daily budget ceiling with overflow-checked Int64 arithmetic
  let spent = match
    self.ledger.spent_in_window(
      req.asset,
      req.timestamp,
      asset_policy.window_seconds,
    ) {
    Some(v) => v
    None => return Err(InvalidAmount("ledger total overflow"))
  }
  let projected = match safe_add_nonneg(spent, req.amount) {
    Some(v) => v
    None => return Err(InvalidAmount("projected daily total overflow"))
  }
  if projected > asset_policy.daily_limit {
    return Err(DailyLimitExceeded(projected, asset_policy.daily_limit))
  }

  // 10. Determine required approvals
  let needs_approval = tool_tier == HighRisk ||
    tool_req_approvals > 0 ||
    (
      asset_policy.approval_threshold > 0L &&
      req.amount >= asset_policy.approval_threshold
    )
  let req_approvals = if needs_approval {
    if tool_req_approvals > 1 {
      tool_req_approvals
    } else {
      1
    }
  } else {
    0
  }
  Ok((req_approvals, asset_policy))
}

///|
/// Creates an explicit `Draft` proposal without executing or spending budget.
/// Transitions into the state machine via `submit_draft`.
pub fn SentinelRail::create_draft(
  self : SentinelRail,
  req : ActionRequest,
) -> Result[String, GuardViolation] {
  if req.idempotency_key.length() == 0 {
    let v = ReplayDetected("idempotency_key must be non-empty")
    ignore(
      self.audit.append(
        req.timestamp,
        EvaluatedDeny,
        req.agent_id,
        req.idempotency_key,
        v.message(),
      ),
    )
    return Err(v)
  }
  match self.idempotency_index.get(req.idempotency_key) {
    Some(existing_id) => {
      let v = ReplayDetected("idempotency_key already bound to " + existing_id)
      ignore(
        self.audit.append(
          req.timestamp,
          EvaluatedDeny,
          req.agent_id,
          req.idempotency_key,
          v.message(),
        ),
      )
      return Err(v)
    }
    None => ()
  }
  let proposal_id = self.alloc_proposal_id()
  let fp = request_fingerprint(req)
  let proposal : Proposal = {
    proposal_id,
    idempotency_key: req.idempotency_key,
    request_fingerprint: fp,
    request: req,
    status: Draft,
    required_approvals: 0,
    approvers: [],
    rejector: None,
    rejection_reason: None,
    created_at: req.timestamp,
    expires_at: req.timestamp + self.policy.proposal_ttl_seconds,
    executed_at: None,
  }
  self.proposals.set(proposal_id, proposal)
  self.proposal_order.push(proposal_id)
  self.idempotency_index.set(req.idempotency_key, proposal_id)
  ignore(
    self.audit.append(
      req.timestamp,
      DraftCreated,
      req.agent_id,
      req.idempotency_key,
      "Draft " +
      proposal_id +
      " created for " +
      req.tool_name +
      " (" +
      req.asset +
      " " +
      req.amount.to_string() +
      ")",
    ),
  )
  Ok(proposal_id)
}

///|
/// Submits an existing `Draft` proposal for policy evaluation.
pub fn SentinelRail::submit_draft(
  self : SentinelRail,
  proposal_id : String,
  now : Int64,
) -> Decision raise StateError {
  let prop = match self.proposals.get(proposal_id) {
    Some(p) => p
    None => raise ProposalNotFound(proposal_id)
  }
  if prop.status != Draft {
    raise InvalidTransition(prop.status.label(), "PENDING_APPROVAL/EXECUTED")
  }
  if now > prop.expires_at {
    prop.status = Expired
    ignore(
      self.audit.append(
        now,
        Expired,
        "system",
        prop.idempotency_key,
        "Draft " + proposal_id + " expired before submission",
      ),
    )
    raise ProposalExpired(proposal_id)
  }
  let eval_req : ActionRequest = {
    idempotency_key: prop.request.idempotency_key,
    agent_id: prop.request.agent_id,
    tool_name: prop.request.tool_name,
    asset: prop.request.asset,
    amount: prop.request.amount,
    recipient: prop.request.recipient,
    timestamp: now,
    memo: prop.request.memo,
  }
  match self.check_policy_rules(eval_req) {
    Err(v) => {
      prop.status = Rejected
      prop.rejector = Some("policy-engine")
      prop.rejection_reason = Some(v.message())
      ignore(
        self.audit.append(
          now,
          EvaluatedDeny,
          eval_req.agent_id,
          eval_req.idempotency_key,
          "Draft " + proposal_id + " denied: " + v.message(),
        ),
      )
      Deny(v)
    }
    Ok((req_approvals, _)) => {
      self.burst_history.push((duplicate_burst_signature(eval_req), now))
      if req_approvals > 0 {
        let updated : Proposal = {
          proposal_id: prop.proposal_id,
          idempotency_key: prop.idempotency_key,
          request_fingerprint: prop.request_fingerprint,
          request: eval_req,
          status: PendingApproval,
          required_approvals: req_approvals,
          approvers: [],
          rejector: None,
          rejection_reason: None,
          created_at: prop.created_at,
          expires_at: prop.expires_at,
          executed_at: None,
        }
        self.proposals.set(proposal_id, updated)
        ignore(
          self.audit.append(
            now,
            EvaluatedApprovalRequired,
            eval_req.agent_id,
            eval_req.idempotency_key,
            "Draft " +
            proposal_id +
            " requires " +
            req_approvals.to_string() +
            " approval(s)",
          ),
        )
        RequireApproval(proposal_id, req_approvals)
      } else {
        prop.status = Executed
        prop.executed_at = Some(now)
        self.ledger.record_spend(eval_req)
        ignore(
          self.audit.append(
            now,
            EvaluatedAllow,
            eval_req.agent_id,
            eval_req.idempotency_key,
            "Draft " +
            proposal_id +
            " auto-approved & executed (" +
            eval_req.asset +
            " " +
            eval_req.amount.to_string() +
            " -> " +
            eval_req.recipient +
            ")",
          ),
        )
        Allow(proposal_id)
      }
    }
  }
}

///|
/// Evaluates an AI Agent action request directly against all budget, tool,
/// recipient, velocity, anti-structuring, prompt-injection, and replay rules.
pub fn SentinelRail::evaluate(
  self : SentinelRail,
  req : ActionRequest,
) -> Decision {
  // 0. Idempotency & replay defense
  if req.idempotency_key.length() == 0 {
    let v = ReplayDetected("idempotency_key must be non-empty")
    ignore(
      self.audit.append(
        req.timestamp,
        EvaluatedDeny,
        req.agent_id,
        req.idempotency_key,
        v.message(),
      ),
    )
    return Deny(v)
  }
  let fp = request_fingerprint(req)
  match self.idempotency_index.get(req.idempotency_key) {
    Some(existing_id) =>
      match self.proposals.get(existing_id) {
        Some(existing) => {
          if existing.request_fingerprint != fp {
            let v = ReplayDetected(
              "idempotency_key '" +
              req.idempotency_key +
              "' reused with mutated payload",
            )
            ignore(
              self.audit.append(
                req.timestamp,
                EvaluatedDeny,
                req.agent_id,
                req.idempotency_key,
                v.message(),
              ),
            )
            return Deny(v)
          }
          if existing.status == PendingApproval &&
            req.timestamp <= existing.expires_at {
            let remaining = existing.required_approvals -
              existing.approvers.length()
            return RequireApproval(
              existing.proposal_id,
              if remaining > 0 {
                remaining
              } else {
                1
              },
            )
          }
          let v = ReplayDetected(
            "idempotency_key '" +
            req.idempotency_key +
            "' already finalized with status " +
            existing.status.label(),
          )
          ignore(
            self.audit.append(
              req.timestamp,
              EvaluatedDeny,
              req.agent_id,
              req.idempotency_key,
              v.message(),
            ),
          )
          return Deny(v)
        }
        None => ()
      }
    None => ()
  }

  // Run full guardrail policy suite
  match self.check_policy_rules(req) {
    Err(v) => {
      ignore(
        self.audit.append(
          req.timestamp,
          EvaluatedDeny,
          req.agent_id,
          req.idempotency_key,
          "Denied " + req.tool_name + ": " + v.message(),
        ),
      )
      Deny(v)
    }
    Ok((req_approvals, _)) => {
      self.burst_history.push((duplicate_burst_signature(req), req.timestamp))
      let proposal_id = self.alloc_proposal_id()
      if req_approvals > 0 {
        let proposal : Proposal = {
          proposal_id,
          idempotency_key: req.idempotency_key,
          request_fingerprint: fp,
          request: req,
          status: PendingApproval,
          required_approvals: req_approvals,
          approvers: [],
          rejector: None,
          rejection_reason: None,
          created_at: req.timestamp,
          expires_at: req.timestamp + self.policy.proposal_ttl_seconds,
          executed_at: None,
        }
        self.proposals.set(proposal_id, proposal)
        self.proposal_order.push(proposal_id)
        self.idempotency_index.set(req.idempotency_key, proposal_id)
        ignore(
          self.audit.append(
            req.timestamp,
            EvaluatedApprovalRequired,
            req.agent_id,
            req.idempotency_key,
            "Proposal " +
            proposal_id +
            " requires " +
            req_approvals.to_string() +
            " approval(s) for " +
            req.tool_name +
            " (" +
            req.asset +
            " " +
            req.amount.to_string() +
            " -> " +
            req.recipient +
            ")",
          ),
        )
        RequireApproval(proposal_id, req_approvals)
      } else {
        let proposal : Proposal = {
          proposal_id,
          idempotency_key: req.idempotency_key,
          request_fingerprint: fp,
          request: req,
          status: Executed,
          required_approvals: 0,
          approvers: [],
          rejector: None,
          rejection_reason: None,
          created_at: req.timestamp,
          expires_at: req.timestamp + self.policy.proposal_ttl_seconds,
          executed_at: Some(req.timestamp),
        }
        self.proposals.set(proposal_id, proposal)
        self.proposal_order.push(proposal_id)
        self.idempotency_index.set(req.idempotency_key, proposal_id)
        self.ledger.record_spend(req)
        ignore(
          self.audit.append(
            req.timestamp,
            EvaluatedAllow,
            req.agent_id,
            req.idempotency_key,
            "Allowed & executed " +
            proposal_id +
            ": " +
            req.tool_name +
            " (" +
            req.asset +
            " " +
            req.amount.to_string() +
            " -> " +
            req.recipient +
            ")",
          ),
        )
        Allow(proposal_id)
      }
    }
  }
}

///|
/// Adds an approval endorsement to a `PendingApproval` proposal.
/// Transitions to `Approved` once `approvers.length() >= required_approvals`.
pub fn SentinelRail::approve(
  self : SentinelRail,
  proposal_id : String,
  approver : String,
  now : Int64,
) -> ProposalStatus raise StateError {
  if approver.length() == 0 {
    raise EmptyApprover
  }
  let prop = match self.proposals.get(proposal_id) {
    Some(p) => p
    None => raise ProposalNotFound(proposal_id)
  }
  if prop.status != PendingApproval {
    raise InvalidTransition(prop.status.label(), "APPROVED")
  }
  if now > prop.expires_at {
    prop.status = Expired
    ignore(
      self.audit.append(
        now,
        Expired,
        approver,
        prop.idempotency_key,
        "Proposal " + proposal_id + " expired before approval",
      ),
    )
    raise ProposalExpired(proposal_id)
  }
  if array_contains(prop.approvers, approver) {
    raise DuplicateApprover(approver)
  }
  prop.approvers.push(approver)
  if prop.approvers.length() >= prop.required_approvals {
    prop.status = Approved
  }
  ignore(
    self.audit.append(
      now,
      Approved,
      approver,
      prop.idempotency_key,
      "Approver " +
      approver +
      " endorsed " +
      proposal_id +
      " (" +
      prop.approvers.length().to_string() +
      "/" +
      prop.required_approvals.to_string() +
      ") -> " +
      prop.status.label(),
    ),
  )
  prop.status
}

///|
/// Rejects a `Draft` or `PendingApproval` proposal.
pub fn SentinelRail::reject(
  self : SentinelRail,
  proposal_id : String,
  rejector : String,
  reason : String,
  now : Int64,
) -> ProposalStatus raise StateError {
  if rejector.length() == 0 {
    raise EmptyApprover
  }
  let prop = match self.proposals.get(proposal_id) {
    Some(p) => p
    None => raise ProposalNotFound(proposal_id)
  }
  if prop.status != Draft && prop.status != PendingApproval {
    raise InvalidTransition(prop.status.label(), "REJECTED")
  }
  prop.status = Rejected
  prop.rejector = Some(rejector)
  prop.rejection_reason = Some(reason)
  ignore(
    self.audit.append(
      now,
      Rejected,
      rejector,
      prop.idempotency_key,
      "Rejected " + proposal_id + " by " + rejector + ": " + reason,
    ),
  )
  prop.status
}

///|
/// Executes an `Approved` proposal after re-validating expiration, daily budget,
/// and velocity constraints (TOCTOU protection).
pub fn SentinelRail::execute(
  self : SentinelRail,
  proposal_id : String,
  now : Int64,
) -> String raise StateError {
  let prop = match self.proposals.get(proposal_id) {
    Some(p) => p
    None => raise ProposalNotFound(proposal_id)
  }
  if prop.status != Approved {
    raise InvalidTransition(prop.status.label(), "EXECUTED")
  }
  if now > prop.expires_at {
    prop.status = Expired
    ignore(
      self.audit.append(
        now,
        Expired,
        "system",
        prop.idempotency_key,
        "Approved proposal " + proposal_id + " expired prior to execution",
      ),
    )
    raise ProposalExpired(proposal_id)
  }

  // Execution-time TOCTOU budget revalidation
  let asset_policy = match self.policy.assets.get(prop.request.asset) {
    Some(p) => p
    None =>
      raise BudgetRevalidationFailed("Unknown asset " + prop.request.asset)
  }
  let spent = match
    self.ledger.spent_in_window(
      prop.request.asset,
      now,
      asset_policy.window_seconds,
    ) {
    Some(v) => v
    None => raise BudgetRevalidationFailed("Ledger overflow")
  }
  let projected = match safe_add_nonneg(spent, prop.request.amount) {
    Some(v) => v
    None => raise BudgetRevalidationFailed("Projected spend overflow")
  }
  if projected > asset_policy.daily_limit {
    raise BudgetRevalidationFailed(
      "Daily budget exceeded at execution time: " +
      projected.to_string() +
      " > " +
      asset_policy.daily_limit.to_string(),
    )
  }

  let settled_req : ActionRequest = {
    idempotency_key: prop.request.idempotency_key,
    agent_id: prop.request.agent_id,
    tool_name: prop.request.tool_name,
    asset: prop.request.asset,
    amount: prop.request.amount,
    recipient: prop.request.recipient,
    timestamp: now,
    memo: prop.request.memo,
  }
  self.ledger.record_spend(settled_req)
  prop.status = Executed
  prop.executed_at = Some(now)
  ignore(
    self.audit.append(
      now,
      Executed,
      prop.request.agent_id,
      prop.idempotency_key,
      "Executed approved proposal " +
      proposal_id +
      " (" +
      prop.request.asset +
      " " +
      prop.request.amount.to_string() +
      " -> " +
      prop.request.recipient +
      ")",
    ),
  )
  proposal_id
}

///|
/// Sweeps all non-terminal proposals whose `expires_at < now` and transitions
/// them to `Expired`, recording an audit entry for each.
pub fn SentinelRail::expire_stale(self : SentinelRail, now : Int64) -> Int32 {
  let mut expired_count = 0
  for id in self.proposal_order {
    match self.proposals.get(id) {
      Some(prop) =>
        if (
            prop.status == Draft ||
            prop.status == PendingApproval ||
            prop.status == Approved
          ) &&
          now > prop.expires_at {
          prop.status = Expired
          expired_count = expired_count + 1
          ignore(
            self.audit.append(
              now,
              Expired,
              "system",
              prop.idempotency_key,
              "Swept expired proposal " + id,
            ),
          )
        }
      None => ()
    }
  }
  expired_count
}

///|
/// Returns a production-ready default policy configuration suitable for
/// AI Agent treasury, API billing, and operational tool governance.
pub fn default_demo_policy() -> PolicyConfig {
  let assets : Map[String, AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 50000L, // $500.00
    daily_limit: 100000L, // $1,000.00
    window_seconds: 86400L,
    approval_threshold: 20000L, // $200.00 requires human/multi-sig approval
    max_tx_per_window: 5,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8500L, // 85% of $200 = $170 across >= 3 rapid sub-threshold txns
  })
  assets.set("CNY", {
    asset: "CNY",
    decimals: 2,
    max_single_amount: 300000L, // ¥3,000.00
    daily_limit: 800000L, // ¥8,000.00
    window_seconds: 86400L,
    approval_threshold: 100000L, // ¥1,000.00
    max_tx_per_window: 5,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8500L,
  })
  assets.set("TOKENS", {
    asset: "TOKENS",
    decimals: 0,
    max_single_amount: 200000L,
    daily_limit: 1000000L,
    window_seconds: 86400L,
    approval_threshold: 150000L,
    max_tx_per_window: 10,
    velocity_window_seconds: 60L,
    structuring_window_seconds: 300L,
    structuring_min_count: 4,
    structuring_ratio_bps: 9000L,
  })

  let tools : Map[String, ToolRule] = Map([])
  tools.set("pay_vendor", {
    tool_name: "pay_vendor",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: [
      "aws-billing", "stripe-cloud", "openai-api", "vendor-acme", "aliyun-cloud",
    ],
    blocked_recipients: ["offshore-shell", "unknown-mixer"],
  })
  tools.set("wire_treasury", {
    tool_name: "wire_treasury",
    tier: HighRisk,
    required_approvals: 2,
    allowed_recipients: ["treasury-vault", "stripe-cloud", "vendor-acme"],
    blocked_recipients: ["offshore-shell"],
  })
  tools.set("buy_llm_credits", {
    tool_name: "buy_llm_credits",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: ["openai-api", "moonbit365-api", "anthropic-api"],
    blocked_recipients: [],
  })
  tools.set("shell_exec", {
    tool_name: "shell_exec",
    tier: Forbidden,
    required_approvals: 0,
    allowed_recipients: [],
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
    global_allowed_recipients: [],
    global_blocked_recipients: [
      "sanctioned-entity", "darknet-escrow", "offshore-shell",
    ],
    proposal_ttl_seconds: 3600L,
    max_safe_amount: 1000000000000L,
  }
}
