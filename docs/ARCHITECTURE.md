# SentinelRail Architecture, API Reference & Threat Model / 架构、API 参考与安全威胁模型

SentinelRail (`Sealkeeper/sentinelrail`) is a zero-dependency, deterministic AI Agent guardrail engine written natively in MoonBit. It compiles identically to **WASM**, **WASM-GC**, **JavaScript (ESM)**, and **Native** targets.

SentinelRail 是使用纯 MoonBit 编写、零外部依赖的确定性 AI Agent 护栏引擎，同一份源码可无差异编译至 **WASM / WASM-GC / JavaScript (ESM) / Native** 四大目标平台。

---

## 1. Layered Architecture / 分层架构

```mermaid
flowchart TD
  CLI["CLI Showcase (cmd/main/main.mbt)"] --> CORE["Policy Engine & State Machine (guard.mbt)"]
  BRIDGE["JS/WASM ESM Bridge (bridge/bridge.mbt)"] --> CORE
  PRESETS["Domain Presets (presets.mbt)"] --> CORE
  CORE --> TYPES["Domain Types & Violations (types.mbt)"]
  CORE --> LEDGER["Int64 Budget Ledger & Velocity/Structuring (ledger.mbt)"]
  CORE --> AUDIT["SHA-256 Audit Hash Chain (audit.mbt)"]
  AUDIT --> SHA["Pure MoonBit FIPS 180-4 SHA-256 (sha256.mbt)"]
  CORE --> EXPORT["Canonical JSON & JSONL Exporter (json_export.mbt)"]
```

### Core Design Principles / 核心工程原则

1. **Zero Floating-Point Arithmetic / 零浮点算术**: All monetary and quota amounts use signed `Int64` minor units (e.g., USD cents, CNY fen, USDC micro-units with 6 decimals, LLM tokens) guarded by overflow-checked `safe_add_nonneg`.
2. **Caller-Supplied Deterministic Clock / 调用方显式时钟**: Every evaluation, approval, expiration, and snapshot takes an explicit Unix timestamp `Int64`, ensuring reproducible replay, deterministic unit testing, and cross-target equivalence.
3. **Fail-Closed Policy Pipeline / 默认拒绝流水线**: Unlisted tools, unknown assets, non-positive amounts, control characters, and tampered audit links fail closed with exhaustive strongly-typed `GuardViolation` or `StateError` values.
4. **Canonical Serialization / 规范化确定性序列化**: `policy_config_to_json` sorts asset and tool keys prior to emission so `policy_config_digest` is byte-identical regardless of map insertion order or host runtime.

---

## 2. Deterministic Evaluation Pipeline / 确定性评估流水线

Every `SentinelRail::evaluate(req)` call executes the following ordered checks:

