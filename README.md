# Max Payne 1 / Max Payne 2 Cheat Engine 修改器

Steam 版《Max Payne》（appid 12140，32 位 `maxpayne.exe` v1.05 Build 171）与《Max Payne 2: The Fall of Max Payne》（appid 12150，32 位 `maxpayne2.exe` Build 98，`x_gameobjectsmfc.dll`）的 Cheat Engine 7.6 修改表。

两作各一张表，全部基于跨重启稳定的静态基址（静态槽 → 玩家对象 → 武器库 → 弹药池数组），不注入代码、不改 exe；读完档、换关卡后记录自动重走指针链。

> 仅用于单人离线游戏与学习交流，请自备正版游戏。本仓库不包含游戏本体或任何游戏资源文件。本项目与 Rockstar Games / Remedy Entertainment 等权利人无关联。

## 仓库内容

| 路径 | 内容 |
| --- | --- |
| `cheat-table/max-payne-1/Max Payne 修改器.CT` | Max Payne 1 修改表 **v1.1**（41 条记录，CE 7.6 表版本 46） |
| `cheat-table/max-payne-1/使用说明.md` | MP1 说明：基址链、弹药池索引、武器持有 map 与解锁脚本、验证记录、已知局限 |
| `cheat-table/max-payne-1/启动游戏并加载修改器.bat` | Windows 启动脚本：Steam `-applaunch 12140 -developer` 启动，再开 CE 加载同目录 `.CT` |
| `cheat-table/max-payne-2/Max Payne 2 修改器.CT` | Max Payne 2 修改表 **v1.0**（35 条记录） |
| `cheat-table/max-payne-2/使用说明.md` | MP2 说明：静态槽、`X_WeaponInventory` 索引、验证记录、已知局限 |
| `cheat-table/max-payne-2/启动游戏并加载修改器.bat` | 同上（appid 12150） |

> 两个 `.bat` 里的 Steam、游戏目录（`G:\SteamLibrary\...`）与 CE 路径是作者本机的示例路径，使用前按自己的安装位置改。

## 功能对照

| 功能 | Max Payne 1（v1.1） | Max Payne 2（v1.0） |
| --- | --- | --- |
| 无限生命 | ★ 一键：无限生命（回满并锁定）——读上限基数写满并冻结 | ★ 一键：无限生命（满血 250 并锁定） |
| 无限弹药 | ★ 一键：无限弹药（全部弹药池 ∞ 标志）——12 个武器池 `+0x0C` 写 1 | ★ 一键：无限弹药（全部武器 ∞ 标志）——12 把武器 `inv+0x0C` 写 1 |
| 无限止痛药 | ★ 一键：无限止痛药（锁定 8 颗） | ★ 一键：无限止痛药（锁定 8 颗） |
| 解锁全武器 | ★ 一键：解锁全武器（写 owned 持有标志）——`setOwned(pool, id, 1)`，ID 1..15 | 无：本作没有「已解锁」flag，只有 2 个武器槽，发武器走游戏控制台（`-developer` 下 `getallweapons` 等） |
| 玩家状态记录 | 9 条：玩家对象指针、生命值、生命上限基数、止痛药、当前武器 ID、子弹时间槽、子弹时间激活、immortal、invulnerable | 4 条：玩家对象指针、生命值、生命上限、止痛药数量 |
| 备用弹药 pocket | 12 条（pool#1..#12），可改可冻结 | 12 条（inv#1..#10、#13、#14），可改可冻结 |
| ∞ 标志 | 12 条（pool#1..#12），勾选 = 持续写 1 | 12 条，勾选 = 持续写 1 |

### Max Payne 1 核心地址（详见 `cheat-table/max-payne-1/使用说明.md`）

```
slot = maxpayne.exe+0x4A6400（theApp 静态对象 +0xC8 的 ModeSwitch 指针槽）
[slot] → +0x80 游戏模式 → +0x1080 玩家包装对象 → +0x8 X_Character*
X_Character: +0x2B3 float health、+0x2A9 当前武器 ID、+0x398 X_WeaponArsenal*、+0x454 immortal、+0x456 invulnerable
X_WeaponArsenal: +0x10 弹药池数组（14 池，步长 0x1E，下标=InventoryID）
弹药池: +0x00 pocket、+0x04 装填余量、+0x08 上限、+0x0C ∞ 标志、+0x11 内嵌 std::map<WeaponID,u8> owned（武器持有）
getPool 0x729ED0 / isOwned 0x748310 / setOwned 0x748370 / canSelectWeapon 0x729DA0
```

- **解锁全武器**用 CE Lua `executeMethod` 对 InventoryID 1..15 逐个调游戏自身的 `setOwned(pool, id, 1)`（与捡到武器走同一个写入路径）。
- **解锁只改「能不能拿」，不给弹药**：解锁后 owned 全 1，但弹药为 0 时 `canSelectWeapon` 仍是 0（实测 15 把全 0）；再开「★ 无限弹药」后 15 把全 1。想立刻拿枪：先勾解锁，再勾无限弹药。
- 解锁不可逆：取消勾选不写回 owned（`[DISABLE]` 为空）；要还原需 `setOwned(pool, id, 0)`。

