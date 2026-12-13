# FF14 国服自动刷本脚本合集（SomethingNeedDoing / Lua）

基于 `SomethingNeedDoing` 编写的《最终幻想14》国服自动化副本脚本合集，目前收录九个成品脚本 + 一个通用模板：

- **77 级「马利卡大井」老三速刷** —— 跳过小怪与老一老二，只打经验最高的老三，一路练到 89 级
- **89 级「星海潜航」闪击练级** —— 89→100 级一路练满，只打三个 Boss
- **90 级「雪山奥窟冥魂石洞」刷本** —— 绝龙诗 BiS 装备刷取，三个 Boss 全打
- **91 级「丛林竞流」练级 + 幻化** —— 木筏段 + 三个 Boss 全清，练级顺路收幻化
- **93 级「通天绝壁沃刻佐莫山」练级 + 幻化** —— 逐波清 12 波小怪 + 三个 Boss，双锚点拉亲信
- **95 级「神圣禁地深空天坑」练级 + 幻化** —— 逐波清 11 波小怪 + 三个 Boss，单锚点拉亲信
- **100 级「军工要地」自动刷本** —— 满级刷装备 / 军票，含道中小怪战
- **100 级「遗忘行路雾之迹」全流程刷本** —— 小怪 + 三个 Boss 全清，道中箱全收
- **100 级「王城古迹永护塔底」全流程刷本** —— 12 波小怪逐波清 + 三个 Boss，每波之间回家拉亲信
- **🧩 通用副本模板** —— 改个 `ZoneId`、把路线坐标填进 `Route(Step)`，就能套出任何剧情辅助器副本

路线可以直接串起来：**77 本练到 89 级 → 89 本练到 100 级**；期间 90 本刷绝龙诗 BiS、91 / 93 / 95 本练级兼幻化都能随时插进去；满级后刷军工要地 / 雾之迹 / 永护塔。所有脚本的配置与维修逻辑完全一致，换文件即可，不用改操作习惯。

十者共用同一套底层逻辑（耐久检测、双模式维修、亲信 NPC 到位检测、自动摸箱、自动排本 / 退本、传送状态检测），成品脚本都是这套模板思路的具体实例。

---

## 📦 脚本一览

| 脚本 | 用途 | 地图 ID | 文件 |
| --- | --- | --- | --- |
| 77 级「马利卡大井」老三速刷 | 跳过小怪 / 老一 / 老二，只打老三，练到 89 级 | `836` | [`Malikahs_Well_77.lua`](Malikahs_Well_77.lua) |
| 89 级「星海潜航」闪击 | 89～100 级练级，跳过小怪只打 3 个 Boss | `978` | [`Star_ocean_89.lua`](Star_ocean_89.lua) |
| 90 级「雪山奥窟」刷本 | 刷绝龙诗 BiS 装备，三个 Boss 全打 | `1097` | [`Lapis_Manalis_90.lua`](Lapis_Manalis_90.lua) |
| 91 级「丛林竞流」练级+幻化 | 木筏段 + 三个 Boss 全清，练级顺路收幻化 | `1167` | [`Ihuykatumu_91.lua`](Ihuykatumu_91.lua) |
| 93 级「沃刻佐莫山」练级+幻化 | 12 波小怪 + 三个 Boss，双锚点拉亲信 | `1193` | [`Worqor_Zormor_93.lua`](Worqor_Zormor_93.lua) |
| 95 级「深空天坑」练级+幻化 | 11 波小怪 + 三个 Boss，单锚点拉亲信 | `1194` | [`The_Skydeep_Cenote_95.lua`](The_Skydeep_Cenote_95.lua) |
| 100 级「军工要地」刷本 | 满级刷本，含道中小怪战 + 宝箱 | `1345` | [`The_Clyteum_100.lua`](The_Clyteum_100.lua) |
| 100 级「雾之迹」全流程 | 小怪 + 3 个 Boss 全清，道中箱全收 | `1314` | [`Mistwake_100.lua`](Mistwake_100.lua) |
| 100 级「永护塔底」全流程 | 12 波小怪逐波清 + 3 个 Boss，每波回家拉亲信 | `1266` | [`The_Underkeep_100.lua`](The_Underkeep_100.lua) |
| 🧩 通用副本模板 | 自己套新副本，只填 Config + 路线 | 自己填 | [`Dungeon_Template.lua`](Dungeon_Template.lua) |

> 仓库：`imztm123/ffxiv-snd-tp-speedrun-dungeons`（原名 `ffxiv-star-ocean-89-snd-script`，已改名）。
> 旧地址的网页 / API 链接会自动 301 跳转到新仓库，`raw` 旧链接也仍然可用，所以之前导入的宏 `Auto Update` 不会断；想用干净的新地址，把宏里的 `GitHub URL` 换成下面的即可。

---

## 🛠️ 通用需求环境

运行任意一个脚本前，请确保已安装并启用以下环境与插件：

- **游戏客户端**：FF14 国服中文客户端
- **宏脚本框架**：`SomethingNeedDoing`（已针对 **v15.20** 接口完成实测适配）
- **位移工具**：`XteleportOnline`（提供 `/stp` 坐标瞬移及可选的 `/tpsave`、`/tpload` 位置重置）
- **机制处理**：`Bossmod`（用于自动躲避 Boss 技能与处理机制）
- **输出循环**：任意 `ACR`（自动战斗循环插件）

**通用准备：**

1. 将游戏内「剧情辅助器」的快捷键设置为 `[`（对应脚本中的 `OEM_4`）。
2. 手动打开一次剧情辅助器，选中对应副本并确认亲信队友配置正常，随后关闭面板。
3. 启动 `ACR` 自动输出循环，并确保 `Bossmod` 自动躲技能处于开启状态。
4. 维修条件二选一：
   - **能工巧匠自修**：对应生产职业等级达标，背包自备充足**暗物质**。
   - **NPC 修理**：启动前把角色停在维修 NPC 附近，并在配置区填好 NPC 名字与菜单序号。

---

## 🚀 导入方式（所有脚本通用）

### 方式一：GitHub URL 在线导入（推荐）

1. 打开 `SomethingNeedDoing`，点击左上角新建宏图标打开 **Create New Macro** 窗口。
2. `Name` 填写任意名称，`Type` 务必勾选 **`Lua`**。
3. 展开下方的 **Optional: Import from Github**，在 `GitHub URL` 输入框中粘贴对应脚本地址：

   **77 级 马利卡大井（老三速刷）：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/Malikahs_Well_77.lua
   ```

   **89 级 星海潜航：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/Star_ocean_89.lua
   ```

   **90 级 雪山奥窟冥魂石洞（绝龙诗 BiS）：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/Lapis_Manalis_90.lua
   ```

   **91 级 丛林竞流（练级 + 幻化）：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/Ihuykatumu_91.lua
   ```

   **93 级 通天绝壁沃刻佐莫山（练级 + 幻化）：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/Worqor_Zormor_93.lua
   ```

   **95 级 神圣禁地深空天坑（练级 + 幻化）：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/The_Skydeep_Cenote_95.lua
   ```

   **100 级 军工要地：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/The_Clyteum_100.lua
   ```

   **100 级 遗忘行路雾之迹：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/Mistwake_100.lua
   ```

   **100 级 王城古迹永护塔底：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/The_Underkeep_100.lua
   ```

   **通用模板（自己套新本）：**

   ```text
   https://github.com/imztm123/ffxiv-snd-tp-speedrun-dungeons/blob/main/Dungeon_Template.lua
   ```

4. 点击 **`Create`** 即可自动拉取并创建脚本（仓库更新后，点编辑器工具栏右侧的 🔔 会提示有新版本，点一下即可更新）。
5. *(注：如果国内网络直连 GitHub 超时拉取失败，请改用下方方式二。)*

### 方式二：手动复制粘贴导入

1. 点开仓库中对应的 `.lua` 文件，点 `Raw` 后全选复制（或下载到本地再打开，**务必保持 UTF-8 编码**，避免中文识别词乱码）。
2. 在 `SomethingNeedDoing` 中新建一个 **`Lua` 类型**的宏，将全部内容粘贴进去并保存（`Ctrl+S`）。

> 小提示：编辑器里如果只看到 Author / Version / GitHub URL / Trigger Events 这一堆设置、看不到代码，是工具栏最右边那个 **⚙ 齿轮（Settings）** 被按下了——它和代码编辑区是互斥的，再点一下齿轮就回到代码。

---

## 1️⃣ 77 级「马利卡大井」老三速刷（`Malikahs_Well_77.lua`）

77 级副本「马利卡大井」（地图 ID `836`）的**纯经验速刷**脚本：跳过全部小怪、跳过老一老二，直线飞到老三门口只打老三，是 77→89 这段练级收益最高的一条路线。打完直接退本重排，一路练到 89 级后换 `Star_ocean_89.lua` 接着练到 100，**无缝衔接**。

### ✨ 核心优势

- **⚡ 只打老三**：整条路线只有 4 个点——副本起点 → 高台拉 NPC 点 → 老三门前 → 老三本体，中间的小怪和两个 Boss 全部跳过。
- **📈 经验效率最高**：77 级副本里老三给的经验占比最大，跳过前置战斗后单轮耗时最短，适合批量刷级 / 亲信等级。
- **📦 开箱可关**：`LootBossChest = true` 时打完老三顺手开箱；`false` 则不开箱直接退本，纯速刷经验时更省时间。
- **🎯 敌我 NPC 先分清**：`findNearestEnemy` 要求 `SubKind == 5` + `o:IsHostile() == true`（亲信与友方 NPC 天然排除）+ 存活 + 可选中（Boss 40 米、高度差 ≤15 米），扫到后「锁定 → 贴近 3.5 米 → `/gaction 自动攻击」三级兜底。
- **🚧 Boss 没进战原地停机**：等待窗口内没进战 → `stop` → `stopAll` **原地停机不退本**，并区分「没扫到目标」和「扫到了打不进战」两种告警，方便现场确认站位或 Bossmod 是否加载了该副本模块。
- **🔧 与另外两份脚本同一套维修 / 排本逻辑**：耐久检测、双模式维修、自动排本 / 退本、传送校验重试全部一致。

