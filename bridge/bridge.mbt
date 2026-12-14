///|
/// JavaScript / Browser ESM bridge for SentinelRail.
/// Compiled via `moon build --target js --release` and loaded directly by
/// the interactive playground in `docs/index.html`.

///|
let engine_ref : Ref[@sr.SentinelRail] = Ref(
  @sr.SentinelRail::new(@sr.default_demo_policy()),
)

///|
/// Resets the stateful browser engine to a clean default demo policy.
#export_name("reset_demo")
pub fn reset_demo() -> String {
  engine_ref.val = @sr.SentinelRail::new(@sr.default_demo_policy())
  engine_ref.val.snapshot_json(1765690000L)
}

///|
/// Evaluates an AI Agent action request. Accepts Int64-safe integer amount
/// (passed from JS as String to avoid IEEE-754 float precision drift) and
/// timestamp (passed as String), returning JSON with the verdict and updated state.
#export_name("evaluate_action")
pub fn evaluate_action(
  idempotency_key : String,
  agent_id : String,
  tool_name : String,
  asset : String,
  amount_str : String,
  recipient : String,
  timestamp_str : String,
  memo : String,
) -> String {
  let amount = parse_int64_strict(amount_str)
  let ts = parse_int64_strict(timestamp_str)
  match (amount, ts) {
    (Some(amt), Some(now)) => {
      let req : @sr.ActionRequest = {
        idempotency_key,
        agent_id,
        tool_name,
        asset,
        amount: amt,
        recipient,
        timestamp: now,
        memo,
      }
      let decision = engine_ref.val.evaluate(req)
      "{\"ok\":true,\"result\":" +
      @sr.decision_to_json(decision) +
      ",\"snapshot\":" +
      engine_ref.val.snapshot_json(now) +
      "}"
    }
    _ =>
      "{\"ok\":false,\"error\":\"Amount and timestamp must be valid base-10 signed integers (minor units, no decimals).\"}"
  }
}

///|
/// Endorses a pending proposal with an approver identity.
#export_name("approve_proposal")
pub fn approve_proposal(
  proposal_id : String,
  approver : String,
  timestamp_str : String,
) -> String {
  match parse_int64_strict(timestamp_str) {
    Some(now) =>
      try {
        let status = engine_ref.val.approve(proposal_id, approver, now)
        "{\"ok\":true,\"status\":" +
        @sr.json_escape(status.label()) +
        ",\"snapshot\":" +
        engine_ref.val.snapshot_json(now) +
        "}"
      } catch {
        err =>
          "{\"ok\":false,\"error\":" +
          @sr.json_escape(err.message()) +
          ",\"snapshot\":" +
          engine_ref.val.snapshot_json(now) +
          "}"
      }
    None => "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}"
  }
}

///|
/// Rejects a pending or draft proposal.
#export_name("reject_proposal")
pub fn reject_proposal(
  proposal_id : String,
  rejector : String,
  reason : String,
  timestamp_str : String,
) -> String {
  match parse_int64_strict(timestamp_str) {
    Some(now) =>
      try {
        let status = engine_ref.val.reject(proposal_id, rejector, reason, now)
        "{\"ok\":true,\"status\":" +
        @sr.json_escape(status.label()) +
        ",\"snapshot\":" +
        engine_ref.val.snapshot_json(now) +
        "}"
      } catch {
        err =>
          "{\"ok\":false,\"error\":" +
          @sr.json_escape(err.message()) +
          ",\"snapshot\":" +
          engine_ref.val.snapshot_json(now) +
          "}"
      }
    None => "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}"
  }
}

///|
/// Executes an approved proposal with live TOCTOU budget revalidation.
#export_name("execute_proposal")
pub fn execute_proposal(proposal_id : String, timestamp_str : String) -> String {
  match parse_int64_strict(timestamp_str) {
    Some(now) =>
      try {
        let id = engine_ref.val.execute(proposal_id, now)
        "{\"ok\":true,\"proposal_id\":" +
        @sr.json_escape(id) +
        ",\"snapshot\":" +
        engine_ref.val.snapshot_json(now) +
        "}"
      } catch {
        err =>
          "{\"ok\":false,\"error\":" +
          @sr.json_escape(err.message()) +
          ",\"snapshot\":" +
          engine_ref.val.snapshot_json(now) +
          "}"
      }
    None => "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}"
  }
}

///|
/// Sweeps expired proposals at timestamp `timestamp_str`.
#export_name("expire_stale")
pub fn expire_stale(timestamp_str : String) -> String {
  match parse_int64_strict(timestamp_str) {
    Some(now) => {
      let count = engine_ref.val.expire_stale(now)
      "{\"ok\":true,\"expired_count\":" +
      count.to_string() +
      ",\"snapshot\":" +
      engine_ref.val.snapshot_json(now) +
      "}"
    }
    None => "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}"
  }
}

///|
/// Simulates a malicious retroactive tamper on audit entry `index` so users
/// can watch `verify_audit()` catch the exact broken sequence number.
#export_name("tamper_audit")
pub fn tamper_audit(
  index : Int32,
  forged_summary : String,
  timestamp_str : String,
) -> String {
  let now = match parse_int64_strict(timestamp_str) {
    Some(v) => v
    None => 1765690000L
  }
  let tampered = engine_ref.val
    .audit_chain()
    .tamper_summary_for_test(index, forged_summary)
  "{\"ok\":" +
  (if tampered { "true" } else { "false" }) +
  ",\"snapshot\":" +
  engine_ref.val.snapshot_json(now) +
  "}"
}

///|
/// Verifies the full SHA-256 audit hash chain and returns JSON result.
#export_name("verify_audit")
pub fn verify_audit() -> String {
  @sr.verify_result_to_json(engine_ref.val.verify_audit_chain())
}

///|
/// Returns the full engine state snapshot JSON at `timestamp_str`.
#export_name("get_snapshot")
pub fn get_snapshot(timestamp_str : String) -> String {
  let now = match parse_int64_strict(timestamp_str) {
    Some(v) => v
    None => 1765690000L
  }
  engine_ref.val.snapshot_json(now)
}

///|
/// Exposes pure MoonBit SHA-256 directly to JS callers.
#export_name("sha256_digest")
pub fn sha256_digest(input : String) -> String {
  @sr.sha256_hex(input)
}

///|
/// Strict base-10 Int64 parser (supports optional leading '-'), rejecting
/// floating-point strings or overflow cleanly.
fn parse_int64_strict(s : String) -> Int64? {
  let len = s.length()
  if len == 0 {
    return None
  }
  let mut idx = 0
  let mut negative = false
  if s[0].to_int() == 45 {
    // '-'
    negative = true
    idx = 1
    if len == 1 {
      return None
    }
  }
  let mut acc : Int64 = 0L
  let limit_div10 : Int64 = 922337203685477580L
  while idx < len {
    let cp = s[idx].to_int()
    if cp < 48 || cp > 57 {
      return None
    }
    let digit = (cp - 48).to_int64()
    if acc > limit_div10 || (acc == limit_div10 && digit > 7L) {
      return None
    }
    acc = acc * 10L + digit
    idx = idx + 1
  }
  Some(if negative { -acc } else { acc })
}
