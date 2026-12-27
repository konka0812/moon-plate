///|
/// 特殊号牌识别（格式层，不查真伪）。
/// 覆盖：挂车、教练车、警用、使馆、领馆、港澳跨境、临时行驶、试车。
/// 规则为公开格式的简化版：尾字/首字定类型 + 主体字符合法性，
/// 不校验发牌机关与序号段的对应关系。

///|
#derive(Eq, Debug)
pub(all) enum SpecialKind {
  Trailer // 挂车：豫A1234挂
  Coach // 教练车：豫A1234学
  Police // 警用：豫A1234警
  Embassy // 使馆：使123456
  Consulate // 领馆：领123456
  CrossBorderHK // 港澳跨境（香港）：粤Z1234港
  CrossBorderMO // 港澳跨境（澳门）：粤Z1234澳
  Temporary // 临时行驶：豫A1234临
  TestDrive // 试车：豫A1234试
}

///|
#derive(Eq)
pub(all) struct SpecialPlate {
  kind : SpecialKind
  normalized : String
  body : String // 去掉类型标识字后的主体
}

///|
fn chars_of(s : String) -> Array[Char] {
  let out : Array[Char] = []
  for c in s {
    out.push(c)
  }
  out
}

///|
fn all_serial(chars : Array[Char], from : Int32, to : Int32) -> Bool {
  for i = from; i < to; i = i + 1 {
    if !is_serial_char(chars[i]) {
      return false
    }
  }
  true
}

///|
fn all_digits(chars : Array[Char], from : Int32, to : Int32) -> Bool {
  for i = from; i < to; i = i + 1 {
    if !(chars[i] >= '0' && chars[i] <= '9') {
      return false
    }
  }
  true
}

///|
/// 省+机关+4位序号+尾字 型（挂/学/警/临/试），共 7 位。
fn parse_suffix_type(chars : Array[Char]) -> SpecialKind? {
  if chars.length() != 7 {
    return None
  }
  if !is_province_abbr(chars[0]) || !is_city_char(chars[1]) {
    return None
  }
  if !all_serial(chars, 2, 6) {
    return None
  }
  match chars[6] {
    '挂' => Some(Trailer)
    '学' => Some(Coach)
    '警' => Some(Police)
    '临' => Some(Temporary)
    '试' => Some(TestDrive)
    _ => None
  }
}

///|
/// 解析特殊号牌，普通民用号牌或格式不合法返回 None。
pub fn parse_special_plate(raw : String) -> SpecialPlate? {
  let normalized = normalize_plate(raw)
  let chars = chars_of(normalized)
  let n = chars.length()
  if n == 0 {
    return None
  }
  // 使馆/领馆：首字定类型，后接 6 位数字（国家/领区代码+序号）
  if (chars[0] == '使' || chars[0] == '领') &&
    n == 7 &&
    all_digits(chars, 1, 7) {
    let kind = if chars[0] == '使' { Embassy } else { Consulate }
    return Some({ kind, normalized, body: normalized[1:7].to_owned(), })
  }
  // 港澳跨境：粤Z + 4 位序号 + 港/澳
  if n == 7 &&
    chars[0] == '粤' &&
    chars[1] == 'Z' &&
    all_serial(chars, 2, 6) &&
    (chars[6] == '港' || chars[6] == '澳') {
    let kind = if chars[6] == '港' { CrossBorderHK } else { CrossBorderMO }
    return Some({ kind, normalized, body: normalized[0:6].to_owned(), })
  }
  // 尾字型
  match parse_suffix_type(chars) {
    Some(kind) => Some({ kind, normalized, body: normalized[0:6].to_owned(), })
    None => None
  }
}

///|
pub fn is_special_plate(raw : String) -> Bool {
  parse_special_plate(raw) is Some(_)
}

///|
/// 特殊号牌中文名，表单回显用。
pub fn special_kind_name(kind : SpecialKind) -> String {
  match kind {
    Trailer => "挂车"
    Coach => "教练车"
    Police => "警用"
    Embassy => "使馆"
    Consulate => "领馆"
    CrossBorderHK => "港澳跨境（香港）"
    CrossBorderMO => "港澳跨境（澳门）"
    Temporary => "临时行驶"
    TestDrive => "试车"
  }
}
