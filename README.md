# SentinelRail MoonBit (`Sealkeeper/sentinelrail`)

[![CI Check](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml/badge.svg)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Live Workbench](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-0ea5e9)](https://sealkeeper.github.io/sentinelrail-moonbit/)
[![License](https://img.shields.io/badge/License-Apache--2.0-10b981)](./LICENSE)
[![MoonBit](https://img.shields.io/badge/MoonBit-v1.0--rc2%20%7C%20WASM%20%2F%20JS%20%2F%20Native-6366f1)](https://www.moonbitlang.com/)

> **面向 AI Agent 的确定性预算账本、工具策略护栏、多签审批状态机与纯 MoonBit SHA-256 审计哈希链。**  
> **Deterministic integer-unit budget ledger, tool RBAC guardrail, two-phase / multi-sig approval state machine, and pure MoonBit SHA-256 audit hash chain for AI Agents.**

🌐 **在线交互演练台（直接加载真实编译出的 MoonBit JS 产物） / Interactive Live Workbench**:  
👉 **https://sealkeeper.github.io/sentinelrail-moonbit/**

---

## 为什么选择 MoonBit 构建 AI Agent 护栏？ / Why MoonBit?

当 AI Agent 拥有调用支付接口、云资源采购、API 额度充值或生产工具的权限时，**不能把安全边界寄托在 LLM 自身的概率性提示词上**。需要一个**确定性、强类型、零浮点误差、可嵌入 WASM / JS / Native 任意运行时的策略内核**：

- **零依赖原生实现**：包括 **FIPS 180-4 SHA-256** 密码学哈希与 JSON 序列化在内，100% 纯 MoonBit 编写，无外部依赖。
- **确定性整数最小单位账本**：所有金额使用 `Int64` 最小单位（如 USD cents、CNY fen、TOKENS 整数）并做显式溢出校验 `safe_add_nonneg`，彻底杜绝 IEEE-754 浮点漂移。
- **跨目标一致行为**：同一份源码通过 `moon test` 覆盖 `wasm`、`wasm-gc`、`js`（及 CI `native`），浏览器演练台直接运行 `moon build --target js --release` 产出的原生 ESM 模块。

---

## 系统架构 / Architecture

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
| **多资产整数预算账本** | [`ledger.mbt`](./ledger.mbt) | 支持多币种/多资产独立额度（`USD` / `CNY` / `TOKENS`）、单笔上限、滚动 24h 日窗口、`safe_add_nonneg` 防 `Int64` 溢出 |
| **频率限流与反拆单绕过** | [`ledger.mbt`](./ledger.mbt) | 滑动窗口频率限制（Velocity Rate Limiter）+ 反拆单/洗钱式拆分（Structuring / Smurfing）拦截 |
| **工具与收款策略引擎** | [`guard.mbt`](./guard.mbt) | `LowRisk` / `HighRisk` / `Forbidden` 分级治理、全局与工具级白名单/黑名单、反提示词注入与路径遍历拦截 |
| **两阶段与多签审批状态机** | [`guard.mbt`](./guard.mbt), [`types.mbt`](./types.mbt) | `Draft -> PendingApproval -> Approved / Rejected -> Executed / Expired`，防重复审批、防重放、防并发 TOCTOU 超支 |
| **纯 MoonBit SHA-256 审计链** | [`sha256.mbt`](./sha256.mbt), [`audit.mbt`](./audit.mbt) | 零依赖 FIPS 180-4 SHA-256（通过 NIST 官方测试向量校验），逐条哈希链接并支持 `verify_audit_chain()` 精确定位篡改序号 |
| **浏览器 ESM 桥接与演练台** | [`bridge/bridge.mbt`](./bridge/bridge.mbt), [`docs/index.html`](./docs/index.html) | `#export_name` 原生导出 ESM，支持 6 大攻击/审批一键演练、时钟推进、篡改注入与实时验真 |

---

## 快速上手 / Quick Start

```bash
# 1. 静态检查（零警告门禁）
moon check --deny-warn

# 2. 运行多目标单元测试（21 个测试块 / 97 个断言）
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
├── types.mbt                     # 领域类型、策略结构、违规枚举与状态机错误
├── sha256.mbt                    # 纯 MoonBit FIPS 180-4 SHA-256 实现
├── audit.mbt                     # 确定性 SHA-256 审计哈希链与防篡改校验
├── ledger.mbt                    # 多资产整数账本、滑动窗口限流与反拆单检测
├── guard.mbt                     # 策略引擎、反注入守卫、幂等重放与多签状态机
├── json_export.mbt               # 零依赖确定性 JSON 快照序列化
├── sentinelrail_test.mbt         # 黑盒单元测试（正常流/边界/攻击/TOCTOU/审计链）
├── sentinelrail_wbtest.mbt       # 白盒单元测试（溢出算术/UTF-8/指纹）
├── bridge/                       # JS ESM 桥接包（#export_name -> docs/sentinelrail_engine.js）
├── cmd/main/                     # 可运行 CLI 端到端演练程序
├── docs/                         # GitHub Pages 交互演练台（加载真实 MoonBit JS 产物）
└── .github/workflows/            # 多平台多目标 GitHub Actions CI
```

---

## 开源协议 / License

Licensed under the [Apache-2.0 License](./LICENSE).
