# SentinelRail MoonBit (`Sealkeeper/sentinelrail`)

[![CI Check](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml/badge.svg)](https://github.com/Sealkeeper/sentinelrail-moonbit/actions/workflows/stable_check.yml)
[![Live Workbench](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-0ea5e9)](https://sealkeeper.github.io/sentinelrail-moonbit/)
[![License](https://img.shields.io/badge/License-Apache--2.0-10b981)](./LICENSE)

Deterministic integer-unit budget ledger, tool RBAC guardrail, two-phase / multi-sig approval state machine, and pure MoonBit SHA-256 audit hash chain for AI Agents.

- Live Interactive Workbench (real compiled MoonBit JS ESM bundle): https://sealkeeper.github.io/sentinelrail-moonbit/
- Full documentation (EN / 中文): see [`README.md`](./README.md)

## Quick Verification

```bash
moon check --deny-warn
moon test --target wasm
moon test --target wasm-gc
moon test --target js --release
moon run cmd/main
```
