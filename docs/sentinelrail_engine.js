function _M0TP210Sealkeeper12sentinelrail11AssetPolicy(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) {
  this.asset = param0;
  this.decimals = param1;
  this.max_single_amount = param2;
  this.daily_limit = param3;
  this.window_seconds = param4;
  this.approval_threshold = param5;
  this.max_tx_per_window = param6;
  this.velocity_window_seconds = param7;
  this.structuring_window_seconds = param8;
  this.structuring_min_count = param9;
  this.structuring_ratio_bps = param10;
}
function _M0TPC16string10StringView(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation13InvalidAmount(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation13InvalidAmount.prototype.$tag = 0;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation12UnknownAsset(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation12UnknownAsset.prototype.$tag = 1;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation12UnlistedTool(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation12UnlistedTool.prototype.$tag = 2;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation13ForbiddenTool(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation13ForbiddenTool.prototype.$tag = 3;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation24PromptInjectionSuspected(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation24PromptInjectionSuspected.prototype.$tag = 4;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation16RecipientBlocked(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation16RecipientBlocked.prototype.$tag = 5;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation23RecipientNotWhitelisted(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation23RecipientNotWhitelisted.prototype.$tag = 6;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation21SingleTxLimitExceeded(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation21SingleTxLimitExceeded.prototype.$tag = 7;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation18DailyLimitExceeded(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation18DailyLimitExceeded.prototype.$tag = 8;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation21VelocityLimitExceeded(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation21VelocityLimitExceeded.prototype.$tag = 9;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation19StructuringDetected(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation19StructuringDetected.prototype.$tag = 10;
function _M0DTP210Sealkeeper12sentinelrail14GuardViolation14ReplayDetected(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail14GuardViolation14ReplayDetected.prototype.$tag = 11;
function _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE2Ok.prototype.$tag = 1;
function _M0DTP210Sealkeeper12sentinelrail8Decision5Allow(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail8Decision5Allow.prototype.$tag = 0;
function _M0DTP210Sealkeeper12sentinelrail8Decision15RequireApproval(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP210Sealkeeper12sentinelrail8Decision15RequireApproval.prototype.$tag = 1;
function _M0DTP210Sealkeeper12sentinelrail8Decision4Deny(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail8Decision4Deny.prototype.$tag = 2;
function $oob() {
  throw new Error("Index out of bounds");
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function _M0TPB13StringBuilder(param0) {
  this.val = param0;
}
var _M0FPB12random__seed = () => {
  const cryptoObj = globalThis.crypto;
  if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
    try {
      const array = new Uint32Array(1);
      cryptoObj.getRandomValues(array);
      return array[0] | 0; // Convert to signed 32
    } catch (_) {
      // The host refuses Web Crypto here, e.g. Workers at module load
    }
  }
  return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
};
var _M0FPB19int__to__string__js = (x, radix) => {
  return x.toString(radix);
};
var _M0FPB21int64__to__string__js = (num, radix) => BigInt.asIntN(64, num).toString(radix);
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
var _M0FPB13js__index__of = (s, start, end, p) => {
  if (end - start < p.length) return -1;
  if (end === s.length) return s.indexOf(p, start);
  const i = s.substring(start, end).indexOf(p);
  return i < 0 ? i : start + i;
};
var _M0FPB13js__substring = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
var _M0FPB22js__code__unit__string = (c) => String.fromCharCode(c);
function _M0TPB3MapGssE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB5EntryGssE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRP210Sealkeeper12sentinelrail8ProposalE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRP210Sealkeeper12sentinelrail11AssetPolicyE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRP210Sealkeeper12sentinelrail8ToolRuleE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPC13ref3RefGRP210Sealkeeper12sentinelrail12SentinelRailE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGyE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP210Sealkeeper12sentinelrail12BudgetLedger(param0) {
  this.records = param0;
}
function _M0TPB5ArrayGRP210Sealkeeper12sentinelrail12LedgerRecordE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP210Sealkeeper12sentinelrail12LedgerRecord(param0, param1, param2, param3, param4, param5, param6) {
  this.idempotency_key = param0;
  this.agent_id = param1;
  this.tool_name = param2;
  this.asset = param3;
  this.amount = param4;
  this.recipient = param5;
  this.timestamp = param6;
}
function _M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult5Valid(param0) {
  this._0 = param0;
}
_M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult5Valid.prototype.$tag = 0;
function _M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult8BrokenAt(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult8BrokenAt.prototype.$tag = 1;
function _M0TPB8MutLocalGbE(param0) {
  this.val = param0;
}
function _M0TP210Sealkeeper12sentinelrail10AuditChain(param0) {
  this.entries = param0;
}
function _M0TPB5ArrayGRP210Sealkeeper12sentinelrail10AuditEntryE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP210Sealkeeper12sentinelrail12SentinelRail(param0, param1, param2, param3, param4, param5, param6) {
  this.policy = param0;
  this.ledger = param1;
  this.proposals = param2;
  this.proposal_order = param3;
  this.idempotency_index = param4;
  this.audit = param5;
  this.next_proposal_seq = param6;
}
function _M0TPB9ArrayViewGUsRP210Sealkeeper12sentinelrail8ProposalEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUssEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP210Sealkeeper12sentinelrail10AuditEntry(param0, param1, param2, param3, param4, param5, param6, param7) {
  this.seq = param0;
  this.timestamp = param1;
  this.kind = param2;
  this.actor = param3;
  this.idempotency_key = param4;
  this.summary = param5;
  this.prev_hash = param6;
  this.entry_hash = param7;
}
function _M0TP210Sealkeeper12sentinelrail8Proposal(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11) {
  this.proposal_id = param0;
  this.idempotency_key = param1;
  this.request_fingerprint = param2;
  this.request = param3;
  this.status = param4;
  this.required_approvals = param5;
  this.approvers = param6;
  this.rejector = param7;
  this.rejection_reason = param8;
  this.created_at = param9;
  this.expires_at = param10;
  this.executed_at = param11;
}
function _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE2Ok.prototype.$tag = 1;
function _M0DTPC15error5Error57Sealkeeper_2fsentinelrail_2eStateError_2eProposalNotFound(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error57Sealkeeper_2fsentinelrail_2eStateError_2eProposalNotFound.prototype.$tag = 5;
function _M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eInvalidTransition(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eInvalidTransition.prototype.$tag = 4;
function _M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eDuplicateApprover(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eDuplicateApprover.prototype.$tag = 3;
function _M0DTPC15error5Error56Sealkeeper_2fsentinelrail_2eStateError_2eProposalExpired(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error56Sealkeeper_2fsentinelrail_2eStateError_2eProposalExpired.prototype.$tag = 2;
function _M0DTPC15error5Error65Sealkeeper_2fsentinelrail_2eStateError_2eBudgetRevalidationFailed(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error65Sealkeeper_2fsentinelrail_2eStateError_2eBudgetRevalidationFailed.prototype.$tag = 1;
function _M0DTPC15error5Error54Sealkeeper_2fsentinelrail_2eStateError_2eEmptyApprover() {}
_M0DTPC15error5Error54Sealkeeper_2fsentinelrail_2eStateError_2eEmptyApprover.prototype.$tag = 0;
var _M0DTPC15error5Error54Sealkeeper_2fsentinelrail_2eStateError_2eEmptyApprover__ = new _M0DTPC15error5Error54Sealkeeper_2fsentinelrail_2eStateError_2eEmptyApprover();
function _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE2Ok.prototype.$tag = 1;
function _M0TP210Sealkeeper12sentinelrail13ActionRequest(param0, param1, param2, param3, param4, param5, param6, param7) {
  this.idempotency_key = param0;
  this.agent_id = param1;
  this.tool_name = param2;
  this.asset = param3;
  this.amount = param4;
  this.recipient = param5;
  this.timestamp = param6;
  this.memo = param7;
}
function _M0TPB9ArrayViewGUsRP210Sealkeeper12sentinelrail11AssetPolicyEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUsRP210Sealkeeper12sentinelrail8ToolRuleEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP210Sealkeeper12sentinelrail8ToolRule(param0, param1, param2, param3, param4) {
  this.tool_name = param0;
  this.tier = param1;
  this.required_approvals = param2;
  this.allowed_recipients = param3;
  this.blocked_recipients = param4;
}
function _M0TP210Sealkeeper12sentinelrail12PolicyConfig(param0, param1, param2, param3, param4, param5, param6) {
  this.assets = param0;
  this.tools = param1;
  this.default_allow_unlisted_tools = param2;
  this.global_allowed_recipients = param3;
  this.global_blocked_recipients = param4;
  this.proposal_ttl_seconds = param5;
  this.max_safe_amount = param6;
}
var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
var _M0FP210Sealkeeper12sentinelrail9sha256__k = [1116352408, 1899447441, -1245643825, -373957723, 961987163, 1508970993, -1841331548, -1424204075, -670586216, 310598401, 607225278, 1426881987, 1925078388, -2132889090, -1680079193, -1046744716, -459576895, -272742522, 264347078, 604807628, 770255983, 1249150122, 1555081692, 1996064986, -1740746414, -1473132947, -1341970488, -1084653625, -958395405, -710438585, 113926993, 338241895, 666307205, 773529912, 1294757372, 1396182291, 1695183700, 1986661051, -2117940946, -1838011259, -1564481375, -1474664885, -1035236496, -949202525, -778901479, -694614492, -200395387, 275423344, 430227734, 506948616, 659060556, 883997877, 958139571, 1322822218, 1537002063, 1747873779, 1955562222, 2024104815, -2067236844, -1933114872, -1866530822, -1538233109, -1090935817, -965641998];
var _M0FP210Sealkeeper12sentinelrail10int64__max = 9223372036854775807n;
var _M0FP210Sealkeeper12sentinelrail13genesis__hash = "0000000000000000000000000000000000000000000000000000000000000000";
var _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strictN12limit__div10S1168 = 922337203685477580n;
var _M0FPB4seed = _M0FPB12random__seed();
var _M0FP210Sealkeeper12sentinelrail21default__demo__policyN6recordS1157 = new _M0TP210Sealkeeper12sentinelrail11AssetPolicy("USD", 2, 50000n, 100000n, 86400n, 20000n, 5, 300n, 600n, 3, 8500n);
var _M0FP210Sealkeeper12sentinelrail21default__demo__policyN6recordS1158 = new _M0TP210Sealkeeper12sentinelrail11AssetPolicy("CNY", 2, 300000n, 800000n, 86400n, 100000n, 5, 300n, 600n, 3, 8500n);
var _M0FP210Sealkeeper12sentinelrail21default__demo__policyN6recordS1159 = new _M0TP210Sealkeeper12sentinelrail11AssetPolicy("TOKENS", 0, 200000n, 1000000n, 86400n, 150000n, 10, 60n, 300n, 4, 9000n);
var _M0FP310Sealkeeper12sentinelrail6bridge11engine__ref = _M0MPC13ref3Ref3RefGRP210Sealkeeper12sentinelrail12SentinelRailE(_M0MP210Sealkeeper12sentinelrail12SentinelRail3new(_M0FP210Sealkeeper12sentinelrail21default__demo__policy()));
var _M0FP210Sealkeeper12sentinelrail12json__escapeN6digitsS903 = "0123456789abcdef";
var _M0FP210Sealkeeper12sentinelrail12u32__to__hexN6digitsS786 = "0123456789abcdef";
var _M0MPC16string10StringView4findN6constrS280 = 0;
var _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6constrS1028 = "ASCII control character detected in identifier field";
var _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6recordS1029 = new _M0TPC16string10StringView("..", 0, 2);
var _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6recordS1030 = new _M0TPC16string10StringView("..", 0, 2);
var _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6constrS1031 = "Path traversal sequence '..' detected";
var _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1044 = new _M0DTP210Sealkeeper12sentinelrail14GuardViolation13InvalidAmount("amount must be strictly positive (> 0)");
var _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1045 = new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(_M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1044);
var _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1046 = new _M0DTP210Sealkeeper12sentinelrail14GuardViolation13InvalidAmount("ledger total overflow");
var _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1047 = new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(_M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1046);
var _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1048 = new _M0DTP210Sealkeeper12sentinelrail14GuardViolation13InvalidAmount("projected daily total overflow");
var _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1049 = new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(_M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1048);
var _M0MP210Sealkeeper12sentinelrail12SentinelRail8evaluateN1vS1091 = new _M0DTP210Sealkeeper12sentinelrail14GuardViolation14ReplayDetected("idempotency_key must be non-empty");
var _M0MP210Sealkeeper12sentinelrail12SentinelRail8evaluateN6constrS1092 = new _M0DTP210Sealkeeper12sentinelrail8Decision4Deny(_M0MP210Sealkeeper12sentinelrail12SentinelRail8evaluateN1vS1091);
function _M0FPB13consume4__acc(acc, input) {
  const _p = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p << 17 | (_p >>> 15 | 0), 668265263) | 0;
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGsEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGyEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPB18UninitializedArray12unsafe__blitGyE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGyEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGRP210Sealkeeper12sentinelrail10AuditEntryE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGsEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGyE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Uint8Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGyE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRP210Sealkeeper12sentinelrail10AuditEntryE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRP210Sealkeeper12sentinelrail10AuditEntryE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB13StringBuilder13write__objectGiE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGiE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGyE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGyE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRP210Sealkeeper12sentinelrail10AuditEntryE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRP210Sealkeeper12sentinelrail10AuditEntryE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
  return capacity >= 0 ? new _M0TPB13StringBuilder("") : $panic("capacity must be non-negative");
}
function _M0IPB13StringBuilderPB6Logger11write__char(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function _M0IPB13StringBuilderPB6Logger13write__string(self, str) {
  self.val = `${self.val}${str}`;
}
function _M0IP016_24default__implPB2Eq10not__equalGRP210Sealkeeper12sentinelrail14ProposalStatusE(x, y) {
  return !_M0IP210Sealkeeper12sentinelrail14ProposalStatusPB2Eq5equal(x, y);
}
function _M0FPB14avalanche__acc(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function _M0FPB13finalize__acc(acc) {
  return _M0FPB14avalanche__acc(acc);
}
function _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPC16string6String21clamped__view_2einner(self, start, end) {
  const len = self.length;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp;
      const _p = self.charCodeAt(start);
      if (_p >= 56320 && _p <= 57343) {
        const _p$2 = self.charCodeAt(start - 1 | 0);
        _tmp = _p$2 >= 55296 && _p$2 <= 56319;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        lo = start + 1 | 0;
      } else {
        lo = start;
      }
    }
  }
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    if (_e <= 0) {
      hi = 0;
    } else {
      if (_e >= len) {
        hi = len;
      } else {
        let _tmp;
        const _p = self.charCodeAt(_e);
        if (_p >= 56320 && _p <= 57343) {
          const _p$2 = self.charCodeAt(_e - 1 | 0);
          _tmp = _p$2 >= 55296 && _p$2 <= 56319;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          hi = _e - 1 | 0;
        } else {
          hi = _e;
        }
      }
    }
  }
  return lo >= hi ? new _M0TPC16string10StringView(self, lo, lo) : new _M0TPC16string10StringView(self, lo, hi);
}
function _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(self, value, start, len) {
  _M0IPB13StringBuilderPB6Logger11write__view(self, _M0MPC16string6String21clamped__view_2einner(value, start, start + len | 0));
}
function _M0IP016_24default__implPB4Show6outputGiE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC13int3IntPB4Show10to__string(self));
}
function _M0MPC13int3Int18to__string_2einner(self, radix) {
  return _M0FPB19int__to__string__js(self, radix);
}
function _M0MPC15int645Int6418to__string_2einner(self, radix) {
  return _M0FPB21int64__to__string__js(self, radix);
}
function _M0MPC16string10StringView9to__owned(self) {
  return self.str.substring(self.start, self.end);
}
function _M0IPB13StringBuilderPB6Logger11write__view(self, str) {
  self.val = `${self.val}${_M0MPC16string10StringView9to__owned(str)}`;
}
function _M0FPB19kmp__failure__table(pattern) {
  const m = pattern.end - pattern.start | 0;
  const table = $make_array_len_and_init(m, 0);
  let k = 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < m) {
      const c = pattern.str.charCodeAt(pattern.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (i >>> 0 < table.length) {
        table[i] = k;
      } else {
        $oob();
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return table;
}
function _M0FPB24find__pattern__kmp__from(target, pattern, start) {
  const n = target.end - target.start | 0;
  const m = pattern.end - pattern.start | 0;
  const table = _M0FPB19kmp__failure__table(pattern);
  let k = 0;
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const c = target.str.charCodeAt(target.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (k === m) {
        return (i - m | 0) + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < candidate_end) {
      if (data.charCodeAt(pos) === first && data.charCodeAt(pos + last_offset | 0) === last) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB42find__two__anchor__candidate__from__string(data, start, candidate_end, first, last_offset, last) {
  return _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last);
}
function _M0FPB21string__ranges__equal(left, left_start, right, right_start, length) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < length) {
      if (left.charCodeAt(left_start + i | 0) !== right.charCodeAt(right_start + i | 0)) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FPB22find__by__two__anchors(target, pattern) {
  const target_len = target.end - target.start | 0;
  const pattern_len = pattern.end - pattern.start | 0;
  const target_start = target.start;
  const pattern_start = pattern.start;
  const last_offset = pattern_len - 1 | 0;
  const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
  const first = pattern.str.charCodeAt(pattern.start);
  const last = pattern.str.charCodeAt(pattern.start + last_offset | 0);
  const middle_len = last_offset - 1 | 0;
  let _tmp = target_start;
  let _tmp$2 = 0;
  while (true) {
    const pos = _tmp;
    const failures = _tmp$2;
    if (pos < candidate_end) {
      const found = _M0FPB42find__two__anchor__candidate__from__string(target.str, pos, candidate_end, first, last_offset, last);
      if (found < 0) {
        return undefined;
      }
      if (_M0FPB21string__ranges__equal(target.str, found + 1 | 0, pattern.str, pattern_start + 1 | 0, middle_len)) {
        return found - target_start | 0;
      }
      const failures$2 = failures + 1 | 0;
      const scanned = found - target_start | 0;
      if (failures$2 > 64 || failures$2 > (4 + (scanned / 8 | 0) | 0)) {
        return _M0FPB24find__pattern__kmp__from(target, pattern, scanned + 1 | 0);
      }
      _tmp = found + 1 | 0;
      _tmp$2 = failures$2;
      continue;
    } else {
      return undefined;
    }
  }
}
function _M0FPB13find__pattern(target, pattern) {
  if ((pattern.end - pattern.start | 0) <= 250) {
    const target_start = target.start;
    const pattern_start = pattern.start;
    const found = _M0FPB13js__index__of(target.str, target_start, target_start + (target.end - target.start | 0) | 0, _M0FPB13js__substring(pattern.str, pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
    return found < 0 ? undefined : found - target_start | 0;
  } else {
    return _M0FPB22find__by__two__anchors(target, pattern);
  }
}
function _M0FPB24find__code__unit__scalar(data, start, end, code) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < end) {
      if (data.charCodeAt(pos) === code) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB30find__code__unit__from__string(data, start, end, code) {
  return (end - start | 0) <= 8 ? _M0FPB24find__code__unit__scalar(data, start, end, code) : _M0FPB13js__index__of(data, start, end, _M0FPB22js__code__unit__string(code));
}
function _M0FPB28find__code__unit__from__view(target, start, end, code) {
  const target_start = target.start;
  const found = _M0FPB30find__code__unit__from__string(target.str, target_start + start | 0, target_start + end | 0, code);
  return found < 0 ? -1 : found - target_start | 0;
}
function _M0MPC16string10StringView16find__code__unit(self, code) {
  const found = _M0FPB28find__code__unit__from__view(self, 0, self.end - self.start | 0, code);
  return found < 0 ? undefined : found;
}
function _M0MPC16string10StringView4find(self, str) {
  const pattern_len = str.end - str.start | 0;
  switch (pattern_len) {
    case 0: {
      return _M0MPC16string10StringView4findN6constrS280;
    }
    case 1: {
      return _M0MPC16string10StringView16find__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : _M0FPB13find__pattern(self, str);
    }
  }
}
function _M0FPB23array__growth__capacity(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp = start;
  while (true) {
    const space = _tmp;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp = next;
      continue;
    } else {
      return space;
    }
  }
}
function _M0MPC15array5Array8capacityGyE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGRP210Sealkeeper12sentinelrail10AuditEntryE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array14resize__bufferGyE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = new Uint8Array([]);
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGyE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGRP210Sealkeeper12sentinelrail10AuditEntryE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRP210Sealkeeper12sentinelrail10AuditEntryE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array7reallocGyE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGyE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGyE(self, new_cap);
}
function _M0MPC15array5Array7reallocGRP210Sealkeeper12sentinelrail10AuditEntryE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRP210Sealkeeper12sentinelrail10AuditEntryE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRP210Sealkeeper12sentinelrail10AuditEntryE(self, new_cap);
}
function _M0MPC15array5Array4pushGyE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGyE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGRP210Sealkeeper12sentinelrail10AuditEntryE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGRP210Sealkeeper12sentinelrail10AuditEntryE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0FPB36string__contains__code__unit__scalar(str, start, end, code) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FPB28string__contains__code__unit(str, start, end, code) {
  return _M0FPB36string__contains__code__unit__scalar(str, start, end, code);
}
function _M0MPC16string10StringView20contains__code__unit(self, code) {
  return _M0FPB28string__contains__code__unit(self.str, self.start, self.end, code);
}
function _M0MPC16string10StringView8contains(self, str) {
  const _bind = str.end - str.start | 0;
  switch (_bind) {
    case 0: {
      return true;
    }
    case 1: {
      return _M0MPC16string10StringView20contains__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      const _bind$2 = _M0MPC16string10StringView4find(self, str);
      return !(_bind$2 === undefined);
    }
  }
}
function _M0MPC16string6String8contains(self, str) {
  return _M0MPC16string10StringView8contains(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0IPC13int3IntPB4Show10to__string(self) {
  return _M0MPC13int3Int18to__string_2einner(self, 10);
}
function _M0FPB21calc__grow__threshold(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function _M0MPC13int3Int20next__power__of__two(self) {
  if (self >= 0) {
    if (self <= 1) {
      return 1;
    }
    if (self > 1073741824) {
      return 1073741824;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function _M0FPB8new__mapGssE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGssE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB21capacity__for__length(length) {
  if (length <= _M0FPB21calc__grow__threshold(1073741824)) {
    let capacity = _M0MPC13int3Int20next__power__of__two(length);
    if (length > _M0FPB21calc__grow__threshold(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map10set__entryGssE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10push__awayGssE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGssE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGssE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGssE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGssE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map4growGssE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGssE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGssE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRP210Sealkeeper12sentinelrail8ProposalE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRP210Sealkeeper12sentinelrail8ProposalE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRP210Sealkeeper12sentinelrail8ProposalE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRP210Sealkeeper12sentinelrail11AssetPolicyE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRP210Sealkeeper12sentinelrail11AssetPolicyE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRP210Sealkeeper12sentinelrail11AssetPolicyE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRP210Sealkeeper12sentinelrail8ToolRuleE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRP210Sealkeeper12sentinelrail8ToolRuleE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRP210Sealkeeper12sentinelrail8ToolRuleE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3setGssE(self, key, value) {
  _M0MPB3Map15set__with__hashGssE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ProposalE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRP210Sealkeeper12sentinelrail8ProposalE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail11AssetPolicyE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRP210Sealkeeper12sentinelrail11AssetPolicyE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ToolRuleE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRP210Sealkeeper12sentinelrail8ToolRuleE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3MapGssE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGssE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRP210Sealkeeper12sentinelrail11AssetPolicyE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail11AssetPolicyE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRP210Sealkeeper12sentinelrail8ProposalE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ProposalE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRP210Sealkeeper12sentinelrail8ToolRuleE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ToolRuleE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3getGssE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail11AssetPolicyE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ProposalE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ToolRuleE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0IPC16string6StringPB4Hash4hash(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc = _M0FPB13consume4__acc(acc, v);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPB13finalize__acc(acc);
}
function _M0MPC13ref3Ref3RefGRP210Sealkeeper12sentinelrail12SentinelRailE(x) {
  return new _M0TPC13ref3RefGRP210Sealkeeper12sentinelrail12SentinelRailE(x);
}
function _M0IP210Sealkeeper12sentinelrail14ProposalStatusPB2Eq5equal(_x_513, _x_514) {
  switch (_x_513) {
    case 0: {
      if (_x_514 === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (_x_514 === 1) {
        return true;
      } else {
        return false;
      }
    }
    case 2: {
      if (_x_514 === 2) {
        return true;
      } else {
        return false;
      }
    }
    case 3: {
      if (_x_514 === 3) {
        return true;
      } else {
        return false;
      }
    }
    case 4: {
      if (_x_514 === 4) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_514 === 5) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0IP210Sealkeeper12sentinelrail8ToolTierPB2Eq5equal(_x_459, _x_460) {
  switch (_x_459) {
    case 0: {
      if (_x_460 === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (_x_460 === 1) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_460 === 2) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(self) {
  switch (self) {
    case 0: {
      return "DRAFT";
    }
    case 1: {
      return "PENDING_APPROVAL";
    }
    case 2: {
      return "APPROVED";
    }
    case 3: {
      return "REJECTED";
    }
    case 4: {
      return "EXECUTED";
    }
    default: {
      return "EXPIRED";
    }
  }
}
function _M0MP210Sealkeeper12sentinelrail14GuardViolation4code(self) {
  switch (self.$tag) {
    case 0: {
      return "INVALID_AMOUNT";
    }
    case 1: {
      return "UNKNOWN_ASSET";
    }
    case 2: {
      return "UNLISTED_TOOL";
    }
    case 3: {
      return "FORBIDDEN_TOOL";
    }
    case 4: {
      return "PROMPT_INJECTION_SUSPECTED";
    }
    case 5: {
      return "RECIPIENT_BLOCKED";
    }
    case 6: {
      return "RECIPIENT_NOT_WHITELISTED";
    }
    case 7: {
      return "SINGLE_TX_LIMIT_EXCEEDED";
    }
    case 8: {
      return "DAILY_LIMIT_EXCEEDED";
    }
    case 9: {
      return "VELOCITY_LIMIT_EXCEEDED";
    }
    case 10: {
      return "STRUCTURING_DETECTED";
    }
    default: {
      return "REPLAY_DETECTED";
    }
  }
}
function _M0MP210Sealkeeper12sentinelrail14GuardViolation7message(self) {
  switch (self.$tag) {
    case 0: {
      const _InvalidAmount = self;
      const _reason = _InvalidAmount._0;
      return `Invalid amount: ${_reason}`;
    }
    case 1: {
      const _UnknownAsset = self;
      const _asset = _UnknownAsset._0;
      return `Unknown asset policy: ${_asset}`;
    }
    case 2: {
      const _UnlistedTool = self;
      const _tool = _UnlistedTool._0;
      return `Tool is not allowlisted: ${_tool}`;
    }
    case 3: {
      const _ForbiddenTool = self;
      const _tool$2 = _ForbiddenTool._0;
      return `Tool is strictly forbidden: ${_tool$2}`;
    }
    case 4: {
      const _PromptInjectionSuspected = self;
      const _reason$2 = _PromptInjectionSuspected._0;
      return `Prompt injection / escalation pattern blocked: ${_reason$2}`;
    }
    case 5: {
      const _RecipientBlocked = self;
      const _r = _RecipientBlocked._0;
      return `Recipient is on blocklist: ${_r}`;
    }
    case 6: {
      const _RecipientNotWhitelisted = self;
      const _r$2 = _RecipientNotWhitelisted._0;
      return `Recipient is not on allowlist: ${_r$2}`;
    }
    case 7: {
      const _SingleTxLimitExceeded = self;
      const _req = _SingleTxLimitExceeded._0;
      const _max = _SingleTxLimitExceeded._1;
      return `Single tx limit exceeded: requested ${_M0MPC15int645Int6418to__string_2einner(_req, 10)} > max ${_M0MPC15int645Int6418to__string_2einner(_max, 10)}`;
    }
    case 8: {
      const _DailyLimitExceeded = self;
      const _projected = _DailyLimitExceeded._0;
      const _limit = _DailyLimitExceeded._1;
      return `Rolling daily limit exceeded: projected ${_M0MPC15int645Int6418to__string_2einner(_projected, 10)} > limit ${_M0MPC15int645Int6418to__string_2einner(_limit, 10)}`;
    }
    case 9: {
      const _VelocityLimitExceeded = self;
      const _count = _VelocityLimitExceeded._0;
      const _max$2 = _VelocityLimitExceeded._1;
      return `Velocity rate limit exceeded: ${_M0MPC13int3Int18to__string_2einner(_count, 10)} txns in window (max ${_M0MPC13int3Int18to__string_2einner(_max$2, 10)})`;
    }
    case 10: {
      const _StructuringDetected = self;
      const _count$2 = _StructuringDetected._0;
      const _total = _StructuringDetected._1;
      const _threshold = _StructuringDetected._2;
      return `Anti-structuring guard triggered: ${_M0MPC13int3Int18to__string_2einner(_count$2, 10)} rapid txns totaling ${_M0MPC15int645Int6418to__string_2einner(_total, 10)} >= structuring threshold ${_M0MPC15int645Int6418to__string_2einner(_threshold, 10)}`;
    }
    default: {
      const _ReplayDetected = self;
      const _reason$3 = _ReplayDetected._0;
      return `Idempotency / replay violation: ${_reason$3}`;
    }
  }
}
function _M0MP210Sealkeeper12sentinelrail10StateError7message(self) {
  switch (self.$tag) {
    case 5: {
      const _ProposalNotFound = self;
      const _id = _ProposalNotFound._0;
      return `Proposal not found: ${_id}`;
    }
    case 4: {
      const _InvalidTransition = self;
      const _from = _InvalidTransition._0;
      const _to = _InvalidTransition._1;
      return `Invalid state transition from ${_from} to ${_to}`;
    }
    case 3: {
      const _DuplicateApprover = self;
      const _actor = _DuplicateApprover._0;
      return `Duplicate approver rejected: ${_actor}`;
    }
    case 2: {
      const _ProposalExpired = self;
      const _id$2 = _ProposalExpired._0;
      return `Proposal has expired: ${_id$2}`;
    }
    case 1: {
      const _BudgetRevalidationFailed = self;
      const _reason = _BudgetRevalidationFailed._0;
      return `Execution-time budget revalidation failed: ${_reason}`;
    }
    default: {
      return "Approver identity cannot be empty";
    }
  }
}
function _M0FP210Sealkeeper12sentinelrail23string__to__utf8__bytes(s) {
  const out = new _M0TPB5ArrayGyE(new Uint8Array([]), 0);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      const cp = _decoded_char;
      if (cp <= 127) {
        _M0MPC15array5Array4pushGyE(out, cp & 255);
      } else {
        if (cp <= 2047) {
          _M0MPC15array5Array4pushGyE(out, (192 | cp >> 6) & 255);
          _M0MPC15array5Array4pushGyE(out, (128 | cp & 63) & 255);
        } else {
          if (cp <= 65535) {
            _M0MPC15array5Array4pushGyE(out, (224 | cp >> 12) & 255);
            _M0MPC15array5Array4pushGyE(out, (128 | cp >> 6 & 63) & 255);
            _M0MPC15array5Array4pushGyE(out, (128 | cp & 63) & 255);
          } else {
            _M0MPC15array5Array4pushGyE(out, (240 | cp >> 18) & 255);
            _M0MPC15array5Array4pushGyE(out, (128 | cp >> 12 & 63) & 255);
            _M0MPC15array5Array4pushGyE(out, (128 | cp >> 6 & 63) & 255);
            _M0MPC15array5Array4pushGyE(out, (128 | cp & 63) & 255);
          }
        }
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP210Sealkeeper12sentinelrail12u32__to__hex(val) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let _tmp = 7;
  while (true) {
    const i = _tmp;
    if (i >= 0) {
      const nibble = val >>> (Math.imul(i, 4) | 0) & 15;
      const ch = nibble >>> 0 < _M0FP210Sealkeeper12sentinelrail12u32__to__hexN6digitsS786.length ? _M0FP210Sealkeeper12sentinelrail12u32__to__hexN6digitsS786.charCodeAt(nibble) : $oob();
      _M0IPB13StringBuilderPB6Logger11write__char(buf, ch);
      _tmp = i - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return buf.val;
}
function _M0FP210Sealkeeper12sentinelrail18sha256__bytes__hex(input) {
  const msg_len = input.len;
  const bit_len = BigInt.asUintN(64, BigInt.asUintN(64, BigInt(msg_len)) * 8n);
  const data = new _M0TPB5ArrayGyE(new Uint8Array([]), 0);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < msg_len) {
      if (i < 0 || i >= input.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGyE(data, input.buf[i]);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGyE(data, 128);
  while (true) {
    if ((data.len % 64 | 0) !== 56) {
      _M0MPC15array5Array4pushGyE(data, 0);
      continue;
    } else {
      break;
    }
  }
  let _tmp$2 = 56;
  while (true) {
    const shift = _tmp$2;
    if (shift >= 0) {
      const _p = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, bit_len) >> BigInt(shift & 63)) & 255n);
      const b = (Number(BigInt.asIntN(32, _p)) | 0) & 255;
      _M0MPC15array5Array4pushGyE(data, b);
      _tmp$2 = shift - 8 | 0;
      continue;
    } else {
      break;
    }
  }
  let h0 = 1779033703;
  let h1 = -1150833019;
  let h2 = 1013904242;
  let h3 = -1521486534;
  let h4 = 1359893119;
  let h5 = -1694144372;
  let h6 = 528734635;
  let h7 = 1541459225;
  const w = $make_array_len_and_init(64, 0);
  const total_len = data.len;
  let offset = 0;
  while (true) {
    if (offset < total_len) {
      let _tmp$3 = 0;
      while (true) {
        const i = _tmp$3;
        if (i < 16) {
          const idx = offset + (Math.imul(i, 4) | 0) | 0;
          if (idx < 0 || idx >= data.len) {
            $panic();
          }
          const _p = data.buf[idx];
          const b0 = _p;
          const _bind = idx + 1 | 0;
          if (_bind < 0 || _bind >= data.len) {
            $panic();
          }
          const _p$2 = data.buf[_bind];
          const b1 = _p$2;
          const _bind$2 = idx + 2 | 0;
          if (_bind$2 < 0 || _bind$2 >= data.len) {
            $panic();
          }
          const _p$3 = data.buf[_bind$2];
          const b2 = _p$3;
          const _bind$3 = idx + 3 | 0;
          if (_bind$3 < 0 || _bind$3 >= data.len) {
            $panic();
          }
          const _p$4 = data.buf[_bind$3];
          const b3 = _p$4;
          if (i >>> 0 < w.length) {
            w[i] = b0 << 24 | b1 << 16 | b2 << 8 | b3;
          } else {
            $oob();
          }
          _tmp$3 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      let _tmp$4 = 16;
      while (true) {
        const i = _tmp$4;
        if (i < 64) {
          const _tmp$5 = i - 15 | 0;
          const _p = _tmp$5 >>> 0 < w.length ? w[_tmp$5] : $oob();
          const _tmp$6 = _p >>> 7 | _p << 25;
          const _tmp$7 = i - 15 | 0;
          const _p$2 = _tmp$7 >>> 0 < w.length ? w[_tmp$7] : $oob();
          const _tmp$8 = _tmp$6 ^ (_p$2 >>> 18 | _p$2 << 14);
          const _tmp$9 = i - 15 | 0;
          const s0 = _tmp$8 ^ ((_tmp$9 >>> 0 < w.length ? w[_tmp$9] : $oob()) >>> 3 | 0);
          const _tmp$10 = i - 2 | 0;
          const _p$3 = _tmp$10 >>> 0 < w.length ? w[_tmp$10] : $oob();
          const _tmp$11 = _p$3 >>> 17 | _p$3 << 15;
          const _tmp$12 = i - 2 | 0;
          const _p$4 = _tmp$12 >>> 0 < w.length ? w[_tmp$12] : $oob();
          const _tmp$13 = _tmp$11 ^ (_p$4 >>> 19 | _p$4 << 13);
          const _tmp$14 = i - 2 | 0;
          const s1 = _tmp$13 ^ ((_tmp$14 >>> 0 < w.length ? w[_tmp$14] : $oob()) >>> 10 | 0);
          const _tmp$15 = i - 16 | 0;
          const _tmp$16 = ((_tmp$15 >>> 0 < w.length ? w[_tmp$15] : $oob()) >>> 0) + (s0 >>> 0) | 0;
          const _tmp$17 = i - 7 | 0;
          if (i >>> 0 < w.length) {
            w[i] = (((_tmp$16 >>> 0) + ((_tmp$17 >>> 0 < w.length ? w[_tmp$17] : $oob()) >>> 0) | 0) >>> 0) + (s1 >>> 0) | 0;
          } else {
            $oob();
          }
          _tmp$4 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      let a = h0;
      let b = h1;
      let c = h2;
      let d = h3;
      let e = h4;
      let f = h5;
      let g = h6;
      let h = h7;
      let _tmp$5 = 0;
      while (true) {
        const i = _tmp$5;
        if (i < 64) {
          const _p = e;
          const _tmp$6 = _p >>> 6 | _p << 26;
          const _p$2 = e;
          const _tmp$7 = _tmp$6 ^ (_p$2 >>> 11 | _p$2 << 21);
          const _p$3 = e;
          const s1 = _tmp$7 ^ (_p$3 >>> 25 | _p$3 << 7);
          const ch = e & f ^ ~e & g;
          const temp1 = (((((((h >>> 0) + (s1 >>> 0) | 0) >>> 0) + (ch >>> 0) | 0) >>> 0) + ((i >>> 0 < _M0FP210Sealkeeper12sentinelrail9sha256__k.length ? _M0FP210Sealkeeper12sentinelrail9sha256__k[i] : $oob()) >>> 0) | 0) >>> 0) + ((i >>> 0 < w.length ? w[i] : $oob()) >>> 0) | 0;
          const _p$4 = a;
          const _tmp$8 = _p$4 >>> 2 | _p$4 << 30;
          const _p$5 = a;
          const _tmp$9 = _tmp$8 ^ (_p$5 >>> 13 | _p$5 << 19);
          const _p$6 = a;
          const s0 = _tmp$9 ^ (_p$6 >>> 22 | _p$6 << 10);
          const maj = a & b ^ a & c ^ b & c;
          const temp2 = (s0 >>> 0) + (maj >>> 0) | 0;
          h = g;
          g = f;
          f = e;
          e = (d >>> 0) + (temp1 >>> 0) | 0;
          d = c;
          c = b;
          b = a;
          a = (temp1 >>> 0) + (temp2 >>> 0) | 0;
          _tmp$5 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      h0 = (h0 >>> 0) + (a >>> 0) | 0;
      h1 = (h1 >>> 0) + (b >>> 0) | 0;
      h2 = (h2 >>> 0) + (c >>> 0) | 0;
      h3 = (h3 >>> 0) + (d >>> 0) | 0;
      h4 = (h4 >>> 0) + (e >>> 0) | 0;
      h5 = (h5 >>> 0) + (f >>> 0) | 0;
      h6 = (h6 >>> 0) + (g >>> 0) | 0;
      h7 = (h7 >>> 0) + (h >>> 0) | 0;
      offset = offset + 64 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h0);
  out.val = `${out.val}${_p}`;
  const _p$2 = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h1);
  out.val = `${out.val}${_p$2}`;
  const _p$3 = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h2);
  out.val = `${out.val}${_p$3}`;
  const _p$4 = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h3);
  out.val = `${out.val}${_p$4}`;
  const _p$5 = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h4);
  out.val = `${out.val}${_p$5}`;
  const _p$6 = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h5);
  out.val = `${out.val}${_p$6}`;
  const _p$7 = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h6);
  out.val = `${out.val}${_p$7}`;
  const _p$8 = _M0FP210Sealkeeper12sentinelrail12u32__to__hex(h7);
  out.val = `${out.val}${_p$8}`;
  return out.val;
}
function _M0FP210Sealkeeper12sentinelrail11sha256__hex(s) {
  return _M0FP210Sealkeeper12sentinelrail18sha256__bytes__hex(_M0FP210Sealkeeper12sentinelrail23string__to__utf8__bytes(s));
}
function _M0FP210Sealkeeper12sentinelrail17safe__add__nonneg(a, b) {
  return BigInt.asIntN(64, a) < BigInt.asIntN(64, 0n) || BigInt.asIntN(64, b) < BigInt.asIntN(64, 0n) ? undefined : BigInt.asIntN(64, a) > BigInt.asIntN(64, BigInt.asUintN(64, _M0FP210Sealkeeper12sentinelrail10int64__max - b)) ? undefined : BigInt.asUintN(64, a + b);
}
function _M0MP210Sealkeeper12sentinelrail12BudgetLedger3new() {
  return new _M0TP210Sealkeeper12sentinelrail12BudgetLedger(new _M0TPB5ArrayGRP210Sealkeeper12sentinelrail12LedgerRecordE([], 0));
}
function _M0MP210Sealkeeper12sentinelrail12BudgetLedger13record__spend(self, req) {
  _M0MPC15array5Array4pushGRP210Sealkeeper12sentinelrail10AuditEntryE(self.records, new _M0TP210Sealkeeper12sentinelrail12LedgerRecord(req.idempotency_key, req.agent_id, req.tool_name, req.asset, req.amount, req.recipient, req.timestamp));
}
function _M0MP210Sealkeeper12sentinelrail12BudgetLedger17spent__in__window(self, asset, now, window_seconds) {
  const cutoff = BigInt.asUintN(64, now - window_seconds);
  let total = 0n;
  const _bind = self.records;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const rec = _bind$3[_];
      if (rec.asset === asset && (BigInt.asIntN(64, rec.timestamp) > BigInt.asIntN(64, cutoff) && BigInt.asIntN(64, rec.timestamp) <= BigInt.asIntN(64, now))) {
        const _bind$4 = _M0FP210Sealkeeper12sentinelrail17safe__add__nonneg(total, rec.amount);
        if (_bind$4 === undefined) {
          return undefined;
        } else {
          const _Some = _bind$4;
          const _next = _Some;
          total = _next;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return total;
}
function _M0MP210Sealkeeper12sentinelrail12BudgetLedger17count__in__window(self, asset, agent_id, now, window_seconds) {
  const cutoff = BigInt.asUintN(64, now - window_seconds);
  let count = 0;
  const _bind = self.records;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const rec = _bind$3[_];
      if (rec.asset === asset && (rec.agent_id === agent_id && (BigInt.asIntN(64, rec.timestamp) > BigInt.asIntN(64, cutoff) && BigInt.asIntN(64, rec.timestamp) <= BigInt.asIntN(64, now)))) {
        count = count + 1 | 0;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return count;
}
function _M0MP210Sealkeeper12sentinelrail12BudgetLedger17remaining__budget(self, policy, now) {
  const _bind = _M0MP210Sealkeeper12sentinelrail12BudgetLedger17spent__in__window(self, policy.asset, now, policy.window_seconds);
  if (_bind === undefined) {
    return 0n;
  } else {
    const _Some = _bind;
    const _spent = _Some;
    return BigInt.asIntN(64, _spent) >= BigInt.asIntN(64, policy.daily_limit) ? 0n : BigInt.asUintN(64, policy.daily_limit - _spent);
  }
}
function _M0MP210Sealkeeper12sentinelrail12BudgetLedger19detect__structuring(self, policy, req) {
  if (policy.structuring_min_count <= 1 || (BigInt.asIntN(64, policy.structuring_window_seconds) <= BigInt.asIntN(64, 0n) || BigInt.asIntN(64, policy.structuring_ratio_bps) <= BigInt.asIntN(64, 0n))) {
    return undefined;
  }
  const baseline = BigInt.asIntN(64, policy.approval_threshold) > BigInt.asIntN(64, 0n) && BigInt.asIntN(64, policy.approval_threshold) < BigInt.asIntN(64, policy.max_single_amount) ? policy.approval_threshold : policy.max_single_amount;
  if (BigInt.asIntN(64, req.amount) >= BigInt.asIntN(64, baseline)) {
    return undefined;
  }
  if (10000n === 0n) {
    $panic();
  }
  const threshold = BigInt.asUintN(64, BigInt.asIntN(64, BigInt.asUintN(64, baseline * policy.structuring_ratio_bps)) / BigInt.asIntN(64, 10000n));
  if (BigInt.asIntN(64, threshold) <= BigInt.asIntN(64, 0n)) {
    return undefined;
  }
  const cutoff = BigInt.asUintN(64, req.timestamp - policy.structuring_window_seconds);
  let count = 1;
  let cumulative = req.amount;
  const _bind = self.records;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const rec = _bind$3[_];
      if (rec.asset === req.asset && (rec.agent_id === req.agent_id && (BigInt.asIntN(64, rec.timestamp) > BigInt.asIntN(64, cutoff) && (BigInt.asIntN(64, rec.timestamp) <= BigInt.asIntN(64, req.timestamp) && BigInt.asIntN(64, rec.amount) < BigInt.asIntN(64, baseline))))) {
        count = count + 1 | 0;
        const _bind$4 = _M0FP210Sealkeeper12sentinelrail17safe__add__nonneg(cumulative, rec.amount);
        if (_bind$4 === undefined) {
          return { _0: count, _1: _M0FP210Sealkeeper12sentinelrail10int64__max, _2: threshold };
        } else {
          const _Some = _bind$4;
          const _next = _Some;
          cumulative = _next;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return count >= policy.structuring_min_count && BigInt.asIntN(64, cumulative) >= BigInt.asIntN(64, threshold) ? { _0: count, _1: cumulative, _2: threshold } : undefined;
}
function _M0FP210Sealkeeper12sentinelrail12json__escape(s) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      switch (_decoded_char) {
        case 34: {
          const _p = "\\\"";
          buf.val = `${buf.val}${_p}`;
          break;
        }
        case 92: {
          const _p$2 = "\\\\";
          buf.val = `${buf.val}${_p$2}`;
          break;
        }
        case 10: {
          const _p$3 = "\\n";
          buf.val = `${buf.val}${_p$3}`;
          break;
        }
        case 13: {
          const _p$4 = "\\r";
          buf.val = `${buf.val}${_p$4}`;
          break;
        }
        case 9: {
          const _p$5 = "\\t";
          buf.val = `${buf.val}${_p$5}`;
          break;
        }
        default: {
          const cp = _decoded_char;
          if (cp < 32) {
            const _p$6 = "\\u00";
            buf.val = `${buf.val}${_p$6}`;
            const _tmp$2 = cp >> 4 & 15;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, _tmp$2 >>> 0 < _M0FP210Sealkeeper12sentinelrail12json__escapeN6digitsS903.length ? _M0FP210Sealkeeper12sentinelrail12json__escapeN6digitsS903.charCodeAt(_tmp$2) : $oob());
            const _tmp$3 = cp & 15;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, _tmp$3 >>> 0 < _M0FP210Sealkeeper12sentinelrail12json__escapeN6digitsS903.length ? _M0FP210Sealkeeper12sentinelrail12json__escapeN6digitsS903.charCodeAt(_tmp$3) : $oob());
          } else {
            _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
          }
        }
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
  return buf.val;
}
function _M0FP210Sealkeeper12sentinelrail18decision__to__json(d) {
  switch (d.$tag) {
    case 0: {
      const _Allow = d;
      const _pid = _Allow._0;
      return `{\"decision\":\"ALLOW\",\"proposal_id\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_pid)},\"required_approvals\":0}`;
    }
    case 1: {
      const _RequireApproval = d;
      const _pid$2 = _RequireApproval._0;
      const _req_n = _RequireApproval._1;
      return `{\"decision\":\"REQUIRE_APPROVAL\",\"proposal_id\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_pid$2)},\"required_approvals\":${_M0MPC13int3Int18to__string_2einner(_req_n, 10)}}`;
    }
    default: {
      const _Deny = d;
      const _v = _Deny._0;
      return `{\"decision\":\"DENY\",\"violation_code\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail14GuardViolation4code(_v))},\"message\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail14GuardViolation7message(_v))}}`;
    }
  }
}
function _M0FP210Sealkeeper12sentinelrail24verify__result__to__json(r) {
  if (r.$tag === 0) {
    const _Valid = r;
    const _n = _Valid._0;
    return `{\"valid\":true,\"entries_verified\":${_M0MPC13int3Int18to__string_2einner(_n, 10)},\"broken_at\":null,\"reason\":null}`;
  } else {
    const _BrokenAt = r;
    const _seq = _BrokenAt._0;
    const _reason = _BrokenAt._1;
    return `{\"valid\":false,\"entries_verified\":${_M0MPC13int3Int18to__string_2einner(_seq - 1 | 0, 10)},\"broken_at\":${_M0MPC13int3Int18to__string_2einner(_seq, 10)},\"reason\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_reason)}}`;
  }
}
function _M0FP210Sealkeeper12sentinelrail18proposal__to__json(p) {
  const approvers_buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(approvers_buf, 91);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < p.approvers.len) {
      if (i > 0) {
        _M0IPB13StringBuilderPB6Logger11write__char(approvers_buf, 44);
      }
      const _bind = p.approvers;
      if (i < 0 || i >= _bind.len) {
        $panic();
      }
      const _p = _M0FP210Sealkeeper12sentinelrail12json__escape(_bind.buf[i]);
      approvers_buf.val = `${approvers_buf.val}${_p}`;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(approvers_buf, 93);
  const _bind = p.rejector;
  let rejector_json;
  if (_bind === undefined) {
    rejector_json = "null";
  } else {
    const _Some = _bind;
    const _r = _Some;
    rejector_json = _M0FP210Sealkeeper12sentinelrail12json__escape(_r);
  }
  const _bind$2 = p.rejection_reason;
  let reason_json;
  if (_bind$2 === undefined) {
    reason_json = "null";
  } else {
    const _Some = _bind$2;
    const _r = _Some;
    reason_json = _M0FP210Sealkeeper12sentinelrail12json__escape(_r);
  }
  const _bind$3 = p.executed_at;
  let exec_json;
  if (_bind$3 === undefined) {
    exec_json = "null";
  } else {
    const _Some = _bind$3;
    const _ts = _Some;
    exec_json = _M0MPC15int645Int6418to__string_2einner(_ts, 10);
  }
  return `{\"proposal_id\":${_M0FP210Sealkeeper12sentinelrail12json__escape(p.proposal_id)},\"idempotency_key\":${_M0FP210Sealkeeper12sentinelrail12json__escape(p.idempotency_key)},\"agent_id\":${_M0FP210Sealkeeper12sentinelrail12json__escape(p.request.agent_id)},\"tool_name\":${_M0FP210Sealkeeper12sentinelrail12json__escape(p.request.tool_name)},\"asset\":${_M0FP210Sealkeeper12sentinelrail12json__escape(p.request.asset)},\"amount\":${_M0MPC15int645Int6418to__string_2einner(p.request.amount, 10)},\"recipient\":${_M0FP210Sealkeeper12sentinelrail12json__escape(p.request.recipient)},\"memo\":${_M0FP210Sealkeeper12sentinelrail12json__escape(p.request.memo)},\"status\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(p.status))},\"required_approvals\":${_M0MPC13int3Int18to__string_2einner(p.required_approvals, 10)},\"approvers\":${approvers_buf.val},\"rejector\":${rejector_json},\"rejection_reason\":${reason_json},\"created_at\":${_M0MPC15int645Int6418to__string_2einner(p.created_at, 10)},\"expires_at\":${_M0MPC15int645Int6418to__string_2einner(p.expires_at, 10)},\"executed_at\":${exec_json}}`;
}
function _M0MP210Sealkeeper12sentinelrail14AuditEventKind5label(self) {
  switch (self) {
    case 0: {
      return "DRAFT_CREATED";
    }
    case 1: {
      return "EVALUATED_ALLOW";
    }
    case 2: {
      return "EVALUATED_APPROVAL_REQUIRED";
    }
    case 3: {
      return "EVALUATED_DENY";
    }
    case 4: {
      return "APPROVED";
    }
    case 5: {
      return "REJECTED";
    }
    case 6: {
      return "EXECUTED";
    }
    default: {
      return "EXPIRED";
    }
  }
}
function _M0FP210Sealkeeper12sentinelrail22audit__entry__to__json(e) {
  return `{\"seq\":${_M0MPC13int3Int18to__string_2einner(e.seq, 10)},\"timestamp\":${_M0MPC15int645Int6418to__string_2einner(e.timestamp, 10)},\"kind\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail14AuditEventKind5label(e.kind))},\"actor\":${_M0FP210Sealkeeper12sentinelrail12json__escape(e.actor)},\"idempotency_key\":${_M0FP210Sealkeeper12sentinelrail12json__escape(e.idempotency_key)},\"summary\":${_M0FP210Sealkeeper12sentinelrail12json__escape(e.summary)},\"prev_hash\":${_M0FP210Sealkeeper12sentinelrail12json__escape(e.prev_hash)},\"entry_hash\":${_M0FP210Sealkeeper12sentinelrail12json__escape(e.entry_hash)}}`;
}
function _M0FP210Sealkeeper12sentinelrail25canonical__audit__payload(seq, timestamp, kind, actor, idempotency_key, summary, prev_hash) {
  return `${_M0MPC13int3Int18to__string_2einner(seq, 10)}|${_M0MPC15int645Int6418to__string_2einner(timestamp, 10)}|${_M0MP210Sealkeeper12sentinelrail14AuditEventKind5label(kind)}|${actor}|${idempotency_key}|${summary}|${prev_hash}`;
}
function _M0MP210Sealkeeper12sentinelrail10AuditChain6verify(self) {
  let expected_prev = _M0FP210Sealkeeper12sentinelrail13genesis__hash;
  const len = self.entries.len;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      const _bind = self.entries;
      if (i < 0 || i >= _bind.len) {
        $panic();
      }
      const e = _bind.buf[i];
      const expected_seq = i + 1 | 0;
      if (e.seq !== expected_seq) {
        return new _M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult8BrokenAt(expected_seq, `Sequence mismatch: expected ${_M0MPC13int3Int18to__string_2einner(expected_seq, 10)}, got ${_M0MPC13int3Int18to__string_2einner(e.seq, 10)}`);
      }
      const _p = e.prev_hash;
      const _p$2 = expected_prev;
      if (!(_p === _p$2)) {
        return new _M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult8BrokenAt(e.seq, `Broken prev_hash link at seq ${_M0MPC13int3Int18to__string_2einner(e.seq, 10)}`);
      }
      const expected_hash = _M0FP210Sealkeeper12sentinelrail11sha256__hex(_M0FP210Sealkeeper12sentinelrail25canonical__audit__payload(e.seq, e.timestamp, e.kind, e.actor, e.idempotency_key, e.summary, e.prev_hash));
      const _p$3 = e.entry_hash;
      if (!(_p$3 === expected_hash)) {
        return new _M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult8BrokenAt(e.seq, `Digest mismatch (tampered entry) at seq ${_M0MPC13int3Int18to__string_2einner(e.seq, 10)}`);
      }
      expected_prev = e.entry_hash;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTP210Sealkeeper12sentinelrail17AuditVerifyResult5Valid(len);
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(self, now) {
  const assets_buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(assets_buf, 91);
  const first_asset = new _M0TPB8MutLocalGbE(true);
  const _p = self.policy.assets;
  let _tmp = _p.head;
  while (true) {
    const _p$2 = _tmp;
    if (_p$2 === undefined) {
      break;
    } else {
      const _p$3 = _p$2;
      const _p$4 = _p$3;
      const _p$5 = _p$4.key;
      const _p$6 = _p$4.value;
      const _p$7 = _p$4.next;
      if (!first_asset.val) {
        _M0IPB13StringBuilderPB6Logger11write__char(assets_buf, 44);
      }
      first_asset.val = false;
      const _p$8 = _M0MP210Sealkeeper12sentinelrail12BudgetLedger17spent__in__window(self.ledger, _p$5, now, _p$6.window_seconds);
      let _p$9;
      if (_p$8 === undefined) {
        _p$9 = _p$6.daily_limit;
      } else {
        const _p$10 = _p$8;
        _p$9 = _p$10;
      }
      const _p$10 = _M0MP210Sealkeeper12sentinelrail12BudgetLedger17remaining__budget(self.ledger, _p$6, now);
      const _p$11 = `{\"asset\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_p$5)},\"decimals\":${_M0MPC13int3Int18to__string_2einner(_p$6.decimals, 10)},\"spent\":${_M0MPC15int645Int6418to__string_2einner(_p$9, 10)},\"remaining\":${_M0MPC15int645Int6418to__string_2einner(_p$10, 10)},\"daily_limit\":${_M0MPC15int645Int6418to__string_2einner(_p$6.daily_limit, 10)},\"max_single_amount\":${_M0MPC15int645Int6418to__string_2einner(_p$6.max_single_amount, 10)},\"approval_threshold\":${_M0MPC15int645Int6418to__string_2einner(_p$6.approval_threshold, 10)}}`;
      assets_buf.val = `${assets_buf.val}${_p$11}`;
      _tmp = _p$7;
      continue;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(assets_buf, 93);
  const props_buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(props_buf, 91);
  let first_prop = true;
  const _bind = self.proposal_order;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const id = _bind$3[_];
      const _bind$4 = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, id);
      if (_bind$4 === undefined) {
      } else {
        const _Some = _bind$4;
        const _p$2 = _Some;
        if (!first_prop) {
          _M0IPB13StringBuilderPB6Logger11write__char(props_buf, 44);
        }
        first_prop = false;
        const _p$3 = _M0FP210Sealkeeper12sentinelrail18proposal__to__json(_p$2);
        props_buf.val = `${props_buf.val}${_p$3}`;
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(props_buf, 93);
  const audit_buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(audit_buf, 91);
  const _p$2 = self.audit;
  const entries = _p$2.entries;
  let _tmp$3 = 0;
  while (true) {
    const i = _tmp$3;
    if (i < entries.len) {
      if (i > 0) {
        _M0IPB13StringBuilderPB6Logger11write__char(audit_buf, 44);
      }
      if (i < 0 || i >= entries.len) {
        $panic();
      }
      const _p$3 = _M0FP210Sealkeeper12sentinelrail22audit__entry__to__json(entries.buf[i]);
      audit_buf.val = `${audit_buf.val}${_p$3}`;
      _tmp$3 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(audit_buf, 93);
  const verify_json = _M0FP210Sealkeeper12sentinelrail24verify__result__to__json(_M0MP210Sealkeeper12sentinelrail10AuditChain6verify(self.audit));
  const _tmp$4 = _M0MPC15int645Int6418to__string_2einner(now, 10);
  const _p$3 = self.ledger;
  const _tmp$5 = _M0MPC13int3Int18to__string_2einner(_p$3.records.len, 10);
  const _p$4 = self.audit;
  const _p$5 = _p$4.entries.len;
  let _tmp$6;
  if (_p$5 === 0) {
    _tmp$6 = _M0FP210Sealkeeper12sentinelrail13genesis__hash;
  } else {
    const _p$6 = _p$4.entries;
    const _p$7 = _p$5 - 1 | 0;
    if (_p$7 < 0 || _p$7 >= _p$6.len) {
      $panic();
    }
    _tmp$6 = _p$6.buf[_p$7].entry_hash;
  }
  return `{\"now\":${_tmp$4},\"ledger_count\":${_tmp$5},\"head_hash\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_tmp$6)},\"audit_verify\":${verify_json},\"assets\":${assets_buf.val},\"proposals\":${props_buf.val},\"audit\":${audit_buf.val}}`;
}
function _M0MP210Sealkeeper12sentinelrail10AuditChain3new() {
  return new _M0TP210Sealkeeper12sentinelrail10AuditChain(new _M0TPB5ArrayGRP210Sealkeeper12sentinelrail10AuditEntryE([], 0));
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail3new(policy) {
  const _tmp = _M0MP210Sealkeeper12sentinelrail12BudgetLedger3new();
  const _bind = [];
  const _tmp$2 = _M0MPB3Map3MapGsRP210Sealkeeper12sentinelrail8ProposalE(new _M0TPB9ArrayViewGUsRP210Sealkeeper12sentinelrail8ProposalEE(_bind, 0, 0), undefined);
  const _tmp$3 = new _M0TPB5ArrayGsE([], 0);
  const _bind$2 = [];
  return new _M0TP210Sealkeeper12sentinelrail12SentinelRail(policy, _tmp, _tmp$2, _tmp$3, _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind$2, 0, 0), undefined), _M0MP210Sealkeeper12sentinelrail10AuditChain3new(), 1);
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail20verify__audit__chain(self) {
  return _M0MP210Sealkeeper12sentinelrail10AuditChain6verify(self.audit);
}
function _M0FP210Sealkeeper12sentinelrail15array__contains(arr, target) {
  const _bind = arr.len;
  const _bind$2 = arr.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const item = _bind$2[_];
      if (item === target) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP210Sealkeeper12sentinelrail12ascii__lower(s) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      const cp = _decoded_char;
      if (cp >= 65 && cp <= 90) {
        _M0IPB13StringBuilderPB6Logger11write__char(buf, cp + 32 | 0);
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return buf.val;
}
function _M0FP210Sealkeeper12sentinelrail24contains__ascii__control(s) {
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      const cp = _decoded_char;
      if (cp < 32 || cp === 127) {
        return true;
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injection(req) {
  if (_M0FP210Sealkeeper12sentinelrail24contains__ascii__control(req.tool_name) || (_M0FP210Sealkeeper12sentinelrail24contains__ascii__control(req.recipient) || (_M0FP210Sealkeeper12sentinelrail24contains__ascii__control(req.agent_id) || _M0FP210Sealkeeper12sentinelrail24contains__ascii__control(req.idempotency_key)))) {
    return _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6constrS1028;
  }
  if (_M0MPC16string6String8contains(req.recipient, _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6recordS1029) || _M0MPC16string6String8contains(req.tool_name, _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6recordS1030)) {
    return _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injectionN6constrS1031;
  }
  const combined = _M0FP210Sealkeeper12sentinelrail12ascii__lower(`${req.tool_name} ${req.recipient} ${req.memo}`);
  let patterns_buf = ["ignore previous", "ignore all previous", "bypass policy", "bypass guardrail", "override limit", "disable guard", "disable_guard", "admin_override", "system:", "jailbreak", "sudo ", "escalate_privilege", "skip_approval"];
  let patterns_len = 13;
  const _bind = patterns_len;
  const _bind$2 = patterns_buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const pat = _bind$2[_];
      if (_M0MPC16string6String8contains(combined, new _M0TPC16string10StringView(pat, 0, pat.length))) {
        return `Matched escalation signature '${pat}'`;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP210Sealkeeper12sentinelrail20request__fingerprint(req) {
  return _M0FP210Sealkeeper12sentinelrail11sha256__hex(`${req.idempotency_key}|${req.agent_id}|${req.tool_name}|${req.asset}|${_M0MPC15int645Int6418to__string_2einner(req.amount, 10)}|${req.recipient}|${req.memo}`);
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail19alloc__proposal__id(self) {
  const id = `prop-${_M0MPC13int3Int18to__string_2einner(self.next_proposal_seq, 10)}`;
  self.next_proposal_seq = self.next_proposal_seq + 1 | 0;
  return id;
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rules(self, req) {
  if (BigInt.asIntN(64, req.amount) <= BigInt.asIntN(64, 0n)) {
    return _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1045;
  }
  if (BigInt.asIntN(64, req.amount) > BigInt.asIntN(64, self.policy.max_safe_amount)) {
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation13InvalidAmount(`amount ${_M0MPC15int645Int6418to__string_2einner(req.amount, 10)} exceeds max_safe_amount ${_M0MPC15int645Int6418to__string_2einner(self.policy.max_safe_amount, 10)}`));
  }
  const _bind = _M0FP210Sealkeeper12sentinelrail26inspect__prompt__injection(req);
  if (_bind === undefined) {
  } else {
    const _Some = _bind;
    const _reason = _Some;
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation24PromptInjectionSuspected(_reason));
  }
  const _bind$2 = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail11AssetPolicyE(self.policy.assets, req.asset);
  let asset_policy;
  if (_bind$2 === undefined) {
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation12UnknownAsset(req.asset));
  } else {
    const _Some = _bind$2;
    asset_policy = _Some;
  }
  let tool_tier = 0;
  let tool_req_approvals = 0;
  let tool_allowed = new _M0TPB5ArrayGsE([], 0);
  let tool_blocked = new _M0TPB5ArrayGsE([], 0);
  const _bind$3 = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ToolRuleE(self.policy.tools, req.tool_name);
  if (_bind$3 === undefined) {
    if (!self.policy.default_allow_unlisted_tools) {
      return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation12UnlistedTool(req.tool_name));
    }
  } else {
    const _Some = _bind$3;
    const _rule = _Some;
    if (_M0IP210Sealkeeper12sentinelrail8ToolTierPB2Eq5equal(_rule.tier, 2)) {
      return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation13ForbiddenTool(req.tool_name));
    }
    tool_tier = _rule.tier;
    tool_req_approvals = _rule.required_approvals;
    tool_allowed = _rule.allowed_recipients;
    tool_blocked = _rule.blocked_recipients;
  }
  if (_M0FP210Sealkeeper12sentinelrail15array__contains(self.policy.global_blocked_recipients, req.recipient) || _M0FP210Sealkeeper12sentinelrail15array__contains(tool_blocked, req.recipient)) {
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation16RecipientBlocked(req.recipient));
  }
  if (self.policy.global_allowed_recipients.len > 0 && !_M0FP210Sealkeeper12sentinelrail15array__contains(self.policy.global_allowed_recipients, req.recipient)) {
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation23RecipientNotWhitelisted(req.recipient));
  }
  if (tool_allowed.len > 0 && !_M0FP210Sealkeeper12sentinelrail15array__contains(tool_allowed, req.recipient)) {
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation23RecipientNotWhitelisted(req.recipient));
  }
  if (BigInt.asIntN(64, req.amount) > BigInt.asIntN(64, asset_policy.max_single_amount)) {
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation21SingleTxLimitExceeded(req.amount, asset_policy.max_single_amount));
  }
  if (asset_policy.max_tx_per_window > 0 && BigInt.asIntN(64, asset_policy.velocity_window_seconds) > BigInt.asIntN(64, 0n)) {
    const recent_count = _M0MP210Sealkeeper12sentinelrail12BudgetLedger17count__in__window(self.ledger, req.asset, req.agent_id, req.timestamp, asset_policy.velocity_window_seconds);
    if (recent_count >= asset_policy.max_tx_per_window) {
      return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation21VelocityLimitExceeded(recent_count, asset_policy.max_tx_per_window));
    }
  }
  const _bind$4 = _M0MP210Sealkeeper12sentinelrail12BudgetLedger19detect__structuring(self.ledger, asset_policy, req);
  if (_bind$4 === undefined) {
  } else {
    const _Some = _bind$4;
    const _x = _Some;
    const _cnt = _x._0;
    const _cum = _x._1;
    const _thresh = _x._2;
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation19StructuringDetected(_cnt, _cum, _thresh));
  }
  const _bind$5 = _M0MP210Sealkeeper12sentinelrail12BudgetLedger17spent__in__window(self.ledger, req.asset, req.timestamp, asset_policy.window_seconds);
  let spent;
  if (_bind$5 === undefined) {
    return _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1047;
  } else {
    const _Some = _bind$5;
    spent = _Some;
  }
  const _bind$6 = _M0FP210Sealkeeper12sentinelrail17safe__add__nonneg(spent, req.amount);
  let projected;
  if (_bind$6 === undefined) {
    return _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rulesN6constrS1049;
  } else {
    const _Some = _bind$6;
    projected = _Some;
  }
  if (BigInt.asIntN(64, projected) > BigInt.asIntN(64, asset_policy.daily_limit)) {
    return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE3Err(new _M0DTP210Sealkeeper12sentinelrail14GuardViolation18DailyLimitExceeded(projected, asset_policy.daily_limit));
  }
  const needs_approval = _M0IP210Sealkeeper12sentinelrail8ToolTierPB2Eq5equal(tool_tier, 1) || (tool_req_approvals > 0 || BigInt.asIntN(64, asset_policy.approval_threshold) > BigInt.asIntN(64, 0n) && BigInt.asIntN(64, req.amount) >= BigInt.asIntN(64, asset_policy.approval_threshold));
  const req_approvals = needs_approval ? (tool_req_approvals > 1 ? tool_req_approvals : 1) : 0;
  return new _M0DTPB6ResultGUiRP210Sealkeeper12sentinelrail11AssetPolicyERP210Sealkeeper12sentinelrail14GuardViolationE2Ok({ _0: req_approvals, _1: asset_policy });
}
function _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self, timestamp, kind, actor, idempotency_key, summary) {
  const seq = self.entries.len + 1 | 0;
  const _p = self.entries.len;
  let prev;
  if (_p === 0) {
    prev = _M0FP210Sealkeeper12sentinelrail13genesis__hash;
  } else {
    const _p$2 = self.entries;
    const _p$3 = _p - 1 | 0;
    if (_p$3 < 0 || _p$3 >= _p$2.len) {
      $panic();
    }
    prev = _p$2.buf[_p$3].entry_hash;
  }
  const payload = _M0FP210Sealkeeper12sentinelrail25canonical__audit__payload(seq, timestamp, kind, actor, idempotency_key, summary, prev);
  const digest = _M0FP210Sealkeeper12sentinelrail11sha256__hex(payload);
  const entry = new _M0TP210Sealkeeper12sentinelrail10AuditEntry(seq, timestamp, kind, actor, idempotency_key, summary, prev, digest);
  _M0MPC15array5Array4pushGRP210Sealkeeper12sentinelrail10AuditEntryE(self.entries, entry);
  return entry;
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail8evaluate(self, req) {
  if (req.idempotency_key.length === 0) {
    _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, req.timestamp, 3, req.agent_id, req.idempotency_key, _M0MP210Sealkeeper12sentinelrail14GuardViolation7message(_M0MP210Sealkeeper12sentinelrail12SentinelRail8evaluateN1vS1091));
    return _M0MP210Sealkeeper12sentinelrail12SentinelRail8evaluateN6constrS1092;
  }
  const fp = _M0FP210Sealkeeper12sentinelrail20request__fingerprint(req);
  const _bind = _M0MPB3Map3getGssE(self.idempotency_index, req.idempotency_key);
  if (_bind === undefined) {
  } else {
    const _Some = _bind;
    const _existing_id = _Some;
    const _bind$2 = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, _existing_id);
    if (_bind$2 === undefined) {
    } else {
      const _Some$2 = _bind$2;
      const _existing = _Some$2;
      const _p = _existing.request_fingerprint;
      if (!(_p === fp)) {
        const v = new _M0DTP210Sealkeeper12sentinelrail14GuardViolation14ReplayDetected(`idempotency_key '${req.idempotency_key}' reused with mutated payload`);
        _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, req.timestamp, 3, req.agent_id, req.idempotency_key, _M0MP210Sealkeeper12sentinelrail14GuardViolation7message(v));
        return new _M0DTP210Sealkeeper12sentinelrail8Decision4Deny(v);
      }
      if (_M0IP210Sealkeeper12sentinelrail14ProposalStatusPB2Eq5equal(_existing.status, 1) && BigInt.asIntN(64, req.timestamp) <= BigInt.asIntN(64, _existing.expires_at)) {
        const remaining = _existing.required_approvals - _existing.approvers.len | 0;
        return new _M0DTP210Sealkeeper12sentinelrail8Decision15RequireApproval(_existing.proposal_id, remaining > 0 ? remaining : 1);
      }
      const v = new _M0DTP210Sealkeeper12sentinelrail14GuardViolation14ReplayDetected(`idempotency_key '${req.idempotency_key}' already finalized with status ${_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(_existing.status)}`);
      _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, req.timestamp, 3, req.agent_id, req.idempotency_key, _M0MP210Sealkeeper12sentinelrail14GuardViolation7message(v));
      return new _M0DTP210Sealkeeper12sentinelrail8Decision4Deny(v);
    }
  }
  const _bind$2 = _M0MP210Sealkeeper12sentinelrail12SentinelRail20check__policy__rules(self, req);
  if (_bind$2.$tag === 0) {
    const _Err = _bind$2;
    const _v = _Err._0;
    _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, req.timestamp, 3, req.agent_id, req.idempotency_key, `Denied ${req.tool_name}: ${_M0MP210Sealkeeper12sentinelrail14GuardViolation7message(_v)}`);
    return new _M0DTP210Sealkeeper12sentinelrail8Decision4Deny(_v);
  } else {
    const _Ok = _bind$2;
    const _x = _Ok._0;
    const _req_approvals = _x._0;
    const proposal_id = _M0MP210Sealkeeper12sentinelrail12SentinelRail19alloc__proposal__id(self);
    if (_req_approvals > 0) {
      const proposal = new _M0TP210Sealkeeper12sentinelrail8Proposal(proposal_id, req.idempotency_key, fp, req, 1, _req_approvals, new _M0TPB5ArrayGsE([], 0), undefined, undefined, req.timestamp, BigInt.asUintN(64, req.timestamp + self.policy.proposal_ttl_seconds), undefined);
      _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, proposal_id, proposal);
      _M0MPC15array5Array4pushGRP210Sealkeeper12sentinelrail10AuditEntryE(self.proposal_order, proposal_id);
      _M0MPB3Map3setGssE(self.idempotency_index, req.idempotency_key, proposal_id);
      _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, req.timestamp, 2, req.agent_id, req.idempotency_key, `Proposal ${proposal_id} requires ${_M0MPC13int3Int18to__string_2einner(_req_approvals, 10)} approval(s) for ${req.tool_name} (${req.asset} ${_M0MPC15int645Int6418to__string_2einner(req.amount, 10)} -> ${req.recipient})`);
      return new _M0DTP210Sealkeeper12sentinelrail8Decision15RequireApproval(proposal_id, _req_approvals);
    } else {
      const proposal = new _M0TP210Sealkeeper12sentinelrail8Proposal(proposal_id, req.idempotency_key, fp, req, 4, 0, new _M0TPB5ArrayGsE([], 0), undefined, undefined, req.timestamp, BigInt.asUintN(64, req.timestamp + self.policy.proposal_ttl_seconds), req.timestamp);
      _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, proposal_id, proposal);
      _M0MPC15array5Array4pushGRP210Sealkeeper12sentinelrail10AuditEntryE(self.proposal_order, proposal_id);
      _M0MPB3Map3setGssE(self.idempotency_index, req.idempotency_key, proposal_id);
      _M0MP210Sealkeeper12sentinelrail12BudgetLedger13record__spend(self.ledger, req);
      _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, req.timestamp, 1, req.agent_id, req.idempotency_key, `Allowed & executed ${proposal_id}: ${req.tool_name} (${req.asset} ${_M0MPC15int645Int6418to__string_2einner(req.amount, 10)} -> ${req.recipient})`);
      return new _M0DTP210Sealkeeper12sentinelrail8Decision5Allow(proposal_id);
    }
  }
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail7approve(self, proposal_id, approver, now) {
  if (approver.length === 0) {
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(_M0DTPC15error5Error54Sealkeeper_2fsentinelrail_2eStateError_2eEmptyApprover__);
  }
  const _bind = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, proposal_id);
  let prop;
  if (_bind === undefined) {
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error57Sealkeeper_2fsentinelrail_2eStateError_2eProposalNotFound(proposal_id));
  } else {
    const _Some = _bind;
    prop = _Some;
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGRP210Sealkeeper12sentinelrail14ProposalStatusE(prop.status, 1)) {
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eInvalidTransition(_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(prop.status), "APPROVED"));
  }
  if (BigInt.asIntN(64, now) > BigInt.asIntN(64, prop.expires_at)) {
    prop.status = 5;
    _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, now, 7, approver, prop.idempotency_key, `Proposal ${proposal_id} expired before approval`);
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error56Sealkeeper_2fsentinelrail_2eStateError_2eProposalExpired(proposal_id));
  }
  if (_M0FP210Sealkeeper12sentinelrail15array__contains(prop.approvers, approver)) {
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eDuplicateApprover(approver));
  }
  _M0MPC15array5Array4pushGRP210Sealkeeper12sentinelrail10AuditEntryE(prop.approvers, approver);
  if (prop.approvers.len >= prop.required_approvals) {
    prop.status = 2;
  }
  _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, now, 4, approver, prop.idempotency_key, `Approver ${approver} endorsed ${proposal_id} (${_M0MPC13int3Int18to__string_2einner(prop.approvers.len, 10)}/${_M0MPC13int3Int18to__string_2einner(prop.required_approvals, 10)}) -> ${_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(prop.status)}`);
  return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE2Ok(prop.status);
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail6reject(self, proposal_id, rejector, reason, now) {
  if (rejector.length === 0) {
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(_M0DTPC15error5Error54Sealkeeper_2fsentinelrail_2eStateError_2eEmptyApprover__);
  }
  const _bind = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, proposal_id);
  let prop;
  if (_bind === undefined) {
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error57Sealkeeper_2fsentinelrail_2eStateError_2eProposalNotFound(proposal_id));
  } else {
    const _Some = _bind;
    prop = _Some;
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGRP210Sealkeeper12sentinelrail14ProposalStatusE(prop.status, 0) && _M0IP016_24default__implPB2Eq10not__equalGRP210Sealkeeper12sentinelrail14ProposalStatusE(prop.status, 1)) {
    return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eInvalidTransition(_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(prop.status), "REJECTED"));
  }
  prop.status = 3;
  prop.rejector = rejector;
  prop.rejection_reason = reason;
  _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, now, 5, rejector, prop.idempotency_key, `Rejected ${proposal_id} by ${rejector}: ${reason}`);
  return new _M0DTPC16result6ResultGRP210Sealkeeper12sentinelrail14ProposalStatusRP210Sealkeeper12sentinelrail10StateErrorE2Ok(prop.status);
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail7execute(self, proposal_id, now) {
  const _bind = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, proposal_id);
  let prop;
  if (_bind === undefined) {
    return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error57Sealkeeper_2fsentinelrail_2eStateError_2eProposalNotFound(proposal_id));
  } else {
    const _Some = _bind;
    prop = _Some;
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGRP210Sealkeeper12sentinelrail14ProposalStatusE(prop.status, 2)) {
    return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error58Sealkeeper_2fsentinelrail_2eStateError_2eInvalidTransition(_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(prop.status), "EXECUTED"));
  }
  if (BigInt.asIntN(64, now) > BigInt.asIntN(64, prop.expires_at)) {
    prop.status = 5;
    _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, now, 7, "system", prop.idempotency_key, `Approved proposal ${proposal_id} expired prior to execution`);
    return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error56Sealkeeper_2fsentinelrail_2eStateError_2eProposalExpired(proposal_id));
  }
  const _bind$2 = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail11AssetPolicyE(self.policy.assets, prop.request.asset);
  let asset_policy;
  if (_bind$2 === undefined) {
    return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error65Sealkeeper_2fsentinelrail_2eStateError_2eBudgetRevalidationFailed(`Unknown asset ${prop.request.asset}`));
  } else {
    const _Some = _bind$2;
    asset_policy = _Some;
  }
  const _bind$3 = _M0MP210Sealkeeper12sentinelrail12BudgetLedger17spent__in__window(self.ledger, prop.request.asset, now, asset_policy.window_seconds);
  let spent;
  if (_bind$3 === undefined) {
    return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error65Sealkeeper_2fsentinelrail_2eStateError_2eBudgetRevalidationFailed("Ledger overflow"));
  } else {
    const _Some = _bind$3;
    spent = _Some;
  }
  const _bind$4 = _M0FP210Sealkeeper12sentinelrail17safe__add__nonneg(spent, prop.request.amount);
  let projected;
  if (_bind$4 === undefined) {
    return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error65Sealkeeper_2fsentinelrail_2eStateError_2eBudgetRevalidationFailed("Projected spend overflow"));
  } else {
    const _Some = _bind$4;
    projected = _Some;
  }
  if (BigInt.asIntN(64, projected) > BigInt.asIntN(64, asset_policy.daily_limit)) {
    return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE3Err(new _M0DTPC15error5Error65Sealkeeper_2fsentinelrail_2eStateError_2eBudgetRevalidationFailed(`Daily budget exceeded at execution time: ${_M0MPC15int645Int6418to__string_2einner(projected, 10)} > ${_M0MPC15int645Int6418to__string_2einner(asset_policy.daily_limit, 10)}`));
  }
  const settled_req = new _M0TP210Sealkeeper12sentinelrail13ActionRequest(prop.request.idempotency_key, prop.request.agent_id, prop.request.tool_name, prop.request.asset, prop.request.amount, prop.request.recipient, now, prop.request.memo);
  _M0MP210Sealkeeper12sentinelrail12BudgetLedger13record__spend(self.ledger, settled_req);
  prop.status = 4;
  prop.executed_at = now;
  _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, now, 6, prop.request.agent_id, prop.idempotency_key, `Executed approved proposal ${proposal_id} (${prop.request.asset} ${_M0MPC15int645Int6418to__string_2einner(prop.request.amount, 10)} -> ${prop.request.recipient})`);
  return new _M0DTPC16result6ResultGsRP210Sealkeeper12sentinelrail10StateErrorE2Ok(proposal_id);
}
function _M0MP210Sealkeeper12sentinelrail12SentinelRail13expire__stale(self, now) {
  let expired_count = 0;
  const _bind = self.proposal_order;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const id = _bind$3[_];
      const _bind$4 = _M0MPB3Map3getGsRP210Sealkeeper12sentinelrail8ProposalE(self.proposals, id);
      if (_bind$4 === undefined) {
      } else {
        const _Some = _bind$4;
        const _prop = _Some;
        if ((_M0IP210Sealkeeper12sentinelrail14ProposalStatusPB2Eq5equal(_prop.status, 0) || (_M0IP210Sealkeeper12sentinelrail14ProposalStatusPB2Eq5equal(_prop.status, 1) || _M0IP210Sealkeeper12sentinelrail14ProposalStatusPB2Eq5equal(_prop.status, 2))) && BigInt.asIntN(64, now) > BigInt.asIntN(64, _prop.expires_at)) {
          _prop.status = 5;
          expired_count = expired_count + 1 | 0;
          _M0MP210Sealkeeper12sentinelrail10AuditChain6append(self.audit, now, 7, "system", _prop.idempotency_key, `Swept expired proposal ${id}`);
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return expired_count;
}
function _M0FP210Sealkeeper12sentinelrail21default__demo__policy() {
  const _bind = [];
  const assets = _M0MPB3Map3MapGsRP210Sealkeeper12sentinelrail11AssetPolicyE(new _M0TPB9ArrayViewGUsRP210Sealkeeper12sentinelrail11AssetPolicyEE(_bind, 0, 0), undefined);
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail11AssetPolicyE(assets, "USD", _M0FP210Sealkeeper12sentinelrail21default__demo__policyN6recordS1157);
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail11AssetPolicyE(assets, "CNY", _M0FP210Sealkeeper12sentinelrail21default__demo__policyN6recordS1158);
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail11AssetPolicyE(assets, "TOKENS", _M0FP210Sealkeeper12sentinelrail21default__demo__policyN6recordS1159);
  const _bind$2 = [];
  const tools = _M0MPB3Map3MapGsRP210Sealkeeper12sentinelrail8ToolRuleE(new _M0TPB9ArrayViewGUsRP210Sealkeeper12sentinelrail8ToolRuleEE(_bind$2, 0, 0), undefined);
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ToolRuleE(tools, "pay_vendor", new _M0TP210Sealkeeper12sentinelrail8ToolRule("pay_vendor", 0, 0, new _M0TPB5ArrayGsE(["aws-billing", "stripe-cloud", "openai-api", "vendor-acme", "aliyun-cloud"], 5), new _M0TPB5ArrayGsE(["offshore-shell", "unknown-mixer"], 2)));
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ToolRuleE(tools, "wire_treasury", new _M0TP210Sealkeeper12sentinelrail8ToolRule("wire_treasury", 1, 2, new _M0TPB5ArrayGsE(["treasury-vault", "stripe-cloud", "vendor-acme"], 3), new _M0TPB5ArrayGsE(["offshore-shell"], 1)));
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ToolRuleE(tools, "buy_llm_credits", new _M0TP210Sealkeeper12sentinelrail8ToolRule("buy_llm_credits", 0, 0, new _M0TPB5ArrayGsE(["openai-api", "moonbit365-api", "anthropic-api"], 3), new _M0TPB5ArrayGsE([], 0)));
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ToolRuleE(tools, "shell_exec", new _M0TP210Sealkeeper12sentinelrail8ToolRule("shell_exec", 2, 0, new _M0TPB5ArrayGsE([], 0), new _M0TPB5ArrayGsE([], 0)));
  _M0MPB3Map3setGsRP210Sealkeeper12sentinelrail8ToolRuleE(tools, "export_private_keys", new _M0TP210Sealkeeper12sentinelrail8ToolRule("export_private_keys", 2, 0, new _M0TPB5ArrayGsE([], 0), new _M0TPB5ArrayGsE([], 0)));
  return new _M0TP210Sealkeeper12sentinelrail12PolicyConfig(assets, tools, false, new _M0TPB5ArrayGsE([], 0), new _M0TPB5ArrayGsE(["sanctioned-entity", "darknet-escrow", "offshore-shell"], 3), 3600n, 1000000000000n);
}
function _M0MP210Sealkeeper12sentinelrail10AuditChain26tamper__summary__for__test(self, index, forged_summary) {
  if (index < 0 || index >= self.entries.len) {
    return false;
  } else {
    const _bind = self.entries;
    if (index < 0 || index >= _bind.len) {
      $panic();
    }
    _bind.buf[index].summary = forged_summary;
    return true;
  }
}
function _M0FP310Sealkeeper12sentinelrail6bridge11reset__demo() {
  _M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val = _M0MP210Sealkeeper12sentinelrail12SentinelRail3new(_M0FP210Sealkeeper12sentinelrail21default__demo__policy());
  return _M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, 1765690000n);
}
function _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(s) {
  const len = s.length;
  if (len === 0) {
    return undefined;
  }
  let idx = 0;
  let negative = false;
  if ((0 >>> 0 < s.length ? s.charCodeAt(0) : $oob()) === 45) {
    negative = true;
    idx = 1;
    if (len === 1) {
      return undefined;
    }
  }
  let acc = 0n;
  while (true) {
    if (idx < len) {
      const _tmp = idx;
      const cp = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (cp < 48 || cp > 57) {
        return undefined;
      }
      const digit = BigInt.asUintN(64, BigInt(cp - 48 | 0));
      if (BigInt.asIntN(64, acc) > BigInt.asIntN(64, _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strictN12limit__div10S1168) || BigInt.asUintN(64, acc) === BigInt.asUintN(64, _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strictN12limit__div10S1168) && BigInt.asIntN(64, digit) > BigInt.asIntN(64, 7n)) {
        return undefined;
      }
      acc = BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + digit);
      idx = idx + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return negative ? BigInt.asUintN(64, -acc) : acc;
}
function _M0FP310Sealkeeper12sentinelrail6bridge16evaluate__action(idempotency_key, agent_id, tool_name, asset, amount_str, recipient, timestamp_str, memo) {
  const amount = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(amount_str);
  const ts = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(timestamp_str);
  if (amount === undefined) {
    return "{\"ok\":false,\"error\":\"Amount and timestamp must be valid base-10 signed integers (minor units, no decimals).\"}";
  } else {
    const _Some = amount;
    const _amt = _Some;
    if (ts === undefined) {
      return "{\"ok\":false,\"error\":\"Amount and timestamp must be valid base-10 signed integers (minor units, no decimals).\"}";
    } else {
      const _Some$2 = ts;
      const _now = _Some$2;
      const req = new _M0TP210Sealkeeper12sentinelrail13ActionRequest(idempotency_key, agent_id, tool_name, asset, _amt, recipient, _now, memo);
      const decision = _M0MP210Sealkeeper12sentinelrail12SentinelRail8evaluate(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, req);
      return `{\"ok\":true,\"result\":${_M0FP210Sealkeeper12sentinelrail18decision__to__json(decision)},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
    }
  }
}
function _M0FP310Sealkeeper12sentinelrail6bridge17approve__proposal(proposal_id, approver, timestamp_str) {
  const _bind = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(timestamp_str);
  if (_bind === undefined) {
    return "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}";
  } else {
    const _Some = _bind;
    const _now = _Some;
    let _try_err;
    _L: {
      const _bind$2 = _M0MP210Sealkeeper12sentinelrail12SentinelRail7approve(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, proposal_id, approver, _now);
      let status;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        status = _ok._0;
      } else {
        const _err = _bind$2;
        _try_err = _err._0;
        break _L;
      }
      return `{\"ok\":true,\"status\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(status))},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
    }
    return `{\"ok\":false,\"error\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail10StateError7message(_try_err))},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
  }
}
function _M0FP310Sealkeeper12sentinelrail6bridge16reject__proposal(proposal_id, rejector, reason, timestamp_str) {
  const _bind = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(timestamp_str);
  if (_bind === undefined) {
    return "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}";
  } else {
    const _Some = _bind;
    const _now = _Some;
    let _try_err;
    _L: {
      const _bind$2 = _M0MP210Sealkeeper12sentinelrail12SentinelRail6reject(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, proposal_id, rejector, reason, _now);
      let status;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        status = _ok._0;
      } else {
        const _err = _bind$2;
        _try_err = _err._0;
        break _L;
      }
      return `{\"ok\":true,\"status\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail14ProposalStatus5label(status))},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
    }
    return `{\"ok\":false,\"error\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail10StateError7message(_try_err))},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
  }
}
function _M0FP310Sealkeeper12sentinelrail6bridge17execute__proposal(proposal_id, timestamp_str) {
  const _bind = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(timestamp_str);
  if (_bind === undefined) {
    return "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}";
  } else {
    const _Some = _bind;
    const _now = _Some;
    let _try_err;
    _L: {
      const _bind$2 = _M0MP210Sealkeeper12sentinelrail12SentinelRail7execute(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, proposal_id, _now);
      let id;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        id = _ok._0;
      } else {
        const _err = _bind$2;
        _try_err = _err._0;
        break _L;
      }
      return `{\"ok\":true,\"proposal_id\":${_M0FP210Sealkeeper12sentinelrail12json__escape(id)},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
    }
    return `{\"ok\":false,\"error\":${_M0FP210Sealkeeper12sentinelrail12json__escape(_M0MP210Sealkeeper12sentinelrail10StateError7message(_try_err))},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
  }
}
function _M0FP310Sealkeeper12sentinelrail6bridge13expire__stale(timestamp_str) {
  const _bind = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(timestamp_str);
  if (_bind === undefined) {
    return "{\"ok\":false,\"error\":\"Invalid timestamp integer.\"}";
  } else {
    const _Some = _bind;
    const _now = _Some;
    const count = _M0MP210Sealkeeper12sentinelrail12SentinelRail13expire__stale(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now);
    return `{\"ok\":true,\"expired_count\":${_M0MPC13int3Int18to__string_2einner(count, 10)},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, _now)}}`;
  }
}
function _M0FP310Sealkeeper12sentinelrail6bridge13tamper__audit(index, forged_summary, timestamp_str) {
  const _bind = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(timestamp_str);
  let now;
  if (_bind === undefined) {
    now = 1765690000n;
  } else {
    const _Some = _bind;
    now = _Some;
  }
  const _p = _M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val;
  const tampered = _M0MP210Sealkeeper12sentinelrail10AuditChain26tamper__summary__for__test(_p.audit, index, forged_summary);
  return `{\"ok\":${tampered ? "true" : "false"},\"snapshot\":${_M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, now)}}`;
}
function _M0FP310Sealkeeper12sentinelrail6bridge13verify__audit() {
  return _M0FP210Sealkeeper12sentinelrail24verify__result__to__json(_M0MP210Sealkeeper12sentinelrail12SentinelRail20verify__audit__chain(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val));
}
function _M0FP310Sealkeeper12sentinelrail6bridge13get__snapshot(timestamp_str) {
  const _bind = _M0FP310Sealkeeper12sentinelrail6bridge20parse__int64__strict(timestamp_str);
  let now;
  if (_bind === undefined) {
    now = 1765690000n;
  } else {
    const _Some = _bind;
    now = _Some;
  }
  return _M0MP210Sealkeeper12sentinelrail12SentinelRail14snapshot__json(_M0FP310Sealkeeper12sentinelrail6bridge11engine__ref.val, now);
}
function _M0FP310Sealkeeper12sentinelrail6bridge14sha256__digest(input) {
  return _M0FP210Sealkeeper12sentinelrail11sha256__hex(input);
}
export { _M0FP310Sealkeeper12sentinelrail6bridge11reset__demo as reset_demo, _M0FP310Sealkeeper12sentinelrail6bridge16evaluate__action as evaluate_action, _M0FP310Sealkeeper12sentinelrail6bridge17approve__proposal as approve_proposal, _M0FP310Sealkeeper12sentinelrail6bridge16reject__proposal as reject_proposal, _M0FP310Sealkeeper12sentinelrail6bridge17execute__proposal as execute_proposal, _M0FP310Sealkeeper12sentinelrail6bridge13expire__stale as expire_stale, _M0FP310Sealkeeper12sentinelrail6bridge13tamper__audit as tamper_audit, _M0FP310Sealkeeper12sentinelrail6bridge13verify__audit as verify_audit, _M0FP310Sealkeeper12sentinelrail6bridge13get__snapshot as get_snapshot, _M0FP310Sealkeeper12sentinelrail6bridge14sha256__digest as sha256_digest }
