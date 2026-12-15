///|
/// Zero-dependency pure MoonBit strict JSON policy parser & validator for
/// SentinelRail. Parses canonical `PolicyConfig` JSON and attested
/// `policy_snapshot_json` payloads with explicit typed errors and zero panics
/// on arbitrary malformed or adversarial input.

///|
/// Typed errors returned by `import_policy_json` and
/// `import_policy_snapshot_json`.
#derive(Eq, Debug)
pub(all) enum PolicyImportError {
  SyntaxError(Int32, String)
  TypeMismatch(String, String)
  MissingField(String)
  InvalidEnumValue(String, String)
  InvalidPolicyValue(String, String)
  DigestMismatch(String, String)
}

///|
pub fn PolicyImportError::code(self : PolicyImportError) -> String {
  match self {
    SyntaxError(_, _) => "SYNTAX_ERROR"
    TypeMismatch(_, _) => "TYPE_MISMATCH"
    MissingField(_) => "MISSING_FIELD"
    InvalidEnumValue(_, _) => "INVALID_ENUM_VALUE"
    InvalidPolicyValue(_, _) => "INVALID_POLICY_VALUE"
    DigestMismatch(_, _) => "DIGEST_MISMATCH"
  }
}

///|
pub fn PolicyImportError::message(self : PolicyImportError) -> String {
  match self {
    SyntaxError(offset, reason) =>
      "JSON syntax error at offset " + offset.to_string() + ": " + reason
    TypeMismatch(path, expected) =>
      "Type mismatch at '" + path + "': expected " + expected
    MissingField(path) => "Missing required field: '" + path + "'"
    InvalidEnumValue(path, got) =>
      "Invalid enum value at '" + path + "': '" + got + "'"
    InvalidPolicyValue(path, reason) =>
      "Invalid policy value at '" + path + "': " + reason
    DigestMismatch(expected, actual) =>
      "Policy snapshot SHA-256 digest mismatch: expected " +
      expected +
      ", computed " +
      actual
  }
}

///|
pub fn policy_import_error_to_json(err : PolicyImportError) -> String {
  "{\"ok\":false,\"error_code\":" +
  json_escape(err.code()) +
  ",\"message\":" +
  json_escape(err.message()) +
  "}"
}

///|
/// Canonical, zero-dependency policy JSON exporter (alias of
/// `policy_config_to_json` with sorted asset & tool keys).
pub fn export_policy_json(cfg : PolicyConfig) -> String {
  policy_config_to_json(cfg)
}

///|
/// Exports the live engine's `PolicyConfig` in canonical deterministic JSON.
pub fn SentinelRail::export_policy_json(self : SentinelRail) -> String {
  policy_config_to_json(self.policy)
}

///|
priv enum JsonVal {
  JNull
  JBool(Bool)
  JInt(Int64)
  JNumberRaw(String)
  JString(String)
  JArray(Array[JsonVal])
  JObject(Map[String, JsonVal])
}

///|
priv struct JsonParser {
  src : String
  len : Int32
  mut pos : Int32
}

///|
let max_json_nesting_depth : Int32 = 32

///|
fn JsonParser::new(src : String) -> JsonParser {
  { src, len: src.length(), pos: 0, }
}

///|
fn JsonParser::peek(self : JsonParser) -> Int32 {
  if self.pos < self.len {
    self.src[self.pos].to_int()
  } else {
    -1
  }
}

///|
fn JsonParser::skip_ws(self : JsonParser) -> Unit {
  while self.pos < self.len {
    let c = self.src[self.pos].to_int()
    if c == 32 || c == 9 || c == 10 || c == 13 {
      self.pos = self.pos + 1
    } else {
      break
    }
  }
}

///|
fn hex_nibble(cp : Int32) -> Int32 {
  if cp >= 48 && cp <= 57 {
    cp - 48
  } else if cp >= 65 && cp <= 70 {
    cp - 55
  } else if cp >= 97 && cp <= 102 {
    cp - 87
  } else {
    -1
  }
}

