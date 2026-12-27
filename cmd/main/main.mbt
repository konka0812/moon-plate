///|
/// moon-plate 交互式 CLI。
/// 用法：moon run cmd/main -- 豫A12345 粤BD12345 豫A1234I
/// 无参数时跑一组示例并打印用法。逐个输入车牌，输出解析结果与错误原因。
fn show(raw : String) -> Unit {
  let v = @lib.validate_plate(raw)
  match v.plate {
    Some(p) => {
      println("✓ \{@lib.describe_plate(raw)}")
      println(
        "  归一化=\{p.normalized} 脱敏=\{@lib.mask_plate(raw).unwrap()} 序号=\{p.serial}",
      )
    }
    None => println("✗ \{raw} 不合法：\{v.message}")
  }
}

///|
fn main {
  let args = @env.args()
  let inputs : Array[String] = []
  for i = 1; i < args.length(); i = i + 1 {
    inputs.push(args[i])
  }
  if inputs.is_empty() {
    println("moon-plate 中国机动车号牌解析校验")
    println("用法: moon run cmd/main -- <车牌> [车牌...]")
    println("示例:")
    for
      raw in ["豫A12345", "粤BD12345", "豫A12345F", "豫A1234I", "京B88888"] {
      show(raw)
    }
  } else {
    for raw in inputs {
      show(raw)
    }
    println(
      "共 \{inputs.length()} 个，合法 \{@lib.count_valid(inputs)} 个",
    )
  }
}
