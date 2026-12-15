///|
/// Comprehensive unit tests for pure MoonBit strict JSON policy export/import,
/// snapshot SHA-256 attestation verification, and typed error handling without
/// panics on malformed or adversarial JSON payloads.

///|
test "export_policy_json and import_policy_json roundtrip all 6 built-in presets identically" {
  let demo = @sentinelrail.default_demo_policy()
  let demo_json = @sentinelrail.export_policy_json(demo)
  match @sentinelrail.import_policy_json(demo_json) {
    Ok(parsed) => {
      assert_eq(parsed, demo)
      assert_eq(@sentinelrail.export_policy_json(parsed), demo_json)
      assert_eq(
        @sentinelrail.policy_config_digest(parsed),
        @sentinelrail.policy_config_digest(demo),
      )
    }
    Err(_) => panic()
  }

  for preset in @sentinelrail.all_presets() {
    let cfg = @sentinelrail.policy_for_preset(preset)
    let exported = @sentinelrail.export_policy_json(cfg)
    match @sentinelrail.import_policy_json(exported) {
      Ok(imported) => {
        assert_eq(imported, cfg)
        assert_eq(@sentinelrail.export_policy_json(imported), exported)
        assert_eq(
          @sentinelrail.policy_config_digest(imported),
          @sentinelrail.policy_config_digest(cfg),
        )
      }
      Err(_) => panic()
    }
  }
}

///|
test "import_policy_json handles whitespace, string escapes, and unicode \\uXXXX accurately" {
  let assets : Map[String, @sentinelrail.AssetPolicy] = Map([])
  assets.set("USD", {
    asset: "USD",
    decimals: 2,
    max_single_amount: 10000L,
    daily_limit: 50000L,
    window_seconds: 86400L,
    approval_threshold: 5000L,
    max_tx_per_window: 5,
    velocity_window_seconds: 300L,
    structuring_window_seconds: 600L,
    structuring_min_count: 3,
    structuring_ratio_bps: 8500L,
  })
  let tools : Map[String, @sentinelrail.ToolRule] = Map([])
  tools.set("pay_\"quoted\"_tool", {
    tool_name: "pay_\"quoted\"_tool",
    tier: LowRisk,
    required_approvals: 0,
    allowed_recipients: ["vendor\\path", "line1\nline2\ttab"],
    blocked_recipients: ["bad-vendor"],
  })
  let original : @sentinelrail.PolicyConfig = {
    assets,
    tools,
    default_allow_unlisted_tools: false,
    global_allowed_recipients: [],
    global_blocked_recipients: ["evil\\corp"],
    proposal_ttl_seconds: 1800L,
    max_safe_amount: 999999999L,
  }
  let exported = @sentinelrail.export_policy_json(original)
  match @sentinelrail.import_policy_json(exported) {
    Ok(roundtripped) => assert_eq(roundtripped, original)
    Err(_) => panic()
  }

  // Pretty-printed JSON with \u0055\u0053\u0044 ("USD") unicode escapes
  let unicode_json =
    #|{
    #|  "default_allow_unlisted_tools": false,
    #|  "proposal_ttl_seconds": 900,
    #|  "max_safe_amount": 1000000,
    #|  "global_allowed_recipients": [],
    #|  "global_blocked_recipients": [],
    #|  "assets": {
    #|    "\u0055\u0053\u0044": {
    #|      "asset": "\u0055SD",
    #|      "decimals": 2,
    #|      "max_single_amount": 5000,
    #|      "daily_limit": 20000,
    #|      "window_seconds": 86400,
    #|      "approval_threshold": 2000,
    #|      "max_tx_per_window": 4,
    #|      "velocity_window_seconds": 300,
    #|      "structuring_window_seconds": 600,
    #|      "structuring_min_count": 3,
    #|      "structuring_ratio_bps": 8000
    #|    }
    #|  },
    #|  "tools": {}
    #|}
  match @sentinelrail.import_policy_json(unicode_json) {
    Ok(cfg) => {
      assert_true(cfg.assets.contains("USD"))
      assert_eq(cfg.proposal_ttl_seconds, 900L)
    }
    Err(_) => panic()
  }
}