///|
fn JsonParser::parse_hex4(
  self : JsonParser,
) -> Result[Int32, PolicyImportError] {
  if self.pos + 4 > self.len {
    return Err(
      SyntaxError(self.pos, "Truncated \\uXXXX unicode escape sequence"),
    )
  }
  let mut acc = 0
  for i = 0; i < 4; i = i + 1 {
    let nib = hex_nibble(self.src[self.pos + i].to_int())
    if nib < 0 {
      return Err(
        SyntaxError(self.pos + i, "Invalid hexadecimal digit in \\uXXXX escape"),
      )
    }
    acc = (acc << 4) | nib
  }
  self.pos = self.pos + 4
  Ok(acc)
}

///|
fn JsonParser::parse_string(
  self : JsonParser,
) -> Result[String, PolicyImportError] {
  if self.peek() != 34 {
    return Err(SyntaxError(self.pos, "Expected '\"' to start string"))
  }
  self.pos = self.pos + 1
  let buf = StringBuilder()
  while self.pos < self.len {
    let c = self.src[self.pos].to_int()
    if c == 34 {
      self.pos = self.pos + 1
      return Ok(buf.to_string())
    }
    if c < 32 {
      return Err(
        SyntaxError(self.pos, "Unescaped control character in JSON string"),
      )
    }
    if c == 92 {
      // Backslash escape
      self.pos = self.pos + 1
      if self.pos >= self.len {
        return Err(SyntaxError(self.pos, "Unterminated escape sequence"))
      }
      let esc = self.src[self.pos].to_int()
      self.pos = self.pos + 1
      match esc {
        34 => buf.write_char('"')
        92 => buf.write_char('\\')
        47 => buf.write_char('/')
        98 => buf.write_char('\u{08}')
        102 => buf.write_char('\u{0c}')
        110 => buf.write_char('\n')
        114 => buf.write_char('\r')
        116 => buf.write_char('\t')
        117 =>
          match self.parse_hex4() {
            Err(e) => return Err(e)
            Ok(code) =>
              if code >= 0xD800 && code <= 0xDBFF {
                // High surrogate must be followed by \uXXXX low surrogate
                if self.pos + 2 > self.len ||
                  self.src[self.pos].to_int() != 92 ||
                  self.src[self.pos + 1].to_int() != 117 {
                  return Err(
                    SyntaxError(
                      self.pos,
                      "Unpaired high UTF-16 surrogate in \\uXXXX escape",
                    ),
                  )
                }
                self.pos = self.pos + 2
                match self.parse_hex4() {
                  Err(e) => return Err(e)
                  Ok(low) =>
                    if low >= 0xDC00 && low <= 0xDFFF {
                      let full_cp = 0x10000 +
                        ((code - 0xD800) << 10) +
                        (low - 0xDC00)
                      buf.write_char(full_cp.unsafe_to_char())
                    } else {
                      return Err(
                        SyntaxError(
                          self.pos,
                          "Invalid low UTF-16 surrogate in \\uXXXX escape",
                        ),
                      )
                    }
                }
              } else if code >= 0xDC00 && code <= 0xDFFF {
                return Err(
                  SyntaxError(
                    self.pos,
                    "Unexpected lone low UTF-16 surrogate in \\uXXXX escape",
                  ),
                )
              } else {
                buf.write_char(code.unsafe_to_char())
              }
          }
        _ =>
          return Err(
            SyntaxError(self.pos - 1, "Invalid escape character in JSON string"),
          )
      }
    } else if c >= 0xD800 && c <= 0xDBFF {
      if self.pos + 1 >= self.len {
        return Err(
          SyntaxError(self.pos, "Unpaired high UTF-16 surrogate in string"),
        )
      }
      let low = self.src[self.pos + 1].to_int()
      if low >= 0xDC00 && low <= 0xDFFF {
        let full_cp = 0x10000 + ((c - 0xD800) << 10) + (low - 0xDC00)
        buf.write_char(full_cp.unsafe_to_char())
        self.pos = self.pos + 2
      } else {
        return Err(
          SyntaxError(self.pos, "Invalid UTF-16 surrogate pair in string"),
        )
      }
    } else if c >= 0xDC00 && c <= 0xDFFF {
      return Err(
        SyntaxError(self.pos, "Unexpected lone low UTF-16 surrogate in string"),
      )
    } else {
      buf.write_char(c.unsafe_to_char())
      self.pos = self.pos + 1
    }
  }
  Err(SyntaxError(self.pos, "Unterminated JSON string"))
}

