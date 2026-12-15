# SentinelRail MoonBit 简体中文快速上手

[![3-OS CI (Ubuntu/macOS/Windows)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml/badge.svg)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Tests](https://img.shields.io/badge/Tests-52%20Suites%20%7C%20274%20Assertions-10b981)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Benchmarks](https://img.shields.io/badge/moon%20bench-5%20Suites%20%7C%2056k%20tx%2Fs-0ea5e9)](./bench_test.mbt)
[![License](https://img.shields.io/badge/License-Apache--2.0-10b981)](./LICENSE)

> [English / Bilingual README](./README.md) · [架构、API 参考与威胁模型 (`docs/ARCHITECTURE.md`)](./docs/ARCHITECTURE.md) · [在线交互演练台](https://sealkeeper.github.io/sentinelrail-moonbit/) · [720p 中文配音演示](https://sealkeeper.github.io/sentinelrail-moonbit/demo.html)

**SentinelRail** 是一个纯 MoonBit 编写、零外部依赖的 **AI Agent 确定性预算账本、工具权限护栏、多签审批状态机与 FIPS 180-4 SHA-256 审计哈希链**。同一份源码可编译运行在 **WASM / WASM-GC / JavaScript (ESM) / Native** 四个目标平台。

---

## 1. 环境准备与本地验证

确保已安装 MoonBit 工具链（`moon`），随后在仓库根目录执行：

```bash
# 1. 零警告静态检查与格式化核验
moon check --deny-warn
moon fmt

# 2. 多目标单元测试（52 个测试块 / 274 个断言）
moon test --target wasm
moon test --target wasm-gc
moon test --target js --release

# 3. 运行原生性能基准测试（moon bench）
moon bench --target wasm-gc --release

# 4. 运行内置端到端 CLI 演示（含 6 套预设、JSON 往返与审计完整性报告）
moon run cmd/main

# 5. 编译浏览器原生 JS ESM 产物 & 校验 mooncakes.io 打包
moon build --target js --release
moon package --list
```

---

## 2. 六大内置生产预设策略（Presets）

通过 [`presets.mbt`](./presets.mbt) 可直接加载六套开箱即用的多资产护栏策略，或用 `preset_from_name("...")` 按名称查找：

| 预设枚举 | 标识名称 | 托管资产（整数最小单位） | 核心规则亮点 |
| --- | --- | --- | --- |
| `CloudOps` | `cloud-ops` | `USD`（分）、`COMPUTE_UNITS` | 集群扩容自动放行；GPU 扩容 1-of-1 审批；密钥轮换 2-of-2 审批；严格禁止 `destroy_production_db` 与 `shell_exec` |
| `ApiBilling` | `api-billing` | `USD`、`CNY`、`TOKENS` | LLM 额度充值防高频刷单与拆单绕过；拦截未认证代理商；变更账单卡需 2-of-2 审批；禁止 `export_api_keys` |
| `Treasury` | `treasury` | `USD`、`USDC`（6 位微单位）、`EUR` | 全局收款白名单；电汇结算 2-of-2 审批；冷库调拨 3-of-3 审批；900s 短 TTL 降低窗口暴露 |
| `TreasuryStrict` | `treasury_strict` | `USD`、`USDC`、`EUR`、`BTC_SATS`（8 位聪） | 机构级全审批：发票 1-of-1、电汇 2-of-2、冷库 3-of-3；600s 短 TTL；75% 严反拆单；禁用 `override_signing_quorum` |
| `DevSandbox` | `dev_sandbox` | `TEST_USD`、`SANDBOX_TOKENS`、`COMPUTE_UNITS` | 本地/预发沙箱低限额高速调试；强制隔离生产银行与生产集群 |
| `HighFreqApiAgent` | `high_freq_api_agent` | `USD`、`TOKENS`、`API_CALLS` | 高频推理与微支付 Agent（60 tx/min 突发窗口 + \$50 单笔硬顶 + 密钥轮换 2-of-2） |

---

## 3. 核心用法示例

### 3.1 启用预设策略 + 单收款人冷却与重复突发保护

```moonbit
// 加载企业财库预设，并启用严格冷却与防死循环重复突发策略（30s 同收款人冷却、60s 同意图最多 2 次）
let engine = @sentinelrail.SentinelRail::with_cooldown(
  @sentinelrail.policy_for_preset(Treasury),
  @sentinelrail.CooldownPolicy::strict_default(),
)
let now = 1765700000L

// 1. 正常 200 USDC 供应商结算（6 位小数 = 200_000_000 微单位）-> 自动放行
let d1 = engine.evaluate({
  idempotency_key: "pay-001",
  agent_id: "agent-treasury",
  tool_name: "pay_invoice",
  asset: "USDC",
  amount: 200000000L,
  recipient: "vendor-clearing",
  timestamp: now,
  memo: "Monthly settlement",
})

// 2. 10 秒后同一 Agent 再次向同一收款人打款 -> 触发单收款人冷却（剩余 20s）
let d2 = engine.evaluate({
  idempotency_key: "pay-002",
  agent_id: "agent-treasury",
  tool_name: "pay_invoice",
  asset: "USDC",
  amount: 100000000L,
  recipient: "vendor-clearing",
  timestamp: now + 10L,
  memo: "Accidental duplicate retry",
})
// d2 == Deny(RecipientCooldownActive("vendor-clearing", 20L))
```

### 3.2 导出确定性策略快照与 JSONL 审计日志

```moonbit
// 导出按键排序的确定性策略快照（含 engine_version 与策略 SHA-256 指纹）
let policy_snap = engine.policy_snapshot_json()
let policy_hash = @sentinelrail.policy_config_digest(engine.policy())

// 导出 NDJSON/JSONL 审计日志，可直接接入 ClickHouse / ELK / Datadog / jq
let jsonl = engine.export_audit_jsonl()

// 输出人类可读的 SHA-256 审计链完整性报告（含创世哈希、头哈希、事件分布或精确篡改断点）
println(engine.audit_integrity_report())
```

---

## 4. 进一步阅读

- 详细系统分层、完整公开 API 参考与 AI Agent 9 类安全威胁模型矩阵：见 [`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md)
- 在线零安装浏览器演练台（直接加载 `moon build --target js --release` 真实产物）：https://sealkeeper.github.io/sentinelrail-moonbit/