### ⚙️ 配置区

```lua
local Config = {
    ZoneId        = 836,        -- 副本的地图ID（马利卡大井 = 836）
    Name          = "马利卡大井",
    MaxRuns       = 50,         -- 刷几轮停

    LootBossChest = true,       -- 打完老三后是否开箱：true = 自动开老三箱子，false = 不开箱直接退本（纯速刷经验 / 亲信等级推荐）

    RepairAt      = 30,         -- 耐久低于多少%才修
    RepairMode    = "npc",      -- "npc" 找商人修 / "self" 自己用暗物质修
    NpcName       = "杂用商人",  -- 找NPC修时的目标名字（提前站它旁边）
    NpcMenuIndex  = 5,          -- NPC对话里"修理"排第几项，从0开始数（纯修理工没菜单填0）
    UseTpLoad     = false,      -- 怕退本偏移够不到NPC，可先在NPC旁 /tpsave，再把这里改 true
}
```

### 🗺️ 路线（`Route(Step)`）

```lua
local function Route(s)
    s.Wait(89.05968, 118.46632, 160.8556, 3.0, "起点")
    s.WaitNpc(197.5549, -71.174255, -41.90947, 15.0, "飞到高台拉NPC")
    s.WaitNpc(196.27553, -93.04914, -73.287994, 15.0, "老三门前等NPC")
    s.Boss(196.23706, -93.3999, -93.299576, 12.0, "老三")
end
```

只用到 `s.Wait` / `s.WaitNpc` / `s.Boss` 三个动作（跳怪本不需要 `s.Pull` / `s.Fight` / `s.Chest`）。想加箱位或补清某段，直接按模板的写法插一行即可。

> ⚠️ 老三前的两个 `WaitNpc` 是关键：剧情辅助器的亲信必须先传送到位，否则老三不会开战。等不到 NPC 时脚本会超时打日志继续，最终由 `s.Boss` 的「未进战 → 原地停机」兜底。

---

## 2️⃣ 89 级「星海潜航」闪击练级（`Star_ocean_89.lua`）

专为 **89～100 级全职业高效练级**设计。通过坐标瞬移与仇恨重置机制全程跳过小怪，仅击杀三个区域 Boss 并自动摸箱，配合实时耐久检测与双模式自动维修，实现无人值守循环刷本。

### ✨ 核心优势

- **⚡ 只打 Boss 不清小怪**：坐标瞬移直达关键触发点，再回起点脱战瞬间清空仇恨，全程跳过小怪波次，只打老一、老二、老三。
- **🛡️ 89～100 级一路练满**：89 级副本「星海深幽 寻因星晶镜」数值压力低，配亲信队友 + 机制规避，一身基础装备即可练到满级。
- **📦 自动摸箱（真实开箱检测）**：Boss 击杀后不再靠 `/target 宝箱` + `/interact` 盲点，而是遍历 `Svc.Objects` 找 `宝箱 / Treasure` 类实体，先按距离和高度差（≤15 米）筛，再用 `IsTargetable` 判定是否还能开，然后精确 `/stp` 到箱边、直接给 `Svc.Targets.Target` 赋值并调 `Interact()`；箱子开完（不可再交互）就跳过，同一坐标最多试 2 次。
- **🔧 实时耐久 + 双模式维修**：排本前读取穿戴装备最低耐久，低于阈值（默认 `30%`）才修，支持能工巧匠自修与 NPC 修理切换。
- **👥 亲信 NPC 到位检测**：15 米内检测到 ≥3 个亲信 NPC 才继续，等不到会超时打日志后前进。
- **🎯 索敌改用对象表扫描（不再依赖 `/targetenemy`）**：`FindNearestEnemy` 走统一判定 `IsValidEnemyObj`——`SubKind == 5` + `o:IsHostile() == true`（亲信 `SubKind == 9`、友方 NPC 全排除）+ 存活 + `IsTargetable`；**打 Boss 时优先按 `MaxHp` 最高锁定**（读不到 MaxHp 自动回退按距离），扫描半径收到 30 米，避免闪击时锁到门口还没刷出来/远处的小怪。
- **🪜 三级开怪兜底**：扫描到目标先锁定（`Svc.Targets.Target = enemy` + `Interact()`）→ 0.8s 后仍未进战就 **`ApproachEnemy` 贴到目标 3.5 米**再交互 → 5s 还没进战再补一记 `/gaction 自动攻击`。三档都失败才判定异常。
- **🚧 没触发战斗就原地停机**：Boss 等待窗口内一直没进战，会区分「40 米内根本没扫到目标」和「扫到了但打不进战斗」两种告警，然后 `stopAll` **原地停机、不退本**，方便你直接看现场（漏怪 / 卡触发 / ACR 没开），而不是退回主城再重排。

### ⚙️ 配置区

```lua
local ZONE_ID = 978                 -- 副本区域 ID（星海深幽 寻因星晶镜）
local MAX_RUNS = 50                 -- 最大循环刷本次数

local REPAIR_THRESHOLD = 30         -- 耐久低于多少百分比时才修（默认 30%）
local REPAIR_MODE = "npc"           -- 修理模式："npc" = 找NPC修，"self" = 能工巧匠自修
local REPAIR_NPC_NAME = "杂用商人"  -- NPC模式下的目标名字（需站在该NPC附近）
local REPAIR_MENU_INDEX = 5         -- 维修选项在NPC菜单里的编号（从0开始数，第1项填0，第6项填5；纯修理工无菜单填0即可）
local USE_XTP_TPLOAD = false        -- 若担心退本位置偏移，可先在NPC旁输入 /tpsave，再把这里改成 true
```

`STEPS` 使用的路线动作：`wait`（停留）、`wait_npc`（等亲信到位）、`clear_aggro`（回起点脱战清仇恨）、`boss`（选中最近的敌人开打 + 摸箱，未进战则原地停机）。

---

## 3️⃣ 90 级「雪山奥窟冥魂石洞」刷本（`Lapis_Manalis_90.lua`）

90 级副本「雪山奥窟冥魂石洞」（地图 ID `1097`）的刷装脚本，用来**刷绝龙诗（绝·龙诗战争）BiS 装备**。三个 Boss 全打，道中按矿车 / 锚点节奏拉怪清场。

### ✨ 核心优势

- **⛏️ 按矿车与锚点节奏走**：一区用矿车落点先清两波，再飞高空拉队友、连拉两波聚怪清掉；二区 / 三区用固定「锚点」反复 `WaitNpc` 把亲信拉回来，避免亲信卡在岔路。
- **🎣 拉怪两段式**：`s.Pull` 连续两跳把人钉在拉怪点上（1.0～7.0 秒不等），被拽偏会自动拉回，聚完再 `s.Fight` 一次清。
- **🧭 过场不手软**：老三前有一个 `s.Cutscene`（`Condition 51` / `isBusy` 等待），动画期间不乱点。
- **📦 箱子**：`LootBossChest = true`、`LootMidChests = true`（嫌扫箱引怪就改 `false`）。
- **🚇 强制位移适配**：`WaitMoveLock = true`（本内有矿车 / 传送 / 锁位移机关）。

### ⚙️ 配置区

```lua
local Config = {
    ZoneId        = 1097,       -- 必填：雪山奥窟地图ID
    Name          = "雪山奥窟",  -- 聊天框播报用的名字
    MaxRuns       = 50,         -- 最多刷几轮停手

    LootBossChest = true,       -- Boss箱子开关：true = 打完自动摸，false = 不摸直接走
    LootMidChests = true,       -- 道中箱子开关（纯刷 Bis 可改 false，省得扫箱引怪）
    MidChestRange = 45.0,       -- 道中扫箱半径（米）
    WaitMoveLock  = true,       -- 等强制位移状态(61)解除再传送（矿车 / 传送机关）

    RepairAt      = 30,         -- 装备耐久掉到多少%以下才修
    RepairMode    = "npc",      -- "npc" 找商人修 / "self" 自己掏暗物质修
    NpcName       = "杂用商人",  -- 找商人修时的目标名字
    NpcMenuIndex  = 5,          -- NPC对话菜单里"修理"排第几项，从0开始数
    UseTpLoad     = false,      -- 退本歪太远够不着商人时，先 /tpsave 再改 true
}
```

### 🗺️ 路线结构（33 步）

| 区段 | 内容 |
| --- | --- |
| 1 区 | 矿车落点 `Fight` ×2 → 高空 `WaitNpc` → `Pull` ×2 聚怪 → `Fight` → 高空等队友 → **老一** |
| 2 区 | 起点等队友 → `Pull` ×2 → `Fight` → 中转等队友 → `Fight` ×2 → 微调 → **老二** |
| 3 区 | 起点等队友 → `Pull` ×2 → `Fight` ×2（含防漏怪补刀）→ 中转 → `Fight` → `Pull` ×2 → `Fight` → `Cutscene` → **老三** |

动作分布：`Fight` ×10、`WaitNpc` ×10、`Pull` ×8、`Boss` ×3、`Wait` ×1、`Cutscene` ×1。

