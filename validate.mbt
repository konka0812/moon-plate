///|
/// 详细校验：不只给 true/false，还给出错误原因，方便表单直接提示用户。
/// 另含号牌脱敏、批量校验与一句话描述。

///|
#derive(Eq, Debug)
pub(all) enum PlateError {
  Empty
  BadLength(Int32) // 归一化后实际长度
  BadProvince(Char) // 首字不是省份简称
  BadCityCode(Char) // 第 2 位不是合法发牌机关代号
  BadSerialChar(Int32, Char) // 位置(0起)与非法字符，如 I/O
  BadNewEnergyMarker // 8 位但 D/F 不在新能源规定位置
}

///|
#derive(Eq)
pub(all) struct Validation {
  input : String
  valid : Bool
  plate : Plate?
  error : PlateError?
  message : String // 中文提示，可直接展示
}

///|
fn err_result(input : String, e : PlateError, msg : String) -> Validation {
  { input, valid: false, plate: None, error: Some(e), message: msg, }
}

///|
/// 详细校验一个号牌。
pub fn validate_plate(raw : String) -> Validation {
  let normalized = normalize_plate(raw)
  let chars : Array[Char] = []
  for c in normalized {
    chars.push(c)
  }
  let n = chars.length()
  if n == 0 {
    return err_result(raw, Empty, "号牌为空")
  }
  if n != 7 && n != 8 {
    return err_result(
      raw,
      BadLength(n),
      "号牌长度应为7位（燃油）或8位（新能源），实际\{n}位",
    )
  }
  if !is_province_abbr(chars[0]) {
    return err_result(
      raw,
      BadProvince(chars[0]),
      "首字'\{chars[0]}'不是省份简称",
    )
  }
  if !is_city_char(chars[1]) {
    return err_result(
      raw,
      BadCityCode(chars[1]),
      "第2位'\{chars[1]}'不是合法发牌机关代号（不用I/O）",
    )
  }
  for i = 2; i < n; i = i + 1 {
    if !is_serial_char(chars[i]) {
      return err_result(
        raw,
        BadSerialChar(i, chars[i]),
        "第\{i + 1}位'\{chars[i]}'不合法（序号只用数字和字母，不用I/O）",
      )
    }
  }
  match parse_plate(raw) {
    Some(p) =>
      {
        input: raw,
        valid: true,
        plate: Some(p),
        error: None,
        message: "合法",
      }
    None =>
      err_result(
        raw,
        BadNewEnergyMarker,
        "8位新能源号牌的D/F位置不对（小型在第3位，大型在末位）",
      )
  }
}

///|
/// 批量校验，逐条返回结果，顺序与输入一致。
pub fn validate_batch(inputs : Array[String]) -> Array[Validation] {
  let out : Array[Validation] = []
  for s in inputs {
    out.push(validate_plate(s))
  }
  out
}

///|
/// 批量校验中合法的数量。
pub fn count_valid(inputs : Array[String]) -> Int32 {
  let mut n = 0
  for s in inputs {
    if is_valid_plate(s) {
      n = n + 1
    }
  }
  n
}

///|
/// 只保留合法号牌的归一化形式，去重保序，数据清洗用。
pub fn filter_valid(inputs : Array[String]) -> Array[String] {
  let out : Array[String] = []
  for s in inputs {
    match parse_plate(s) {
      Some(p) => if !out.contains(p.normalized) { out.push(p.normalized) }
      None => ()
    }
  }
  out
}

///|
/// 号牌脱敏展示：豫A·12***（保留省市与序号前2位）。
/// 不合法输入返回 None，避免把任意字符串当号牌展示。
pub fn mask_plate(raw : String) -> String? {
  match parse_plate(raw) {
    Some(p) => {
      let sc : Array[Char] = []
      for c in p.serial {
        sc.push(c)
      }
      let stars : Array[Char] = []
      for _i = 2; _i < sc.length(); _i = _i + 1 {
        stars.push('*')
      }
      Some(
        "\{p.province}\{p.city}·\{sc[0]}\{sc[1]}\{String::from_array(stars)}",
      )
    }
    None => None
  }
}

///|
/// 号牌类型中文名。
pub fn kind_name(kind : PlateKind) -> String {
  match kind {
    Fuel => "燃油车"
    NewEnergySmall => "新能源小型车"
    NewEnergyLarge => "新能源大型车"
  }
}

///|
/// 一句话描述，如：豫A·12345 河南省郑州市 燃油车。
/// 城市未收录时只显示省份；不合法时返回错误原因。
pub fn describe_plate(raw : String) -> String {
  let v = validate_plate(raw)
  match v.plate {
    Some(p) => {
      let prov = province_name(p.province).unwrap_or("")
      let city = city_name(p.province, p.city).unwrap_or("")
      let place = if city == "" { prov } else { prov + city }
      "\{format_plate(raw).unwrap()} \{place} \{kind_name(p.kind)}"
    }
    None => "\{raw} 不合法：\{v.message}"
  }
}
