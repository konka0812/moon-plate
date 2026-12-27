///|
test "fuel plate" {
  assert_true(@moon-plate.is_valid_plate("豫A12345"))
  assert_eq(@moon-plate.format_plate("豫a-12345"), Some("豫A·12345"))
  match @moon-plate.parse_plate("京B88888") {
    Some(p) => {
      assert_eq(p.province, '京')
      assert_eq(p.city, 'B')
      assert_eq(p.serial, "88888")
      assert_true(p.kind is Fuel)
    }
    None => fail("should parse")
  }
}

///|
test "new energy plates" {
  match @moon-plate.parse_plate("豫AD12345") {
    Some(p) => assert_true(p.kind is NewEnergySmall)
    None => fail("small nev")
  }
  match @moon-plate.parse_plate("豫A12345F") {
    Some(p) => assert_true(p.kind is NewEnergyLarge)
    None => fail("large nev")
  }
  assert_false(@moon-plate.is_valid_plate("豫A123456"))
}

///|
test "invalid plates" {
  assert_false(@moon-plate.is_valid_plate(""))
  assert_false(@moon-plate.is_valid_plate("豫A1234"))
  assert_false(@moon-plate.is_valid_plate("XA12345"))
  assert_false(@moon-plate.is_valid_plate("豫I12345"))
  assert_false(@moon-plate.is_valid_plate("豫A1234I"))
  assert_false(@moon-plate.is_valid_plate("豫A1234O"))
  assert_eq(@moon-plate.format_plate("not a plate"), None)
}

///|
test "normalize and format variants" {
  assert_eq(@moon-plate.normalize_plate(" 豫a·12345 "), "豫A12345")
  assert_eq(@moon-plate.format_plate("粤B d12345"), Some("粤B·D12345"))
  assert_true(@moon-plate.is_valid_plate("沪A12345F"))
  assert_false(@moon-plate.is_valid_plate("豫A12345D6"))
  assert_false(@moon-plate.is_valid_plate("豫A1234567"))
}