> ⚠️ 老一前有两处**高空等队友**（Y ≈ 500），这是等亲信飞上来的必需步骤，别删；如果亲信老不齐，把这两处 `15.0` 调到 `20.0`。另外 90 本小怪伤害不低，ACR 记得开减伤。

---

## 4️⃣ 91 级「丛林竞流」练级 + 幻化（`Ihuykatumu_91.lua`）

91 级副本「丛林竞流」（地图 ID `1167`）的**练级兼幻化**脚本：木筏段三波怪、三个 Boss 全打。练级之余顺路收幻化（掉落装备），箱子默认也开着。

### ✨ 核心优势

- **🛶 木筏段按波次站桩**：起点 `Wait` 后连打三波木筏怪（`Fight` 分别给 25 / 15 / 20 秒），再来一个 30 秒的 `Wait` 等木筏靠岸，节奏跟着船走而不是死等固定时间。
- **🧭 三区逐波清 + 回位拉亲信**：每波清完 `WaitNpc` 回老一房门口把亲信拉齐——这份本亲信很容易卡在木筏/岔路上，不拉会在 Boss 房门口不开战。
- **🎬 两处剧情处理**：二区剧情触发点用 `Wait`（5s + 3s 缓冲），老三前用 `s.Cutscene`（等 `isBusy` 结束）。
- **📦 练级顺手收箱**：`LootBossChest = true`、`LootMidChests = true`（`MidChestRange = 30.0`，本内空间窄，半径给小一点避免扫到隔壁怪）。
- **🚇 强制位移适配**：`WaitMoveLock = true`（木筏、高空传送点）。

### ⚙️ 配置区

```lua
local Config = {
    ZoneId        = 1167,              -- 必填：丛林竞流地图ID
    Name          = "丛林竞流",         -- 聊天框播报用的名字
    MaxRuns       = 50,                -- 最多刷几轮停手

    LootBossChest = true,              -- Boss箱子开关：true = 打完自动摸，false = 不摸直接走
    LootMidChests = true,              -- 道中箱子开关（纯练级可改 false，省得扫箱引怪）
    MidChestRange = 30.0,              -- 道中扫箱半径（米，本内空间窄，别给太大）
    WaitMoveLock  = true,              -- 等强制位移状态(61)解除再传送（木筏/高空传送）

    RepairAt      = 30,                -- 装备耐久掉到多少%以下才修
    RepairMode    = "npc",             -- "npc" 找商人修 / "self" 自己掏暗物质修
    NpcName       = "杂用商人",         -- 找商人修时的目标名字
    NpcMenuIndex  = 5,                 -- NPC对话菜单里"修理"排第几项，从0开始数
    UseTpLoad     = false,             -- 退本歪太远够不着商人时，先 /tpsave 再改 true
}
```

### 🗺️ 路线结构（30 步）

| 区段 | 内容 |
| --- | --- |
| 1 区 | 起点 → 木筏 `Fight` ×3 → 等靠岸 → 老一门口 → **老一** |
| 2 区 | 登岸拉队友 → `Fight` ×4（中间夹剧情触发）→ 老二前拉亲信 → **老二** |
| 3 区 | 拉亲信 → `Fight` ×4 → `Cutscene` → 老三前拉亲信 → **老三** |

动作分布：`Fight` ×11、`WaitNpc` ×10、`Wait` ×5、`Boss` ×3、`Cutscene` ×1。

> ⚠️ 木筏三波怪的 `Fight` 秒数（25/15/20）是给“等船到点”留的余量，**别改小**——改小会在船还没到时就开始判定“空场跳过”。另外这份本是练级用，建议开 ACR 减伤并留意木筏上的击退。

---

## 5️⃣ 93 级「通天绝壁沃刻佐莫山」练级 + 幻化（`Worqor_Zormor_93.lua`）

93 级副本「通天绝壁沃刻佐莫山」（地图 ID `1193`）的**练级兼幻化**脚本：12 波小怪逐波清 + 三个 Boss 全打。

这份本的地形是垂直分层（地面 → 崖壁 → 山顶），所以**锚点选择**是关键：全程只用两个**平地锚点**拉亲信，不用高空点也不越界。

### ✨ 核心优势

- **⚓ 双锚点拉亲信，全程平地**：一 / 二区锚点用老三场地平地 `(-53.72, 378, -194.98)`（老三此时未刷新，距战斗点 341～574 米）；三区锚点用副本起点平地 `(208.21, -10.89, 176.62)`（距三区 527～598 米）。不用 `Y=900` 高空点，也没有越界传送。
- **🧗 垂直地形逐波清**：`Fight` ×12（各 6～8 秒）+ `ResetNpc` ×14 交替，每波清完回锚点脱战、等亲信，再上下一波。
- **🎬 老三前过场**：`s.Cutscene` 等 `isBusy` 结束（15 秒窗口），动画期间不乱点。
- **📦 箱子默认关道中**：`LootMidChests = false`、`MidChestRange = 18.0`——山路窄，乱扫会引怪；想开就把开关改 `true`，半径保持 18 左右。
- **🚇 强制位移适配**：`WaitMoveLock = true`（有高空点和锁位移机关）。

### ⚙️ 配置区

```lua
local Config = {
    ZoneId        = 1193,                -- 必填：通天绝壁沃刻佐莫山地图ID
    Name          = "通天绝壁沃刻佐莫山", -- 聊天框播报用的名字
    MaxRuns       = 50,                  -- 最多刷几轮停手

    LootBossChest = true,                -- Boss箱子开关：true = 打完自动摸，false = 不摸直接走
    LootMidChests = false,               -- 道中箱子开关：默认关闭，要开的话半径别超 18.0
    MidChestRange = 18.0,                -- 道中扫箱半径（米），山路窄，给大了会引怪
    WaitMoveLock  = true,                -- 等强制位移状态(61)解除再传送（高空点/机关）

    RepairAt      = 30,                  -- 装备耐久掉到多少%以下才修
    RepairMode    = "npc",               -- "npc" 找商人修 / "self" 自己掏暗物质修
    NpcName       = "杂用商人",           -- 找商人修时的目标名字
    NpcMenuIndex  = 5,                   -- NPC对话菜单里"修理"排第几项，从0开始数
    UseTpLoad     = false,               -- 退本歪太远够不着商人时，先 /tpsave 再改 true
}
```

### 🗺️ 路线结构（31 步）

| 区段 | 内容 |
| --- | --- |
| 1 区 | `Fight` ×4（6s 各一波）+ 每波后回锚点 → **老一** |
| 2 区 | 锚点拉亲信 → `Fight` ×2 → 剧情触发 `Wait` 5s → `Fight` ×2 → **老二** |
| 3 区 | 切到起点锚点 → `Fight` ×4 → `Cutscene` → 拉亲信 → **老三** |

动作分布：`Fight` ×12、`ResetNpc` ×14、`Boss` ×3、`Wait` ×1、`Cutscene` ×1。

> ⚠️ 两个锚点坐标别乱改：它们是 0614 版实测过的**平地**点，换成别的位置可能掉进崖壁夹层或触发越界传送。老二 `Boss` 给了 45 秒窗口、老三 30 秒，因为要等亲信从锚点跑上来。

---

## 6️⃣ 95 级「神圣禁地深空天坑」练级 + 幻化（`The_Skydeep_Cenote_95.lua`）

95 级副本「神圣禁地深空天坑」（地图 ID `1194`）的**练级兼幻化**脚本：11 波小怪逐波清 + 三个 Boss 全打。

### ✨ 核心优势

- **⚓ 单锚点管全程**：只用副本起点平地 `(180.49, -21.67, -47.81)` 一个锚点拉亲信——0614 / 260713 版实测过，避开 `Y=600/400` 高空点，距全本各波小怪与 Boss 都在 123～463 米。
- **🧭 三个区都是「拉亲信 → 逐波清 → Boss」**：`Fight` ×11 + `ResetNpc` ×13 交替，每波清完回锚点脱战等亲信，亲信不会掉在半路。
- **🎬 三处剧情/过场**：一区起点 `Wait` 5s 触发、二区剧情 `Wait` 3s、三区中段 `Wait` 3s，老三前 `s.Cutscene`。
- **📦 箱子默认关道中**：`LootMidChests = false`、`MidChestRange = 40.0`（想开就把开关改 `true`，半径 40 是按原预设给的）。
- **🚇 强制位移适配**：`WaitMoveLock = true`。

### ⚙️ 配置区

```lua
local Config = {
    ZoneId        = 1194,                -- 必填：神圣禁地深空天坑地图ID
    Name          = "神圣禁地深空天坑",   -- 聊天框播报用的名字
    MaxRuns       = 50,                  -- 最多刷几轮停手

    LootBossChest = true,                -- Boss箱子开关：true = 打完自动摸，false = 不摸直接走
    LootMidChests = false,               -- 道中箱子开关：默认关闭，要开的话半径按 40.0
    MidChestRange = 40.0,                -- 道中扫箱半径（米）
    WaitMoveLock  = true,                -- 等强制位移状态(61)解除再传送

    RepairAt      = 30,                  -- 装备耐久掉到多少%以下才修
    RepairMode    = "npc",               -- "npc" 找商人修 / "self" 自己掏暗物质修
    NpcName       = "杂用商人",           -- 找商人修时的目标名字
    NpcMenuIndex  = 5,                   -- NPC对话菜单里"修理"排第几项，从0开始数
    UseTpLoad     = false,               -- 退本歪太远够不着商人时，先 /tpsave 再改 true
}
```

