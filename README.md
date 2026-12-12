# Zen User Styles

个人维护的 **Zen Browser**（Firefox）界面样式：`userChrome.css` + `userContent.css`。

- 适配版本：**Zen 1.26b**（Windows）
- 使用场景：简洁模式（Compact Mode）+ 隐藏侧边栏 + 隐藏工具栏
- 视觉目标：顶部「刘海」式工具栏、浮层不占位、悬浮地址栏为高斯模糊玻璃

## 目录

| 文件 | 负责什么 |
| --- | --- |
| `userChrome.css` | 浏览器界面：刘海底板（居中 1200px / 可调）、工具栏浮层、悬浮地址栏玻璃效果、窗口按钮 hover 圆角、侧边栏与标题栏细节 |
| `userContent.css` | 网页内容侧：`about:addons` 响应式网格、`about:` 系列页面透明化、菜单 / 对话框玻璃背景、设置页内边距 |
| `install.ps1` | 一键安装 / 更新到当前 Zen 配置，覆盖前自动备份 |

## 安装

0. 取一份代码：

   ```bash
   git clone https://github.com/Sostay/zen-user-styles.git
   ```

1. 在 Zen 里打开 `about:support` → **配置文件夹** → 打开 Open Folder → 进入 `chrome/` 目录
2. 把本仓库的 `userChrome.css`、`userContent.css` 复制进去（已有文件先备份）
3. `about:config` 确认 `toolkit.legacyUserProfileCustomizations.stylesheets` = `true`
4. **完全退出 Zen 再启动**（`userChrome.css` 只在启动时读取，关窗口不算）

或者直接在本目录执行：

```powershell
pwsh -File .\install.ps1
# 有多个配置文件夹时：
pwsh -File .\install.ps1 -ProfileDir "C:\Users\<you>\AppData\Roaming\zen\Profiles\<profile>"
```

## 更新

```bash
git pull
pwsh -File .\install.ps1     # 覆盖前会自动备份到 <name>.backup-<时间戳>.css
```

然后重启 Zen。

## 这套样式做了什么

- **刘海工具栏浮层**：导航条 `position: absolute` 脱离文档流，地址栏收起时不占位、页面顶满窗口；出现时浮在页面之上，页面不位移。
- **悬浮地址栏玻璃**：半透明底色 + `backdrop-filter: blur(32px) saturate(180%)` + 顶部高光渐变 + 1px 内亮边 + 外投影，暗色 / 亮色自适应。
- **窗口按钮圆角**：关闭按钮 hover 色块的圆角与刘海完全重合（由刘海 `overflow: clip` 裁切）。
- **窗口按钮盒铺满**：`.titlebar-buttonbox-container` 拉伸到刘海高度，hover 色块不再上下缩进。
- **标题栏 / 侧边栏**：紧凑模式下标题栏轻微毛玻璃、侧边栏宽度与圆角修正。
- **`userContent.css`**：`about:addons` 按窗口宽度 1–5 列自适应；`about:` 页面与对话框透明化 + 玻璃背景。

## 设计要点 / 踩坑记录

改动前建议先读这几条，它们解释了为什么很多「经典写法」在 Zen 1.26 上会失效。

1. **`#urlbar` 打开后是 popover（top layer）**
   `UrlbarInputBase.mjs` 会 `popover="manual"` + `showPopover()`，所以：
   - 祖先元素的 `opacity` / `overflow` 再也不会影响它 —— 想「藏住」地址栏只能改它自己；
   - 也就出现了「把导航条 `opacity: 0` 后地址栏还在、只是留下一圈深色底板」的现象。

2. **`#zen-appcontent-navbar-wrapper` 是参与布局的块**
   它的 `height` 就是页面位置。在紧凑模式下 Zen 会动画 `0 ↔ 38px`，所以：
   - 任何 `height: 0` 的「隐藏」都会让页面整体上移；
   - 本仓库改成 `position: absolute` 浮层，高度动画不再参与页面布局。

3. **Zen 的负 margin 补偿**
   `.browserContainer` 在工具栏出现时会拿到 `margin-top: calc(-1 * 工具栏高度)`。导航条一旦不再推页面，这个负值就只剩「把页面往上顶」，必须归零（`--zen-browser-container-margin-top-fix: 0`）。

4. **`#zen-urlbar-underlay`**
   Zen 在地址栏下方垫了一层 `position: fixed; z-index: -1; background: light-dark(white, black)` 的不透明盒子（`zen.theme.acrylic-urlbar` 开启时 `[shown]`），本意是给透明窗口的亚克力一个可模糊的底。结果 `backdrop-filter` 模糊到的是纯黑，玻璃变成实心黑板 —— 本仓库把它关掉了。

## 可调参数

`userChrome.css` 顶部参数区：

```css
:root {
  --notch-width: 1200px;                              /* 刘海宽度 */
  --notch-height: var(--zen-toolbar-height-with-bookmarks);  /* 刘海高度，跟随 Zen */
}
```

悬浮地址栏玻璃（`#urlbar[open] .urlbar-background`）：

| 想要的效果 | 改哪里 |
| --- | --- |
| 更通透 | 底色 `rgba(20, 20, 24, 0.42)` 的 alpha 调小（0.3 很玻璃） |
| 更磨砂 | `blur(32px)` → 20–40 |
| 颜色更鲜活 | `saturate(180%)` 调大 |
| 圆角 | `border-radius: 18px` |

## 变更记录

### 2026-12-12

- 修复紧凑模式下**悬浮地址栏两侧出现深色底板**：`#urlbar` 已是 popover，改由容器透明化处理（`height` 保持 `var(--notch-height)`，不再塌陷）。
- 修复**地址栏弹出 / 刘海出现时页面整体位移**：导航条改为 `position: absolute` 浮层，页面顶满窗口；Zen 的负 margin 补偿归零。
- 迁移「常驻 38px 留白」方案到浮层方案（留白版保留在文件末尾注释中，零遮挡需求可切换回去）。
- 统一**关闭按钮 hover 色块与刘海的圆角**：按钮盒拉伸铺满刘海，色块改由溢出伪元素绘制、由刘海 `overflow: clip` 裁切。
- 悬浮地址栏改为**高斯模糊玻璃**：移除 `#zen-urlbar-underlay` 不透明垫底，重写半透明底色 / 高光 / 内亮边 / 外投影，并补 `prefers-reduced-transparency` 回退。

## 致谢

样式基于 Zen Browser 自带样式与社区写法反复调整而成。`userChrome.css` 中部分规则（如滚动条、菜单、对话框透明化）来源已不可考，欢迎在 issue 里指出出处以便补全致谢。