///|
fn JsonParser::parse_number(
  self : JsonParser,
) -> Result[JsonVal, PolicyImportError] {
  let start = self.pos
  let mut negative = false
  if self.peek() == 45 {
    // '-'
    negative = true
    self.pos = self.pos + 1
  }
  let first = self.peek()
  if first < 48 || first > 57 {
    return Err(SyntaxError(self.pos, "Expected digit in JSON number"))
  }
  let mut is_float_or_overflow = false
  let mut acc : Int64 = 0L
  let limit_div10 : Int64 = 922337203685477580L
  let mut is_min_int64 = false
  if first == 48 {
    // Leading '0' cannot be followed directly by another digit in RFC 8259
    self.pos = self.pos + 1
    let next = self.peek()
    if next >= 48 && next <= 57 {
      return Err(
        SyntaxError(self.pos, "Leading zeros are not permitted in JSON numbers"),
      )
    }
  } else {
    while self.pos < self.len {
      let c = self.src[self.pos].to_int()
      if c < 48 || c > 57 {
        break
      }
      let digit = (c - 48).to_int64()
      if !is_float_or_overflow {
        if is_min_int64 {
          is_float_or_overflow = true
        } else if acc > limit_div10 {
          is_float_or_overflow = true
        } else if acc == limit_div10 {
          if negative && digit == 8L {
            is_min_int64 = true
          } else if digit > 7L {
            is_float_or_overflow = true
          } else {
            acc = acc * 10L + digit
          }
        } else {
          acc = acc * 10L + digit
        }
      }
      self.pos = self.pos + 1
    }
  }
  // Optional fraction part
  if self.peek() == 46 {
    // '.'
    is_float_or_overflow = true
    self.pos = self.pos + 1
    let frac_first = self.peek()
    if frac_first < 48 || frac_first > 57 {
      return Err(
        SyntaxError(self.pos, "Expected digit after decimal point in number"),
      )
    }
    while self.pos < self.len {
      let c = self.src[self.pos].to_int()
      if c >= 48 && c <= 57 {
        self.pos = self.pos + 1
      } else {
        break
      }
    }
  }
  // Optional exponent part
  let exp_ch = self.peek()
  if exp_ch == 101 || exp_ch == 69 {
    // 'e' or 'E'
    is_float_or_overflow = true
    self.pos = self.pos + 1
    let sign_ch = self.peek()
    if sign_ch == 43 || sign_ch == 45 {
      self.pos = self.pos + 1
    }
    let exp_first = self.peek()
    if exp_first < 48 || exp_first > 57 {
      return Err(SyntaxError(self.pos, "Expected digit in number exponent"))
    }
    while self.pos < self.len {
      let c = self.src[self.pos].to_int()
      if c >= 48 && c <= 57 {
        self.pos = self.pos + 1
      } else {
        break
      }
    }
  }
  if is_float_or_overflow {
    let raw_buf = StringBuilder()
    for i = start; i < self.pos; i = i + 1 {
      raw_buf.write_char(self.src[i].to_int().unsafe_to_char())
    }
    Ok(JNumberRaw(raw_buf.to_string()))
  } else if is_min_int64 {
    Ok(JInt(-9223372036854775807L - 1L))
  } else {
    Ok(JInt(if negative { -acc } else { acc }))
  }
}

///|
fn JsonParser::match_literal(self : JsonParser, lit : String) -> Bool {
  let lit_len = lit.length()
  if self.pos + lit_len > self.len {
    return false
  }
  for i = 0; i < lit_len; i = i + 1 {
    if self.src[self.pos + i] != lit[i] {
      return false
    }
  }
  self.pos = self.pos + lit_len
  true
}

