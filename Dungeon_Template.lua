-- FF14 国服剧情辅助器通用刷本模板 (SND v15.20 + XTP + Bossmod + ACR)
-- 兼容闪击跳怪本与清小怪本。
-- 用法：把剧情辅助器快捷键设为 [ ，手动打开选中一次目标副本再启动；只改【配置】和【路线】两块就行。

-- ==================== 1. 基础配置 ====================
local Config = {
    ZoneId        = 0,          -- 必填：副本的地图ID (例如星海潜航是 978，军工要地是 1345)
    Name          = "新副本",    -- 聊天框提示用，随便填
    MaxRuns       = 50,         -- 刷几轮停

    LootMidChests = false,      -- 道中自动开箱开关：true = 清完小怪顺手开周围箱子（适合清怪本），false = 关闭、只开Boss箱（闪击跳怪本务必填 false）
    MidChestRange = 45.0,       -- 道中宝箱扫描半径（米，仅 LootMidChests = true 时生效）；漏箱可调大，误引怪请调小

    RepairAt      = 30,         -- 耐久低于多少%才修
    RepairMode    = "npc",      -- "npc" 找商人修 / "self" 自己用暗物质修
    NpcName       = "杂用商人",  -- 找NPC修时的目标名字（提前站它旁边）
    NpcMenuIndex  = 5,          -- NPC对话里“修理”排第几项，从0开始数（纯修理工没菜单填0）
    UseTpLoad     = false,      -- 怕退本偏移够不到NPC，可先在NPC旁 /tpsave，再把这里改 true
}

-- ==================== 2. 副本路线 ====================
-- 按顺序一行写一个点，闪击本和清怪本按需混用：
--   s.Wait(x, y, z, 秒数, "备注")      普通等待（高空中转、等过图/滑梯、不拉怪的触发点）
--   s.Pull(x, y, z, 秒数, "备注")      拉怪/触发定点等待（期间防自动走位、突进拉偏或吞传送）
--   s.WaitNpc(x, y, z, "备注")         等3个亲信队友传过来（默认最多等15秒，可再加秒数）
--   s.Fight(x, y, z, "备注")           清小怪（打完脱战才走，开启 LootMidChests 时顺手摸周围道中箱子）
--   s.Boss(x, y, z, "老一")            打Boss，打完自动摸Boss箱子（若超时未进战会原地停机不退本）
--   s.Reset(x, y, z)                   回安全点脱战清仇恨
--   s.ResetNpc(x, y, z, "备注")        先脱战，再等亲信传过来
--   s.Chest(x, y, z)                   单独摸一次指定位置附近的箱子（箱子离清怪点太远时可手动补）
--   s.Cutscene(x, y, z)                关底过场/退本前缓冲
local function Route(s)
    -- 闪击本示例（只跳怪打Boss）：
    -- s.Wait(-3.0425, 200.0000, 598.6243, 2, "起点")
    -- s.Reset(-3.0425, 200.0000, 598.6243, "回起点清仇恨")
    -- s.WaitNpc(-5.7527, 164.0000, 493.7488, "老一门前")
    -- s.Boss(-6.5740, 164.0000, 458.6206, "老一")

    -- 清怪本示例（连拉两批怪 + 防漏怪兜底）：
    -- s.WaitNpc(-805.0087, 0.3000, 864.0624, "起点")
    -- s.Pull(562.6063, 6.0269, -218.6480, 3.0, "拉第一批")
    -- s.Pull(542.6068, 6.0001, -277.7454, 3.5, "拉第二批")
    -- s.Fight(562.6437, 6.0269, -204.4862, "回NPC身边清怪")
    -- s.Fight(542.6068, 6.0001, -277.7454, "保险回跳防漏怪", 3.5)
    -- s.Boss(759.8558, 61.0000, -809.8893, "老三", 15.0)
    -- s.Cutscene(759.9755, 61.0664, -744.4114, "通关出口")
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

local function getZone()  return safe(function() return Svc.ClientState.TerritoryType end, 0) end
local function cond(id)   return safe(function() return Svc.Condition[id] == true end, false) end
local function addonOk(n) return safe(function() local a = Addons.GetAddon(n) return a ~= nil and a.Ready end, false) end
local function inCombat() return cond(26) end
local function isDead()   return cond(2) end
local function isBusy()   return cond(35) or cond(45) or cond(51) end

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

local function distSqTo(x, y, z)
    local p = getPlayerPos()
    if not p then return 0 end
    local dx, dy, dz = p.X - x, p.Y - y, p.Z - z
    return dx * dx + dy * dy + dz * dz
end

local function isNearPos(x, y, z)
    local p = getPlayerPos()
    if not p then return true end
    local dx, dy, dz = p.X - x, p.Y - y, p.Z - z
    return (dx * dx + dz * dz) <= 9.0 and math.abs(dy) <= 12.0
end

local function safeTp(x, y, z)
    if getZone() ~= Config.ZoneId then return false end
    for _ = 1, 3 do
        yield(string.format("/stp %.4f %.4f %.4f %d", x, y, z, Config.ZoneId))
        yield("/wait 0.45")
        if isNearPos(x, y, z) then return true end
    end
    log(string.format("[警告] 传送3次仍未落到位 (距目标 %.1f米)", math.sqrt(distSqTo(x, y, z))))
    return true
end

local function targetDistSq()
    local p = getPlayerPos()
    if not p then return nil end
    return safe(function()
        local t = Svc.Targets.Target
        if t and t.Position then
            local dx, dy, dz = t.Position.X - p.X, t.Position.Y - p.Y, t.Position.Z - p.Z
            return dx * dx + dy * dy + dz * dz
        end
        return nil
    end, nil)
end

-- 等待期间盯紧坐标，偏离超过 2.5 米立刻拉回，防自动走位/突进拽跑或传送被吞
local function waitPinned(x, y, z, sec)
    local t, step = 0, 0.35
    while t < sec do
        if getZone() ~= Config.ZoneId or isDead() then return end
        if distSqTo(x, y, z) > 6.25 then
            yield(string.format("/stp %.4f %.4f %.4f %d", x, y, z, Config.ZoneId))
        end
        local dt = math.min(step, sec - t)
        if dt <= 0 then break end
        yield(string.format("/wait %.2f", dt))
        t = t + dt
    end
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

local function waitTrustNpcs(timeout)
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
    if not pcall(function() Entity.Target:Interact() end) then
        yield("/interact")
    end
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
local runLootedChests = {}

local function isChestOpenable(o)
    return safe(function() return o ~= nil and o.IsTargetable == true end, false)
end

local function findChest(maxDist, skip)
    local p = getPlayerPos()
    if not p then return nil end
    local best, bestD2 = nil, maxDist * maxDist
    pcall(function()
        local len = Svc.Objects.Length
        if type(len) ~= "number" then return end
        for i = 0, len - 1 do
            local o = Svc.Objects[i]
            if o and o.Name and o.Position then
                local name, kind = tostring(o.Name), tostring(o.ObjectKind)
                if (string.find(name, "宝箱") or string.find(kind, "Treasure") or kind == "6") and isChestOpenable(o) then
                    local pos = o.Position
                    local dy = pos.Y - p.Y
                    if math.abs(dy) <= 15.0 then
                        local key = string.format("%.1f_%.1f_%.1f", pos.X, pos.Y, pos.Z)
                        if not (skip and skip[key]) then
                            local dx, dz = pos.X - p.X, pos.Z - p.Z
                            local d2 = dx * dx + dy * dy + dz * dz
                            if d2 <= bestD2 then
                                best, bestD2 = o, d2
                            end
                        end
                    end
                end
            end
        end
    end)
    return best
end

-- 靠近箱子 3 米内且选中后调用内置 Interact，整轮记录已交互过的箱子防独占绿装反复点
local function lootChests(maxDist, waitBefore, isMidChest)
    maxDist = maxDist or 25.0
    if waitBefore and waitBefore > 0 then
        yield(string.format("/wait %.2f", waitBefore))
    end

    for _ = 1, 6 do
        if getZone() ~= Config.ZoneId or isDead() then return end
        if isMidChest and inCombat() then
            log("[宝箱] 检测到战斗状态，停止继续搜索道中宝箱")
            return
        end

        local chest = findChest(maxDist, runLootedChests)
        if not chest then break end

        local pos = chest.Position
        local key = string.format("%.1f_%.1f_%.1f", pos.X, pos.Y, pos.Z)
        log(string.format("[宝箱] 开启%s宝箱...", isMidChest and "道中" or ""))

        local interacted = false
        for _ = 1, 2 do
            yield(string.format("/stp %.4f %.4f %.4f %d", pos.X, pos.Y, pos.Z, Config.ZoneId))
            yield("/wait 0.8")

            if distSqTo(pos.X, pos.Y, pos.Z) <= 9.0 then
                if not pcall(function() Svc.Targets.Target = chest end) then
                    yield("/target 宝箱")
                end
                yield("/wait 0.3")

                local tName = targetName()
                if tName and string.find(tName, "宝箱") then
                    local okInt = pcall(function() Entity.Target:Interact() end)
                    if okInt then
                        yield("/wait 1.0")
                        interacted = true
                        break
                    end
                end
            end
        end

        runLootedChests[key] = true
        if not interacted then
            log("[宝箱] 两次未能靠近或选中该宝箱，跳过")
        end
    end
end

local function waitCombat(engageTimeout, attackDelay, tpDelay, tpRange, note, isBoss)
    local tag = isBoss and "[Boss]" or "[小怪]"
    if note ~= "" then log(tag .. " 准备开打: " .. note) end

    if not inCombat() then
        pcall(function() Svc.Targets.Target = nil end)
    end

    local t, triedTp = 0, false
    local tpRangeSq = tpRange * tpRange
    while not inCombat() and t < engageTimeout do
        if isDead() or getZone() ~= Config.ZoneId then return "abort" end
        if t >= attackDelay then
            if targetDistSq() == nil then
                yield("/targetenemy")
                yield("/wait 0.2")
            end
            local d2 = targetDistSq()
            if d2 ~= nil then
                if not triedTp and t >= tpDelay and d2 <= tpRangeSq then
                    yield("/ftptotar")
                    yield("/wait 0.3")
                    triedTp = true
                end
                yield("/ac 自动攻击")
            end
        end
        yield("/wait 0.5")
        t = t + 0.5
    end

    if not inCombat() then
        if isBoss then
            log(tag .. " 警告：没触发战斗，已原地停机（不退本），请检查位置或是否漏怪")
            return "stop"
        end
        log(tag .. " 没触发战斗（可能已清空或未刷怪），继续下一步")
        if Config.LootMidChests then
            lootChests(Config.MidChestRange, 0.3, true)
        end
        return "ok"
    end

    while inCombat() do
        if isDead() then
            log(tag .. " 阵亡，结束本轮")
            return "abort"
        end
        if getZone() ~= Config.ZoneId then return "abort" end
        yield("/wait 0.5")
    end

    if isBoss then
        log(tag .. " 击杀完成，摸箱")
        lootChests(25.0, 1.5, false)
    else
        yield("/wait 1.0")
        while inCombat() do
            if isDead() or getZone() ~= Config.ZoneId then return "abort" end
            yield("/wait 0.5")
        end
        if Config.LootMidChests then
            lootChests(Config.MidChestRange, 0.3, true)
        end
    end
    return "ok"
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

-- -------------------- 路线构建与执行 --------------------
local plan = {}
local function add(kind, x, y, z, a, b, defaultSec)
    local sec, note = parseArgs(a, b, defaultSec)
    plan[#plan + 1] = { kind = kind, x = x, y = y, z = z, sec = sec, note = note }
end

local Step = {
    Wait     = function(x, y, z, a, b) add("wait",      x, y, z, a, b, 1.0)  end,
    Pull     = function(x, y, z, a, b) add("pull",      x, y, z, a, b, 2.0)  end,
    WaitNpc  = function(x, y, z, a, b) add("wait_npc",  x, y, z, a, b, 15.0) end,
    Reset    = function(x, y, z, a, b) add("reset",     x, y, z, a, b, 12.0) end,
    ResetNpc = function(x, y, z, a, b) add("reset_npc", x, y, z, a, b, 15.0) end,
    Fight    = function(x, y, z, a, b) add("fight",     x, y, z, a, b, 3.0)  end,
    Boss     = function(x, y, z, a, b) add("boss",      x, y, z, a, b, 12.0) end,
    Chest    = function(x, y, z, a, b) add("chest",     x, y, z, a, b, 1.0)  end,
    Cutscene = function(x, y, z, a, b) add("cutscene",  x, y, z, a, b, 10.0) end,
}

local function runRoute()
    runLootedChests = {}
    for i, p in ipairs(plan) do
        if getZone() ~= Config.ZoneId or isDead() then return "abort" end

        local label = p.note ~= "" and p.note or p.kind
        log(string.format("[路线 %d/%d] %s", i, #plan, label))

        safeTp(p.x, p.y, p.z)

        if p.kind == "wait" then
            yield("/wait " .. tostring(p.sec))
        elseif p.kind == "pull" then
            waitPinned(p.x, p.y, p.z, p.sec)
        elseif p.kind == "wait_npc" then
            waitTrustNpcs(p.sec)
        elseif p.kind == "reset" then
            waitClearAggro(p.sec, 1.0)
        elseif p.kind == "reset_npc" then
            if inCombat() then waitClearAggro(10.0, 0.5) end
            waitTrustNpcs(p.sec)
        elseif p.kind == "fight" then
            local status = waitCombat(p.sec, 0.5, 1.5, 20.0, p.note, false)
            if status ~= "ok" then return status end
        elseif p.kind == "boss" then
            local status = waitCombat(p.sec, 1.0, 2.5, 35.0, p.note, true)
            if status ~= "ok" then return status end
        elseif p.kind == "chest" then
            lootChests(25.0, 0.5, false)
        elseif p.kind == "cutscene" then
            yield("/wait 2.0")
            waitUntil(function() return not isBusy() end, p.sec, 0.5)
        end
    end
    return "ok"
end

-- -------------------- 主循环 --------------------
Route(Step)

if Config.ZoneId == 0 then
    log("[脚本] 请先在顶部 Config 里填好副本的 ZoneId！")
    return
end
if #plan == 0 then
    log("[脚本] Route 里还没有填路线点位！")
    return
end

local stopAll = false

for run = 1, Config.MaxRuns do
    if stopAll then break end
    log(string.format("[脚本] ====== 第 %d / %d 轮 (%s) ======", run, Config.MaxRuns, Config.Name))

    if getZone() ~= Config.ZoneId then
        if not autoRepair() then
            log("[脚本] 修理没通过，已停机防翻车")
            break
        end
        queueDuty()
    end

    if getZone() == Config.ZoneId then
        local status = runRoute()
        if status == "stop" then
            stopAll = true
            break
        end
    end

    if stopAll then break end

    if getZone() == Config.ZoneId then
        leaveDuty()
    end
end