### 🗺️ 路线结构（31 步）

| 区段 | 内容 |
| --- | --- |
| 1 区 | 起点触发剧情 `Wait` 5s → 锚点拉亲信 → `Fight` ×4 → 老一前拉亲信 → **老一** |
| 2 区 | 锚点拉亲信 → `Fight` ×2 → 剧情 `Wait` 3s → `Fight` ×2（同房间连波）→ **老二** |
| 3 区 | 锚点拉亲信 → `Fight` → 中段触发 `Wait` 3s → `Fight` ×2 → `Cutscene` → 拉亲信 → **老三** |

动作分布：`ResetNpc` ×13、`Fight` ×11、`Wait` ×3、`Boss` ×3、`Cutscene` ×1。

> ⚠️ 二区「清怪3 / 清怪4」两波在同一个房间，脚本用 15s + 6s 两段 `Fight` 连清——别合并成一条，否则第二波刷出来时会被判成“已清空”直接往下走。老三给了 25 秒窗口，等亲信从起点跑下来。

---

## 7️⃣ 100 级「军工要地」自动刷本（`The_Clyteum_100.lua`）

面向**满级后的循环刷本**。7.5 新副本「军工要地」含道中小怪战，脚本按"小怪段 → Boss → 宝箱"逐段推进，同样带耐久检测、双模式维修、亲信到位检测与自动排本 / 退本。

### ✨ 核心优势

- **⚔️ 道中小怪段单独处理**：`battle` 类型的步骤会先自动选敌、开自动攻击，血量打完后继续推进，不会因为没进战斗而卡住。
- **👥 清仇恨 + 等 NPC 二合一**：`clear_aggro_npc` 先等脱战（最多 10 秒），再等亲信 NPC 到位，避免拉怪冲脸。
- **🎬 过场动画等待**：`cutscene` 步骤检测 `IsBusy()`，动画期间不乱点，看完自动继续。
- **📦 分段落箱 + 道中宝箱**：`chest` 步骤在指定位置主动搜箱；新增开关 `LOOT_MID_CHESTS`，清完小怪按 `MID_CHEST_RANGE`（默认 45 米）顺手把周围箱子收掉，避免为了漏掉的箱子再折返。
- **🔍 开箱有检测，不是盲点**：会遍历对象表找 `宝箱 / Treasure` 实体，按距离 + 高度差 ≤15 米筛，再用 `IsTargetable` 判断这个箱子还能不能开（开过的直接进 skip 名单），开完校验一次，同一坐标最多试 2 次。
- **🛑 上怪就停手**：道中开箱时一旦进入战斗状态立刻停止搜索并继续路线，不会为了摸箱被怪追着跑。
- **🎯 索敌用对象表扫描**：`IsValidEnemyObj` 统一判定（`SubKind == 5` + `obj:IsHostile()` + 存活 + 可选中），Boss 优先锁 `MaxHp` 最高者、扫描 30 米，避免锁到未刷新的小怪。
- **🚧 Boss 没进战就原地停机**：`HandleBoss` 返回三态 `ok / stop / abort` —— Boss 迟迟没进战返回 `stop`，脚本 `stopAll` **原地停下不退本**（现场排查漏怪或站位问题）；死亡 / 出本返回 `abort`；正常击杀返回 `ok` 并摸箱。
- **🔁 传送带校验重试**：`SafeTeleport` 现在最多连发 3 次 `/stp`，每次用 `IsNearPos`（水平 3 米、垂直 12 米）校验是否到位，3 次都没到位会打一行「目标距离 xx 米」告警后继续，不会因为一次被吞就歪着往下跑。
- **🔧 与 89 本完全一致的维修 / 排本逻辑**：换个文件就能用，配置项写法不变。

### ⚙️ 配置区

```lua
local ZONE_ID = 1345                -- 副本区域 ID（7.5 军工要地）
local MAX_RUNS = 50                 -- 最大循环刷本次数

local LOOT_MID_CHESTS = true        -- 清完道中小怪后是否顺手开掉周围的道中宝箱
local MID_CHEST_RANGE = 45.0        -- 道中宝箱扫描半径（米），漏怪或箱子分散时留一点余量

local REPAIR_THRESHOLD = 30         -- 耐久低于多少百分比时才修（默认 30%）
local REPAIR_MODE = "npc"           -- 修理模式："npc" = 找NPC修，"self" = 能工巧匠自修
local REPAIR_NPC_NAME = "杂用商人"  -- NPC模式下的目标名字（需站在该NPC附近）
local REPAIR_MENU_INDEX = 5         -- 维修选项在NPC菜单里的编号（从0开始数，第1项填0，第6项填5；纯修理工无菜单填0即可）
local USE_XTP_TPLOAD = false        -- 若担心退本位置偏移，可先在NPC旁输入 /tpsave，再把这里改成 true
```

### 📍 路线动作一览

| 动作 | 作用 |
| --- | --- |
| `wait` | 传送到点后停留 `sec` 秒 |
| `wait_npc` | 等亲信 NPC 到位（15 米内 ≥3 个），最长 `sec` 秒 |
| `battle` | 小怪战：对象表扫描就近敌人（25 米）→ 锁定 → 未进战则贴近 → 仍不进战补 `/gaction 自动攻击` |
| `boss` | Boss 战：同上（扫描 40 米，贴近阈值 2.5s），打完自动摸箱；**未进战返回 `stop` → 原地停机不退本** |
| `chest` | 主动搜索并开启周围宝箱（**有开箱检测**：只认还能交互的 `宝箱 / Treasure` 实体；开过的按坐标记进本轮 `RUN_LOOTED_CHESTS`，整轮不再重复顶） |
| `cutscene` | 等过场动画 / 读条结束（`IsBusy()`） |
| `clear_aggro_npc` | 先脱战清仇恨（≤10s），再等亲信 NPC 到位 |
| `pull_wait` | **拉怪 / 触发点专用**：驻守式等待，每 `0.35s` 检查一次位置，一旦偏离该点超过 **2.5 米**（被 Bossmod 自动走位、突进技能拽跑，或 `/stp` 被吞没生效）立刻补发 `/stp` 拉回原地站稳 |

路线共 43 个点，含 2 个 `chest` 段、3 个 `boss` 段、9 个 `battle` 小怪段、4 个 `clear_aggro_npc` 段、16 个 `pull_wait` 驻守点。想改路线直接编辑 `STEPS` 表：`{x, y, z, 动作, 秒数, 备注}`。

---

## 8️⃣ 100 级「遗忘行路雾之迹」全流程刷本（`Mistwake_100.lua`）

100 级副本「遗忘行路雾之迹」（地图 ID `1314`）的**全流程**脚本：道中小怪清、三个 Boss 全打、道中宝箱全收。和 100 级军工要地那种「拉怪速刷」不同，这份是老老实实按副本流程推，适合满级后正常刷装备 / 军票 / 亲信等级。

### ✨ 核心优势

- **⚔️ 拉怪 → 清怪 → 回拉扯**的完整节奏：每波小怪都是 `s.Pull` 连续拉两段、再 `s.Pull` 反向回拉，把怪聚到一处后 `s.Fight` 一次清完（路线共 20 个 `Pull` 点、6 个 `Fight` 段）。
- **🏃 段间回位拉 NPC**：9 个 `s.ResetNpc` 把角色拉回安全点脱战并等亲信，避免带着小怪仇恨冲 Boss 房、也避免亲信跟不上导致 Boss 不开。
- **🎯 三个 Boss 一一对应**：老一、老二、老三都用 `s.Boss`（扫描 30 米 + 优先锁 `MaxHp` 最高 + 三级开怪兜底），老三后还有 `s.Wait` 处理触发段。
- **📦 道中箱全收**：`LootMidChests = true` + 2 个显式 `s.Chest` 点，配合 Boss 后自动摸箱，一条流程不漏箱。
- **🚇 强制位移适配**：`WaitMoveLock = true`，管道 / 滑梯 / 剧情推人期间不会瞎发 `/stp`。

### ⚙️ 配置区

```lua
local Config = {
    ZoneId        = 1314,             -- 地图ID：遗忘行路雾之迹固定 1314
    Name          = "遗忘行路雾之迹",   -- 聊天框播报用的名字
    MaxRuns       = 50,               -- 最多刷几轮停手

    LootBossChest = true,             -- Boss箱子开关：true = 打完自动摸，false = 不摸直接走
    LootMidChests = true,             -- 道中箱子开关：清完小怪顺手扫周围箱子（全流程本建议开着）
    MidChestRange = 45.0,             -- 道中扫箱半径（米）
    WaitMoveLock  = true,             -- 等强制位移状态(61)解除再传送（本内有管道/滑梯）

    RepairAt      = 30,               -- 装备耐久掉到多少%以下才修
    RepairMode    = "npc",            -- "npc" 找商人修 / "self" 自己掏暗物质修
    NpcName       = "杂用商人",        -- 找商人修时的目标名字
    NpcMenuIndex  = 5,                -- NPC对话菜单里"修理"排第几项，从0开始数
    UseTpLoad     = false,            -- 退本歪太远够不着商人时，先 /tpsave 再改 true
}
```

### 🗺️ 路线结构（44 步）

| 区段 | 内容 |
| --- | --- |
| 1 区 | 起点等 NPC → 拉 NPC → `1-1`/`1-2` 两波小怪（各两段拉 + 回拉 + `Fight`）→ 老一 |
| 2 区 | 回位等 NPC → `2-1` 小怪 → 道中箱 → `2-2` 小怪 → 老二 → 触发段 |
| 3 区 | 回位等 NPC → `3-1` 小怪 → 道中箱 → `3-2` 小怪 → 老三 → 通关出口 |

