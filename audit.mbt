///|
/// Deterministic cryptographic audit hash chain backed by pure MoonBit SHA-256.
/// Every policy evaluation, approval, rejection, execution, and expiration is
/// linked to the previous entry's SHA-256 hash, making retroactive tampering
/// immediately detectable via `verify()`.

///|
pub let genesis_hash : String = "0000000000000000000000000000000000000000000000000000000000000000"

///|
#derive(Eq, Debug)
pub(all) enum AuditEventKind {
  DraftCreated
  EvaluatedAllow
  EvaluatedApprovalRequired
  EvaluatedDeny
  Approved
  Rejected
  Executed
  Expired
}

///|
pub fn AuditEventKind::label(self : AuditEventKind) -> String {
  match self {
    DraftCreated => "DRAFT_CREATED"
    EvaluatedAllow => "EVALUATED_ALLOW"
    EvaluatedApprovalRequired => "EVALUATED_APPROVAL_REQUIRED"
    EvaluatedDeny => "EVALUATED_DENY"
    Approved => "APPROVED"
    Rejected => "REJECTED"
    Executed => "EXECUTED"
    Expired => "EXPIRED"
  }
}

///|
#derive(Eq, Debug)
pub(all) struct AuditEntry {
  seq : Int32
  timestamp : Int64
  kind : AuditEventKind
  actor : String
  idempotency_key : String
  mut summary : String
  prev_hash : String
  entry_hash : String
}

///|
#derive(Eq, Debug)
pub(all) enum AuditVerifyResult {
  Valid(Int32)
  BrokenAt(Int32, String)
}

///|
#derive(Eq, Debug)
pub struct AuditChain {
  entries : Array[AuditEntry]
}

///|
pub fn AuditChain::new() -> AuditChain {
  { entries: [], }
}

///|
fn canonical_audit_payload(
  seq : Int32,
  timestamp : Int64,
  kind : AuditEventKind,
  actor : String,
  idempotency_key : String,
  summary : String,
  prev_hash : String,
) -> String {
  seq.to_string() +
  "|" +
  timestamp.to_string() +
  "|" +
  kind.label() +
  "|" +
  actor +
  "|" +
  idempotency_key +
  "|" +
  summary +
  "|" +
  prev_hash
}

///|
pub fn AuditChain::head_hash(self : AuditChain) -> String {
  let len = self.entries.length()
  if len == 0 {
    genesis_hash
  } else {
    self.entries[len - 1].entry_hash
  }
}

///|
pub fn AuditChain::length(self : AuditChain) -> Int32 {
  self.entries.length()
}

///|
pub fn AuditChain::entries(self : AuditChain) -> Array[AuditEntry] {
  self.entries
}

///|
pub fn AuditChain::append(
  self : AuditChain,
  timestamp : Int64,
  kind : AuditEventKind,
  actor : String,
  idempotency_key : String,
  summary : String,
) -> AuditEntry {
  let seq = self.entries.length() + 1
  let prev = self.head_hash()
  let payload = canonical_audit_payload(
    seq, timestamp, kind, actor, idempotency_key, summary, prev,
  )
  let digest = sha256_hex(payload)
  let entry : AuditEntry = {
    seq,
    timestamp,
    kind,
    actor,
    idempotency_key,
    summary,
    prev_hash: prev,
    entry_hash: digest,
  }
  self.entries.push(entry)
  entry
}

///|
/// Verifies every link and recomputes every SHA-256 digest in the audit chain.
pub fn AuditChain::verify(self : AuditChain) -> AuditVerifyResult {
  let mut expected_prev = genesis_hash
  let len = self.entries.length()
  for i = 0; i < len; i = i + 1 {
    let e = self.entries[i]
    let expected_seq = i + 1
    if e.seq != expected_seq {
      return BrokenAt(
        expected_seq,
        "Sequence mismatch: expected " +
        expected_seq.to_string() +
        ", got " +
        e.seq.to_string(),
      )
    }
    if e.prev_hash != expected_prev {
      return BrokenAt(
        e.seq,
        "Broken prev_hash link at seq " + e.seq.to_string(),
      )
    }
    let expected_hash = sha256_hex(
      canonical_audit_payload(
        e.seq,
        e.timestamp,
        e.kind,
        e.actor,
        e.idempotency_key,
        e.summary,
        e.prev_hash,
      ),
    )
    if e.entry_hash != expected_hash {
      return BrokenAt(
        e.seq,
        "Digest mismatch (tampered entry) at seq " + e.seq.to_string(),
      )
    }
    expected_prev = e.entry_hash
  }
  Valid(len)
}

///|
/// Counts audit entries matching a specific `AuditEventKind`.
pub fn AuditChain::count_by_kind(
  self : AuditChain,
  kind : AuditEventKind,
) -> Int32 {
  let mut count = 0
  for e in self.entries {
    if e.kind == kind {
      count = count + 1
    }
  }
  count
}

///|
/// Formats a deterministic, human-readable SHA-256 chain integrity report
/// summarizing verification status, genesis/head hashes, event breakdown,
/// and exact tamper location when broken.
pub fn AuditChain::integrity_report(self : AuditChain) -> String {
  let total = self.entries.length()
  let buf = StringBuilder()
  buf.write_string("=== SentinelRail Audit Chain Integrity Report ===\n")
  match self.verify() {
    Valid(verified) => {
      buf.write_string("status: VALID\n")
      buf.write_string("total_entries: " + total.to_string() + "\n")
      buf.write_string("verified_entries: " + verified.to_string() + "\n")
    }
    BrokenAt(seq, reason) => {
      buf.write_string("status: BROKEN\n")
      buf.write_string("total_entries: " + total.to_string() + "\n")
      buf.write_string("verified_entries: " + (seq - 1).to_string() + "\n")
      buf.write_string("broken_at_seq: " + seq.to_string() + "\n")
      buf.write_string("failure_reason: " + reason + "\n")
    }
  }
  buf.write_string("genesis_hash: " + genesis_hash + "\n")
  buf.write_string("head_hash: " + self.head_hash() + "\n")
  buf.write_string(
    "events: draft=" +
    self.count_by_kind(DraftCreated).to_string() +
    " allow=" +
    self.count_by_kind(EvaluatedAllow).to_string() +
    " approval_required=" +
    self.count_by_kind(EvaluatedApprovalRequired).to_string() +
    " deny=" +
    self.count_by_kind(EvaluatedDeny).to_string() +
    " approved=" +
    self.count_by_kind(Approved).to_string() +
    " rejected=" +
    self.count_by_kind(Rejected).to_string() +
    " executed=" +
    self.count_by_kind(Executed).to_string() +
    " expired=" +
    self.count_by_kind(Expired).to_string(),
  )
  buf.to_string()
}

///|
/// Deliberately mutates a summary in-place (for security verification tests
/// and interactive tamper-detection demonstrations).
pub fn AuditChain::tamper_summary_for_test(
  self : AuditChain,
  index : Int32,
  forged_summary : String,
) -> Bool {
  if index < 0 || index >= self.entries.length() {
    false
  } else {
    self.entries[index].summary = forged_summary
    true
  }
}
