# Flow Sync

在 [Tern](https://github.com/stencil-hq/tern) 侧边栏标出**任务已完成、但尚未查看**的标签页。适合同时运行多个任务时，快速找到需要回去查看结果的标签页。

<img src="./screenshot.png" alt="Tern 侧边栏演示：构建通过的标签页以绿色高亮，等待确认的标签页保留原样" width="212">

## 安装

需要 Tern 和 Git。不需要 OMP、Python 或额外账号。

```sh
tern plugin install https://github.com/Caph-dev/tern-flow-sync.git
```

插件直接作用于侧边栏，不需要添加状态栏组件。用 `tern plugin list` 确认 **Flow Sync** 已就绪。

## 使用效果

在一个标签页启动任务，切换到另一个标签页。任务结束后，如果 Tern 为原标签页保留了未读完成提醒，插件会在副标题前加上「已完成 · 」，并用主题的成功色突出显示。查看结果、提醒消失后，标签页恢复原样。

插件只处理当前会话，不覆盖运行中、等待输入、失败或响铃等已有状态。它不发送系统通知，也不负责运行中图标的旋转动画。

## 兼容性与更新

插件依赖 Tern 侧边栏的标签页结构和主题颜色变量。如果已加载但看不到效果，请先确认使用的是侧边栏标签布局，并且任务结束时确实产生了未读提醒。Tern 更改侧边栏结构后可能需要更新插件。

```sh
tern plugin install https://github.com/Caph-dev/tern-flow-sync.git --force
```

[查看其他 Tern 插件](https://github.com/Caph-dev/tern-plugins)