动作分布：`Pull` ×20、`ResetNpc` ×9、`Fight` ×6、`Boss` ×3、`Chest` ×2、`WaitNpc` ×2、`Wait` ×2。

> ⚠️ 这份本含大量道中小怪，**建议在 ACR 里开自动减伤**，并确认 `Bossmod` 已支持 7.x 雾之迹机制；不熟悉路线时先手动跟一遍再开自动。

---

## 9️⃣ 100 级「王城古迹永护塔底」全流程刷本（`The_Underkeep_100.lua`）

100 级副本「王城古迹永护塔底」（地图 ID `1266`）的**全流程**脚本：12 波小怪一波一波清、三个 Boss 全打。

这份本和军工要地那种「拉怪聚堆」不一样——**每波小怪打完都要回家（`ResetNpc`）把亲信拉齐**，否则亲信跟不上会在后面卡住，Boss 房门口直接不开战。路线就是按这个节奏写的。

### ✨ 核心优势

- **🔁 每波小怪「打完就回家」**：12 个 `s.Fight` + 13 个 `s.ResetNpc` 交替，清完一波立刻回安全点脱战、等亲信到位，再打下一波，避免亲信掉队导致后面不开 Boss。
- **🎯 三个 Boss 一一对应**：老一 / 老二 / 老三都用 `s.Boss`（扫描 30 米 + 优先锁 `MaxHp` 最高 + 三级开怪兜底 + 战斗中掉目标自动重锁）。
- **📍 分区推进**：一区 4 波 → 老一；二区 4 波 → 老二；三区 4 波 → 老三，区段之间用注释隔开，方便单独调。
- **🚇 强制位移适配**：`WaitMoveLock = true`（本内有锁位移机关），传送前会先等状态解除。
- **📦 道中 + Boss 箱全收**：`LootMidChests = true`、`LootBossChest = true`。

### ⚙️ 配置区

```lua
local Config = {
    ZoneId        = 1266,               -- 地图ID，王城古迹永护塔底固定 1266
    Name          = "王城古迹永护塔底",  -- 聊天框播报用的名字
    MaxRuns       = 50,                 -- 最多刷几轮停手

    LootBossChest = true,               -- Boss箱子开关：true = 打完自动摸，false = 不摸直接走
    LootMidChests = true,               -- 道中箱子开关：true = 清完小怪顺手扫周围箱子（误引下波怪就关掉或调小半径）
    MidChestRange = 45.0,               -- 道中扫箱半径（米）
    WaitMoveLock  = true,               -- 等强制位移状态(61)解除再传送

    RepairAt      = 30,                 -- 装备耐久掉到多少%以下才修
    RepairMode    = "npc",              -- "npc" 找商人修 / "self" 自己掏暗物质修
    NpcName       = "杂用商人",          -- 找商人修时的目标名字
    NpcMenuIndex  = 5,                  -- NPC对话菜单里"修理"排第几项，从0开始数
    UseTpLoad     = false,              -- 退本歪太远够不着商人时，先 /tpsave 再改 true
}
```

### 🗺️ 路线结构（28 步）

| 区段 | 内容 |
| --- | --- |
| 1 区 | `Fight` ×4（老一第 1～4 波小怪）+ `ResetNpc` 每波后回家 → **老一** |
| 2 区 | `Fight` ×4（老二第 1～4 波）+ 每波回位 → **老二** |
| 3 区 | 老二后先回位 → `Fight` ×4（老三第 1～4 波）+ 每波回位 → **老三** |

动作分布：`Fight` ×12、`ResetNpc` ×13、`Boss` ×3。

> ⚠️ 12 波小怪全在道中，**务必给 ACR 开自动减伤**，并确认 `Bossmod` 已支持王城古迹永护塔底机制；不熟路线先手动跟一轮。若某波亲信老是跟不上，把那一处的 `s.ResetNpc` 秒数从 `15.0` 调到 `20.0`。

---

## 🔟 🧩 通用副本模板（`Dungeon_Template.lua`）

不想每次从成品脚本里删坐标？用这个模板。整份文件只有两块要动：**顶部 `Config`** 和 **`Route(Step)`**，其余通用逻辑（进本 / 退本 / 修理 / 摸箱 / 脱战 / 等亲信）都是写好的。

### 第一步：填 Config

```lua
local Config = {
    ZoneId       = 0,           -- 必填：副本的地图ID（星海潜航 978，军工要地 1345，马利卡大井 836）
    Name         = "新副本",     -- 聊天框提示用
    MaxRuns      = 50,          -- 刷几轮停

    LootBossChest = true,       -- Boss 箱：true = 打完 Boss 自动摸箱，false = 摸完直接走（速刷经验/亲信）
    LootMidChests = false,      -- 道中自动摸箱：清完小怪顺手开周围箱子（跳怪本保持 false）
    MidChestRange = 45.0,       -- 道中宝箱扫描半径（米）
    WaitMoveLock  = false,      -- 是否等强制位移状态(61)解除再传送：副本有管道/滑梯/剧情推人就开

    RepairAt     = 30,          -- 耐久低于多少%才修
    RepairMode   = "npc",       -- "npc" 找商人修 / "self" 自己用暗物质修
    NpcName      = "杂用商人",   -- 找NPC修时的目标名字
    NpcMenuIndex = 5,           -- 修理在 NPC 菜单里第几项（从0开始）
    UseTpLoad    = false,       -- NPC 旁 /tpsave 过就改 true
}
```

`ZoneId` 留 `0` 时脚本会在第一行直接提示并退出，不会瞎跑。

### 第二步：把坐标写进路线

```lua
local function Route(s)
    -- 闪击本示例（只跳怪打 Boss）
    s.Wait(-3.0425, 200.0000, 598.6243, 2, "起点")
    s.Reset(-3.0425, 200.0000, 598.6243, "回起点清仇恨")
    s.WaitNpc(-5.7527, 164.0000, 493.7488, "老一门前")
    s.Boss(-6.5740, 164.0000, 458.6206, "老一")

    -- 清怪本示例（连拉两批 + 防漏怪兜底）
    s.Pull(562.6063, 6.0269, -218.6480, 3.0, "拉第一批")
    s.Pull(542.6068, 6.0001, -277.7454, 3.5, "拉第二批")
    s.Fight(562.6437, 6.0269, -204.4862, "回 NPC 身边清怪")
    s.Fight(542.6068, 6.0001, -277.7454, "保险回跳防漏怪", 3.5)
    s.Cutscene(759.9755, 61.0664, -744.4114, "通关出口")
end
```

| 方法 | 作用 | 第 4/5 个参数 |
| --- | --- | --- |
| `s.Wait(x,y,z,秒,"备注")` | 普通等待（高空中转、等过图/滑梯、不拉怪的触发点） | 秒数，默认 `1.0` |
| `s.Pull(x,y,z,秒,"备注")` | **拉怪/触发定点驻守**：期间每 0.35s 校验位置，偏离超 2.5 米立刻补 `/stp` 拉回（防自动走位、突进、吞传送） | 秒数，默认 `2.0` |
| `s.WaitNpc(x,y,z,"备注"[,秒])` | 等 ≥3 个亲信到位 | 超时，默认 `15s` |
| `s.Fight(x,y,z,"备注"[,秒])` | 清小怪：对象表扫描就近敌人（25 米）→ 锁定 → 未进战则贴近 → 仍不进战补 `/gaction`；**空场没怪会打日志跳过**，所以也能当防漏怪回跳用 | 进战超时，默认 `3s` |
| `s.Boss(x,y,z,"备注"[,秒])` | 打 Boss：扫描 40 米，同样三级兜底，打完按 `LootBossChest` 决定是否摸箱；**没进战返回 `stop` → 原地停机不退本** | 进战超时，默认 `12s` |
| `s.Reset(x,y,z[,秒])` | 回安全点脱战清仇恨 | 超时，默认 `12s` |
| `s.ResetNpc(x,y,z,"备注"[,秒])` | 先脱战，再等亲信传过来 | 超时，默认 `15s` |
| `s.Chest(x,y,z)` | 在该点附近开箱（有开箱检测：只认还能交互的 `宝箱 / Treasure`，开过的自动跳过；离 Boss 太远时用） | — |
| `s.Cutscene(x,y,z[,秒])` | 关底过场 / 退本前缓冲 | 超时，默认 `10s` |

> 秒数和备注**填反了也不会报错**——`parseArgs` 会自己判断参数是数字还是字符串，`s.Boss(x,y,z,"老一")` 和 `s.Boss(x,y,z,10,"老一")` 两种写法都认。

`Route(Step)` 只是把点位**登记**进 `plan` 表（`add()` 构建，不在加载时执行任何指令），真正的执行由主循环里的 `runRoute()` 逐条跑，所以路线可以按不同副本整块注释/切换。

### 特点

