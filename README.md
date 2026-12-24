# 金偶像崛起 · 双语切换与中文字体

**The Rise of the Golden Idol**　｜　Windows · Steam · R6 汉化

按一次 <kbd>Q</kbd> 看英文原文，再按一次回到中文。读信、翻笔记、核对名字时，都可以留在当前页面。

[下载 v1.0.0 补丁](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/releases/download/v1.0.0/GoldenIdol-Bilingual-Fonts-v1.0.0.zip)　·　[安装方法](#安装)　·　[更多场景](#场景展示)

![第一章，同一段中文，左边仅安装 R6，右边加装字体补丁](screenshots/chapter-before-after.png)

左边是 R6 汉化的思源黑体，右边是加装补丁后的同一章。标题换成了**汇文明朝**，字边带有铅印的墨痕。上下两段小字用**京华老宋**，保留细横和清楚的字脚。

## 安装

1. 准备好 Windows Steam 版游戏及 R6 汉化。补丁使用 R6 的 `zh_TW` 语言槽显示简体中文，不包含汉化文本。
2. 退出游戏。按 <kbd>Win</kbd> + <kbd>R</kbd>，打开 `%APPDATA%\The Rise of the Golden Idol\mods`。如果没有 `mods` 文件夹，先创建它。
3. 如果装过独立版 `IdolType`、`LocaleRefresh` 或旧快捷键模组，请先移到 `mods` 外备份。旧快捷键模组常放在 `1` 目录，请先核对其中的 README 和 config.txt。
4. 从 [Releases](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/releases/latest) 下载文件名带版本号的补丁 ZIP。解压一次，将整个 `GoldenIdolBilingual` 文件夹放入 `mods`，保留里面的 `mod.zip`。
5. 启动游戏，在英文或 R6 中文界面轻按 <kbd>Q</kbd>。切换只对本次游戏生效，输入框内和长按连发时不会触发。

```text
mods/
└── GoldenIdolBilingual/
    ├── mod.cfg
    └── mod.zip
```

卸载时退出游戏，移走 `GoldenIdolBilingual` 文件夹即可。无需安装系统字体，补丁不改写游戏包和存档。

## 场景展示

以下图片由游戏引擎在独立测试窗口加载原场景后截取。章节首图对照补丁前后，下面展示启用补丁后的效果。点击图片可以查看原尺寸。

### 影院海报

大标题保留粗糙的印刷边缘，放映机下方的说明采用常规字重，分行居中。

![汇文明朝海报标题和京华老宋说明](screenshots/poster-zh_TW.png)


<details>
<summary>展开报纸、笔记、信件与布告栏（含前两章线索）</summary>

### 报纸

粗体标题使用寒蝉活宋体 F，正文用京华老宋。窄栏遇到连续中文会自动折行。

![报纸标题和正文](screenshots/press-zh_TW.png)


### 调查笔记与私人信件

笔记里的地址、下划线和双破折号需要一眼辨认。长信则给双栏正文留出行距，让目光容易找到下一行。

![调查笔记](screenshots/notes-zh_TW.png)

![私人信件](screenshots/letter-zh_TW.png)


### 布告栏

同页同级文字按原字号排版，保留便签、名单和海报在英文页面上的大小关系。

![旋转便签与布告栏](screenshots/board-zh_TW.png)


</details>

## 按 Q 切换

![同一章节的英文和中文](screenshots/chapter.png)

英文标题和正文优先使用本机游戏里的原字形。切换时同步刷新章节、收集进度、词条和答题状态。答题板复用已填槽位，按译文调整顺序。遇到无法匹配的槽位会保留原段落。

[英文信件](screenshots/letter-en.png) · [英文笔记](screenshots/notes-en.png) · [英文报纸](screenshots/press-en.png) · [英文海报](screenshots/poster-en.png) · [英文布告栏](screenshots/board-en.png)

## 兼容性与反馈

验证环境为 Windows Steam 版 `cb73f49df6`、R6 汉化和 Godot 4.3。已用隔离场景检查第一章和上述五个页面。尚未逐案验证全部谜题与 DLC。直接画进插图的文字不会改变。游戏更新后若原字体数据不匹配，英文沿用当前游戏字体。

按键无反应时请先检查目录是否多套了一层、是否同时启用了旧快捷键模组，以及当前语言是否为英文或中文。遇到文字重叠或切换残留，欢迎在 [Issues](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/issues) 附上章节、场景、分辨率及切换前后的截图。

## 字体与致谢

感谢 R6 汉化团队、原快捷键模组作者及字体作者。补丁独立处理 Q 键，不包含旧模组、游戏本体或 R6 安装包。截图中的美术和文本归各自权利人所有。本项目为非官方玩家补丁。

- [特里王的京华老宋与汇文明朝](licenses/Notices.md)用于正文、信件和展示标题。字库保持原样。
- [寒蝉活宋体 F](licenses/Chill-LICENSE.txt)用于词条、判定和粗体强调。
- [Noto Serif SC](licenses/notoserifsc-OFL.txt)用于补充缺字。

脚本与翻译键索引在 [src](src)。需要改脚本时，保留发布包内的 `idol_faces/` 目录，用同名文件替换 `mod.zip` 根目录中的两个脚本和 `lr_keys.txt`。外层目录保留 `mod.cfg`。GitHub 自动生成的源码压缩包不含字体。
