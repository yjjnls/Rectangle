# Rectangle（个人 Fork）维护说明

本仓库是 [rxhanson/Rectangle](https://github.com/rxhanson/Rectangle) 的 fork，用于维护一组自用的窗口管理增强功能。

- 基线：上游 tag `v2.0.5`（commit `1a48978`，2026-11-20）
- 特性分支：`feat/custom-ratio`
- `main` 分支保持与上游一致，不承载自定义改动

## 功能：可配置的自定义分屏比例

上游只提供 1/4、1/3、1/2、2/3、3/4 这类整分预设（`Twelfths` 等动作是 4×3 网格单元，不是整高竖条），无法做 5/12 : 7/12 这种任意比例。本 fork 增加：

- **4 个可配置槽位**，每个槽位一个屏宽比例（5%–95%，支持两位小数）
- **每槽位两个动作**：`自定义比例 N（左）` 使用比例 r，`自定义比例 N（右）` 使用 1−r，两者相加恰好铺满屏宽
- 动作入口：菜单「自定义比例」子菜单；设置 → 快捷键 → `⋯` → Extra；无默认键位，需自行录制
- 比例配置：设置 → 行为 → Custom ratios（滑杆 + 百分比输入框）

例：槽位 1 设为 `41.67`，左动作给左窗、右动作给右窗，即得 5/12 : 7/12。

### 改动文件

| 文件 | 内容 |
|---|---|
| `Rectangle/WindowAction/WindowAction.swift` | 8 个新动作（raw 147–154）、名称/菜单名/图标/分类/间距适用性 |
| `Rectangle/WindowAction/WindowActionCategory.swift` | 新增 `custom` 分类 |
| `Rectangle/WindowCalculation/CustomRatioCalculation.swift` | 按槽位比例计算整高左右矩形 |
| `Rectangle/WindowCalculation/WindowCalculation.swift` | 工厂注册与动作映射 |
| `Rectangle/Config/Defaults.swift` | `customRatio1...4`（默认 0.5） |
| `Rectangle/SettingsWindow/BehaviorSettingsView(Model).swift` | 比例配置 UI |
| `Rectangle/SettingsWindow/ShortcutsViewController.swift` | 快捷键分组 |
| `Rectangle/Localizable.xcstrings` | en / zh-Hans 文案 |

## 构建与安装（arm64，自签名）

本 fork 只用于本机自用，未做 Developer ID 签名：

```bash
xcodebuild -project Rectangle.xcodeproj -scheme Rectangle -configuration Release \
  -derivedDataPath /tmp/rect-dd -destination 'platform=macOS,arch=arm64' \
  MACOSX_DEPLOYMENT_TARGET=14.0 \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="-" DEVELOPMENT_TEAM="" build

ditto /tmp/rect-dd/Build/Products/Release/Rectangle.app /Applications/Rectangle.app

# 关键：Xcode 产物带 hardened runtime，会因库校验拒绝加载第三方签名的 Sparkle.framework
codesign --force --deep --sign - /Applications/Rectangle.app

tccutil reset Accessibility com.knollsoft.Rectangle
open /Applications/Rectangle.app
```

首次启动需在「系统设置 → 隐私与安全性 → 辅助功能」重新勾选。自编译版本为 ad-hoc 签名，Sparkle 自动更新不可用（应用内已关闭自动检查），升级需重新构建。

## 与上游同步

```bash
git fetch upstream
git switch main && git merge --ff-only upstream/main
git switch feat/custom-ratio && git rebase upstream/main
```

上游若调整 `WindowAction` 枚举、动作映射表或设置界面结构，rebase 时需重点核对 `customRatio*` 相关改动。

## 许可证

上游为 MIT，本 fork 遵循同一许可证，见 [LICENSE](LICENSE)。