///|
test "import_policy_snapshot_json verifies SHA-256 policy digest and detects tampering" {
  let engine = @sentinelrail.SentinelRail::new(
    @sentinelrail.policy_for_preset(TreasuryStrict),
  )
  let snap = engine.policy_snapshot_json()
  assert_eq(
    engine.export_policy_json(),
    @sentinelrail.export_policy_json(engine.policy()),
  )
  match @sentinelrail.import_policy_snapshot_json(snap) {
    Ok(cfg) => assert_eq(cfg, engine.policy())
    Err(_) => panic()
  }

  // Tamper daily_limit inside snapshot without updating policy_digest -> DigestMismatch
  let tampered = snap.replace(old="250000", new="950000")
  match @sentinelrail.import_policy_snapshot_json(tampered) {
    Err(DigestMismatch(exp, act)) => {
      assert_eq(exp.length(), 64)
      assert_eq(act.length(), 64)
      assert_true(exp != act)
    }
    _ => panic()
  }
}

///|
test "import_policy_json rejects malformed JSON syntax without panicking" {
  let malformed_cases : Array[String] = [
    "", "   ", "{", "{\"a\":", "{\"a\":1,}", "{\"a\":01}", "{\"a\":\"unterminated}",
    "{\"a\":\"bad\\xescape\"}", "{\"a\":\"\\u123\"}", "{\"a\":\"\\uD800\"}", "{\"a\":true} trailing",
    "{\"dup\":1,\"dup\":2}", "[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[0]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]]",
  ]
  for raw in malformed_cases {
    match @sentinelrail.import_policy_json(raw) {
      Err(SyntaxError(_, msg)) => {
        assert_true(msg.length() > 0)
        assert_eq(
          @sentinelrail.PolicyImportError::SyntaxError(0, msg).code(),
          "SYNTAX_ERROR",
        )
      }
      _ => panic()
    }
  }
}

///|
test "import_policy_json rejects type mismatches, floats, missing fields, and invalid enums" {
  // Non-object root
  assert_true(
    @sentinelrail.import_policy_json("[]") is Err(TypeMismatch("$", _)),
  )

  // Missing required field
  let missing_assets = "{\"default_allow_unlisted_tools\":false,\"proposal_ttl_seconds\":600,\"max_safe_amount\":1000,\"global_allowed_recipients\":[],\"global_blocked_recipients\":[],\"tools\":{}}"
  assert_eq(
    @sentinelrail.import_policy_json(missing_assets),
    Err(MissingField("assets")),
  )

  // Floating-point amount strictly rejected (no IEEE-754 drift)
  let float_limit =
    #|{"default_allow_unlisted_tools":false,"proposal_ttl_seconds":600,"max_safe_amount":100000,"global_allowed_recipients":[],"global_blocked_recipients":[],"assets":{"USD":{"asset":"USD","decimals":2,"max_single_amount":12.50,"daily_limit":5000,"window_seconds":86400,"approval_threshold":1000,"max_tx_per_window":5,"velocity_window_seconds":300,"structuring_window_seconds":600,"structuring_min_count":3,"structuring_ratio_bps":8000}},"tools":{}}
  match @sentinelrail.import_policy_json(float_limit) {
    Err(TypeMismatch(path, _)) =>
      assert_eq(path, "assets.USD.max_single_amount")
    _ => panic()
  }

  // Int64 overflow rejected cleanly
  let overflow_safe =
    #|{"default_allow_unlisted_tools":false,"proposal_ttl_seconds":600,"max_safe_amount":99999999999999999999999,"global_allowed_recipients":[],"global_blocked_recipients":[],"assets":{},"tools":{}}
  match @sentinelrail.import_policy_json(overflow_safe) {
    Err(TypeMismatch(path, _)) => assert_eq(path, "max_safe_amount")
    _ => panic()
  }

  // Invalid ToolTier enum value
  let bad_tier =
    #|{"default_allow_unlisted_tools":false,"proposal_ttl_seconds":600,"max_safe_amount":100000,"global_allowed_recipients":[],"global_blocked_recipients":[],"assets":{},"tools":{"sudo_run":{"tool_name":"sudo_run","tier":"SUPER_ADMIN","required_approvals":0,"allowed_recipients":[],"blocked_recipients":[]}}}
  assert_eq(
    @sentinelrail.import_policy_json(bad_tier),
    Err(InvalidEnumValue("tools.sudo_run.tier", "SUPER_ADMIN")),
  )
}