///|
fn JsonParser::parse_value(
  self : JsonParser,
  depth : Int32,
) -> Result[JsonVal, PolicyImportError] {
  if depth > max_json_nesting_depth {
    return Err(SyntaxError(self.pos, "Maximum JSON nesting depth exceeded"))
  }
  self.skip_ws()
  let c = self.peek()
  if c < 0 {
    return Err(SyntaxError(self.pos, "Unexpected end of JSON input"))
  }
  if c == 123 {
    // '{'
    self.parse_object(depth + 1)
  } else if c == 91 {
    // '['
    self.parse_array(depth + 1)
  } else if c == 34 {
    // '"'
    match self.parse_string() {
      Ok(s) => Ok(JString(s))
      Err(e) => Err(e)
    }
  } else if c == 116 {
    // 't'
    if self.match_literal("true") {
      Ok(JBool(true))
    } else {
      Err(SyntaxError(self.pos, "Invalid token; expected 'true'"))
    }
  } else if c == 102 {
    // 'f'
    if self.match_literal("false") {
      Ok(JBool(false))
    } else {
      Err(SyntaxError(self.pos, "Invalid token; expected 'false'"))
    }
  } else if c == 110 {
    // 'n'
    if self.match_literal("null") {
      Ok(JNull)
    } else {
      Err(SyntaxError(self.pos, "Invalid token; expected 'null'"))
    }
  } else if c == 45 || (c >= 48 && c <= 57) {
    self.parse_number()
  } else {
    Err(SyntaxError(self.pos, "Unexpected character in JSON value"))
  }
}

///|
fn JsonParser::parse_array(
  self : JsonParser,
  depth : Int32,
) -> Result[JsonVal, PolicyImportError] {
  self.pos = self.pos + 1 // skip '['
  let items : Array[JsonVal] = []
  self.skip_ws()
  if self.peek() == 93 {
    // ']'
    self.pos = self.pos + 1
    return Ok(JArray(items))
  }
  while true {
    match self.parse_value(depth) {
      Err(e) => return Err(e)
      Ok(v) => items.push(v)
    }
    self.skip_ws()
    let sep = self.peek()
    if sep == 44 {
      // ','
      self.pos = self.pos + 1
    } else if sep == 93 {
      // ']'
      self.pos = self.pos + 1
      return Ok(JArray(items))
    } else {
      return Err(SyntaxError(self.pos, "Expected ',' or ']' in JSON array"))
    }
  }
  Ok(JArray(items))
}

///|
fn JsonParser::parse_object(
  self : JsonParser,
  depth : Int32,
) -> Result[JsonVal, PolicyImportError] {
  self.pos = self.pos + 1 // skip '{'
  let map : Map[String, JsonVal] = Map([])
  self.skip_ws()
  if self.peek() == 125 {
    // '}'
    self.pos = self.pos + 1
    return Ok(JObject(map))
  }
  while true {
    self.skip_ws()
    let key_pos = self.pos
    let key = match self.parse_string() {
      Err(e) => return Err(e)
      Ok(k) => k
    }
    if map.contains(key) {
      return Err(
        SyntaxError(
          key_pos,
          "Duplicate object key not permitted: '" + key + "'",
        ),
      )
    }
    self.skip_ws()
    if self.peek() != 58 {
      // ':'
      return Err(SyntaxError(self.pos, "Expected ':' after object key"))
    }
    self.pos = self.pos + 1
    match self.parse_value(depth) {
      Err(e) => return Err(e)
      Ok(v) => map.set(key, v)
    }
    self.skip_ws()
    let sep = self.peek()
    if sep == 44 {
      // ','
      self.pos = self.pos + 1
    } else if sep == 125 {
      // '}'
      self.pos = self.pos + 1
      return Ok(JObject(map))
    } else {
      return Err(SyntaxError(self.pos, "Expected ',' or '}' in JSON object"))
    }
  }
  Ok(JObject(map))
}

