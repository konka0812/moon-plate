///|
/// Web 演示的 JS 导出层：只暴露 String -> String(JSON)，
/// 网页调用 MoonBit 编译产物，不在前端重写校验逻辑。

///|
fn json_escape(s : String) -> String {
  let out : Array[Char] = []
  for c in s {
    if c == '"' {
      out.push('\\')
      out.push('"')
    } else if c == '\\' {
      out.push('\\')
      out.push('\\')
    } else {
      out.push(c)
    }
  }
  String::from_array(out)
}

///|
/// 校验一个号牌，返回 JSON：
/// {"valid":bool,"message":str,"describe":str,"formatted":str,"masked":str,
///  "province":str,"city":str,"kind":str,"normalized":str,"serial":str}
pub fn check_plate_json(raw : String) -> String {
  let v = @lib.validate_plate(raw)
  match v.plate {
    Some(p) => {
      let prov = @lib.province_name(p.province).unwrap_or("")
      let city = @lib.city_name(p.province, p.city).unwrap_or("")
      "{\"valid\":true,\"message\":\"合法\",\"describe\":\"\{json_escape(@lib.describe_plate(raw))}\",\"formatted\":\"\{json_escape(@lib.format_plate(raw).unwrap_or(""))}\",\"masked\":\"\{json_escape(@lib.mask_plate(raw).unwrap_or(""))}\",\"province\":\"\{json_escape(prov)}\",\"city\":\"\{json_escape(city)}\",\"kind\":\"\{json_escape(@lib.kind_name(p.kind))}\",\"normalized\":\"\{json_escape(p.normalized)}\",\"serial\":\"\{json_escape(p.serial)}\"}"
    }
    None =>
      "{\"valid\":false,\"message\":\"\{json_escape(v.message)}\",\"describe\":\"\",\"formatted\":\"\",\"masked\":\"\",\"province\":\"\",\"city\":\"\",\"kind\":\"\",\"normalized\":\"\{json_escape(@lib.normalize_plate(raw))}\",\"serial\":\"\"}"
  }
}
