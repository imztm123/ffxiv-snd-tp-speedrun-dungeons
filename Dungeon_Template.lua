-- FF14 国服剧情辅助器刷本模板 (SND v15.20 + XTP + Bossmod + ACR)
-- 用法：把剧情辅助器快捷键设为 [ ，手动打开选中一次目标副本再启动；只改下面【配置】和【路线】两块就行。

-- ==================== 1. 基础配置 ====================
local Config = {
    ZoneId       = 0,           -- 必填：副本的地图ID (例如星海潜航是 978，军工要地是 1345)
    Name         = "新副本",     -- 聊天框提示用，随便填
    MaxRuns      = 50,          -- 刷几轮停

    RepairAt     = 30,          -- 耐久低于多少%才修
    RepairMode   = "npc",       -- "npc" 找商人修 / "self" 自己用暗物质修
    NpcName      = "杂用商人",   -- 找NPC修时的目标名字（提前站它旁边）
    NpcMenuIndex = 5,           -- NPC对话里“修理”排第几项，从0开始数（纯修理工没菜单填0）
    UseTpLoad    = false,       -- 怕退本偏移够不到NPC，可先在NPC旁 /tpsave，再把这里改 true
}

-- ==================== 2. 副本路线 ====================
-- 照着顺序一行写一个点，常用动作：
--   s.Wait(x, y, z, 秒数)              瞬移后等几秒
--   s.WaitNpc(x, y, z, "备注")         等3个亲信队友传过来（默认最多等15秒，也可在后面加秒数）
--   s.Fight(x, y, z, "备注")           清小怪，打完脱战才走
--   s.Boss(x, y, z, "老一")            打Boss，打完自动摸附近箱子
--   s.Reset(x, y, z)                   回安全点脱战清仇恨
--   s.ResetNpc(x, y, z, "备注")        先脱战，再等亲信传过来
--   s.Chest(x, y, z)                   单独摸一次箱子（箱子离Boss太远时用）
--   s.Cutscene(x, y, z)                关底过场/退本前缓冲
local function Route(s)
    -- 下面这几行是示例，换成你自己抓的坐标即可：
    -- s.WaitNpc(-805.0087, 0.3000, 864.0624, "起点")
    -- s.Wait(-804.7700, 0.0000, 806.3196, 5)
    -- s.Fight(-805.9538, 0.0000, 801.1730, "第一波小怪")
    -- s.Reset(-3.0425, 200.0000, 598.6243)
    -- s.Boss(-6.5740, 164.0000, 458.6206, "老一")
    -- s.Chest(-614.4762, 0.0000, 557.6616)
    -- s.Cutscene(759.9755, 61.0664, -744.4114)
end

-- ==================== 以下为通用逻辑，换本一般不用动 ====================

local function log(msg)
    yield("/echo " .. msg)
end

local function safe(fn, fallback)
    local ok, res = pcall(fn)
    if ok and res ~= nil then return res end
    return fallback
end

local function getZone()   return safe(function() return Svc.ClientState.TerritoryType end, 0) end
local function cond(id)    return safe(function() return Svc.Condition[id] == true end, false) end
local function addonOk(n)  return safe(function() local a = Addons.GetAddon(n) return a ~= nil and a.Ready end, false) end
local function inCombat()  return cond(26) end
local function isDead()    return cond(2) end
local function isBusy()    return cond(35) or cond(45) or cond(51) end

local function targetName()
    return safe(function()
        local t = Svc.Targets.Target
        return (t and t.Name) and tostring(t.Name) or nil
    end, nil)
end

local function waitUntil(checkFn, timeout, step)
    step = step or 0.2
    local t = 0
    while t < timeout do
        if checkFn() then return true end
        yield("/wait " .. tostring(step))
        t = t + step
    end
    return checkFn()
end

-- 兼容把秒数放第4位或备注放第4位两种写法，防止填反报错
local function parseArgs(a, b, defaultSec)
    if type(a) == "number" then
        return a, b or ""
    end
    return b or defaultSec, a or ""
end

-- 新版里 LocalPlayer 可能读不到，优先走 Entity.Player
local function getPlayerPos()
    return safe(function()
        if Entity and Entity.Player and Entity.Player.Position then
            return Entity.Player.Position
        end
        if Svc.Objects and Svc.Objects.LocalPlayer and Svc.Objects.LocalPlayer.Position then
            return Svc.Objects.LocalPlayer.Position
        end
        return nil
    end, nil)
end

-- 剧情辅助器里 Svc.Party 是空的，直接扫对象表里 SubKind == 9 的亲信NPC
local function countTrustNpcs(range)
    local p = getPlayerPos()
    if not p then return 0 end
    local r2 = range * range
    return safe(function()
        local n, len = 0, Svc.Objects.Length
        if type(len) ~= "number" then return 0 end
        for i = 0, len - 1 do
            local o = Svc.Objects[i]
            if o and o.SubKind == 9 and o.Position then
                local kind = tostring(o.ObjectKind)
                if string.find(kind, "BattleNpc") or kind == "2" then
                    local dx = o.Position.X - p.X
                    local dy = o.Position.Y - p.Y
                    local dz = o.Position.Z - p.Z
                    if dx * dx + dy * dy + dz * dz <= r2 then
                        n = n + 1
                    end
                end
            end
        end
        return n
    end, 0)
end

local function waitTrustNpcs(timeout, note)
    if note ~= "" then log("[路线] 等亲信到位: " .. note) end
    local t = 0
    while t < timeout do
        if getZone() ~= Config.ZoneId or isDead() then return end
        local n = countTrustNpcs(15.0)
        if n >= 3 then
            log(string.format("[路线] 亲信已到位 (%d/3, %.1fs)", n, t))
            return
        end
        yield("/wait 0.3")
        t = t + 0.3
    end
    log(string.format("[路线] 等亲信超时 (当前 %d/3)，继续走", countTrustNpcs(15.0)))
end

local function waitClearAggro(timeout, settleSec)
    log("[路线] 等脱战清仇恨...")
    local t = 0
    while inCombat() and t < timeout do
        if getZone() ~= Config.ZoneId or isDead() then return end
        yield("/wait 0.3")
        t = t + 0.3
    end
    if settleSec and settleSec > 0 then
        yield("/wait " .. tostring(settleSec))
    end
end

-- -------------------- 修理 --------------------
local function checkRepair(threshold)
    local count = safe(function()
        local list = Inventory.GetItemsInNeedOfRepairs(threshold)
        return list and list.Count or 0
    end, 0)
    return (type(count) == "number" and count > 0), count
end

local function repairBySelf()
    log("[修理] 准备自修...")
    waitUntil(function() return not isBusy() and not inCombat() end, 5.0, 0.3)

    local cmds = { "/gaction 修理", "/通用技能 修理", "/gaction 修理" }
    for i = 1, 3 do
        if addonOk("Repair") then break end
        yield(cmds[i])
        waitUntil(function() return addonOk("Repair") end, 2.5, 0.2)
    end

    if not addonOk("Repair") then
        log("[修理] 没打开修理面板，检查下是不是在坐骑上或忙碌中")
        return false
    end

    yield("/wait 0.3")
    yield("/callback Repair true 0")

    waitUntil(function()
        return addonOk("SelectYesno") or not checkRepair(Config.RepairAt)
    end, 2.0, 0.2)

    if addonOk("SelectYesno") then
        yield("/callback SelectYesno true 0")
        yield("/wait 0.6")
    end

    -- 等修理读条结束且耐久刷上去
    local t = 0
    while t < 8.0 do
        if not checkRepair(Config.RepairAt) and not cond(27) and t >= 0.9 then
            break
        end
        yield("/wait 0.3")
        t = t + 0.3
    end

    if addonOk("Repair") then
        yield("/callback Repair true -1")
        yield("/wait 0.8")
    end

    local stillNeed, left = checkRepair(Config.RepairAt)
    if stillNeed then
        log(string.format("[修理] 自修没成功，还有 %d 件低于 %d%%，检查暗物质或生产等级", left, Config.RepairAt))
        return false
    end

    log("[修理] 自修完成")
    return true
end

local function repairByNpc()
    log("[修理] 找 " .. Config.NpcName .. " 修装备...")
    waitUntil(function() return not isBusy() and not inCombat() end, 5.0, 0.3)

    if Config.UseTpLoad then
        yield("/tpload")
        yield("/wait 0.8")
    end

    yield("/target " .. Config.NpcName)
    yield("/wait 0.3")
    if not targetName() then
        log("[修理] 附近没找到【" .. Config.NpcName .. "】")
        return false
    end

    yield("/ftptotar")
    yield("/wait 0.5")
    yield("/interact")
    yield("/wait 0.8")

    for _ = 1, 3 do
        if not addonOk("Talk") then break end
        yield("/callback Talk true 0")
        yield("/wait 0.5")
    end

    if addonOk("SelectIconString") then
        yield("/callback SelectIconString true " .. tostring(Config.NpcMenuIndex))
        yield("/wait 0.6")
    elseif addonOk("SelectString") then
        yield("/callback SelectString true " .. tostring(Config.NpcMenuIndex))
        yield("/wait 0.6")
    end

    if not waitUntil(function() return addonOk("Repair") end, 3.0, 0.2) then
        log("[修理] 对话了但没弹出修理界面，检查 NpcMenuIndex 填得对不对")
        return false
    end

    yield("/wait 0.3")
    yield("/callback Repair true 0")

    waitUntil(function()
        return addonOk("SelectYesno") or not checkRepair(Config.RepairAt)
    end, 2.0, 0.2)

    if addonOk("SelectYesno") then
        yield("/callback SelectYesno true 0")
        yield("/wait 0.6")
    end

    local t = 0
    while t < 5.0 do
        if not checkRepair(Config.RepairAt) and t >= 0.6 then break end
        yield("/wait 0.3")
        t = t + 0.3
    end

    if addonOk("Repair") then
        yield("/callback Repair true -1")
        yield("/wait 0.8")
    end

    local stillNeed, left = checkRepair(Config.RepairAt)
    if stillNeed then
        log(string.format("[修理] NPC修理没成功，还有 %d 件低于 %d%%", left, Config.RepairAt))
        return false
    end

    log("[修理] NPC修理完成")
    return true
end

local function autoRepair()
    local need, count = checkRepair(Config.RepairAt)
    if not need then
        log(string.format("[修理] 耐久都高于 %d%%，直接排本", Config.RepairAt))
        return true
    end
    log(string.format("[修理] 有 %d 件装备低于 %d%%，开始修理 (%s)", count, Config.RepairAt, Config.RepairMode))
    if Config.RepairMode == "npc" then return repairByNpc() end
    if Config.RepairMode == "self" then return repairBySelf() end
    log("[修理] RepairMode 只能填 npc 或 self")
    return false
end

-- -------------------- 摸箱 & 战斗 --------------------
local function getChestId()
    return safe(function()
        local t = Svc.Targets.Target
        if t and t.Name and string.find(tostring(t.Name), "宝箱") then
            return tostring(t.EntityId)
        end
        return nil
    end, nil)
end

local function lootChests()
    local tried = {}
    yield("/wait 1.2")
    for _ = 1, 3 do
        yield("/target 宝箱")
        yield("/wait 0.25")
        local id = getChestId()
        if not id or (tried[id] or 0) >= 2 then break end
        tried[id] = (tried[id] or 0) + 1
        yield("/ftptotar")
        yield("/wait 0.4")
        yield("/interact")
        yield("/wait 1.0")
    end
end

local function waitCombat(engageTimeout, attackDelay, note, isBoss)
    local tag = isBoss and "[Boss]" or "[小怪]"
    if note ~= "" then log(tag .. " 开打: " .. note) end

    local t = 0
    while not inCombat() and t < engageTimeout do
        if isDead() or getZone() ~= Config.ZoneId then return false end
        if t >= attackDelay then
            yield("/battletarget")
            yield("/wait 0.2")
            yield("/ac 自动攻击")
        end
        yield("/wait 0.5")
        t = t + 0.5
    end

    while inCombat() do
        if isDead() then
            log(tag .. " 阵亡，结束本轮")
            return false
        end
        if getZone() ~= Config.ZoneId then return false end
        yield("/wait 0.5")
    end

    if isBoss then
        log(tag .. " 击杀完成，摸箱")
        lootChests()
    else
        -- 防止两波小怪之间短暂脱战误判
        yield("/wait 1.0")
        while inCombat() do
            if isDead() or getZone() ~= Config.ZoneId then return false end
            yield("/wait 0.5")
        end
    end
    return true
end

-- -------------------- 进出副本 --------------------
local function queueDuty()
    log("[排本] 打开剧情辅助器")
    if not addonOk("DawnStory") then
        yield("/send OEM_4")
    end
    if not waitUntil(function() return addonOk("DawnStory") end, 3.0, 0.2) then
        log("[排本] 没弹出剧情辅助器，检查游戏窗口有没有激活")
        return
    end
    yield("/wait 0.8")

    for i = 1, 3 do
        if getZone() == Config.ZoneId or isBusy() or addonOk("ContentsFinderConfirm") then break end
        log(string.format("[排本] 尝试点击进入 (%d/3)", i))
        yield("/callback DawnStory true 14")
        yield("/wait 1.5")
    end

    if addonOk("ContentsFinderConfirm") then
        yield("/wait 0.5")
        yield("/callback ContentsFinderConfirm true 8")
        yield("/wait 0.8")
        if addonOk("ContentsFinderConfirm") then
            yield("/callback ContentsFinderConfirm true 0")
        end
    end

    waitUntil(function() return getZone() == Config.ZoneId and not isBusy() end, 20.0, 0.5)
    yield("/wait 3.0")
end

local function leaveDuty()
    log("[退本] 本轮结束，退出副本")
    if not addonOk("ContentsFinderMenu") then
        yield("/任务搜索器")
    end
    if waitUntil(function() return addonOk("ContentsFinderMenu") end, 3.0, 0.2) then
        yield("/callback ContentsFinderMenu true 0")
        yield("/wait 0.5")
        if addonOk("SelectYesno") then
            yield("/callback SelectYesno true 0")
        end
    end
    while getZone() == Config.ZoneId or isBusy() do
        yield("/wait 0.5")
    end
    yield("/wait 2.0")
end

-- -------------------- 路线执行器 --------------------
local aborted = false

local function tp(x, y, z)
    if aborted or getZone() ~= Config.ZoneId or isDead() then
        aborted = true
        return false
    end
    yield(string.format("/stp %.4f %.4f %.4f %d", x, y, z, Config.ZoneId))
    yield("/wait 0.35")
    return true
end

local Step = {}

function Step.Wait(x, y, z, a, b)
    if not tp(x, y, z) then return end
    local sec = parseArgs(a, b, 1.0)
    yield("/wait " .. tostring(sec))
end

function Step.WaitNpc(x, y, z, a, b)
    if not tp(x, y, z) then return end
    local sec, note = parseArgs(a, b, 15.0)
    waitTrustNpcs(sec, note)
end

function Step.Reset(x, y, z, a, b)
    if not tp(x, y, z) then return end
    local sec = parseArgs(a, b, 12.0)
    waitClearAggro(sec, 1.0)
end

function Step.ResetNpc(x, y, z, a, b)
    if not tp(x, y, z) then return end
    local sec, note = parseArgs(a, b, 15.0)
    if inCombat() then waitClearAggro(10.0, 0.5) end
    waitTrustNpcs(sec, note)
end

function Step.Fight(x, y, z, a, b)
    if not tp(x, y, z) then return end
    local sec, note = parseArgs(a, b, 3.0)
    if not waitCombat(sec, 1.0, note, false) then aborted = true end
end

function Step.Boss(x, y, z, a, b)
    if not tp(x, y, z) then return end
    local sec, note = parseArgs(a, b, 10.0)
    if not waitCombat(sec, 1.5, note, true) then aborted = true end
end

function Step.Chest(x, y, z)
    if not tp(x, y, z) then return end
    lootChests()
end

function Step.Cutscene(x, y, z, a, b)
    if not tp(x, y, z) then return end
    local sec = parseArgs(a, b, 10.0)
    yield("/wait 2.0")
    waitUntil(function() return not isBusy() end, sec, 0.5)
end

-- -------------------- 主循环 --------------------
if Config.ZoneId == 0 then
    log("[脚本] 请先在顶部 Config 里填好副本的 ZoneId！")
    return
end

for run = 1, Config.MaxRuns do
    log(string.format("[脚本] ====== 第 %d / %d 轮 (%s) ======", run, Config.MaxRuns, Config.Name))

    if getZone() ~= Config.ZoneId then
        if not autoRepair() then
            log("[脚本] 修理没通过，已停机防翻车")
            break
        end
        queueDuty()
    end

    if getZone() == Config.ZoneId then
        aborted = false
        Route(Step)
    end

    if getZone() == Config.ZoneId then
        leaveDuty()
    end
end