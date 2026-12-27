# moon-plate 网页演示

架构：校验逻辑只有一份，在仓库根目录的 MoonBit 库里。

- `export.mbt`：JS 导出层，只暴露 `check_plate_json(String) -> String`（JSON），
  内部调用库的 `validate_plate / describe_plate / mask_plate / province_name / city_name`。
- `moon-plate.js`：`moon build --target js --release web` 的编译产物（ESM），
  由 `sh web/build.sh` 重新生成，不要手改。
- `index.html`：纯展示层，`import { check_plate_json } from "./moon-plate.js"`，
  不含任何校验逻辑；漫画厚涂风（侦探猫头图 `assets/hero.webp`、粗黑描边、
  网点/速度线背景、拟物蓝/绿车牌卡），零外网资源（系统字体栈），手机优先。
  结果分三态：格式合法（绿）/ 格式不合法（红，指出错误位置）/
  常驻提示「只能判格式真假，真车牌需交管数据库」。
- `preview.html`：单文件打包版（头图与编译产物内联，约 233KB），
  直接打开即可看，不依赖同目录文件；改 `index.html` 后需重新打包。

本地运行（ESM 需要 http，不能直接双击 file://）：

```bash
cd web && python3 -m http.server 8765
# 打开 http://127.0.0.1:8765/
```

部署：把 `web/` 目录放到任意静态托管（GitHub Pages 等）即可，无后端。
