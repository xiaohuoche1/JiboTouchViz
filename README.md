# 季伯触影（JiboTouchViz）

把每一次点按和滑动都画在屏幕上：手指按下时出现一个填充色 + 描边的「触点」，抬手时扩散淡出，还能叠加跟踪尾迹、笔刷轨迹、变形与自定义图片（Emoji）效果。

- 包名：`com.jiboteng.touchviz`
- 显示名 / 设置项名称：季伯触影
- 作者 / 维护者：winaviation-tweaks—季伯腾
- 版本：4.3.4（基于 [Touch-Viz](https://github.com/Lessica/Touch-Viz) 4.3 二次开发）
- 适配：iOS 15.0–17.3.1，rootless（无根）与 roothide（隐根）双引擎

## 这次改了什么

| 项目 | 原版 Touch-Viz | 季伯触影 |
| --- | --- | --- |
| 包名 | com.82flex.touchvis | com.jiboteng.touchviz |
| 偏好域 | com.82flex.touchviz | com.jiboteng.touchviz |
| 通知名 | com.82flex.touchviz.reload-prefs | com.jiboteng.touchviz.reload-prefs |
| 设置包 | TVZPrefs.bundle | JiboTouchVizPrefs.bundle |
| 控制中心模块 | com.82flex.cctouchviz | com.jiboteng.cctouchviz |
| 图片缓存目录 | /var/mobile/Library/Touch-Viz | /var/mobile/Library/JiboTouchViz |
| 设置页 | 英文 + 少量汉化条目 | 全中文，品牌渐变头卡、分区图标、实时触摸预览 |
| 主题色 | #EB3B5A | #FF3B6B → #7B59FF 渐变 |

触摸渲染逻辑（SpringBoard 注入、LNTouchVisualizer 绘制、控制中心开关、录屏联动）与原版一致，只做了品牌与界面层改造。

## 与原版共存的注意

原版 Touch-Viz 与本插件都会 `method_exchangeImplementations` 交换 `-[UIWindow sendEvent:]`，**两者同时安装会让交换后的实现互相指向自己，造成 `__jtv_vis_sendEvent:` 无限自调用、SpringBoard 栈溢出反复注销**。

- 本包已声明 `Conflicts: com.82flex.touchvis`，包管理器会在安装时先卸载原版；
- dylib 加载阶段还会检测原版是否注入，命中则整体停用并打日志，避免手动强装后崩溃。

## 触摸形状（4.3.4 起）

设置页新增「触摸形状」分区，五选一，全部为 CoreGraphics 矢量绘制、不依赖图片资源：

| 编号 | 形状 | 说明 |
|---|---|---|
| 0 | 圆形 | 原有圆角形状（跟随圆角半径设置） |
| 1 | 双层环 | 外环 + 内环，环带用填充色，双圈描边 |
| 2 | 手型 | 五指手轮廓，指节分明 |
| 3 | 五角星 | 十点星形路径 |
| 4 | 吉祥物 | 圆脸 + 挖空双眼 + 微笑 + 双触须发光小球 |

跟踪涟漪（笔刷/跟踪特效的拖尾）固定为圆环，避免异形拖影。

## 视觉主题（4.3.3 起）

主题整体换为「极光青」：主色电光青 `#00D1FF`、渐变收尾荧光翠 `#17E6A8`、点缀暖金沙 `#FFC15C`，设置页顶部品牌卡改为深墨玻璃底 + 双极光光晕 + 青蓝描边，开关与图标统一走主色；默认触摸配色也随之改为青蓝。应用图标、控制中心图标与图片特效示例图全部重绘为同一套青翠视觉。

## 设置页

- 顶部品牌卡：显示版本、启用状态与特效状态
- 触摸预览：随填充大小、颜色、圆角、不透明度实时变化
- 通用：启用、仅录屏显示
- 触摸颜色 / 不透明度 / 填充大小 / 边框粗细 / 圆角半径 / 动画时长 / 抬起缩放
- 触摸特效：跟踪、笔刷、变形、图片（Emoji / 自选图片）
- 重置与关于

## 构建

出包统一走 GitHub Actions（`.github/workflows/build.yml`），矩阵编译 rootless / roothide 两个引擎，产物：

```
JiboTouchViz-4.3.4-test-rootless.deb
JiboTouchViz-4.3.4-test-roothide.deb
```

工作流步骤：Xcode 16.4 → roothide/theos（固定 commit）→ iPhoneOS16.5 SDK → `make package FINALPACKAGE=1` → 重命名并上传 artifact + SHA256SUMS。

本地如需自测（可选，需要 Xcode 16 + Theos）：

```sh
source devkit/rootless.sh
make clean package FINALPACKAGE=1

source devkit/roothide.sh
make clean package FINALPACKAGE=1
```

## 致谢

- @LeoNatan：[LNTouchVisualizer](https://github.com/LeoNatan/LNTouchVisualizer)（MIT）
- Ivan Izyumkin：[MCEmojiPicker](https://github.com/izyumkin/MCEmojiPicker)（MIT）
- Lessica：[Touch-Viz](https://github.com/Lessica/Touch-Viz)（MIT）