///|
fn parse_json_root(input : String) -> Result[JsonVal, PolicyImportError] {
  let parser = JsonParser::new(input)
  let root = match parser.parse_value(0) {
    Err(e) => return Err(e)
    Ok(v) => v
  }
  parser.skip_ws()
  if parser.pos < parser.len {
    return Err(
      SyntaxError(parser.pos, "Unexpected trailing characters after JSON value"),
    )
  }
  Ok(root)
}

///|
fn require_field(
  obj : Map[String, JsonVal],
  key : String,
  path : String,
) -> Result[JsonVal, PolicyImportError] {
  match obj.get(key) {
    Some(v) => Ok(v)
    None => Err(MissingField(path))
  }
}

///|
fn expect_object(
  v : JsonVal,
  path : String,
) -> Result[Map[String, JsonVal], PolicyImportError] {
  match v {
    JObject(m) => Ok(m)
    _ => Err(TypeMismatch(path, "JSON object"))
  }
}

///|
fn expect_string(
  v : JsonVal,
  path : String,
) -> Result[String, PolicyImportError] {
  match v {
    JString(s) => Ok(s)
    _ => Err(TypeMismatch(path, "string"))
  }
}

///|
fn expect_bool(v : JsonVal, path : String) -> Result[Bool, PolicyImportError] {
  match v {
    JBool(b) => Ok(b)
    _ => Err(TypeMismatch(path, "boolean"))
  }
}

///|
fn expect_int64(v : JsonVal, path : String) -> Result[Int64, PolicyImportError] {
  match v {
    JInt(n) => Ok(n)
    JNumberRaw(raw) =>
      Err(
        TypeMismatch(path, "strict base-10 Int64 integer (got '" + raw + "')"),
      )
    _ => Err(TypeMismatch(path, "strict base-10 Int64 integer"))
  }
}

///|
fn expect_int32(v : JsonVal, path : String) -> Result[Int32, PolicyImportError] {
  match expect_int64(v, path) {
    Err(e) => Err(e)
    Ok(n) =>
      if n < -2147483648L || n > 2147483647L {
        Err(
          TypeMismatch(path, "Int32 integer within [-2147483648, 2147483647]"),
        )
      } else {
        Ok(n.to_int())
      }
  }
}

///|
fn expect_string_array(
  v : JsonVal,
  path : String,
) -> Result[Array[String], PolicyImportError] {
  match v {
    JArray(items) => {
      let out : Array[String] = []
      for i = 0; i < items.length(); i = i + 1 {
        match items[i] {
          JString(s) => out.push(s)
          _ =>
            return Err(TypeMismatch(path + "[" + i.to_string() + "]", "string"))
        }
      }
      Ok(out)
    }
    _ => Err(TypeMismatch(path, "array of strings"))
  }
}

///|
fn parse_tool_tier(
  s : String,
  path : String,
) -> Result[ToolTier, PolicyImportError] {
  match s {
    "LOW_RISK" => Ok(LowRisk)
    "HIGH_RISK" => Ok(HighRisk)
    "FORBIDDEN" => Ok(Forbidden)
    _ => Err(InvalidEnumValue(path, s))
  }
}

