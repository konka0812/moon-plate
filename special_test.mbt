///|
test "suffix special plates" {
  let cases : Array[(String, @moon-plate.SpecialKind)] = [
    ("豫A1234挂", Trailer),
    ("豫A1234学", Coach),
    ("京A0001警", Police),
    ("豫A1234临", Temporary),
    ("豫A1234试", TestDrive),
  ]
  for (raw, kind) in cases {
    match @moon-plate.parse_special_plate(raw) {
      Some(p) => assert_true(p.kind == kind)
      None => fail("should parse \{raw}")
    }
  }
}

///|
test "embassy consulate cross-border" {
  match @moon-plate.parse_special_plate("使123456") {
    Some(p) => {
      assert_true(p.kind is Embassy)
      assert_eq(p.body, "123456")
    }
    None => fail("embassy")
  }
  match @moon-plate.parse_special_plate("领123456") {
    Some(p) => assert_true(p.kind is Consulate)
    None => fail("consulate")
  }
  match @moon-plate.parse_special_plate("粤Z1234港") {
    Some(p) => assert_true(p.kind is CrossBorderHK)
    None => fail("hk")
  }
  match @moon-plate.parse_special_plate("粤z1234澳") {
    Some(p) => assert_true(p.kind is CrossBorderMO)
    None => fail("mo")
  }
}

///|
test "special rejects normal and invalid" {
  assert_false(@moon-plate.is_special_plate("豫A12345"))
  assert_false(@moon-plate.is_special_plate("豫AD12345"))
  assert_false(@moon-plate.is_special_plate("使12345A"))
  assert_false(@moon-plate.is_special_plate("粤A1234港"))
  assert_false(@moon-plate.is_special_plate("XA1234挂"))
  assert_false(@moon-plate.is_special_plate(""))
  assert_eq(@moon-plate.special_kind_name(Trailer), "挂车")
}
