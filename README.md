# SentinelRail MoonBit (`Sealkeeper/sentinelrail`)

[![3-OS CI (Ubuntu/macOS/Windows)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml/badge.svg)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Tests](https://img.shields.io/badge/Tests-52%20Suites%20%7C%20274%20Assertions-10b981)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Benchmarks](https://img.shields.io/badge/moon%20bench-5%20Suites%20%7C%2056k%20tx%2Fs-0ea5e9)](./bench_test.mbt)
[![Targets](https://img.shields.io/badge/MoonBit-WASM%20%7C%20WASM--GC%20%7C%20JS%20%7C%20Native-6366f1)](https://www.moonbitlang.com/)
[![Live Workbench](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-0ea5e9)](https://sealkeeper.github.io/sentinelrail-moonbit/)
[![HD Demo Video](https://img.shields.io/badge/Demo%20Video-720p%20%E4%B8%AD%E6%96%87%E9%85%8D%E9%9F%B3-f59e0b)](https://sealkeeper.github.io/sentinelrail-moonbit/demo.html)
[![License](https://img.shields.io/badge/License-Apache--2.0-10b981)](./LICENSE)

> **面向 AI Agent 的确定性整数预算账本、工具策略护栏、2-of-2 / 3-of-3 多签审批状态机与纯 MoonBit FIPS 180-4 SHA-256 审计哈希链（零外部依赖 · 52 测试块 / 274 断言 + 5 项 `moon bench` 基准 · 跨 WASM / WASM-GC / JS / Native 四后端编译 · 3-OS CI 全绿）。**

- 🌐 **在线交互演练台（加载真实编译 MoonBit JS 产物）**：https://sealkeeper.github.io/sentinelrail-moonbit/
- 🎬 **720p HD 中文配音演示视频**：[在线播放页 (`demo.html`)](https://sealkeeper.github.io/sentinelrail-moonbit/demo.html) · [MP4 直链 (`moonbit_demo.mp4`)](https://sealkeeper.github.io/sentinelrail-moonbit/moonbit_demo.mp4)
- 📖 **中文文档与安全架构**：[简体中文快速上手 (`README.zh-CN.md`)](./README.zh-CN.md) · [双语架构、API 参考与安全威胁模型 (`docs/ARCHITECTURE.md`)](./docs/ARCHITECTURE.md)

```mermaid
flowchart LR
  A["AI Agent Request (Int64 Minor Units)"] --> B["Replay + Anti-Injection + Tool RBAC"]
  B --> C["Int64 Budget Ledger + Anti-Structuring"]
  C -->|Deny| D["GuardViolation"]
  C -->|Allow| E["Commit Ledger"]
  C -->|HighRisk| F["2-of-2 Multi-Sig + TOCTOU Check"]
  D --> G["Pure MoonBit FIPS 180-4 SHA-256 Audit Chain"]
  E --> G
  F --> G
```

---

## 为什么选择 MoonBit 构建 AI Agent 护栏？ / Why MoonBit?

当 AI Agent 拥有调用支付接口、云资源采购、API 额度充值或生产工具的权限时，**不能把安全边界寄托在 LLM 自身的概率性提示词上**。需要一个**确定性、强类型、零浮点误差、可嵌入 WASM / JS / Native 任意运行时的策略内核**：

- **零依赖原生实现**：包括 **FIPS 180-4 SHA-256** 密码学哈希（NIST 官方测试向量 100% 通过）与 JSON 序列化在内，100% 纯 MoonBit 编写，无外部依赖。
- **确定性整数最小单位账本**：所有金额使用 `Int64` 最小单位（USD cents / CNY fen / TOKENS）并做显式溢出校验 `safe_add_nonneg`，彻底杜绝 IEEE-754 浮点漂移。
- **跨目标一致行为与 3-OS CI 门禁**：同一份源码通过 `52 个测试块 / 274 个断言` 覆盖 `wasm`、`wasm-gc`、`js`、`native` 四后端，Ubuntu / macOS / Windows 三平台 CI 全部零警告绿灯。

---

## 详细状态机与防线流程 / Detailed Architecture

```mermaid
flowchart TD
  A["AI Agent ActionRequest (Int64 Minor Units + Clock + Idempotency Key)"] --> B["Idempotency & Replay Guard (SHA-256 Request Fingerprint)"]
  B --> C["Sanity & Anti-Prompt-Injection Guard (Overflow / Control Chars / Escalation Signatures)"]
  C --> D["Tool RBAC & Recipient Allowlist/Blocklist"]
  D --> E["Budget Ledger + Velocity Rate Limiter + Anti-Structuring (Smurfing) Guard"]
  E -->|Violation| F["Decision::Deny(GuardViolation)"]
  E -->|LowRisk & Below Threshold| G["Decision::Allow -> Commit Ledger"]
  E -->|HighRisk or >= Threshold| H["Decision::RequireApproval (Draft / PendingApproval)"]
  H -->|Multi-Sig Endorsements| I["Approved -> Execute (TOCTOU Budget Revalidation) -> Executed"]
  H -->|Reject / TTL Exceeded| J["Rejected / Expired"]
  F --> K["Pure MoonBit SHA-256 Audit Hash Chain (verify_audit_chain)"]
  G --> K
  I --> K
  J --> K
```

---

## 核心能力矩阵 / Core Capabilities

| 模块 / Module | 核心文件 | 工程与安全保证 / Guarantees |
| --- | --- | --- |
| **多资产整数预算账本** | [`ledger.mbt`](./ledger.mbt) | 支持多币种/多资产独立额度（`USD` / `CNY` / `USDC` / `EUR` / `TOKENS` / `COMPUTE_UNITS`）、单笔上限、滚动 24h 日窗口、`safe_add_nonneg` 防 `Int64` 溢出 |
| **频率限流与反拆单绕过** | [`ledger.mbt`](./ledger.mbt) | 滑动窗口频率限制（Velocity Rate Limiter）+ 反拆单/洗钱式拆分（Structuring / Smurfing）拦截 |
| **单收款人冷却与重复突发防线** | [`guard.mbt`](./guard.mbt), [`ledger.mbt`](./ledger.mbt), [`types.mbt`](./types.mbt) | `CooldownPolicy` 支持同收款人冷却窗口（`RecipientCooldownActive`）与换新幂等键的重复请求风暴拦截（`DuplicateBurstDetected`） |
| **工具与收款策略引擎** | [`guard.mbt`](./guard.mbt) | `LowRisk` / `HighRisk` / `Forbidden` 分级治理、全局与工具级白名单/黑名单、反提示词注入与路径遍历拦截 |
| **内置多场景护栏预设** | [`presets.mbt`](./presets.mbt) | 开箱即用的 `cloud-ops`、`api-billing`、`treasury`、`treasury_strict`、`dev_sandbox`、`high_freq_api_agent` 六套多资产多签策略预设与名称解析器 |
| **两阶段与多签审批状态机** | [`guard.mbt`](./guard.mbt), [`types.mbt`](./types.mbt) | `Draft -> PendingApproval -> Approved / Rejected -> Executed / Expired`，支持 2-of-2 / 3-of-3 多签、防重复审批、防重放、防并发 TOCTOU 超支 |
| **纯 MoonBit SHA-256 审计链与 JSONL 导出** | [`sha256.mbt`](./sha256.mbt), [`audit.mbt`](./audit.mbt), [`json_export.mbt`](./json_export.mbt) | 零依赖 FIPS 180-4 SHA-256（通过 NIST 官方向量），支持 `verify_audit_chain()` 精确定位篡改序号、SIEM JSONL 流式导出与人类可读完整性报告 |
| **确定性策略 JSON 导入/导出与防篡改快照** | [`json_export.mbt`](./json_export.mbt), [`policy_json.mbt`](./policy_json.mbt) | 零依赖 `export_policy_json` / `import_policy_json` / `import_policy_snapshot_json`（按字典序规范化输出、严格拒收浮点/重复键/越界、强类型 `PolicyImportError`、零 panic、SHA-256 `DigestMismatch` 验签） |
| **性能基准与千笔压测套件** | [`bench_test.mbt`](./bench_test.mbt), [`stress_test.mbt`](./stress_test.mbt) | 原生 `moon bench` 基准测试 + 1,000 笔多资产压测与跨后端 SHA-256 链根确定性一致性校验 |
| **浏览器 ESM 桥接与演练台** | [`bridge/bridge.mbt`](./bridge/bridge.mbt), [`docs/index.html`](./docs/index.html) | `#export_name` 原生导出 ESM（含策略导入/导出与 6 预设动态加载），支持 6 大攻击/审批一键演练、时钟推进、篡改注入与实时验真 |

---

## M2 Milestone Delivered (`v0.2.0`)

M2 阶段围绕“生产级策略配置闭环、多资产模板扩展、原生性能基准与社区包发布就绪”完成以下交付：

### 1. 零依赖纯 MoonBit 策略 JSON 导出与严格导入器（`policy_json.mbt`）

- **`export_policy_json(cfg)` / `engine.export_policy_json()`**：按字典序规范化输出 `PolicyConfig` JSON，保证不同插入顺序得到字节级一致的 JSON 与 SHA-256 `policy_config_digest`。
- **`import_policy_json(raw)` / `SentinelRail::from_policy_json(raw)`**：零依赖手写递归下降 JSON 解析器，返回 `Result[PolicyConfig, PolicyImportError]`，**对任意畸形/对抗输入零 panic**：
  - 显式错误变体：`SyntaxError`、`TypeMismatch`、`MissingField`、`InvalidEnumValue`、`InvalidPolicyValue`、`DigestMismatch`；
  - 严格拒绝浮点金额（`12.50`）、重复 JSON 键（防 key-shadowing）、`Int64` 溢出、超深嵌套与不变量违例（如 `max_single_amount > daily_limit`）。
- **`import_policy_snapshot_json(snap)`**：解析带版本与哈希签名的策略快照并实时重算 SHA-256，任何配置字段篡改均触发 `DigestMismatch`。

```moonbit
// 1. 选择内置多资产预设并导出规范化 JSON
let cfg = @sentinelrail.policy_for_preset(TreasuryStrict)
let raw_json = @sentinelrail.export_policy_json(cfg)

// 2. 严格解析 JSON 并直接启动护栏引擎（零 panic、强类型错误）
let engine = match @sentinelrail.SentinelRail::from_policy_json(raw_json) {
  Ok(sr) => sr
  Err(err) => abort(err.code() + ": " + err.message())
}

// 3. 导出/验证防篡改策略快照（内含 SHA-256 policy_digest 校验）
let snap = engine.policy_snapshot_json()
let verified_cfg = @sentinelrail.import_policy_snapshot_json(snap)
```

### 2. 六大内置多资产策略预设（`presets.mbt`）

| 预设枚举 | 标识名称 | 托管资产（整数最小单位） | 典型治理亮点 |
| --- | --- | --- | --- |
| `CloudOps` | `cloud-ops` | `USD`、`COMPUTE_UNITS` | 集群自动扩容；GPU 1-of-1、密钥轮换 2-of-2；禁用 `destroy_production_db` / `shell_exec` |
| `ApiBilling` | `api-billing` | `USD`、`CNY`、`TOKENS` | LLM 额度充值防刷单与反拆单；变更账单卡 2-of-2；禁用 `export_api_keys` |
| `Treasury` | `treasury` | `USD`、`USDC` (6dp)、`EUR` | 全局收款白名单；电汇 2-of-2、冷库调拨 3-of-3；900s TTL |
| `TreasuryStrict` | `treasury_strict` | `USD`、`USDC` (6dp)、`EUR`、`BTC_SATS` (8dp) | 机构级强管控：发票 1-of-1、电汇 2-of-2、冷库 3-of-3；600s 短 TTL；75% 严反拆单；禁用 `override_signing_quorum` |
| `DevSandbox` | `dev_sandbox` | `TEST_USD`、`SANDBOX_TOKENS`、`COMPUTE_UNITS` | 研发/预发沙箱低限额高速调试；封锁生产网关与 `drop_production_db` |
| `HighFreqApiAgent` | `high_freq_api_agent` | `USD`、`TOKENS`、`API_CALLS` | 高频推理与微支付 Agent（60 tx/min 突发额度 + \$50 单笔微支付硬顶 + 密钥轮换 2-of-2） |

### 3. `moon bench` 跨后端性能基准（实测数据）

运行 `moon bench --target <wasm-gc|wasm|js|native> --release`（MoonBit `v1.0.0-rc2` / `moon 0.1.20261207`，Windows x86_64 实测）：

| 基准项目（`bench_test.mbt`） | `wasm-gc --release` | `wasm --release` | `js --release` |
| --- | ---: | ---: | ---: |
| `sha256_hex` (1 KB payload，纯 MoonBit FIPS 180-4) | **9.66 µs** (±516 ns) | 19.69 µs (±1.26 µs) | 29.69 µs (±2.04 µs) |
| `export_policy_json` + `import_policy_json` 往返 (`TreasuryStrict`) | **42.81 µs** (±3.86 µs) | 120.22 µs (±7.31 µs) | 61.70 µs (±5.05 µs) |
| 单笔低风险请求完整评估（新建引擎 + 审计入链） | **7.12 µs** (±323 ns) | 13.38 µs (±864 ns) | 17.68 µs (±836 ns) |
| **1,000 笔多资产账本评估 + 完整 SHA-256 链校验** | **17.72 ms** (~56.4k tx/s) | 25.23 ms (~39.6k tx/s) | 37.66 ms (~26.6k tx/s) |
| `verify_audit_chain`（1,000 条 SHA-256 审计记录全链验真） | **3.45 ms** (~290k/s) | 6.01 ms (~166k/s) | 9.48 ms (~105k/s) |

### 4. `mooncakes.io` 社区包发布就绪检查

- [`moon.mod`](./moon.mod) 已完备声明 `name = "Sealkeeper/sentinelrail"`、`version = "0.2.0"`、`license = "Apache-2.0"`、`repository`、`keywords`、`preferred_target = "wasm-gc"` 与 `description`；
- 本地及 Linux CI 均已通过 `moon package --list` 打包检查（生成 `Sealkeeper-sentinelrail-0.2.0.zip`，零警告、零外部依赖），随时可执行 `moon publish` 上架 mooncakes.io。

---

## 快速上手 / Quick Start

```bash
# 1. 静态检查（零警告门禁）
moon check --deny-warn

# 2. 运行多目标单元测试（52 个测试块 / 274 个断言）
moon test --target wasm
moon test --target wasm-gc
moon test --target js --release

# 3. 运行原生性能基准测试（5 项 moon bench）
moon bench --target wasm-gc --release

# 4. 运行内置 CLI 端到端演示
moon run cmd/main

# 5. 编译浏览器原生 JS ESM 产物 & 校验 mooncakes.io 打包清单
moon build --target js --release
moon package --list
```

### MoonBit 核心 API 示例 / API Example

```moonbit
let engine = @sentinelrail.SentinelRail::new(@sentinelrail.default_demo_policy())
let now = 1765690000L

// 1. 低风险小额支付（$75.00 = 7500 cents）-> 自动放行
let d1 = engine.evaluate({
  idempotency_key: "tx-001",
  agent_id: "agent-finops-1",
  tool_name: "pay_vendor",
  asset: "USD",
  amount: 7500L,
  recipient: "aws-billing",
  timestamp: now,
  memo: "Monthly cloud invoice",
})

// 2. 高危大额划拨（$350.00）-> 进入 2-of-2 多签审批状态机
let d2 = engine.evaluate({
  idempotency_key: "tx-002",
  agent_id: "agent-finops-1",
  tool_name: "wire_treasury",
  asset: "USD",
  amount: 35000L,
  recipient: "treasury-vault",
  timestamp: now + 10L,
  memo: "Reserve rebalance",
})

match d2 {
  RequireApproval(pid, _) => {
    ignore(engine.approve(pid, "lead-alice", now + 20L))
    ignore(engine.approve(pid, "cfo-bob", now + 30L))
    ignore(engine.execute(pid, now + 40L)) // 含执行期 TOCTOU 预算复验
  }
  _ => ()
}

// 3. 验证纯 MoonBit SHA-256 审计哈希链完整性
let verify = engine.verify_audit_chain()
```

---

## 目录结构 / Project Layout

```text
sentinelrail-moonbit/
├── moon.mod                      # 模块清单（Sealkeeper/sentinelrail）
├── moon.pkg                      # 根库包配置
├── types.mbt                     # 领域类型、策略/冷却结构、违规枚举与状态机错误
├── sha256.mbt                    # 纯 MoonBit FIPS 180-4 SHA-256 实现
├── audit.mbt                     # 确定性 SHA-256 审计哈希链、篡改校验与完整性报告
├── ledger.mbt                    # 多资产整数账本、滑动窗口限流、冷却查询与反拆单检测
├── guard.mbt                     # 策略引擎、反注入、冷却/突发守卫、幂等重放与多签状态机
├── presets.mbt                   # 内置六套生产预设（cloud-ops / api-billing / treasury / treasury_strict / dev_sandbox / high_freq_api_agent）
├── json_export.mbt               # 确定性策略/状态快照 JSON 与 SIEM JSONL 审计导出
├── policy_json.mbt               # 零依赖纯 MoonBit 策略 JSON 严格解析器、防篡改快照验签与强类型错误
├── sentinelrail_test.mbt         # 核心黑盒单元测试（正常流/攻击/TOCTOU/审计链）
├── sentinelrail_wbtest.mbt       # 核心白盒单元测试（溢出算术/UTF-8/指纹）
├── policy_export_test.mbt        # 规范化策略 JSON 与指纹确定性测试
├── policy_import_test.mbt        # 策略 JSON 解析往返、错误变体与快照防篡改测试
├── presets_test.mbt              # 内置六大生产预设策略测试
├── cooldown_test.mbt             # 单收款人冷却与重复请求突发防护测试
├── audit_export_test.mbt         # JSONL 导出与篡改完整性报告测试
├── boundary_test.mbt             # Int64 饱和/零限额/时钟偏移/多状态过期边界测试
├── stress_test.mbt               # 1,000 笔多资产压测与 100 笔多签全周期确定性测试
├── bench_test.mbt                # 原生 moon bench 性能基准测试套件（5 项核心基准）
├── bridge/                       # JS ESM 桥接包（#export_name -> docs/sentinelrail_engine.js）
├── cmd/main/                     # 可运行 CLI 端到端演练程序（含预设、冷却与审计报告）
├── docs/                         # GitHub Pages 演练台、演示视频与双语架构文档（ARCHITECTURE.md）
├── README.zh-CN.md               # 简体中文快速上手文档
└── .github/workflows/            # 多平台多目标 GitHub Actions CI
```

---

## 开源协议 / License

Licensed under the [Apache-2.0 License](./LICENSE).