///|
fn parse_asset_policy(
  map_key : String,
  val : JsonVal,
) -> Result[AssetPolicy, PolicyImportError] {
  let prefix = "assets." + map_key
  let obj = match expect_object(val, prefix) {
    Err(e) => return Err(e)
    Ok(o) => o
  }
  let asset = match require_field(obj, "asset", prefix + ".asset") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string(v, prefix + ".asset") {
        Err(e) => return Err(e)
        Ok(s) => s
      }
  }
  if asset.length() == 0 {
    return Err(
      InvalidPolicyValue(prefix + ".asset", "Asset code cannot be empty"),
    )
  }
  if asset != map_key {
    return Err(
      InvalidPolicyValue(
        prefix + ".asset",
        "Asset field '" + asset + "' does not match map key '" + map_key + "'",
      ),
    )
  }
  let decimals = match require_field(obj, "decimals", prefix + ".decimals") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int32(v, prefix + ".decimals") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if decimals < 0 || decimals > 18 {
    return Err(
      InvalidPolicyValue(
        prefix + ".decimals",
        "decimals must be between 0 and 18",
      ),
    )
  }
  let max_single_amount = match
    require_field(obj, "max_single_amount", prefix + ".max_single_amount") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, prefix + ".max_single_amount") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  let daily_limit = match
    require_field(obj, "daily_limit", prefix + ".daily_limit") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, prefix + ".daily_limit") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if max_single_amount < 0L {
    return Err(
      InvalidPolicyValue(
        prefix + ".max_single_amount",
        "max_single_amount must be >= 0",
      ),
    )
  }
  if daily_limit < 0L {
    return Err(
      InvalidPolicyValue(prefix + ".daily_limit", "daily_limit must be >= 0"),
    )
  }
  if max_single_amount > daily_limit {
    return Err(
      InvalidPolicyValue(
        prefix + ".max_single_amount",
        "max_single_amount cannot exceed daily_limit",
      ),
    )
  }
  let window_seconds = match
    require_field(obj, "window_seconds", prefix + ".window_seconds") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, prefix + ".window_seconds") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if window_seconds <= 0L {
    return Err(
      InvalidPolicyValue(
        prefix + ".window_seconds",
        "window_seconds must be > 0",
      ),
    )
  }
  let approval_threshold = match
    require_field(obj, "approval_threshold", prefix + ".approval_threshold") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, prefix + ".approval_threshold") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if approval_threshold < 0L {
    return Err(
      InvalidPolicyValue(
        prefix + ".approval_threshold",
        "approval_threshold must be >= 0",
      ),
    )
  }
  let max_tx_per_window = match
    require_field(obj, "max_tx_per_window", prefix + ".max_tx_per_window") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int32(v, prefix + ".max_tx_per_window") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if max_tx_per_window < 0 {
    return Err(
      InvalidPolicyValue(
        prefix + ".max_tx_per_window",
        "max_tx_per_window must be >= 0",
      ),
    )
  }
  let velocity_window_seconds = match
    require_field(
      obj,
      "velocity_window_seconds",
      prefix + ".velocity_window_seconds",
    ) {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, prefix + ".velocity_window_seconds") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if velocity_window_seconds < 0L {
    return Err(
      InvalidPolicyValue(
        prefix + ".velocity_window_seconds",
        "velocity_window_seconds must be >= 0",
      ),
    )
  }
  let structuring_window_seconds = match
    require_field(
      obj,
      "structuring_window_seconds",
      prefix + ".structuring_window_seconds",
    ) {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, prefix + ".structuring_window_seconds") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if structuring_window_seconds < 0L {
    return Err(
      InvalidPolicyValue(
        prefix + ".structuring_window_seconds",
        "structuring_window_seconds must be >= 0",
      ),
    )
  }
  let structuring_min_count = match
    require_field(
      obj,
      "structuring_min_count",
      prefix + ".structuring_min_count",
    ) {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int32(v, prefix + ".structuring_min_count") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if structuring_min_count < 0 {
    return Err(
      InvalidPolicyValue(
        prefix + ".structuring_min_count",
        "structuring_min_count must be >= 0",
      ),
    )
  }
  let structuring_ratio_bps = match
    require_field(
      obj,
      "structuring_ratio_bps",
      prefix + ".structuring_ratio_bps",
    ) {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, prefix + ".structuring_ratio_bps") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if structuring_ratio_bps < 0L || structuring_ratio_bps > 10000L {
    return Err(
      InvalidPolicyValue(
        prefix + ".structuring_ratio_bps",
        "structuring_ratio_bps must be between 0 and 10000",
      ),
    )
  }
  Ok({
    asset,
    decimals,
    max_single_amount,
    daily_limit,
    window_seconds,
    approval_threshold,
    max_tx_per_window,
    velocity_window_seconds,
    structuring_window_seconds,
    structuring_min_count,
    structuring_ratio_bps,
  })
}