### Max Payne 2 核心地址（详见 `cheat-table/max-payne-2/使用说明.md`）

```
slot = x_gameobjectsmfc.dll+0x1A8B20 → X_Character*
X_Character: +0x28A float health（上限 250）、+0x4F4 → +0xC1 生命上限、+0x2DC X_WeaponArsenal*
X_WeaponArsenal: +0x0C X_WeaponInventory[15]（步长 0x1E：+0x00 pocket、+0x08 上限、+0x0C ∞ 标志）
```

- 没拿到武器也能预写 pocket / ∞ 标志：拿到武器时游戏会补一次弹药 `pocket = clamp(pocket + 量, 0, 上限 − 弹夹)`，预写超过「上限 − 初始弹夹」的部分会被截掉。
- 没有武器解锁 flag：持有关系在 `X_WeaponArsenal+0x08` 的 2 个 `X_WeaponSet` 里，不是位图；**不要**直接写 `X_WeaponSet` 的 weaponID（未验证）。

## 使用步骤

1. 启动对应游戏并**进入关卡**（主菜单 / 读档界面里玩家指针为空，一键脚本会报错中止）。两个游戏各自独立，可分别加载。
2. 以管理员身份运行 Cheat Engine 7.6（`cheatengine-x86_64.exe`）→ 打开对应 `.CT` → Open Process 选对进程（MP1 `maxpayne.exe` / MP2 `maxpayne2.exe`）→ 勾选需要的「★ 一键」脚本或记录；也可以直接跑同目录的 `启动游戏并加载修改器.bat`。
3. 勾选「★ 一键」= 执行 `[ENABLE]`，取消勾选 = 执行 `[DISABLE]`；其它记录双击 Value 可改，勾左侧方框 = 冻结（CE 持续回写）。
4. 「★ 一键：解锁全武器」（仅 MP1 v1.1）取消不写回，解锁后想拿武器还要配合「无限弹药」（或该武器本身有弹药）。

## 验证状态

2026-12-30 在 Cheat Engine 7.6 内对两张表做了实际加载与启用验证（原始日志 `ce_verification.log` 留在各修改器本地目录，按 `.gitignore` 未入库）：

| 表 | 已验证（内存层） |
| --- | --- |
| MP1 v1.1 | `COUNT 41` 加载正常；★无限生命 / ★无限弹药 / ★无限止痛药 激活→回写→取消；★解锁全武器 激活后 owned（ID 1..15）全 0→1、解锁+弹药后 `canSelectWeapon` 15 把全 1、关弹药回 0、取消解锁不写回、`setOwned(…,0)` 复原成功；测试后 hp=100、pocket 全 0、∞ 全 0、owned 全 0（与进关卡初始一致） |
| MP2 v1.0 | `COUNT 35` 加载正常，各记录 CurrentAddress 与外部读值一致；★无限生命 / ★无限弹药 / ★无限止痛药 冻结与回写；取消后写值保持；测试后数值写回原状 |

已知局限（两表相同）：

- 验证都是 **CE 内存层**（写入 → 回读、冻结 → 外部改值被回写）加字段地址/类型核对；**没有做键鼠实机行为验证**（本机键盘注入进不了游戏的 DirectInput）：锁血后挨打不掉血、∞ 后开火不耗弹、实机切枪这类画面级测试未做。
- MP1 的子弹时间、immortal、invulnerable 只核对过字段地址与类型，没做行为测试；MP1 解锁后读档/换关卡是否保留 owned 未验证。
- 只在本机 Steam 版上验证：MP1 v1.05 Build 171；MP2 Build 98。其它版本 / 发行版 RVA 可能不同。

## 目录结构

```text
max-payne-ce-trainer/
├─ README.md
├─ LICENSE                          # GNU GPL-3.0
├─ .gitignore
└─ cheat-table/
   ├─ max-payne-1/
   │  ├─ Max Payne 修改器.CT        # v1.1，41 条记录
   │  ├─ 使用说明.md
   │  └─ 启动游戏并加载修改器.bat
   └─ max-payne-2/
      ├─ Max Payne 2 修改器.CT      # v1.0，35 条记录
      ├─ 使用说明.md
      └─ 启动游戏并加载修改器.bat
```

## 许可协议

本项目原创的 Cheat Engine 表与文档采用 **GNU General Public License v3.0（GPL-3.0-only）**，完整条款见 [`LICENSE`](LICENSE)。

## 免责声明

- 本项目仅供单人离线游戏与学习交流使用，请勿用于联机、绕过 DRM 或侵犯他人权益的场景。
- 使用修改器可能影响游戏成就、存档或体验，请自行承担风险。
- 游戏名称与相关商标版权归其各自权利人所有；本项目与官方无关。
