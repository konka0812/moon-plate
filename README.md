# moon-plate — 中国机动车号牌解析校验（MoonBit）

离线格式校验民用小型汽车号牌：燃油 7 位、新能源小型/大型 8 位。
不联网、不查真伪，只判断格式是否合法并拆出省简称、发牌机关代号、序号和类型。

## 为什么做这个

表单、停车、违章查询类应用都要先校验车牌格式，MoonBit 生态里没搜到现成的中国号牌库。边界小、规则明确（序号不用 I/O、新能源 D/F 位置区分大小型），适合做成零依赖小库。

## 用法

```moonbit nocheck
is_valid_plate("豫A12345")        // true
is_valid_plate("豫AD12345")       // true，新能源小型
format_plate("豫a-12345")         // Some("豫A·12345")
parse_plate("京B88888")           // Some({ province: '京', city: 'B', serial: "88888", kind: Fuel, ... })
```

归一化自动处理空格、连字符、间隔点和小写字母。

## 更多功能

```moonbit nocheck
city_name('豫', 'A')              // Some("郑州市")，200+ 主要城市
city_code('粤', "深圳")           // Some('B')
describe_plate("粤BD12345")       // "粤B·D12345 广东省深圳市 新能源小型车"
mask_plate("豫A12345")            // Some("豫A·12***")，脱敏展示
validate_plate("豫A1234I").message // "第7位'I'不合法（序号只用数字和字母，不用I/O）"
count_valid(["豫A12345", "bad"])  // 1，批量校验
filter_valid(["豫A12345", "豫A12345", "x"]) // ["豫A12345"]，清洗去重
parse_special_plate("豫A1234警")  // 警用等特殊号牌识别
```

## 交互式 CLI

```bash
moon run cmd/main -- 豫A12345 粤BD12345 豫A1234I
# ✓ 豫A·12345 河南省郑州市 燃油车
# ✓ 粤B·D12345 广东省深圳市 新能源小型车
# ✗ 豫A1234I 不合法：第7位'I'不合法（序号只用数字和字母，不用I/O）
# 共 3 个，合法 2 个
```

## 开发

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
moon test
moon run cmd/main
```

## 范围与不做

- 民用小型汽车燃油/新能源号牌 + 特殊号牌识别（挂车/教练/警用/使领馆/港澳跨境/临时/试车，`parse_special_plate`）；军用号牌不在范围。
- 省份简称表：`province_name('豫')` -> "河南省"，`province_abbr("河南")` -> '豫'，`all_provinces()` 共 31 个。
- 城市表覆盖 200+ 主要城市的发牌机关代号，未收录城市 `city_name` 返回 None，不影响格式校验。

## Proposal（MoonBit 黑客松申报）

- **目标**：给 MoonBit 生态补一个零依赖的中国机动车号牌格式解析/校验库，表单、停车、出行类应用可直接引用。
- **核心功能**：归一化（空格/连字符/间隔点/小写）、燃油 7 位与新能源小型/大型 8 位校验、结构化解析（省简称/发牌机关代号/序号/类型）、展示格式化。
- **技术路线**：纯 MoonBit 标准库实现，规则按民用小型汽车号牌格式（序号不用 I/O、新能源 D/F 位置区分大小型），黑盒测试覆盖合法/非法/归一化用例，CI 跑 check/fmt/test。
- **预计交付**：公开仓库 + 可运行示例（`cmd/main`）+ 测试全过 + 本 README，后续按反馈补特殊号牌类型。