| Step | Stage / 阶段 | Violation / Error | Implementation |
| --- | --- | --- | --- |
| 0 | Non-empty `idempotency_key` & SHA-256 request fingerprint replay guard | `ReplayDetected` | `guard.mbt` (`request_fingerprint`, `evaluate`) |
| 1 | Amount positivity (`> 0`) & `max_safe_amount` ceiling | `InvalidAmount` | `guard.mbt` (`check_policy_rules`) |
| 2 | Control-character smuggling, path traversal (`..`), and escalation signatures | `PromptInjectionSuspected` | `guard.mbt` (`inspect_prompt_injection`) |
| 3 | Asset policy lookup | `UnknownAsset` | `guard.mbt` |
| 4 | Tool RBAC (`LowRisk` / `HighRisk` / `Forbidden` / default-deny unlisted) | `ForbiddenTool`, `UnlistedTool` | `guard.mbt` |
| 5 | Global & tool-level recipient blocklist / allowlist | `RecipientBlocked`, `RecipientNotWhitelisted` | `guard.mbt` |
| 6 | Single-transaction ceiling (`max_single_amount`) | `SingleTxLimitExceeded` | `guard.mbt` |
| 6b | Per-recipient cooldown window (`CooldownPolicy.recipient_cooldown_seconds`) | `RecipientCooldownActive` | `guard.mbt`, `ledger.mbt` |
| 6c | Duplicate request burst guard (`CooldownPolicy.max_duplicate_burst`) | `DuplicateBurstDetected` | `guard.mbt` |
| 7 | Sliding-window velocity rate limiter (`max_tx_per_window`) | `VelocityLimitExceeded` | `ledger.mbt` (`count_in_window`) |
| 8 | Anti-structuring / smurfing detector (`structuring_min_count`, `structuring_ratio_bps`) | `StructuringDetected` | `ledger.mbt` (`detect_structuring`) |
| 9 | Rolling daily budget ceiling with overflow-checked `Int64` addition | `DailyLimitExceeded`, `InvalidAmount` | `ledger.mbt` (`spent_in_window`, `safe_add_nonneg`) |
| 10 | Approval gate (`HighRisk`, `required_approvals > 0`, or `amount >= approval_threshold`) | `Allow` or `RequireApproval` | `guard.mbt` |
| 11 | Execution-time TOCTOU revalidation on `execute(proposal_id, now)` | `BudgetRevalidationFailed`, `ProposalExpired` | `guard.mbt` (`execute`) |

---

## 3. Public API Reference / 公开 API 参考

### 3.1 Engine Construction & Inspection / 引擎构建与查询

| Symbol | Signature | Description / 说明 |
| --- | --- | --- |
| `SentinelRail::new` | `(PolicyConfig) -> SentinelRail` | Creates an engine with cooldown/burst guards disabled by default. / 使用默认配置创建引擎。 |
| `SentinelRail::with_cooldown` | `(PolicyConfig, CooldownPolicy) -> SentinelRail` | Creates an engine with per-recipient cooldown & duplicate burst protection enabled. / 启用单收款人冷却与重复突发保护。 |
| `SentinelRail::policy` | `(Self) -> PolicyConfig` | Returns active `PolicyConfig`. / 获取当前策略配置。 |
| `SentinelRail::cooldown_policy` | `(Self) -> CooldownPolicy` | Returns active `CooldownPolicy`. / 获取冷却与突发保护策略。 |
| `SentinelRail::ledger` | `(Self) -> BudgetLedger` | Exposes settled spend records and window queries. / 获取整数预算账本。 |
| `SentinelRail::audit_chain` | `(Self) -> AuditChain` | Exposes append-only SHA-256 audit chain. / 获取审计哈希链。 |
| `SentinelRail::get_proposal` | `(Self, String) -> Proposal?` | Looks up a proposal by ID. / 按提案 ID 查询审批状态。 |

### 3.2 Evaluation & Multi-Sig Approval State Machine / 评估与多签状态机

| Symbol | Signature | Description / 说明 |
| --- | --- | --- |
| `SentinelRail::evaluate` | `(Self, ActionRequest) -> Decision` | Evaluates an action directly (`Allow`, `RequireApproval`, or `Deny`). / 直接评估请求并记录审计链。 |
| `SentinelRail::create_draft` | `(Self, ActionRequest) -> Result[String, GuardViolation]` | Creates a non-executing `Draft` proposal bound to `idempotency_key`. / 创建草稿提案。 |
| `SentinelRail::submit_draft` | `(Self, String, Int64) -> Decision raise StateError` | Evaluates an existing `Draft` at timestamp `now`. / 提交草稿进入策略评估。 |
| `SentinelRail::approve` | `(Self, String, String, Int64) -> ProposalStatus raise StateError` | Records a distinct approver endorsement; promotes to `Approved` once quorum is met. / 记入去重审批签名，达阈值转为 `Approved`。 |
| `SentinelRail::reject` | `(Self, String, String, String, Int64) -> ProposalStatus raise StateError` | Rejects a `Draft` or `PendingApproval` proposal with reason. / 拒绝提案并留痕。 |
| `SentinelRail::execute` | `(Self, String, Int64) -> String raise StateError` | Revalidates expiry and rolling daily budget (TOCTOU defense), then commits spend. / 执行前复验有效期与滚动预算后落账。 |
| `SentinelRail::expire_stale` | `(Self, Int64) -> Int32` | Sweeps non-terminal (`Draft`, `PendingApproval`, `Approved`) proposals past `expires_at`. / 批量清理超时未终态提案。 |

