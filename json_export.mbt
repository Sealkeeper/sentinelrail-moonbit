///|
/// Zero-dependency deterministic JSON serializer for SentinelRail snapshots,
/// decisions, proposals, and SHA-256 audit chains (used by both CLI and JS/WASM bridge).

///|
pub fn json_escape(s : String) -> String {
  let buf = StringBuilder()
  buf.write_char('"')
  for ch in s {
    match ch {
      '"' => buf.write_string("\\\"")
      '\\' => buf.write_string("\\\\")
      '\n' => buf.write_string("\\n")
      '\r' => buf.write_string("\\r")
      '\t' => buf.write_string("\\t")
      _ => {
        let cp = ch.to_int()
        if cp < 32 {
          buf.write_string("\\u00")
          let digits = "0123456789abcdef"
          buf.write_char(digits[(cp >> 4) & 0xF].to_int().unsafe_to_char())
          buf.write_char(digits[cp & 0xF].to_int().unsafe_to_char())
        } else {
          buf.write_char(ch)
        }
      }
    }
  }
  buf.write_char('"')
  buf.to_string()
}

///|
pub fn decision_to_json(d : Decision) -> String {
  match d {
    Allow(pid) =>
      "{\"decision\":\"ALLOW\",\"proposal_id\":" +
      json_escape(pid) +
      ",\"required_approvals\":0}"
    RequireApproval(pid, req_n) =>
      "{\"decision\":\"REQUIRE_APPROVAL\",\"proposal_id\":" +
      json_escape(pid) +
      ",\"required_approvals\":" +
      req_n.to_string() +
      "}"
    Deny(v) =>
      "{\"decision\":\"DENY\",\"violation_code\":" +
      json_escape(v.code()) +
      ",\"message\":" +
      json_escape(v.message()) +
      "}"
  }
}

///|
pub fn verify_result_to_json(r : AuditVerifyResult) -> String {
  match r {
    Valid(n) =>
      "{\"valid\":true,\"entries_verified\":" +
      n.to_string() +
      ",\"broken_at\":null,\"reason\":null}"
    BrokenAt(seq, reason) =>
      "{\"valid\":false,\"entries_verified\":" +
      (seq - 1).to_string() +
      ",\"broken_at\":" +
      seq.to_string() +
      ",\"reason\":" +
      json_escape(reason) +
      "}"
  }
}

///|
fn proposal_to_json(p : Proposal) -> String {
  let approvers_buf = StringBuilder()
  approvers_buf.write_char('[')
  for i = 0; i < p.approvers.length(); i = i + 1 {
    if i > 0 {
      approvers_buf.write_char(',')
    }
    approvers_buf.write_string(json_escape(p.approvers[i]))
  }
  approvers_buf.write_char(']')

  let rejector_json = match p.rejector {
    Some(r) => json_escape(r)
    None => "null"
  }
  let reason_json = match p.rejection_reason {
    Some(r) => json_escape(r)
    None => "null"
  }
  let exec_json = match p.executed_at {
    Some(ts) => ts.to_string()
    None => "null"
  }

  "{\"proposal_id\":" +
  json_escape(p.proposal_id) +
  ",\"idempotency_key\":" +
  json_escape(p.idempotency_key) +
  ",\"agent_id\":" +
  json_escape(p.request.agent_id) +
  ",\"tool_name\":" +
  json_escape(p.request.tool_name) +
  ",\"asset\":" +
  json_escape(p.request.asset) +
  ",\"amount\":" +
  p.request.amount.to_string() +
  ",\"recipient\":" +
  json_escape(p.request.recipient) +
  ",\"memo\":" +
  json_escape(p.request.memo) +
  ",\"status\":" +
  json_escape(p.status.label()) +
  ",\"required_approvals\":" +
  p.required_approvals.to_string() +
  ",\"approvers\":" +
  approvers_buf.to_string() +
  ",\"rejector\":" +
  rejector_json +
  ",\"rejection_reason\":" +
  reason_json +
  ",\"created_at\":" +
  p.created_at.to_string() +
  ",\"expires_at\":" +
  p.expires_at.to_string() +
  ",\"executed_at\":" +
  exec_json +
  "}"
}

///|
fn audit_entry_to_json(e : AuditEntry) -> String {
  "{\"seq\":" +
  e.seq.to_string() +
  ",\"timestamp\":" +
  e.timestamp.to_string() +
  ",\"kind\":" +
  json_escape(e.kind.label()) +
  ",\"actor\":" +
  json_escape(e.actor) +
  ",\"idempotency_key\":" +
  json_escape(e.idempotency_key) +
  ",\"summary\":" +
  json_escape(e.summary) +
  ",\"prev_hash\":" +
  json_escape(e.prev_hash) +
  ",\"entry_hash\":" +
  json_escape(e.entry_hash) +
  "}"
}

///|
/// Serializes full SentinelRail runtime state (asset budgets at `now`,
/// proposals, settled ledger count, audit chain, and live chain integrity)
/// as a deterministic JSON string.
pub fn SentinelRail::snapshot_json(self : SentinelRail, now : Int64) -> String {
  let assets_buf = StringBuilder()
  assets_buf.write_char('[')
  let mut first_asset = true
  self.policy.assets.each(fn(code, ap) {
    if !first_asset {
      assets_buf.write_char(',')
    }
    first_asset = false
    let spent = match
      self.ledger.spent_in_window(code, now, ap.window_seconds) {
      Some(v) => v
      None => ap.daily_limit
    }
    let remaining = self.ledger.remaining_budget(ap, now)
    assets_buf.write_string(
      "{\"asset\":" +
      json_escape(code) +
      ",\"decimals\":" +
      ap.decimals.to_string() +
      ",\"spent\":" +
      spent.to_string() +
      ",\"remaining\":" +
      remaining.to_string() +
      ",\"daily_limit\":" +
      ap.daily_limit.to_string() +
      ",\"max_single_amount\":" +
      ap.max_single_amount.to_string() +
      ",\"approval_threshold\":" +
      ap.approval_threshold.to_string() +
      "}",
    )
  })
  assets_buf.write_char(']')

  let props_buf = StringBuilder()
  props_buf.write_char('[')
  let mut first_prop = true
  for id in self.proposal_order {
    match self.proposals.get(id) {
      Some(p) => {
        if !first_prop {
          props_buf.write_char(',')
        }
        first_prop = false
        props_buf.write_string(proposal_to_json(p))
      }
      None => ()
    }
  }
  props_buf.write_char(']')

  let audit_buf = StringBuilder()
  audit_buf.write_char('[')
  let entries = self.audit.entries()
  for i = 0; i < entries.length(); i = i + 1 {
    if i > 0 {
      audit_buf.write_char(',')
    }
    audit_buf.write_string(audit_entry_to_json(entries[i]))
  }
  audit_buf.write_char(']')

  let verify_json = verify_result_to_json(self.audit.verify())

  "{\"now\":" +
  now.to_string() +
  ",\"ledger_count\":" +
  self.ledger.records().length().to_string() +
  ",\"head_hash\":" +
  json_escape(self.audit.head_hash()) +
  ",\"audit_verify\":" +
  verify_json +
  ",\"assets\":" +
  assets_buf.to_string() +
  ",\"proposals\":" +
  props_buf.to_string() +
  ",\"audit\":" +
  audit_buf.to_string() +
  "}"
}