///|
fn parse_tool_rule(
  map_key : String,
  val : JsonVal,
) -> Result[ToolRule, PolicyImportError] {
  let prefix = "tools." + map_key
  let obj = match expect_object(val, prefix) {
    Err(e) => return Err(e)
    Ok(o) => o
  }
  let tool_name = match require_field(obj, "tool_name", prefix + ".tool_name") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string(v, prefix + ".tool_name") {
        Err(e) => return Err(e)
        Ok(s) => s
      }
  }
  if tool_name.length() == 0 {
    return Err(
      InvalidPolicyValue(prefix + ".tool_name", "Tool name cannot be empty"),
    )
  }
  if tool_name != map_key {
    return Err(
      InvalidPolicyValue(
        prefix + ".tool_name",
        "tool_name '" + tool_name + "' does not match map key '" + map_key + "'",
      ),
    )
  }
  let tier_str = match require_field(obj, "tier", prefix + ".tier") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string(v, prefix + ".tier") {
        Err(e) => return Err(e)
        Ok(s) => s
      }
  }
  let tier = match parse_tool_tier(tier_str, prefix + ".tier") {
    Err(e) => return Err(e)
    Ok(t) => t
  }
  let required_approvals = match
    require_field(obj, "required_approvals", prefix + ".required_approvals") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int32(v, prefix + ".required_approvals") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if required_approvals < 0 {
    return Err(
      InvalidPolicyValue(
        prefix + ".required_approvals",
        "required_approvals must be >= 0",
      ),
    )
  }
  let allowed_recipients = match
    require_field(obj, "allowed_recipients", prefix + ".allowed_recipients") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string_array(v, prefix + ".allowed_recipients") {
        Err(e) => return Err(e)
        Ok(arr) => arr
      }
  }
  let blocked_recipients = match
    require_field(obj, "blocked_recipients", prefix + ".blocked_recipients") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string_array(v, prefix + ".blocked_recipients") {
        Err(e) => return Err(e)
        Ok(arr) => arr
      }
  }
  Ok({
    tool_name,
    tier,
    required_approvals,
    allowed_recipients,
    blocked_recipients,
  })
}

///|
fn parse_policy_object(
  obj : Map[String, JsonVal],
) -> Result[PolicyConfig, PolicyImportError] {
  let default_allow_unlisted_tools = match
    require_field(
      obj, "default_allow_unlisted_tools", "default_allow_unlisted_tools",
    ) {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_bool(v, "default_allow_unlisted_tools") {
        Err(e) => return Err(e)
        Ok(b) => b
      }
  }
  let proposal_ttl_seconds = match
    require_field(obj, "proposal_ttl_seconds", "proposal_ttl_seconds") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, "proposal_ttl_seconds") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if proposal_ttl_seconds <= 0L {
    return Err(
      InvalidPolicyValue(
        "proposal_ttl_seconds", "proposal_ttl_seconds must be > 0",
      ),
    )
  }
  let max_safe_amount = match
    require_field(obj, "max_safe_amount", "max_safe_amount") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_int64(v, "max_safe_amount") {
        Err(e) => return Err(e)
        Ok(n) => n
      }
  }
  if max_safe_amount <= 0L {
    return Err(
      InvalidPolicyValue("max_safe_amount", "max_safe_amount must be > 0"),
    )
  }
  let global_allowed_recipients = match
    require_field(obj, "global_allowed_recipients", "global_allowed_recipients") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string_array(v, "global_allowed_recipients") {
        Err(e) => return Err(e)
        Ok(arr) => arr
      }
  }
  let global_blocked_recipients = match
    require_field(obj, "global_blocked_recipients", "global_blocked_recipients") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string_array(v, "global_blocked_recipients") {
        Err(e) => return Err(e)
        Ok(arr) => arr
      }
  }
  let assets_obj = match require_field(obj, "assets", "assets") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_object(v, "assets") {
        Err(e) => return Err(e)
        Ok(o) => o
      }
  }
  let asset_keys : Array[String] = []
  assets_obj.each(fn(k, _) { asset_keys.push(k) })
  let sorted_asset_keys = sort_strings_copy(asset_keys)
  let assets : Map[String, AssetPolicy] = Map([])
  for k in sorted_asset_keys {
    match assets_obj.get(k) {
      Some(av) =>
        match parse_asset_policy(k, av) {
          Err(e) => return Err(e)
          Ok(ap) => assets.set(k, ap)
        }
      None => ()
    }
  }

  let tools_obj = match require_field(obj, "tools", "tools") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_object(v, "tools") {
        Err(e) => return Err(e)
        Ok(o) => o
      }
  }
  let tool_keys : Array[String] = []
  tools_obj.each(fn(k, _) { tool_keys.push(k) })
  let sorted_tool_keys = sort_strings_copy(tool_keys)
  let tools : Map[String, ToolRule] = Map([])
  for k in sorted_tool_keys {
    match tools_obj.get(k) {
      Some(tv) =>
        match parse_tool_rule(k, tv) {
          Err(e) => return Err(e)
          Ok(rule) => tools.set(k, rule)
        }
      None => ()
    }
  }

  Ok({
    assets,
    tools,
    default_allow_unlisted_tools,
    global_allowed_recipients,
    global_blocked_recipients,
    proposal_ttl_seconds,
    max_safe_amount,
  })
}

