# 《金偶像崛起》中英切换与中文字体补丁

最早只是想给《金偶像崛起》换套中文字体。很喜欢原版章节名那种油墨深一块浅一块的感觉，想让中文版也尽量保留这股诡谲的复古味儿，翻信件、读剪报的时候能更入戏些。

玩的时候，我们常用 [Waiitch 的切换模组](https://github.com/Waiitch/godot-mods) 对照英文原文。换完字体才发现，开着答题板来回切语言，按一下键就得等上一会儿。后来光是为了让切换顺畅些，就反复改了好几版，干脆把这两个功能做进了同一个补丁。现在按一下 <kbd>Q</kbd> 看原文，再按一下就能切回来。

![第一章中文字体对比，左边只装简体中文汉化，右边加装本补丁](screenshots/chapter-before-after.png)

左边只装了 Phoebe_像素版的简体中文汉化，右边加装了本补丁。章名用汇文明朝，旁白用京华老宋。

## 安装

1. 先装好 [Phoebe_像素版的《金偶像崛起》简体中文补丁（Windows 版）](https://github.com/Phoebestar5/rise-of-the-golden-idol-zh-cn/releases/tag/v2026.10.04-r6)。已经装过就跳过这步。
2. 退出游戏，[下载字体与中英切换补丁](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/releases/download/v1.0.0/GoldenIdol-Bilingual-Fonts-v1.0.0.zip)。按 <kbd>Win</kbd> + <kbd>R</kbd>，粘贴下面的路径并回车，把压缩包里的 `GoldenIdolBilingual` 文件夹整个解压到这里。

   ```text
   %APPDATA%\The Rise of the Golden Idol\mods
   ```

3. 启动游戏，语言选「繁體中文」就能玩简体中文版了。游戏里按 <kbd>Q</kbd> 切换中英文。

## 场景展示

![七洋拍卖会日程](screenshots/auction.png)

「七洋拍卖会」几个字用了汇文明朝，下面密密排着的时间和拍品编号用了京华老宋。游戏里的信件、笔记也用京华老宋，答题时要拖动的词条换成了笔画更厚实的寒蝉活宋体 F。

挑字体时，我们把同一封信、同一块答题板换上好几套字，来回比着看。换完字，便签的最后一行跑到了纸外，笔记里的一条破折号还断成了两截。我们又对着英文原页，把字号、行距和换行反复调了几遍。

为了少让大家等那一下，补丁会缓存常用译文，按 Q 时只给当前看得见的文字换字体，其他页面等打开时再处理。答题板上已经填好的词也会跟着切换，按新语言的语序重新排列，方便对照着推敲。

## 常见问题

**为什么要选「繁體中文」？**

Phoebe_像素版的汉化用这个语言选项显示简体中文。这里用的是作者在 2026 年 10 月 4 日发布的第六次修订版（R6）。本补丁不带译文。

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

目前只在 Windows Steam 版（`cb73f49df6`）上测试过，没逐案跑完所有 DLC。画在插图里的字不会跟着换。遇到缺字、文字重叠或切换后没刷新的地方，欢迎[发张截图](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/issues)，带上章节和场景名就好。

**怎么卸载？**

退出游戏，把 `GoldenIdolBilingual` 文件夹移出 `mods` 即可。简体中文汉化和存档都会保留。

## 原作与致谢

- 简体中文汉化 · Phoebe_像素版 — [Phoebestar5/rise-of-the-golden-idol-zh-cn](https://github.com/Phoebestar5/rise-of-the-golden-idol-zh-cn)
- 游戏内切换语言原模组 · Waiitch — [Waiitch/godot-mods](https://github.com/Waiitch/godot-mods)
- 字体 · [特里王的京华老宋、汇文明朝](licenses/Notices.md) · [寒蝉活宋体 F](licenses/Chill-LICENSE.txt) · [Noto Serif SC](licenses/notoserifsc-OFL.txt)

感谢汉化、模组和字体作者。本补丁由玩家制作，游戏画面及译文归各自的权利人所有。
