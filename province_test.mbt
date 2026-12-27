///|
test "province table" {
  assert_eq(@moon-plate.all_provinces().length(), 31)
  assert_eq(@moon-plate.province_name('豫'), Some("河南省"))
  assert_eq(@moon-plate.province_name('京'), Some("北京市"))
  assert_eq(@moon-plate.province_name('蒙'), Some("内蒙古自治区"))
  assert_eq(@moon-plate.province_name('X'), None)
  assert_true(@moon-plate.is_province_abbr('粤'))
  assert_false(@moon-plate.is_province_abbr('港'))
}

///|
test "province abbr lookup" {
  assert_eq(@moon-plate.province_abbr("河南省"), Some('豫'))
  assert_eq(@moon-plate.province_abbr("河南"), Some('豫'))
  assert_eq(@moon-plate.province_abbr("内蒙古"), Some('蒙'))
  assert_eq(@moon-plate.province_abbr("新疆"), Some('新'))
  assert_eq(@moon-plate.province_abbr("北京"), Some('京'))
  assert_eq(@moon-plate.province_abbr("火星省"), None)
}