- **开箱有检测（不再是盲点 `/interact`）**：`findChest` 遍历 `Svc.Objects`，认名字含「宝箱」、`ObjectKind` 含 `Treasure` 或等于 `6` 的实体，按距离 + 高度差 ≤15 米筛最近的一个，再用 `IsTargetable` 判断是否还能开；开箱用 `Svc.Targets.Target = chest` + `Entity.Target:Interact()`，失败回退 `/target 宝箱`，同一坐标最多试 2 次，开过的进 `skip` 不再重复。
- **道中宝箱可选**：`Config.LootMidChests = true` 时，`s.Fight` / 清小怪段结束后会按 `MidChestRange`（默认 45 米）顺手收箱；扫描期间一旦 `inCombat()` 立刻停手，不为了摸箱被怪追。
- **拉怪防跑偏**：`s.Pull` 用 `waitPinned` 驻守——0.35 秒轮询一次，`distSqTo > 6.25`（2.5 米）就补发 `/stp`，被 Bossmod 自动走位、突进技能或吞指令拽走都能拉回来。
- **漏怪兜底**：`s.Fight` 在等待窗口内没进战只打日志不中止（空场/已清空即跳过），所以可以放心多加一条“保险回跳”去补清漏掉的那批怪；`s.Boss` 没进战则返回 `stop` → 主循环 `stopAll` 原地停机（不退本），方便直接看现场。
- **选中敌人用 `/targetenemy`**：`waitCombat` 先 `Svc.Targets.Target = nil` 清目标，再用原生 `/targetenemy` 选最近的敌人，`targetDistSq()` 有值才 `/ac 自动攻击`；小怪 20 米、Boss 35 米内各补一次 `/ftptotar`，远了不硬拉。
- **三态返回值 `ok / stop / abort`**：Boss 没进战 → `stop`（`stopAll` 原地停机不退本）；死亡 / 出本 → `abort`（结束本轮并退本）；正常 → `ok`。
- **索敌走对象表 + 敌我区分，三级兜底**：`findNearestEnemy` 要求 `SubKind == 5` + `o:IsHostile()`（亲信/友方 NPC 排除）+ 存活可选中（Boss 40 米、小怪 25 米，高度差 ≤15 米）；锁定 → `approachEnemy` 贴到 3.5 米 → `/gaction 自动攻击`。
- **`safeTp` 带校验重试**：连发最多 3 次 `/stp`，每次用 `isNearPos`（水平 3 米 / 垂直 12 米）确认，3 次都没到位会播报「目标距离 xx 米」再继续。
- **开箱去重按整轮计**：`runRoute()` 每轮开始清空 `runLootedChests`，开过的箱子坐标整轮不再重复顶。
- **进度播报**：每条路线执行前都会 `/echo [路线 i/N] 备注`，卡住时一眼能看出停在哪一步。
- **自带全部修理修复**：先等脱战/空闲、`/gaction 修理` + `/通用技能 修理` 三次重试、修完用 `CheckNeedRepair` 校验耐久；没过就停机，不会带着坏装备进本。
- **亲信检测走对象表**：剧情辅助器里 `Svc.Party` 是空的，模板直接扫 `Svc.Objects` 里 `SubKind == 9` 的战斗 NPC，比读队伍列表可靠。
- **`LocalPlayer` 兼容**：优先 `Entity.Player.Position`，取不到再退回 `Svc.Objects.LocalPlayer`。

---

## 📁 文件说明

| 文件 | 说明 |
| --- | --- |
| `Malikahs_Well_77.lua` | 77 级「马利卡大井」老三速刷脚本（856 行） |
| `Star_ocean_89.lua` | 89 级「星海潜航」闪击练级脚本（894 行） |
| `Lapis_Manalis_90.lua` | 90 级「雪山奥窟冥魂石洞」刷本脚本（876 行） |
| `Ihuykatumu_91.lua` | 91 级「丛林竞流」练级 + 幻化脚本（873 行） |
| `Worqor_Zormor_93.lua` | 93 级「通天绝壁沃刻佐莫山」练级 + 幻化脚本（878 行） |
| `The_Skydeep_Cenote_95.lua` | 95 级「神圣禁地深空天坑」练级 + 幻化脚本（876 行） |
| `The_Clyteum_100.lua` | 100 级「军工要地」自动刷本脚本（895 行） |
| `Mistwake_100.lua` | 100 级「遗忘行路雾之迹」全流程刷本脚本（901 行） |
| `The_Underkeep_100.lua` | 100 级「王城古迹永护塔底」全流程刷本脚本（885 行） |
| `Dungeon_Template.lua` | 通用副本模板，改 Config + Route 即可套新副本（876 行） |
| `README.md` | 本说明文档 |

所有脚本均为 **UTF-8 无 BOM / CRLF**，可直接被 SND 的 GitHub 导入读取。

---

## 🧬 统一架构说明（九份脚本同构）

九份脚本（77 / 89 / 90 / 91 / 93 / 95 / 100×3）现在是**同一套骨架**，每份都是 41 个同名函数，只有 `Config` 和 `Route(Step)` 的内容不同。以后哪个本出 bug，改完一份就能照搬到其余八份。

```
┌─ Config（你要改的）           ZoneId / Name / MaxRuns / 箱子开关 / 修理配置
├─ Route(Step)（你要改的）      用 s.Wait / s.Pull / s.WaitNpc / s.Fight / s.Boss / s.Reset / s.ResetNpc / s.Chest / s.Cutscene 写路线
│                               ↓ 只是登记进 plan 表，加载时不发任何指令
├─ 工具层                       getZone / cond / addonOk / inCombat / isDead / isBusy / objName / objMaxHp
│                              getPlayerPos / distSqTo / isNearPos / safeTp / waitPinned / waitUntil / parseArgs
├─ 感知层                       countTrustNpcs / waitTrustNpcs / waitClearAggro
├─ 修理层                       checkRepair / repairBySelf / repairByNpc / autoRepair
├─ 开箱层                       isChestOpenable / findChest / lootChests（整轮 runLootedChests 去重）
├─ 战斗层                       isValidEnemyObj / hasValidEnemyTarget / findNearestEnemy / approachEnemy
│                              / maintainCombatTarget / waitCombat
├─ 进出本层                     queueDuty / leaveDuty（都带超时与重试）
└─ 主循环                       每轮：修理 → 排本 → runRoute → 退本，任一环节失败就停机
```

### 这版新增的「卡死防护」

| 环节 | 之前的风险 | 现在的行为 |
| --- | --- | --- |
| **排本** `queueDuty` | 读图慢时脚本会继续往下跑，刚落地就被当成打完了 | 读图最多等 **25 秒**，超时返回 `false` → 本轮跳过，主循环 `wait 2s` 后重新判断所在地图 |
| **退本** `leaveDuty` | 一次点不掉就卡在副本里干等 | 菜单最多重试 **10 次**（每次给 4 秒生效），10 次都没退出来就 `return false` → 主循环 `stopAll` **停机**，不傻站着 |
| **暴毙退本** | 复活黑屏期间退本菜单会被吞 | 退本前先等 `isDead()` / `isBusy()` 结束（最多 15 秒），再点搜索器 |
| **主循环** | 排本/退本失败后继续刷下一轮，越卡越乱 | 每一步都有返回值：`readyInDuty` / `runRoute` 的 `ok`·`stop`·`abort` / `leaveDuty` 的 bool，任一处失败即 `break` |
| **传送被状态吞** | 人物处于过场 / 读图 / 管道滑梯（`Condition 61` 强制位移）时 `/stp` 会被游戏忽略，脚本却以为已经传过去了，后续点位全错、流程直接跳过 | 新增 `isTpBlocked()` + `waitCanTp()`：发 `/stp` 前先等状态解除（最多 15 秒），连发 3 次仍未落位才告警继续；`waitPinned` 驻守期间遇到禁传状态也不瞎刷 `/stp` |

### 传送状态检测（`WaitMoveLock`）

```lua
local function isTpBlocked() return isBusy() or (Config.WaitMoveLock and cond(61)) end
```

- `isBusy()` = `Condition 35`（就绪/CD 中）或 `45`（读图）或 `51`（过场），这些状态下发 `/stp` 会被丢。
- `Condition 61` = **强制位移锁定**（管道、滑梯、被拽、剧情推人那类），只在 `WaitMoveLock = true` 时参与判定——因为有机关的本才需要等它。

`safeTp` 现在的流程：**状态未解除 → 先等（≤15s）→ 再传 → 校验是否落位 → 落位后又被吸进管道？这次不算失败，退回重来**。最多 3 次，全失败才打一行「试了3次还没落到位（离目标还有 x.x 米），先硬着头皮往下走」。

> ⚠️ 配置差异：**100 本（军工要地）默认 `WaitMoveLock = true`**，因为它有管道/滑梯；77 本、89 本、模板默认 `false`（闪击跳怪本没有这类机关，开着只会白白拖慢节奏）。你玩的副本里有管道、被拽、剧情推人，就把这项打开。

---

## 🔄 更新日志

### 2026-12-13（晚间·四）· 新增 95 级「神圣禁地深空天坑」
- **新增 `The_Skydeep_Cenote_95.lua`**：95 级副本「神圣禁地深空天坑」（地图 ID `1194`）练级 + 幻化脚本，31 步路线（`ResetNpc` ×13 / `Fight` ×11 / `Wait` ×3 / `Boss` ×3 / `Cutscene` ×1）。
- **单锚点管全程**：副本起点平地 `(180.49, -21.67, -47.81)`，避开 `Y=600/400` 高空点，距各波战斗点 123～463 米。
- 配置默认 `LootMidChests = false`（想开用 40.0 半径）、`WaitMoveLock = true`；与其余脚本同一套骨架（41 个同名函数）。
- 顺带核对命名：仓库内所有脚本与 README 已统一为「丛林竞流」（91 本 `Config.Name = "丛林竞流生息河岸"`），旧译名已全部清除。

