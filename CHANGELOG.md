# Changelog

All notable milestones for `Sealkeeper/sentinelrail` (MoonBit zero-dependency AI Agent financial & high-risk policy guardrail engine).

## [0.2.0] - 2026-12-15 (Milestone 2)

### Added
- **Zero-Dependency RFC 8259 JSON Policy Codec (`policy_json.mbt`)**:
  - Deterministic key-sorted exporter (`export_policy_json`, `SentinelRail::export_policy_json`).
  - Strict zero-panic recursive-descent parser (`import_policy_json`, `SentinelRail::from_policy_json`) with typed `PolicyImportError` variants (`SyntaxError`, `TypeMismatch`, `MissingField`, `InvalidEnumValue`, `InvalidPolicyValue`, `DigestMismatch`), duplicate-key defense, depth cap (`<= 32`), `Int64`/`Int32` overflow rejection, and semantic invariant checks.
  - Tamper-evident SHA-256 snapshot verification (`import_policy_snapshot_json`).
- **3 New Curated Multi-Asset Presets (`presets.mbt`)**: `TreasuryStrict`, `DevSandbox`, and `HighFreqApiAgent` (total 6 built-in presets).
- **Benchmark & Stress Test Suite (`bench_test.mbt`, `stress_test.mbt`)**:
  - Expanded test coverage to **52 passing test blocks / 274 assertions** across `wasm`, `wasm-gc`, `js`, and `native`.
  - Added 1,000-tx multi-asset stress tests, SHA-256 chain replay byte-identity verification, and 100 full 2-of-2 multi-sig approval lifecycles.
  - Added 5 `moon bench --release` benchmarks: Linux `native --release` measured **9.80 ms (~102k tx/s)** for 1,000 multi-asset evaluations + SHA-256 chain verification and **2.34 ms (~427k/s)** for 1,000-entry audit chain verification.
- **Browser JS ESM Policy Bridge (`bridge/bridge.mbt`, `docs/sentinelrail_engine.js`)**:
  - Exported `export_policy_json`, `import_policy_json`, `load_preset`, and `list_presets` for the compiled MoonBit playground at `https://sealkeeper.github.io/sentinelrail-moonbit/`.
- **Bilingual Documentation**: Added `README.zh-CN.md`, architecture & AI Agent threat model notes, and verified `moon package --list` (`Sealkeeper-sentinelrail-0.2.0.zip`, zero warnings).

### Verification
- 3-OS GitHub Actions CI (`ubuntu-latest`, `macos-latest`, `windows-latest`): `moon check --deny-warn`, `moon fmt`, all 52/52 tests across targets, `moon bench`, and JS ESM bundle smoke tests passed.

## [0.1.0] - 2026-12-14 (Milestone 1)

### Added
- Core deterministic policy engine (`SentinelRail`) enforcing per-tx caps, daily rolling budgets, velocity limits, anti-structuring ratios, allowlist/denylist rules, M-of-N approval workflows, and tamper-evident SHA-256 hash-chained audit logs with zero external dependencies.
- Initial 3 presets (`CloudOps`, `ApiBilling`, `Treasury`), 38 test blocks / 200 assertions, GitHub Actions 3-OS CI, and interactive GitHub Pages demo (`docs/`).