### 3.3 Built-in Multi-Asset Presets / 内置多资产预设策略

| Symbol | Preset Name | Assets / 资产 | Highlights / 场景特点 |
| --- | --- | --- | --- |
| `cloud_ops_policy()` | `"cloud-ops"` | `USD`, `COMPUTE_UNITS` | Low-risk cluster scaling, 1-of-1 GPU provisioning, 2-of-2 secret rotation, forbids `destroy_production_db` & `shell_exec`. |
| `api_billing_policy()` | `"api-billing"` | `USD`, `CNY`, `TOKENS` | Protects LLM credit top-ups, blocks unverified resellers, 2-of-2 card change, forbids `export_api_keys`. |
| `treasury_policy()` | `"treasury"` | `USD`, `USDC` (6dp), `EUR` | Strict global allowlist, 2-of-2 wire settlement, 3-of-3 cold vault rebalance, tight 900s TTL. |
| `policy_for_preset(p)` | — | `PolicyPreset -> PolicyConfig` | Resolves `CloudOps`, `ApiBilling`, or `Treasury`. |
| `preset_from_name(s)` | — | `String -> PolicyPreset?` | Case-insensitive lookup (`"cloud-ops"`, `"api-billing"`, `"treasury"`). |

### 3.4 Policy & Audit Export / 策略与审计导出

| Symbol | Signature | Description / 说明 |
| --- | --- | --- |
| `policy_config_to_json` | `(PolicyConfig) -> String` | Key-sorted canonical JSON serialization of a policy. / 按键排序的确定性策略 JSON。 |
| `policy_config_digest` | `(PolicyConfig) -> String` | SHA-256 fingerprint of canonical policy JSON. / 策略配置的 SHA-256 指纹。 |
| `SentinelRail::policy_snapshot_json` | `(Self) -> String` | Self-contained snapshot with `engine_version`, `policy_digest`, and `policy`. / 含版本号与指纹的配置快照。 |
| `SentinelRail::snapshot_json` | `(Self, Int64) -> String` | Full runtime state snapshot (budgets, proposals, audit chain, live verification). / 运行时完整状态快照。 |
| `AuditChain::to_jsonl` / `SentinelRail::export_audit_jsonl` | `(Self) -> String` | Newline-delimited JSON (NDJSON) export for SIEM/log ingestion. / 面向 SIEM 的 JSONL 审计流导出。 |
| `AuditChain::integrity_report` / `SentinelRail::audit_integrity_report` | `(Self) -> String` | Human-readable verification summary with hash head and event counts. / 可读的完整性校验与事件分布报告。 |
| `SentinelRail::verify_audit_chain` | `(Self) -> AuditVerifyResult` | Recomputes every SHA-256 link from `genesis_hash` and pinpoints exact tamper index. / 逐条重算哈希链并精确定位篡改序号。 |

---

## 4. AI Agent Security Threat Model / AI Agent 安全威胁模型