### 2026-12-13（晚间·三）· 新增 93 级「通天绝壁沃刻佐莫山」
- **新增 `Worqor_Zormor_93.lua`**：93 级副本「通天绝壁沃刻佐莫山」（地图 ID `1193`）练级 + 幻化脚本，31 步路线（`Fight` ×12 / `ResetNpc` ×14 / `Boss` ×3 / `Wait` ×1 / `Cutscene` ×1）。
- **双平地锚点**拉亲信：一/二区用老三场地平地 `(-53.72, 378, -194.98)`，三区用副本起点平地 `(208.21, -10.89, 176.62)`——不用高空点、不越界，垂直地形里亲信不会卡夹层。
- 配置默认关道中箱（`LootMidChests = false`、`MidChestRange = 18.0`，山路窄易引怪）、`WaitMoveLock = true`。
- 与其余脚本同一套骨架（41 个同名函数）；README 章节按等级插入，模板顺延。

### 2026-12-13（晚间·二）· 新增 91 级「丛林竞流」练级 + 幻化
- **新增 `Ihuykatumu_91.lua`**：91 级副本「丛林竞流」（地图 ID `1167`）练级 + 幻化脚本，30 步路线（`Fight` ×11 / `WaitNpc` ×10 / `Wait` ×5 / `Boss` ×3 / `Cutscene` ×1）。
- 木筏段三波怪按 25 / 15 / 20 秒推进，再等 30 秒靠岸——秒数是给船到点留的余量，别改小。
- 配置 `LootMidChests = true`、`MidChestRange = 30.0`（本内空间窄）、`WaitMoveLock = true`（木筏/高空传送），与其余脚本同一套骨架（41 个同名函数）。

### 2026-12-13（晚间）· 新增 90 级「雪山奥窟冥魂石洞」
- **新增 `Lapis_Manalis_90.lua`**：90 级副本「雪山奥窟冥魂石洞」（地图 ID `1097`）刷绝龙诗 BiS 装备脚本，33 步路线（`Fight` ×10 / `WaitNpc` ×10 / `Pull` ×8 / `Boss` ×3 / `Wait` ×1 / `Cutscene` ×1）。
- 一区按矿车落点开怪、高空拉队友；二区 / 三区用固定锚点反复 `WaitNpc` 把亲信拉回，避免卡岔路。
- 配置默认 `LootMidChests = true`、`WaitMoveLock = true`（矿车/传送机关），与其余脚本同一套骨架（41 个同名函数）。
- README 增加专章与导入地址，模板章节顺延为 `7️⃣`。

### 2026-12-13（傍晚·二）· 新增 100 级「王城古迹永护塔底」
- **新增 `The_Underkeep_100.lua`**：100 级副本「王城古迹永护塔底」（地图 ID `1266`）全流程刷本，28 步路线（`Fight` ×12 / `ResetNpc` ×13 / `Boss` ×3）。
- 节奏是**每波小怪打完立刻回家拉亲信**：亲信掉队会导致 Boss 房门口不开战，所以 12 波小怪之间夹了 13 次 `s.ResetNpc`。
- 配置默认 `LootMidChests = true`、`WaitMoveLock = true`，与另外几份脚本同一套骨架（41 个同名函数）。
- README 增加专章与导入地址，模板章节顺延为 `6️⃣`。

### 2026-12-13（傍晚）· 新增 100 级「遗忘行路雾之迹」
- **新增 `Mistwake_100.lua`**：100 级副本「遗忘行路雾之迹」（地图 ID `1314`）全流程刷本，44 步路线（`Pull` ×20 / `ResetNpc` ×9 / `Fight` ×6 / `Boss` ×3 / `Chest` ×2）。
- 拉怪节奏为「两段拉 + 回拉 → `Fight` 清完」，每段之间用 `ResetNpc` 回安全点脱战等亲信，三个 Boss 全打，道中箱与 Boss 箱都收。
- 配置默认 `LootMidChests = true`、`WaitMoveLock = true`（本内有管道/滑梯），其余与其它脚本完全一致；九份成品 + 模板现在都是同一套骨架（41 个同名函数）。
- README 增加专章与导入地址，模板章节顺延为 `5️⃣`。

### 2026-12-13（午间）· 传送状态检测（防「传了但没传」导致流程跳过）
- **新增 `isTpBlocked()`**：`isBusy()`（`Condition 35` 就绪/CD、`45` 读图、`51` 过场）一律视为禁传；再按配置叠加 `Condition 61`（强制位移锁定：管道、滑梯、被拽、剧情推人）。
- **新增 `waitCanTp(timeout)`**：禁传时先等状态解除（默认最多 15 秒）再发 `/stp`，并打日志 `[传送] 检测到管道/滑梯或过场禁传状态，先等状态结束再传...`。
- **`safeTp` 重写**：最多 3 次「等状态 → 传送 → 校验落位」；**如果落位后又被吸进管道/进过场，这次不算失败，退回重来**（`tries = tries - 1`），避免把状态导致的一次失败当成真实失败；三次都没落位才告警继续。
- **`waitPinned` 加保护**：拉怪驻守期间遇到禁传状态时不再反复刷 `/stp`（刷了也无效还会刷屏）。
- **新增 `Config.WaitMoveLock`（默认随本不同）**：100 本军工要地 **`true`**（有管道/滑梯），77 本、89 本、模板 **`false`**。

### 2026-12-13（凌晨）· 四份脚本架构统一 + 进退本防卡死
- **架构统一**：89 本 / 100 本 / 77 本 / 模板现在都是同一套骨架（Config + Route(Step) + plan/`runRoute` + 39 个同名函数），从 89 本里删坐标改路线的时代结束——以后修 bug 改一份、照搬其余三份即可。
- **排本加超时**：queueDuty 等读图最多 **25 秒**，超时 `return false`，主循环跳过本轮并重新判断所在地图，不会出现「刚落地就被当成打完直接秒退」。
- **退本加重试**：leaveDuty 菜单最多重试 **10 次**（每次 4 秒生效），10 次都退不出来就 `return false` → 主循环停机，不再卡在副本里干等。
- **暴毙也能正常退本**：退本前先等死亡/读条状态结束（≤15 秒），复活黑屏不会再吞掉退本菜单。
- **注释重写**：全部换成口语化说明（"先站商人脸上敲个 /tpsave"、"重试 10 次都没退出来，先停机省得傻站着"），改配置时不用再猜字段含义。

### 2026-12-12（深夜·三次）· 索敌优化 + 稳目标机制（四份脚本同步）
- **不再索到门口没刷的怪**：Boss 扫描半径 `40 米 → 30 米`，并新增 `preferMaxHp` —— 打 Boss 时在候选里**优先锁 `MaxHp` 最高的那个**（读不到 `MaxHp` 才回退按距离最近），闪击本里门口那几只残血小怪、远处待刷的怪不会再被优先选中。
- **统一敌对判定收口到** `IsValidEnemyObj`：`IsTargetable` + `SubKind == 5` + `BattleNpc` + `o:IsHostile()` + 存活，四项全过才算候选；战斗中重锁时额外要求 `StatusFlags` 里有 `InCombat`，不会锁到紫线外跳过的小怪。
- **新增稳目标机制** `maintainCombatTarget`：战斗中每 0.5s 检查一次「当前目标是否仍是有效敌对且已进战」，**连续 1 秒没有有效目标就静默补锁**最近的已进战敌人，并打一行 `战斗中掉目标，自动重锁: XXX`。掉目标（被 ACR 抢走、目标死亡、被 Bossmod 清目标）不会让输出停摆，也不会误锁到外面。
- **锁定也更严**：`hasValidEnemyTarget` 用于判断「当前目标还算不算数」，`waitCombat` 的进战循环与小怪二段脱战循环都接入了稳目标逻辑。
### 2026-12-12（深夜·二次）· 敌我 NPC 区分（四份脚本同步）
- **索敌前先判敌我**：`FindNearestEnemy` 现在在对象筛选阶段就硬性要求 `o.SubKind == 5`（BattleNpc 里真正能打的子类型），并额外用方法调用 `o:IsHostile() == true` 二次确认敌对。亲信队友（`SubKind == 9`）、友方 NPC、中立物件一律进不了候选，不会出现「传送到亲信身上然后一直不开怪」。
- **名称读取修正**：新增 `objName` / `GetObjName`，正确取 `o.Name.TextValue`（`SeString` 的文本）后再 `tostring`，之前直接 `tostring(o.Name)` 在部分对象上会拿到类型名而不是真实名字——影响箱子名判断和日志里的目标名。
- **日志更可信**：扫描日志与停机告警里的目标名现在是真实名字（如 `已看到 XXX 但仍未进战`），排查时能直接对上是哪只怪。
- 影响范围：模板、77 本、89 本、100 本四份同步；`SubKind == 5` 的判定让「区分敌我 NPC」从“靠 `IsHostile` 兜”变成“先按类型筛，再按敌对确认”。

### 2026-12-12（深夜）· 索敌判定重写（四份脚本同步）
- **不再依赖 `/targetenemy`**：新增 `FindNearestEnemy` / `findNearestEnemy`，直接遍历 `Svc.Objects`，只认 `BattleNpc` 且 `SubKind == 5`（或 `IsHostile`）的**存活 + `IsTargetable`** 目标，按距离挑最近的一个；Boss 扫描 40 米、小怪 25～20 米，高度差 ≤15 米，避免选到尸体、友方 NPC 或隔壁高台的怪。
- **三级开怪兜底**：扫描到目标先锁定（`Svc.Targets.Target = enemy` + `Interact()`）→ 0.8s 后仍未进战就 `ApproachEnemy` 贴到目标 3.5 米再交互 → 5s 还没进战补一记 `/gaction 自动攻击`，三档都失败才判定异常。
- **停机告警更准**：Boss 未进战时区分「周围 40 米内根本没扫到可攻击目标（可能漏怪/卡触发）」和「扫到了但打不进战斗（检查 ACR 或目标状态）」两句话，再 `stopAll` 原地停机不退本。
- **模板新增 `LootBossChest`**：Boss 箱与道中箱彻底分开控制——`LootBossChest` 管 Boss 箱，`LootMidChests` 管道中箱；77 本速刷可直接关掉 Boss 箱以省时间。

