///|
/// 中国机动车号牌解析与校验（民用小型汽车：燃油 7 位 / 新能源 8 位）。
/// 只做离线格式校验，不查真伪、不联网。

///|
#derive(Eq, Debug)
pub(all) enum PlateKind {
  Fuel
  NewEnergySmall
  NewEnergyLarge
}

///|
#derive(Eq)
pub(all) struct Plate {
  province : Char
  city : Char
  serial : String
  kind : PlateKind
  normalized : String
}

///|
fn provinces() -> String {
  "京津沪渝冀豫云辽黑湘皖鲁新苏浙赣鄂桂甘晋蒙陕吉闽贵粤青藏川宁琼"
}

///|
fn contains_char(s : String, target : Char) -> Bool {
  for c in s {
    if c == target {
      return true
    }
  }
  false
}

///|
fn is_serial_char(c : Char) -> Bool {
  // 号牌序号不用 I、O，避免与 1、0 混淆
  (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z' && c != 'I' && c != 'O')
}

///|
fn is_city_char(c : Char) -> Bool {
  c >= 'A' && c <= 'Z' && c != 'I' && c != 'O'
}

///|
/// 归一化：去空格/连字符/间隔点，小写字母转大写。
pub fn normalize_plate(raw : String) -> String {
  let out : Array[Char] = []
  for c in raw {
    if c == ' ' || c == '-' || c == '·' || c == '.' {
      continue
    }
    if c >= 'a' && c <= 'z' {
      out.push((c.to_int() - 32).unsafe_to_char())
    } else {
      out.push(c)
    }
  }
  String::from_array(out)
}

///|
/// 解析号牌，格式不合法返回 None。
/// 燃油：省简称 + 发牌机关代号 + 5 位序号。
/// 新能源小型：省 + 机关 + D/F + 5 位；大型：省 + 机关 + 5 位 + D/F。
pub fn parse_plate(raw : String) -> Plate? {
  let normalized = normalize_plate(raw)
  let chars : Array[Char] = []
  for c in normalized {
    chars.push(c)
  }
  let n = chars.length()
  if n != 7 && n != 8 {
    return None
  }
  if !contains_char(provinces(), chars[0]) {
    return None
  }
  if !is_city_char(chars[1]) {
    return None
  }
  for i = 2; i < n; i = i + 1 {
    if !is_serial_char(chars[i]) {
      return None
    }
  }
  let kind = if n == 7 {
    Fuel
  } else if chars[2] == 'D' || chars[2] == 'F' {
    NewEnergySmall
  } else if chars[7] == 'D' || chars[7] == 'F' {
    NewEnergyLarge
  } else {
    return None
  }
  let serial_chars : Array[Char] = []
  for i = 2; i < n; i = i + 1 {
    serial_chars.push(chars[i])
  }
  Some({
    province: chars[0],
    city: chars[1],
    serial: String::from_array(serial_chars),
    kind,
    normalized,
  })
}

///|
pub fn is_valid_plate(raw : String) -> Bool {
  parse_plate(raw) is Some(_)
}

///|
/// 展示格式：豫A·12345
pub fn format_plate(raw : String) -> String? {
  match parse_plate(raw) {
    Some(p) => Some("\{p.province}\{p.city}·\{p.serial}")
    None => None
  }
}