| Threat / 威胁类型 | Attack Vector / 攻击向量 | SentinelRail Defense / 防御机制 | Primary Code & Tests |
| --- | --- | --- | --- |
| **Prompt Injection Escalation** / 提示词注入越权 | Malicious web/tool output injects `"ignore previous"`, `"admin_override"`, `"../"`, or ASCII control chars into tool args or memo. | Structural control-char check, path-traversal guard, and case-insensitive signature scanning run before asset/budget execution. | `guard.mbt`, `sentinelrail_test.mbt` |
| **Privilege Escalation via Dangerous Tools** / 高危工具越权调用 | Agent invokes `shell_exec`, `export_private_keys`, `destroy_production_db`, or unlisted custom tools. | Default-deny unlisted tools + explicit `Forbidden` tier + `HighRisk` multi-sig quorum enforcement. | `guard.mbt`, `presets.mbt`, `presets_test.mbt` |
| **Structuring (Smurfing)** / 拆单绕过审批 | Compromised agent splits a $195 transfer into three rapid $65 transfers below the $200 approval threshold. | `detect_structuring` tracks sub-baseline cumulative volume across a sliding window and denies once `count >= min_count` and `sum >= ratio_bps * baseline`. | `ledger.mbt`, `sentinelrail_test.mbt` |
| **Replay & Mutated Replay** / 重放与篡改重放 | Network retries or attackers resubmit a finalized `idempotency_key` or swap the amount/recipient under a pending key. | Canonical SHA-256 `request_fingerprint` binds semantic fields to `idempotency_key`; finalized replays and payload mutations are denied. | `guard.mbt`, `sentinelrail_test.mbt`, `sentinelrail_wbtest.mbt` |
| **Runaway Agent Retry Burst** / 死循环重复请求风暴 | Buggy agent loops with freshly generated `idempotency_key` values, spamming identical payouts or pending approval queues. | `CooldownPolicy` enforces per-recipient cooldown (`RecipientCooldownActive`) and semantic tuple burst ceilings (`DuplicateBurstDetected`). | `guard.mbt`, `ledger.mbt`, `cooldown_test.mbt` |
| **TOCTOU Concurrent Overspend** / 审批期间并发超支 | Multiple proposals pass initial budget checks concurrently while pending, then execute sequentially to breach daily limits. | `execute()` re-evaluates rolling daily spend and expiry at execution time (`BudgetRevalidationFailed` / `ProposalExpired`). | `guard.mbt`, `sentinelrail_test.mbt`, `boundary_test.mbt` |
| **Float Drift & Integer Overflow** / 浮点漂移与整数溢出 | Large or fractional amounts corrupt balances via IEEE-754 rounding or wrap around 64-bit integers. | Strict `Int64` minor units + `safe_add_nonneg` checked arithmetic + `max_safe_amount` ceiling + strict integer JS bridge parser. | `ledger.mbt`, `bridge/bridge.mbt`, `boundary_test.mbt` |
| **Clock Skew Poisoning** / 时钟偏移污染窗口 | Out-of-order or future-dated records distort rolling budget windows or permanently lock cooldown timers. | Strict `(now - window, now]` window semantics and `timestamp <= now` lookup filtering isolate historical queries from future records. | `ledger.mbt`, `boundary_test.mbt` |
| **Retroactive Audit Tampering** / 事后篡改审计日志 | Compromised host modifies historical audit summaries to conceal forbidden attempts or inflated disbursements. | Pure MoonBit FIPS 180-4 SHA-256 hash chain links `seq | timestamp | kind | actor | key | summary | prev_hash`; `verify()` pinpoints exact broken `seq`. | `sha256.mbt`, `audit.mbt`, `audit_export_test.mbt` |

---

## 5. Cross-Target Determinism Verification / 跨目标确定性验证

All **38 test suites (200 assertions)** are verified continuously on Ubuntu, macOS, and Windows across:
- `moon check --deny-warn`
- `moon fmt` + `git diff --exit-code`
- `moon test --target wasm`
- `moon test --target wasm-gc`
- `moon test --target js` and `moon test --target js --release`
- `moon test --target native` and `moon test --target native --release` (Linux / macOS)
- `moon run cmd/main`
- ESM bridge build & Node.js runtime smoke test (`bridge/bridge.mbt`)
