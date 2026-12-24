# 《金偶像崛起》中英切换与中文字体补丁

玩《金偶像崛起》时，我总觉得那些旧报纸和信件上的字，跟游戏诡谲复古的画风特别搭。就想试试，换成中文能不能也有这个味儿。

挑了几套字体放进游戏里对比，最先定下来的是章名用的汇文明朝。尤其喜欢这个「诅咒」。

![第一章中文字体对比，左边只装简体中文汉化，右边加装本补丁](screenshots/chapter-before-after.png)

左边是民间大佬汉化，右边加了字体补丁。

最开始用的是 [Waiitch 的中英切换模组](https://github.com/Waiitch/godot-mods)，换上新字体后，来回切换稍微有点卡，就做了些针对性的优化。现在读到哪句想看看原文，按一下 <kbd>Q</kbd> 就行，再按一下切回来。

## 安装

1. 先装好 [民间大佬汉化（Windows 版）](https://github.com/Phoebestar5/rise-of-the-golden-idol-zh-cn/releases/tag/v2026.10.04-r6)。已经装过就跳过这步。
2. 退出游戏，[下载字体与中英切换补丁](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/releases/download/v1.0.0/GoldenIdol-Bilingual-Fonts-v1.0.0.zip)。按 <kbd>Win</kbd> + <kbd>R</kbd>，粘贴下面的路径并回车，把压缩包里的 `GoldenIdolBilingual` 文件夹整个解压到这里。

   ```text
   %APPDATA%\The Rise of the Golden Idol\mods
   ```

3. 启动游戏，语言选「繁體中文」就能玩简体中文版了。游戏里按 <kbd>Q</kbd> 切换中英文。

## 场景展示

![七洋拍卖会日程](screenshots/auction.png)

像这张拍卖会日程，标题可以印得粗一点，底下那一串时间和拍品编号就得看得清、分得开。正文选了京华老宋，信件和笔记也用这套字。答题板上能拖动的词条用的是稍粗的寒蝉活宋体 F。

换完字体，又对着英文版调了字号、行距和换行。答题填到一半也能切换语言，已经填好的词会跟着调整语序，方便两边对着看。

## 常见问题

**为什么要选「繁體中文」？**

民间大佬汉化借用了「繁體中文」这个选项，选中后显示的就是简体中文。字体补丁本身不带译文。

**还要装原来的中英切换模组吗？**

不用。如果装过 Waiitch 的切换模组，先把它移到 `mods` 外面，免得按一次 Q 切两次。旧版通常放在 `mods\1`，移之前看一下里面的 README，别挪错了。之前分开装的 `IdolType` 和 `LocaleRefresh` 也可以一起移走。

**找不到 mods 文件夹，或者装完没反应？**

打开 `%APPDATA%\The Rise of the Golden Idol`，没有 `mods` 就新建一个。装好后目录应该是这样，里面的 `mod.zip` 留着，不用再解压，也不用往系统里装字体。

```text
mods/
└── GoldenIdolBilingual/
    ├── mod.cfg
    └── mod.zip
```

**能用在哪个版本？**

目前只在 Windows Steam 版（`cb73f49df6`）搭配民间大佬汉化第六次修订版（R6）测试过，没逐案跑完所有 DLC。画在插图里的字不会跟着换。遇到缺字、文字重叠或切换后没刷新的地方，欢迎[发张截图](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/issues)，带上章节和场景名就好。

**怎么卸载？**

退出游戏，把 `GoldenIdolBilingual` 文件夹移出 `mods` 即可。汉化和存档都会保留。

## 原作与致谢

- 简体中文汉化 · Phoebe_像素版 — [Phoebestar5/rise-of-the-golden-idol-zh-cn](https://github.com/Phoebestar5/rise-of-the-golden-idol-zh-cn)
- 游戏内切换语言原模组 · Waiitch — [Waiitch/godot-mods](https://github.com/Waiitch/godot-mods)
- 字体 · [特里王的京华老宋、汇文明朝](licenses/Notices.md) · [寒蝉活宋体 F](licenses/Chill-LICENSE.txt) · [Noto Serif SC](licenses/notoserifsc-OFL.txt)

感谢汉化、模组和字体作者。本补丁由玩家制作，游戏画面及译文归各自的权利人所有。