///|
test "import_policy_json enforces semantic budget & identity invariants" {
  // max_single_amount > daily_limit
  let bad_single =
    #|{"default_allow_unlisted_tools":false,"proposal_ttl_seconds":600,"max_safe_amount":100000,"global_allowed_recipients":[],"global_blocked_recipients":[],"assets":{"USD":{"asset":"USD","decimals":2,"max_single_amount":9000,"daily_limit":5000,"window_seconds":86400,"approval_threshold":1000,"max_tx_per_window":5,"velocity_window_seconds":300,"structuring_window_seconds":600,"structuring_min_count":3,"structuring_ratio_bps":8000}},"tools":{}}
  match @sentinelrail.import_policy_json(bad_single) {
    Err(InvalidPolicyValue(path, _)) =>
      assert_eq(path, "assets.USD.max_single_amount")
    _ => panic()
  }

  // Map key != inner asset name
  let key_mismatch =
    #|{"default_allow_unlisted_tools":false,"proposal_ttl_seconds":600,"max_safe_amount":100000,"global_allowed_recipients":[],"global_blocked_recipients":[],"assets":{"USD":{"asset":"EUR","decimals":2,"max_single_amount":1000,"daily_limit":5000,"window_seconds":86400,"approval_threshold":1000,"max_tx_per_window":5,"velocity_window_seconds":300,"structuring_window_seconds":600,"structuring_min_count":3,"structuring_ratio_bps":8000}},"tools":{}}
  match @sentinelrail.import_policy_json(key_mismatch) {
    Err(InvalidPolicyValue(path, _)) => assert_eq(path, "assets.USD.asset")
    _ => panic()
  }

  // structuring_ratio_bps > 10000
  let bad_bps =
    #|{"default_allow_unlisted_tools":false,"proposal_ttl_seconds":600,"max_safe_amount":100000,"global_allowed_recipients":[],"global_blocked_recipients":[],"assets":{"USD":{"asset":"USD","decimals":2,"max_single_amount":1000,"daily_limit":5000,"window_seconds":86400,"approval_threshold":1000,"max_tx_per_window":5,"velocity_window_seconds":300,"structuring_window_seconds":600,"structuring_min_count":3,"structuring_ratio_bps":12000}},"tools":{}}
  match @sentinelrail.import_policy_json(bad_bps) {
    Err(InvalidPolicyValue(path, _)) =>
      assert_eq(path, "assets.USD.structuring_ratio_bps")
    _ => panic()
  }

  // proposal_ttl_seconds <= 0
  let bad_ttl =
    #|{"default_allow_unlisted_tools":false,"proposal_ttl_seconds":0,"max_safe_amount":100000,"global_allowed_recipients":[],"global_blocked_recipients":[],"assets":{},"tools":{}}
  match @sentinelrail.import_policy_json(bad_ttl) {
    Err(InvalidPolicyValue(path, _)) => assert_eq(path, "proposal_ttl_seconds")
    _ => panic()
  }

  // Error JSON formatter produces structured JSON
  let err_json = @sentinelrail.policy_import_error_to_json(
    @sentinelrail.PolicyImportError::MissingField("assets"),
  )
  assert_true(err_json.contains("\"error_code\":\"MISSING_FIELD\""))
  assert_true(err_json.contains("assets"))
}

///|
test "SentinelRail::from_policy_json boots a live engine directly from exported JSON" {
  let raw = @sentinelrail.export_policy_json(
    @sentinelrail.policy_for_preset(HighFreqApiAgent),
  )
  let engine = match @sentinelrail.SentinelRail::from_policy_json(raw) {
    Ok(e) => e
    Err(_) => panic()
  }
  let d = engine.evaluate({
    idempotency_key: "json-boot-1",
    agent_id: "agent-json",
    tool_name: "call_inference_api",
    asset: "TOKENS",
    amount: 50000L,
    recipient: "moonbit-cloud-api",
    timestamp: 1765710000L,
    memo: "Booted from imported JSON policy",
  })
  assert_true(d is Allow(_))
  assert_eq(engine.verify_audit_chain(), Valid(1))
}