### 2026-12-12（夜间·新增 77 本）· 马利卡大井老三速刷
- **新增 `Malikahs_Well_77.lua`**：77 级「马利卡大井」（地图 ID `836`）老三速刷，跳过全部小怪与老一老二，只打经验最高的老三，可直接用于 77→89 级练级，之后无缝接 `Star_ocean_89.lua` 练到 100。
- 路线仅 4 个点：起点 → 高台拉 NPC → 老三门前 → 老三；`Route(Step)` 只用 `s.Wait` / `s.WaitNpc` / `s.Boss`。
- 新增 `LootBossChest` 开关：`true` 打完老三顺手开箱，`false` 不开箱直接退本（纯速刷经验 / 亲信等级推荐）。
- 与另外两份成品脚本共用同一套修理、排本 / 退本、传送校验与「Boss 未进战原地停机」逻辑。

### 2026-12-12（夜间）· 选中 Boss 指令重写 + 传送校验（三份脚本同步）
- **`/battletarget` → 清目标 + `/targetenemy`**：进 Boss 点/小怪点先 `Svc.Targets.Target = nil`，再用原生 `/targetenemy` 选最近敌人；`GetTargetDistSq()` / `targetDistSq()` 读到距离后才 `/ac 自动攻击`，小怪 20 米、Boss 35 米内才补一次 `/ftptotar`，避免锁到远处目标或空放技能。
- **Boss 未进战改为原地停机**：`HandleBoss` / `waitCombat` 改为三态返回 `ok / stop / abort`，未进战返回 `stop` 并置 `stopAll` —— 停在副本里不退还，方便现场看漏怪或站位；死亡/出本仍是 `abort`。
- **传送带校验重试**：`SafeTeleport` / `safeTp` 连发最多 3 次 `/stp`，用 `IsNearPos`（水平 3 米 / 垂直 12 米）逐次校验，3 次未到位播报剩余距离后继续。
- **Boss 开打等待放宽**：89 本 Boss 步骤 `10s → 12s`，100 本老一/老二 `12s`、老三 `15s`，给刷怪和读条多留余量。
- **整轮开箱去重**：100 本与模板新增 `RUN_LOOTED_CHESTS` / `runLootedChests`，每轮开始清空，开过的箱子整轮不再重复顶。

### 2026-12-12（下午·二次更新）· 开箱去重升级：整轮记忆，彻底不重复开箱

- **修掉「同一个箱子反复开」**：开完的宝箱要过约 2 秒才消失，旧逻辑是「不可交互或同坐标试满 2 次」才写进 `skip`，那 2 秒里同一箱子会被反复扫到、反复传送过去点。现在新增**整轮记忆表**（89/100 本为 `RUN_LOOTED_CHESTS`，模板为 `runLootedChests`）：**只要检测到并处理过就记为已开**，后续扫描直接用这张表当 `skipKeys`，开过的箱子不会再被选中；每轮进本（阶段 3 / `runRoute()` 开头）清空一次，跨轮不残留、不会漏掉新一轮的箱子。
- **传送后先校验距离再交互**：新增 `DistSqTo(x,y,z)`，`/stp` 过去后确认**离箱子 3 米内**（平方距离 ≤ 9.0）才选中并交互，避免传送偶尔没生效时隔着半张地图硬点；点不到就再试一次，最多 2 次。
- **只点真的宝箱**：`Svc.Targets.Target = chest` 之后读目标名，**必须含「宝箱」**才执行 `Entity.Target:Interact()`，防止误点到旁边的怪或物件。
- **坐标键加入高度**：去重 key 从 `X_Z` 改为 `X_Y_Z`（`%.1f_%.1f_%.1f`），避免 X/Z 相同但上下楼层的两个箱子互相误判成同一个。
- **失败不再死磕**：两次仍未靠近或未选中时打印 `[宝箱] 两次未能靠近或选中该宝箱，跳过`，然后继续路线，不会在原地卡住。
- **注释同步**：100 本 `LOOT_MID_CHESTS` / `MID_CHEST_RANGE`、模板 `LootMidChests` / `MidChestRange` 的说明补上「仅开关为 true 时生效」，避免误以为关掉开关也还会扫箱子。

### 2026-12-12（下午）· 开箱逻辑重写（三份脚本同步）

- **开箱不再盲点**：原来的 `/target 宝箱` + `/interact` 换成对象表扫描 + 真实交互判定——`findChest` 认名字含「宝箱」/`Treasure`/`ObjectKind == 6` 的实体，按距离 + 高度差 ≤15 米挑最近的，`IsTargetable` 判定是否还能开，`Svc.Targets.Target = chest` 后调 `Entity.Target:Interact()`（失败回退 `/target 宝箱`）。
- **开过的箱子自动跳过**：开完再校验一次可交互性，不可交互就写进 `skip`，同一坐标最多试 2 次；89 本单轮最多找 4 次、100 本最多 6 次，避免在已开的箱子上反复顶。
- **100 本新增道中开箱开关**：`LOOT_MID_CHESTS`（默认 `true`）+ `MID_CHEST_RANGE`（默认 `45.0` 米），清完小怪顺手收周围箱子；扫描中一旦进战斗立即停手继续路线。
- **模板同步**：`Config` 增加 `LootMidChests` / `MidChestRange`，`s.Chest` 与清怪段共用同一套开箱检测，`s.Boss` 击杀后自动摸 Boss 箱。

### 2026-12-12（午间）· 通用模板更新 v2（拉怪驻守 + 漏怪兜底）
- **新增 `s.Pull(x,y,z,秒,"备注")` 拉怪驻守**：等待期间每 `0.35s` 校验一次坐标，偏离点位超过 **2.5 米**（被 Bossmod 自动走位、突进技能拽跑，或 `/stp` 被吞）立刻补发 `/stp` 拉回原地，解决“拉怪被拽偏 / 传送没生效导致漏拉第二批”的问题。
- **`s.Fight` 支持当漏怪兜底**：等待窗口内没进战只打日志跳过（`没触发战斗（可能已清空或未刷怪），继续下一步`），所以可以在清怪段后面补一条“保险回跳”去补清漏怪；`s.Boss` 没进战则会告警并中止本轮，避免 Boss 不刷新时原地空等。
- **路线改成“先登记再执行”**：`Route(Step)` 只往 `plan` 表里登记点位（`add()` 构建，加载时不发任何指令），由 `runRoute()` 逐条执行，并在每条前播报 `[路线 i/N] 备注`；`Route` 为空时直接提示 `Route 里还没有填路线点位！` 后退出。
- 模板现已同时兼容闪击跳怪本和清小怪本，`Route` 里给了两套可切换的示例。

### 2026-12-12（午间）· 100 级「军工要地」脚本更新
- **拉怪防跑偏**：拉怪和触发点位改成实时盯位置（新增 `pull_wait` 动作 + `WaitPinned`），等待期间如果被自动走位、突进技能拽跑，或者传送偶尔没生效，会自动把人拉回原点站稳，减少漏拉第二批怪的情况。
- **三区防漏怪兜底**：在三区第一波清完后增加了一次保险回跳，万一漏掉第二批怪会自动回去补清，防止后面小怪和老三刷不出来导致卡进度（正常不漏怪时整把仅多花约 5～6 秒）。
- **新增进度播报与异常提醒**：聊天框会实时显示当前步数（`[路线 12/43] 备注`），遇到 Boss 没刷出来或未进战时会直接提示并中止，不再原地干等。

### 2026-12-12 · 新增通用模板 + 修理流程修复
- 新增 `Dungeon_Template.lua`：`Config` + `Route(Step)` 两块配置即可套新副本，内置 8 种路线动作。
- 修复 89 / 100 两个脚本的自修流程：先等脱战空闲、多命令重试、修完校验耐久，修理失败直接停机（不再“跳过修理照样进本”）。

### 2026-12-11 · 新增 100 级军工要地
- 新增 `The_Clyteum_100.lua`：7.5 军工要地（地图 ID 1345）自动刷本，含小怪战 / 过场等待 / 分段摸箱。
- README 改为双脚本合集结构，89 本的导入地址保持不变。

### v2（89 本）
- 新增亲信 NPC 到位检测（`CountNearbyTrustNPCs`，15 米内 ≥3 个）。
- 新增宝箱搜索去重（同一宝箱实体最多尝试 2 次）。
- `IsBusy()` 补入 `Condition 35`，退本 / 读图判定更稳。
- 脱战轮询 `0.5s → 0.3s`；三区收尾流程与滑梯触发等待细化。

### v1（89 本）
- 首个版本：三 Boss 闪击路线 + 自动摸箱 + 双模式智能维修。

---

## ⚠️ 注意

- 脚本依赖第三方插件与坐标瞬移，请自行确认插件版本与国服客户端匹配；副本 ID / 坐标随版本变动，客户端大版本更新后可能需要重新校准 `STEPS`。
- 建议先在副本内手动跑 1～2 轮确认路线、NPC 与维修配置无误，再开自动循环。
- 100 本含道中小怪战，建议在 ACR 中开启自动减伤，并确认 `Bossmod` 已支持 7.5 军工要地机制。
- 使用任何自动化工具均有不可预知风险，请自行评估并承担相应后果。