///|
/// Strictly parses and validates a JSON-encoded `PolicyConfig`.
/// Never panics on malformed input; rejects floating-point amounts, duplicate
/// keys, missing fields, unknown tool tiers, and violated budget invariants.
pub fn import_policy_json(
  input : String,
) -> Result[PolicyConfig, PolicyImportError] {
  let root = match parse_json_root(input) {
    Err(e) => return Err(e)
    Ok(v) => v
  }
  let obj = match expect_object(root, "$") {
    Err(e) => return Err(e)
    Ok(o) => o
  }
  parse_policy_object(obj)
}

///|
/// Parses a `policy_snapshot_json` envelope (`engine_version`, `policy_digest`,
/// `policy`) and cryptographically verifies that the embedded SHA-256
/// `policy_digest` matches the canonical serialization of `policy`.
pub fn import_policy_snapshot_json(
  input : String,
) -> Result[PolicyConfig, PolicyImportError] {
  let root = match parse_json_root(input) {
    Err(e) => return Err(e)
    Ok(v) => v
  }
  let obj = match expect_object(root, "$") {
    Err(e) => return Err(e)
    Ok(o) => o
  }
  // Ensure engine_version is present and is a string
  match require_field(obj, "engine_version", "engine_version") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string(v, "engine_version") {
        Err(e) => return Err(e)
        Ok(_) => ()
      }
  }
  let expected_digest = match
    require_field(obj, "policy_digest", "policy_digest") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_string(v, "policy_digest") {
        Err(e) => return Err(e)
        Ok(s) => s
      }
  }
  let policy_obj = match require_field(obj, "policy", "policy") {
    Err(e) => return Err(e)
    Ok(v) =>
      match expect_object(v, "policy") {
        Err(e) => return Err(e)
        Ok(o) => o
      }
  }
  let cfg = match parse_policy_object(policy_obj) {
    Err(e) => return Err(e)
    Ok(c) => c
  }
  let computed_digest = policy_config_digest(cfg)
  if computed_digest != expected_digest {
    return Err(DigestMismatch(expected_digest, computed_digest))
  }
  Ok(cfg)
}

///|
/// Convenience constructor: parses a JSON `PolicyConfig` and initializes a
/// fresh `SentinelRail` engine in one step.
pub fn SentinelRail::from_policy_json(
  input : String,
) -> Result[SentinelRail, PolicyImportError] {
  match import_policy_json(input) {
    Ok(cfg) => Ok(SentinelRail::new(cfg))
    Err(e) => Err(e)
  }
}
