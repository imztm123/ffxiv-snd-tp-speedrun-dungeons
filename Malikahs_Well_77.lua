-- FF14 国服 77级 马利卡大井 (地图ID: 836) 闪击老三完整脚本
-- 需求工具：国服中文客户端 / SomethingNeedDoing v15.20 / XteleportOnline / Bossmod / 任意ACR
-- 用法：把剧情辅助器快捷键设为 [ ，提前手动打开选中一次【马利卡大井】再启动；确认 Bossmod 已启用该副本模块。

-- ==================== 1. 基础配置 ====================
local Config = {
    ZoneId        = 836,        -- 副本的地图ID（马利卡大井 = 836）
    Name          = "马利卡大井",
    MaxRuns       = 50,         -- 刷几轮停

    LootBossChest = true,       -- 打完老三后是否开箱：true = 自动开老三箱子，false = 不开箱直接退本（纯速刷经验/亲信等级推荐）

    RepairAt      = 30,         -- 耐久低于多少%才修
    RepairMode    = "npc",      -- "npc" 找商人修 / "self" 自己用暗物质修
    NpcName       = "杂用商人",  -- 找NPC修时的目标名字（提前站它旁边）
    NpcMenuIndex  = 5,          -- NPC对话里“修理”排第几项，从0开始数（纯修理工没菜单填0）
    UseTpLoad     = false,      -- 怕退本偏移够不到NPC，可先在NPC旁 /tpsave，再把这里改 true
}

-- ==================== 2. 副本路线 ====================
local function Route(s)
    s.Wait(89.05968, 118.46632, 160.8556, 3.0, "起点")
    s.WaitNpc(197.5549, -71.174255, -41.90947, 15.0, "飞到高台拉NPC")
    s.WaitNpc(196.27553, -93.04914, -73.287994, 15.0, "老三门前等NPC")
    s.Boss(196.23706, -93.3999, -93.299576, 12.0, "老三")
end

-- ==================== 以下为通用逻辑，一般不用动 ====================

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

-- -------------------- 摸箱 & Boss --------------------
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

local function lootChests(maxDist, waitBefore)
    maxDist = maxDist or 25.0
    if waitBefore and waitBefore > 0 then
        yield(string.format("/wait %.2f", waitBefore))
    end

    for _ = 1, 4 do
        if getZone() ~= Config.ZoneId or isDead() then return end

        local chest = findChest(maxDist, runLootedChests)
        if not chest then break end

        local pos = chest.Position
        local key = string.format("%.1f_%.1f_%.1f", pos.X, pos.Y, pos.Z)
        log("[宝箱] 开启Boss宝箱...")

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

local function fightBoss(engageTimeout, note)
    if note ~= "" then log("[Boss] 准备开打: " .. note) end

    if not inCombat() then
        pcall(function() Svc.Targets.Target = nil end)
    end

    local t, triedTp = 0, false
    while not inCombat() and t < engageTimeout do
        if isDead() or getZone() ~= Config.ZoneId then return "abort" end
        if t >= 1.0 then
            if targetDistSq() == nil then
                yield("/targetenemy")
                yield("/wait 0.2")
            end
            local d2 = targetDistSq()
            if d2 ~= nil then
                if not triedTp and t >= 2.5 and d2 <= 1225.0 then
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
        log("[Boss] 警告：没触发战斗，已原地停机（不退本），请检查位置或触发状态")
        return "stop"
    end

    while inCombat() do
        if isDead() then
            log("[Boss] 阵亡，结束本轮")
            return "abort"
        end
        if getZone() ~= Config.ZoneId then return "abort" end
        yield("/wait 0.5")
    end

    if Config.LootBossChest then
        log("[Boss] 击杀完成，摸箱")
        lootChests(25.0, 1.5)
    else
        log("[Boss] 击杀完成，等待结算后退本")
        yield("/wait 2.0")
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
    Wait    = function(x, y, z, a, b) add("wait",     x, y, z, a, b, 1.0)  end,
    WaitNpc = function(x, y, z, a, b) add("wait_npc", x, y, z, a, b, 15.0) end,
    Boss    = function(x, y, z, a, b) add("boss",     x, y, z, a, b, 12.0) end,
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
        elseif p.kind == "wait_npc" then
            waitTrustNpcs(p.sec)
        elseif p.kind == "boss" then
            local status = fightBoss(p.sec, p.note)
            if status ~= "ok" then return status end
        end
    end
    return "ok"
end

-- -------------------- 主循环 --------------------
Route(Step)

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