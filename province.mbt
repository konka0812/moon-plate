///|
/// 省级行政区简称表（31 个省/自治区/直辖市，不含港澳台号牌体系）。
/// 简称即号牌首字，全称用于表单回显与数据清洗。

///|
#derive(Eq, Debug)
pub(all) struct Province {
  abbr : Char
  name : String
}

///|
/// 全部省份简称与全称，顺序按简称表常用排列。
pub fn all_provinces() -> Array[Province] {
  [
    { abbr: '京', name: "北京市", },
    { abbr: '津', name: "天津市", },
    { abbr: '沪', name: "上海市", },
    { abbr: '渝', name: "重庆市", },
    { abbr: '冀', name: "河北省", },
    { abbr: '豫', name: "河南省", },
    { abbr: '云', name: "云南省", },
    { abbr: '辽', name: "辽宁省", },
    { abbr: '黑', name: "黑龙江省", },
    { abbr: '湘', name: "湖南省", },
    { abbr: '皖', name: "安徽省", },
    { abbr: '鲁', name: "山东省", },
    { abbr: '新', name: "新疆维吾尔自治区", },
    { abbr: '苏', name: "江苏省", },
    { abbr: '浙', name: "浙江省", },
    { abbr: '赣', name: "江西省", },
    { abbr: '鄂', name: "湖北省", },
    { abbr: '桂', name: "广西壮族自治区", },
    { abbr: '甘', name: "甘肃省", },
    { abbr: '晋', name: "山西省", },
    { abbr: '蒙', name: "内蒙古自治区", },
    { abbr: '陕', name: "陕西省", },
    { abbr: '吉', name: "吉林省", },
    { abbr: '闽', name: "福建省", },
    { abbr: '贵', name: "贵州省", },
    { abbr: '粤', name: "广东省", },
    { abbr: '青', name: "青海省", },
    { abbr: '藏', name: "西藏自治区", },
    { abbr: '川', name: "四川省", },
    { abbr: '宁', name: "宁夏回族自治区", },
    { abbr: '琼', name: "海南省", },
  ]
}

///|
/// 简称 -> 全称，未知简称返回 None。
pub fn province_name(abbr : Char) -> String? {
  for p in all_provinces() {
    if p.abbr == abbr {
      return Some(p.name)
    }
  }
  None
}

///|
/// 全称（可带/不带省市区后缀）-> 简称，未知返回 None。
/// 例："河南省" -> '豫'，"河南" -> '豫'，"内蒙古" -> '蒙'。
pub fn province_abbr(name : String) -> Char? {
  for p in all_provinces() {
    if p.name == name {
      return Some(p.abbr)
    }
  }
  // 去后缀再比：省/市/自治区/维吾尔/壮族/回族
  for p in all_provinces() {
    let short = strip_region_suffix(p.name)
    if short == name {
      return Some(p.abbr)
    }
  }
  None
}

///|
fn strip_region_suffix(name : String) -> String {
  let suffixes = [
    "维吾尔自治区", "壮族自治区", "回族自治区", "自治区", "省",
    "市",
  ]
  for suf in suffixes {
    if name.has_suffix(suf) {
      return name[0:name.length() - suf.length()].to_owned()
    }
  }
  name
}

///|
/// 是否为合法省份简称。
pub fn is_province_abbr(abbr : Char) -> Bool {
  province_name(abbr) is Some(_)
}
