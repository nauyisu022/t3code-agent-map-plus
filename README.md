# Agent Map Plus — Custom Frontend for T3 Code

基于 [tzachbon/t3code-custom-frontends](https://github.com/tzachbon/t3code-custom-frontends)（Agent Map）与 [pingdotgg/t3code](https://github.com/pingdotgg/t3code) 的个人增强版 T3 Code 自定义前端，采用**分层 TS/TSX 源码补丁**维护，支持本地编译和 GitHub Actions 自动发版。

## 补丁结构

- [patches/01-upstream-agent-map.patch](patches/01-upstream-agent-map.patch)：上游 `@tzachbon/agent-map` 补丁（已变基适配 `v0.1.19-nightly.20261230.7005`，便于后续直接替换升级）。
- [patches/02-enhancements.patch](patches/02-enhancements.patch)：全部个人增强的干净 TS/TSX/CSS diff：
  1. **去掉顶部 `unofficial` 标识**（`SidebarChrome.tsx`、`standalone-page.tsx`）。
  2. **支线对话「搞定」自动关闭右侧面板标签**（`useThreadActions.ts`）：在左侧或右侧对支线对话点搞定后，自动关掉右侧对应的面板标签；若是最后一个标签则自动收起面板。
  3. **右侧支线对话顶栏增强**（`SideThreadPane.tsx`）：在「Add to chat」与「删除」之间新增 **复制链接** 与 **搞定（✓）** 快捷按钮。
  4. **侧边栏统一四层视觉层级（纯 `rem` 缩放）**（`SidebarProjectFolderHeader.tsx`、`SidebarThreadGroup.tsx`、`SidebarThreadRow.tsx`、`SidebarNestedSubagents.tsx`、`index.css`）：
     - **项目（L1）**：`0.875rem` 半粗体 + 项目图标 + 右侧折叠箭头，仅在相邻项目间绘制顶部分隔线；
     - **分组（L2）**：淡色圆角容器卡片（`.am-group-card-head` / `.am-group-card-row`）+ `0.75rem` 紧凑头部 + 默认 `LayersIcon` 叠层图标，补齐项目内分组的键盘树导航父节点关系；
     - **主会话（L3）**：分组内外统一为 `0.875rem` / `h-8` 与一致字重（仅当前选中项加粗），折叠态行尾显示未搞定子项计数徽标（`.am-collapsed-count`），「再显示 N 个」按钮对齐箭头与标题列；
     - **子会话（L4）**：唯一使用 `1px` 竖向树引导线（`.am-tree`，精确对齐各层父级箭头中心）；支线对话 `0.8125rem` + 柔和强调色图标 + 行尾相对时间（悬停切换搞定），区分右侧激活标签（`.am-beside`）与后台标签（`.am-beside-bg`）；子 Agent `0.75rem` 弱化色，与支线间加细分隔线。
  5. **左侧支线/子 Agent 右键菜单**（`SidebarNestedSubagents.tsx`）：支持 **复制链接**、**在主视图中打开**、**搞定/取消搞定**、**折叠其他对话**（完整保留多层祖先链路）、**删除…**（带确认弹窗并同步关闭右侧面板）。
  6. **项目文件夹内嵌套会话分组**（`Sidebar.tsx`、`SidebarThreadGroup.tsx`、`SidebarThreadRow.tsx`、`index.css`）：同时开启「按项目文件夹显示（`boringSidebarEnabled`）」与「会话分组（`threadGroupsEnabled`）」时，在每个项目文件夹内部按分组折叠/着色渲染，并完整遵循设置中的 `boringSidebarMultilineRows` 单/多行配置。
  7. **全局固定状态条与项目级任务计数**（`SidebarChrome.tsx`、`SidebarProjectFolderHeader.tsx`、`Sidebar.tsx`）：搜索栏下方固定显示全局 `工作中 N`（如有待确认任务同步显示 `待确认 M`，点击可循环跳转至活跃任务）与总活跃条目数；每个项目头右侧常驻显示该项目总条目数，并在有任务运行时显示 `● N` 脉冲计数胶囊；主会话行仅保留旋转状态图标，隐藏冗余的「工作中」文字。
  8. **独立窗口支持侧聊**（`ChatView.tsx`、`sideChatPane.ts`、`SidebarNestedSubagents.tsx`）：移除独立窗口内禁用与隐藏右侧支线对话面板的限制，在独立窗口中可正常发起、查看与切换支线对话；从主侧边栏点击已弹出主会话下的支线对话时，自动打开并聚焦对应独立窗口。
  9. **多项目自由组合独立工作区窗口（持久化 + 预设）**（`threadPopoutStore.ts`、`threadPopoutActions.ts`、`ThreadPopoutHost.tsx`、`ProjectPopoutWindow.tsx`、`useThreadRouteTarget.ts`、`useShownThreadRouteTarget.ts`、`DialogWindow.tsx`、`Sidebar.tsx`、`SidebarChrome.tsx`）：支持同时打开多个独立工作区窗口，直接复用主窗口的 `SidebarProvider` + `ThreadSidebar` + `SidebarRail` + `SidebarInset`（布局、四层层级与树线 100% 一致，且每个窗口的展开/收起状态互相独立）。支持双击重命名独立窗口、刷新/重启自动恢复上次打开的工作区窗口及会话，并支持通过顶栏书签保存/更新「工作区预设」，在主侧边栏状态条的独立窗口菜单中一键打开、切换或删除预设。
  10. **Markdown 表格行内代码防拆词优化**（`index.css`）：避免表格内行内 `<code>` 在中文标点后被截断拆行或产生孤立括号。
  11. **分支与 Worktree 检出状态标识**（`SidebarNestedSubagents.tsx`、`SidebarThreadRow.tsx`、`SideThreadPane.tsx`、`index.css`）：主会话（单行模式与多行外观设置）与右侧支线/子 Agent 顶栏显示当前分支或 Worktree 检出标签，侧边栏子会话在与父会话所处分支/Worktree 不同时内联展示差异徽标并在悬停提示完整检出路径；同步修复项目文件夹头部 `+` 按钮垂直居中偏移（`SidebarProjectFolderHeader.tsx`）。
  12. **主/副窗口独立缩放**（`appearanceFonts.ts`、`threadPopoutStore.ts`、`ThreadPopoutHost.tsx`、`ProjectPopoutWindow.tsx`、`SidebarChrome.tsx`、`Sidebar.tsx`）：按当前焦点窗口分流 Electron 的 `⌘+`/`⌘-`/`⌘0`（仅缩放当前聚焦的主窗口或独立窗口，其余窗口自动反向抵消保持原比例），按窗口组合持久化至 `localStorage`，同时支持独立窗口内 `⌘⌥+`/`⌘⌥-`/`⌘⌥0` 快捷键与侧边栏状态条内置缩放控件（50%–200%）。

## 本地构建与安装

前置要求：Node.js 22+、`pnpm`、`git`。

```bash
# 构建并生成 dist/agent-map-plus.tar.gz（同时输出 SHA-256）
./scripts/build.sh --tag v0.1.19-nightly.20261230.7005

# 构建并直接安装到 ~/.t3-extensions/active
./scripts/build.sh --tag v0.1.19-nightly.20261230.7005 --install
```

首次使用时在 T3 Code 中执行：
**View → Use Custom Frontend…** → 粘贴 `~/.t3-extensions/active` → 点击 **Trust and Use**。

随时可在菜单 **View → Restore Bundled Frontend** 切回官方内置界面。

## 推送到 GitHub 并自动发布（供 `npx t3extensions install` 使用）

1. 在 GitHub 创建新仓库并推送本仓库：
   ```bash
   git remote add origin https://github.com/<你的用户名>/<你的仓库名>.git
   git push -u origin main
   ```
2. 打版本标签触发 GitHub Actions（`.github/workflows/release.yml`）自动编译并发布 Release：
   ```bash
   git tag agent-map-plus-0.1.18-1
   git push origin agent-map-plus-0.1.18-1
   ```
3. 把 Release 页面输出的 `agent-map-plus.tar.gz` 链接与 SHA-256 填入 [t3/agent-map-plus.json](t3/agent-map-plus.json) 并提交推送；之后你和他人都可以一键安装：
   ```bash
   npx t3extensions install https://raw.githubusercontent.com/<你的用户名>/<你的仓库名>/main/t3/agent-map-plus.json
   ```

## T3 Code 升级后如何同步

1. 当上游 `tzachbon/t3code-custom-frontends` 更新到新版本（例如 `v0.1.19`）时，用新版补丁替换 `patches/01-upstream-agent-map.patch`；
2. 运行 `./scripts/build.sh --tag v0.1.19 --keep-work` 测试 `patches/02-enhancements.patch` 是否干净应用（如有小冲突在 `.build/t3code` 中解决后重新 `git diff > patches/02-enhancements.patch`）；
3. 提交并打新 tag 发布。

## License

[MIT](LICENSE)。原始代码版权归 T3 Tools Inc. 与 Zach (@tzachbon) 所有。
