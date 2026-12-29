# 海浪之歌 Android 入口

2026-12-29 开工。Flutter 30660da，含题头修复，Vue 2e66c8e，正式舞台 v40。核对总工程 Docs 3e25afd 的 principles/开发范式.md、protocol/README.md、status/README.md，前端游戏运行架构、开发进度、海浪之歌专项及 bar.runtime。复用主站侧栏、MethodChannel 和线上 /#/bar。用户确认横屏进入、一次返回主页。验收手机抽屉、其他站点隔离、退出到时间线、调试包构建和线上入口。范围限 Android，保留网页自身的登录状态，不传 Flutter 饼干。

## 2026-12-30 验证记录

Android 主站手机抽屉与宽屏侧栏共用「04 海浪之歌」。通过 islander/game 的 openSongBar 调用非导出的 SongBarActivity。仅访问固定正式入口 https://islander.top/#/bar，主框架导航限本站，页面启用 JavaScript、DOM 存储与硬件加速。独立页面使用 sensorLandscape，系统返回结束页面，网页跳到 #/plate/ 时也结束页面。收到成功结果后 Flutter 回 /plate/0。失败留在原页，主文档请求失败可重试。回退可移除入口、通道和 Activity，不涉及游戏存档或协议变更，无需更新游戏进度。未来网页更新沿用此入口。

flutter test --no-pub test/forum_song_bar_test.dart test/forum_drawer_gesture_test.dart test/forum_scroll_rendering_test.dart 共 22 项通过，含模拟通道成功和失败、X 岛隐藏、抽屉与题头恢复。静态检查通过。Java 17 构建 ARM64 debug 0.0.9+10，aapt 核验方向值 6、非导出、硬件加速，apksigner 验签通过。未接手机，无本地模拟器，设备方向切换、系统返回、硬件帧率、异常网络和身份未实测，未发布。与正式版分包。

横屏 Chromium 720 × 360 单独复测，确认线上 v40 舞台 db448ef398125822 加载完成，已目检吧台和视角控件，截图 build/song-bar-browser.png。另一次 844 × 390 验证网页菜单返回实际到 #/plate/0/page/1，符合原生监听路径。浏览器复测不代表 Android WebView 实测。

## 2026-12-30 正式发布

开工基线 v0.0.9（30660da），拟发布 0.0.10+11。范围含上面两轮论坛题头、游戏入口及测试。复用 scripts/build_android.sh、外部正式签名及三架构 GitHub Release。核对签名、包名、版本、测试、校验清单及远端产物。

正式构建完成。全量 flutter test 224 项通过，外站读取和表单两项联网测试按默认配置跳过，flutter analyze 无问题。三个 APK 均通过 apksigner 和 SHA256SUMS 校验，证书指纹与 v0.0.9 一致，aapt 核验正式包名、API 24、版本码 2011／1011／4011 和横屏配置，包内确认 Dart 与 Android 两侧的 openSongBar。无设备安装验证。发布产物与校验清单见 [v0.0.10](https://github.com/A-islander/islander-flutter/releases/tag/v0.0.10)。
