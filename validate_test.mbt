///|
test "city lookup" {
  assert_eq(@moon-plate.city_name('豫', 'A'), Some("郑州市"))
  assert_eq(@moon-plate.city_name('粤', 'B'), Some("深圳市"))
  assert_eq(@moon-plate.city_name('豫', 'Z'), None)
  assert_eq(@moon-plate.city_code('豫', "郑州"), Some('A'))
  assert_eq(@moon-plate.city_code('苏', "苏州市"), Some('E'))
  assert_true(@moon-plate.cities_of_province('豫').length() >= 18)
  assert_true(@moon-plate.all_cities().length() >= 200)
}

///|
test "validate with reasons" {
  let ok = @moon-plate.validate_plate("豫AD12345")
  assert_true(ok.valid)
  assert_true(ok.error is None)
  let bad_len = @moon-plate.validate_plate("豫A123")
  assert_false(bad_len.valid)
  assert_true(bad_len.error is Some(BadLength(5)))
  let bad_prov = @moon-plate.validate_plate("XA12345")
  assert_true(bad_prov.error is Some(BadProvince('X')))
  let bad_serial = @moon-plate.validate_plate("豫A1234I")
  assert_true(bad_serial.error is Some(BadSerialChar(6, 'I')))
  let bad_nev = @moon-plate.validate_plate("豫A123456")
  assert_true(bad_nev.error is Some(BadNewEnergyMarker))
  assert_true(@moon-plate.validate_plate("").error is Some(Empty))
}

///|
test "batch mask describe" {
  let inputs = ["豫A12345", "bad", "粤bd12345", "豫A12345"]
  assert_eq(@moon-plate.count_valid(inputs), 3)
  assert_eq(@moon-plate.validate_batch(inputs).length(), 4)
  assert_eq(@moon-plate.filter_valid(inputs), ["豫A12345", "粤BD12345"])
  assert_eq(@moon-plate.mask_plate("豫A12345"), Some("豫A·12***"))
  assert_eq(@moon-plate.mask_plate("豫AD12345"), Some("豫A·D1****"))
  assert_eq(@moon-plate.mask_plate("nope"), None)
  assert_eq(
    @moon-plate.describe_plate("豫A12345"),
    "豫A·12345 河南省郑州市 燃油车",
  )
  assert_eq(
    @moon-plate.describe_plate("粤BD12345"),
    "粤B·D12345 广东省深圳市 新能源小型车",
  )
}
