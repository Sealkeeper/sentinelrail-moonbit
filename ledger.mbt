///|
/// Integer minor-unit multi-asset budget ledger, sliding-window velocity
/// rate limiter, and anti-structuring (smurfing) detector.

///|
pub let int64_max : Int64 = 9223372036854775807L

///|
/// Overflow-safe addition for non-negative Int64 minor-unit amounts.
pub fn safe_add_nonneg(a : Int64, b : Int64) -> Int64? {
  if a < 0L || b < 0L {
    None
  } else if a > int64_max - b {
    None
  } else {
    Some(a + b)
  }
}

///|
/// Immutable settled transaction record in the multi-asset budget ledger.
#derive(Eq, Debug)
pub(all) struct LedgerRecord {
  idempotency_key : String
  agent_id : String
  tool_name : String
  asset : String
  amount : Int64
  recipient : String
  timestamp : Int64
}

///|
#derive(Eq, Debug)
pub struct BudgetLedger {
  records : Array[LedgerRecord]
}

///|
pub fn BudgetLedger::new() -> BudgetLedger {
  { records: [], }
}

///|
pub fn BudgetLedger::records(self : BudgetLedger) -> Array[LedgerRecord] {
  self.records
}

///|
pub fn BudgetLedger::record_spend(
  self : BudgetLedger,
  req : ActionRequest,
) -> Unit {
  self.records.push({
    idempotency_key: req.idempotency_key,
    agent_id: req.agent_id,
    tool_name: req.tool_name,
    asset: req.asset,
    amount: req.amount,
    recipient: req.recipient,
    timestamp: req.timestamp,
  })
}

///|
/// Computes total minor units spent for `asset` within `(now - window_seconds, now]`.
pub fn BudgetLedger::spent_in_window(
  self : BudgetLedger,
  asset : String,
  now : Int64,
  window_seconds : Int64,
) -> Int64? {
  let cutoff = now - window_seconds
  let mut total = 0L
  for rec in self.records {
    if rec.asset == asset && rec.timestamp > cutoff && rec.timestamp <= now {
      match safe_add_nonneg(total, rec.amount) {
        Some(next) => total = next
        None => return None
      }
    }
  }
  Some(total)
}

///|
/// Counts settled transactions by `agent_id` for `asset` within
/// `(now - window_seconds, now]`.
pub fn BudgetLedger::count_in_window(
  self : BudgetLedger,
  asset : String,
  agent_id : String,
  now : Int64,
  window_seconds : Int64,
) -> Int32 {
  let cutoff = now - window_seconds
  let mut count = 0
  for rec in self.records {
    if rec.asset == asset &&
      rec.agent_id == agent_id &&
      rec.timestamp > cutoff &&
      rec.timestamp <= now {
      count = count + 1
    }
  }
  count
}

///|
/// Returns the most recent settled spend timestamp (`<= now`) for a given
/// `(agent_id, asset, recipient)` tuple, or `None` if no prior spend exists.
pub fn BudgetLedger::last_recipient_spend_ts(
  self : BudgetLedger,
  agent_id : String,
  asset : String,
  recipient : String,
  now : Int64,
) -> Int64? {
  let mut latest : Int64? = None
  for rec in self.records {
    if rec.agent_id == agent_id &&
      rec.asset == asset &&
      rec.recipient == recipient &&
      rec.timestamp <= now {
      match latest {
        Some(prev) => if rec.timestamp > prev { latest = Some(rec.timestamp) }
        None => latest = Some(rec.timestamp)
      }
    }
  }
  latest
}

///|
/// Computes remaining daily budget in minor units for `asset` at timestamp `now`.
pub fn BudgetLedger::remaining_budget(
  self : BudgetLedger,
  policy : AssetPolicy,
  now : Int64,
) -> Int64 {
  match self.spent_in_window(policy.asset, now, policy.window_seconds) {
    Some(spent) =>
      if spent >= policy.daily_limit {
        0L
      } else {
        policy.daily_limit - spent
      }
    None => 0L
  }
}

///|
/// Detects structuring / smurfing attempts where an AI Agent splits a larger
/// transfer into multiple rapid sub-threshold transactions within
/// `policy.structuring_window_seconds` to evade `approval_threshold` or
/// `max_single_amount`.
///
/// Returns `Some((tx_count, cumulative_amount, structuring_threshold))` if
/// structuring is detected, or `None` otherwise.
pub fn BudgetLedger::detect_structuring(
  self : BudgetLedger,
  policy : AssetPolicy,
  req : ActionRequest,
) -> (Int32, Int64, Int64)? {
  if policy.structuring_min_count <= 1 ||
    policy.structuring_window_seconds <= 0L ||
    policy.structuring_ratio_bps <= 0L {
    return None
  }
  // Baseline is the tighter of approval_threshold (if > 0) and max_single_amount
  let baseline = if policy.approval_threshold > 0L &&
    policy.approval_threshold < policy.max_single_amount {
    policy.approval_threshold
  } else {
    policy.max_single_amount
  }
  // Only evaluate structuring for sub-baseline transactions (above-baseline
  // transactions are already caught by approval gate or single-tx limit).
  if req.amount >= baseline {
    return None
  }
  let threshold = baseline * policy.structuring_ratio_bps / 10000L
  if threshold <= 0L {
    return None
  }
  let cutoff = req.timestamp - policy.structuring_window_seconds
  let mut count = 1
  let mut cumulative = req.amount
  for rec in self.records {
    if rec.asset == req.asset &&
      rec.agent_id == req.agent_id &&
      rec.timestamp > cutoff &&
      rec.timestamp <= req.timestamp &&
      rec.amount < baseline {
      count = count + 1
      match safe_add_nonneg(cumulative, rec.amount) {
        Some(next) => cumulative = next
        None => return Some((count, int64_max, threshold))
      }
    }
  }
  if count >= policy.structuring_min_count && cumulative >= threshold {
    Some((count, cumulative, threshold))
  } else {
    None
  }
}
