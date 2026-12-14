# SentinelRail MoonBit (`Sealkeeper/sentinelrail`)

[![3-OS CI (Ubuntu/macOS/Windows)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml/badge.svg)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Tests](https://img.shields.io/badge/Tests-38%20Suites%20%7C%20200%20Assertions-10b981)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Targets](https://img.shields.io/badge/MoonBit-WASM%20%7C%20WASM--GC%20%7C%20JS%20%7C%20Native-6366f1)](https://www.moonbitlang.com/)
[![Live Workbench](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-0ea5e9)](https://sealkeeper.github.io/sentinelrail-moonbit/)
[![HD Demo Video](https://img.shields.io/badge/Demo%20Video-720p%20%E4%B8%AD%E6%96%87%E9%85%8D%E9%9F%B3-f59e0b)](https://sealkeeper.github.io/sentinelrail-moonbit/demo.html)
[![License](https://img.shields.io/badge/License-Apache--2.0-10b981)](./LICENSE)

> **面向 AI Agent 的确定性整数预算账本、工具策略护栏、2-of-2 / 3-of-3 多签审批状态机与纯 MoonBit FIPS 180-4 SHA-256 审计哈希链（零外部依赖 · 38 测试块 / 200 断言跨 WASM / WASM-GC / JS / Native 四后端编译 · 3-OS CI 全绿）。**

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
- **跨目标一致行为与 3-OS CI 门禁**：同一份源码通过 `38 个测试块 / 200 个断言` 覆盖 `wasm`、`wasm-gc`、`js`、`native` 四后端，Ubuntu / macOS / Windows 三平台 CI 全部零警告绿灯。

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
| **内置多场景护栏预设** | [`presets.mbt`](./presets.mbt) | 开箱即用的 `cloud-ops`、`api-billing`、`treasury` 三套多资产多签策略预设与名称解析器 |
| **两阶段与多签审批状态机** | [`guard.mbt`](./guard.mbt), [`types.mbt`](./types.mbt) | `Draft -> PendingApproval -> Approved / Rejected -> Executed / Expired`，支持 2-of-2 / 3-of-3 多签、防重复审批、防重放、防并发 TOCTOU 超支 |
| **纯 MoonBit SHA-256 审计链与 JSONL 导出** | [`sha256.mbt`](./sha256.mbt), [`audit.mbt`](./audit.mbt), [`json_export.mbt`](./json_export.mbt) | 零依赖 FIPS 180-4 SHA-256（通过 NIST 官方向量），支持 `verify_audit_chain()` 精确定位篡改序号、SIEM JSONL 流式导出与人类可读完整性报告 |
| **确定性策略快照序列化** | [`json_export.mbt`](./json_export.mbt) | 按键排序规范化导出 `PolicyConfig` JSON 与 `policy_config_digest` SHA-256 指纹，跨平台/跨插入顺序字节级一致 |
| **浏览器 ESM 桥接与演练台** | [`bridge/bridge.mbt`](./bridge/bridge.mbt), [`docs/index.html`](./docs/index.html) | `#export_name` 原生导出 ESM，支持 6 大攻击/审批一键演练、时钟推进、篡改注入与实时验真 |

---

## 快速上手 / Quick Start

```bash
# 1. 静态检查（零警告门禁）
moon check --deny-warn

# 2. 运行多目标单元测试（38 个测试块 / 200 个断言）
moon test --target wasm
moon test --target wasm-gc
moon test --target js --release

# 3. 运行内置 CLI 端到端演示
moon run cmd/main

# 4. 编译浏览器原生 JS ESM 产物
moon build --target js --release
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
├── presets.mbt                   # 内置三套生产预设（cloud-ops / api-billing / treasury）
├── json_export.mbt               # 确定性策略/状态快照 JSON 与 SIEM JSONL 审计导出
├── sentinelrail_test.mbt         # 核心黑盒单元测试（正常流/攻击/TOCTOU/审计链）
├── sentinelrail_wbtest.mbt       # 核心白盒单元测试（溢出算术/UTF-8/指纹）
├── policy_export_test.mbt        # 规范化策略 JSON 与指纹确定性测试
├── presets_test.mbt              # 内置三大生产预设策略测试
├── cooldown_test.mbt             # 单收款人冷却与重复请求突发防护测试
├── audit_export_test.mbt         # JSONL 导出与篡改完整性报告测试
├── boundary_test.mbt             # Int64 饱和/零限额/时钟偏移/多状态过期边界测试
├── bridge/                       # JS ESM 桥接包（#export_name -> docs/sentinelrail_engine.js）
├── cmd/main/                     # 可运行 CLI 端到端演练程序（含预设、冷却与审计报告）
├── docs/                         # GitHub Pages 演练台、演示视频与双语架构文档（ARCHITECTURE.md）
├── README.zh-CN.md               # 简体中文快速上手文档
└── .github/workflows/            # 多平台多目标 GitHub Actions CI
```

---

## 开源协议 / License

Licensed under the [Apache-2.0 License](./LICENSE).
