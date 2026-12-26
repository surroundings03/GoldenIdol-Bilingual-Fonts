# 《金偶像崛起》中英切换与中文字体补丁

最早只是想给《金偶像崛起》换套中文字体。很喜欢原版章节名那种油墨深一块浅一块的感觉，想让中文版也尽量保留这股诡谲的复古味儿，翻信件、读剪报的时候能更入戏些。

玩的时候，我们常用 [Waiitch 的切换模组](https://github.com/Waiitch/godot-mods) 对照英文原文。换上新字体后，来回切换时稍微有点卡，就针对字体刷新做了些优化，把这两个功能放进了同一个补丁。现在按一下 <kbd>Q</kbd> 看原文，再按一下就能切回来。

![第一章中文字体对比，左边只装简体中文汉化，右边加装本补丁](screenshots/chapter-before-after.png)

左边只装了 Phoebe_像素版的简体中文汉化，右边加装了本补丁。章名用汇文明朝，旁白用京华老宋。

## 安装

1. 先装好 [Phoebe_像素版的《金偶像崛起》简体中文补丁（Windows 版）](https://github.com/Phoebestar5/rise-of-the-golden-idol-zh-cn/releases/tag/v2026.10.04-r6)。已经装过就跳过这步。
2. 退出游戏，[下载补丁 ZIP](https://github.com/surroundings03/GoldenIdol-Bilingual-Fonts/releases/download/v1.0.4/GoldenIdol-Bilingual-Fonts-v1.0.4.zip)，完整解压到任意临时文件夹，双击 `install.cmd`。以后更新也只需重复这一步。
3. 启动游戏，语言选「繁體中文」就能玩简体中文版了。游戏里按 <kbd>Q</kbd> 切换中英文。

## 场景展示

![七洋拍卖会日程](screenshots/auction.png)

「七洋拍卖会」这几个字用的是汇文明朝。我们很喜欢它印在旧纸上的感觉，不过下面那一长串时间和拍品编号，还是京华老宋读起来更清楚。

### 字体是怎么挑的

挑字的时候，我们把同一封信、同一块答题板换上好几套字体，放回游戏里来回看。信件和笔记一读就是好几段，最后跟上面那张日程一样，选了京华老宋。答题板上要拖来拖去的词条，则用了笔画更厚实的寒蝉活宋体 F。填进句子里以后，一眼就能分清哪些字是题目里的，哪些是自己填的。

换完字才发现，一张小便签也挺费工夫。英文版里，便签和旁边的告示用的是同一号字，换成中文，便签上的字却大了一圈，有时最后一行还跑到了纸外。我们就对着英文原页，把同页同字号的正文统一起来，原文加粗的地方也跟着加粗，再按纸面能放下的行数调整行距。

还有些小地方，读到那里才会注意。比如笔记里的一条破折号，前一半留在行尾，后一半跑到了下一行。现在会尽量让「——」完整显示，门牌号和日期也尽量不拆开。笔记里的等号也借用了原版英文字体的字形，免得挨着汉字「一」时看花了眼。

### 装上补丁前后

![警察局招牌，左侧仅安装汉化，右侧加装字体补丁](screenshots/station.png)

![便签的字体和换行，上方仅安装汉化，下方加装字体补丁](screenshots/note.png)

<details>
<summary>查看章节菜单和登记表对比（含关卡名和人物信息）</summary>

![章节菜单，上方仅安装汉化，下方加装字体补丁](screenshots/menu.png)

![登记表中的日期和姓名，左侧仅安装汉化，右侧加装字体补丁](screenshots/register.png)

</details>

### 填到一半，也能按 Q 看原文

中英文的语序经常对不上。同一个空，中文里可能在句首，英文里却排到了句尾。切换时，补丁会先按编号把两边的空一一对上，再按新语言的语序重新排好。你填进去的词也跟着走。遇到两边对不上的情况，就保留那一段原来的样子，免得把答案挪错。

切换时，收集进度和答题结果也会跟着换语言。就连章节开头那段一个字一个字冒出来的旁白，打到一半按 Q，也会从大致相同的进度接着往下显示。

为了让来回切换更顺畅，我们把需要查找的译文按章节整理了一遍，常用译文和题目的填空顺序也会缓存下来。按 Q 时只给眼前看得见的文字换字体，其他页面等打开时再处理。

## 常见问题

**为什么要选「繁體中文」？**

Phoebe_像素版的汉化用这个语言选项显示简体中文。这里用的是作者在 2026 年 10 月 4 日发布的第六次修订版（R6）。本补丁不带译文。

**更新前要删掉旧版吗？**

不用。安装程序会把旧版合包、分开安装的 `IdolType` 和 `LocaleRefresh`，以及能识别的 `mods\1` 里的 Waiitch 切换模组，移到 `%APPDATA%\The Rise of the Golden Idol\GoldenIdolBilingual-backups`。同一版本重复安装不会再备份相同的合包。改过目录名的旧模组请手动移出 `mods`，避免重复切换。

想回退时，退出游戏，把当前 `GoldenIdolBilingual` 移出 `mods`，再把对应备份里的模组文件夹移回去。

**可以手动安装吗？**

可以。退出游戏，移出旧版字体和切换模组，把解压出来的 `GoldenIdolBilingual` 文件夹整个放进 `%APPDATA%\The Rise of the Golden Idol\mods`。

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

GPT-6.3 Astra 参与了补丁开发、中文排版调试、双语切换测试和说明文案整理。

感谢汉化、模组和字体作者。本补丁由玩家制作，游戏画面及译文归各自的权利人所有。
