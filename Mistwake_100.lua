-- 100级 遗忘行路雾之迹 (地图ID: 1314) 自动刷本脚本
-- 环境：国服客户端 / SomethingNeedDoing v15.20 / XteleportOnline / Bossmod / 任意ACR
-- 准备：把剧情辅助器快捷键绑成 [ (OEM_4)，提前手动打开选中一次【遗忘行路雾之迹】再启动；道中要清小怪，记得给 ACR 开上自动减伤。

-- ==================== 1. 基础配置 ====================
local Config = {
    ZoneId        = 1314,             -- 地图ID，遗忘行路雾之迹固定 1314
    Name          = "遗忘行路雾之迹",  -- 聊天框播报用的名字
    MaxRuns       = 50,               -- 最多刷几轮停手

    LootBossChest = true,             -- Boss箱子开关：true = 打完自动摸，false = 不摸直接走
    LootMidChests = true,             -- 道中箱子开关：true = 清完小怪顺手扫周围箱子，false = 关闭（注：路线里两处定点 s.Chest 仍随 LootBossChest 生效）
    MidChestRange = 45.0,             -- 道中扫箱半径（米，开启道中开箱才生效）；漏箱子调大，误引怪调小
    WaitMoveLock  = true,            -- 是否等待强制位移状态(61号)：副本里有管道、滑梯这类锁位移机关再打开

    RepairAt      = 30,               -- 装备耐久掉到多少%以下才修
    RepairMode    = "npc",            -- "npc" 找商人修 / "self" 自己掏暗物质修
    NpcName       = "杂用商人",        -- 找商人修时的目标名字（退本后得在它附近）
    NpcMenuIndex  = 5,                -- NPC对话菜单里“修理”排第几项，从0开始数（纯修理工没菜单就填0）
    UseTpLoad     = false,            -- 怕退本歪太远够不着商人，先站商人脸上敲个 /tpsave，再把这里改 true
}

-- ==================== 2. 副本路线 ====================
local function Route(s)
    -- 1区：初始拉队友 + 小怪1-1 / 1-2 + 老一
    s.WaitNpc(174.5634, 47.07522, 617.23, 15.0, "初始点")
    s.WaitNpc(280.60577, -115.112564, -587.87665, 15.0, "飞老三拉NPC")
    s.Pull(173.50002, 47.374523, 560.2482, 3.0, "1-1前推1")
    s.Pull(205.04378, 46.557224, 469.9109, 0.6, "1-1前推2")
    s.Pull(171.66893, 47.24236, 557.97455, 6.0, "1-1保险重复1")
    s.Pull(205.04378, 46.557224, 469.9109, 0.8, "1-1保险重复2")
    s.Fight(173.50002, 47.374523, 560.2482, 5.0, "小怪1-1")
    s.ResetNpc(280.60577, -115.112564, -587.87665, 15.0, "1-1后拉NPC")
    s.Pull(106.41392, 47.000877, 473.4518, 4.0, "1-2前推1")
    s.Pull(84.40357, 47.00061, 439.75598, 1.0, "1-2前推2")
    s.Pull(89.06864, 47.00102, 475.1619, 3.0, "1-2保险重复1")
    s.Pull(83.5274, 47.00138, 437.52466, 1.0, "1-2保险重复2")
    s.Fight(106.76892, 47.000877, 473.05695, 5.0, "小怪1-2")
    s.ResetNpc(280.60577, -115.112564, -587.87665, 15.0, "老一前拉NPC")
    s.Boss(83.957214, 48.00001, 371.9446, 12.0, "老一")

    -- 2区：小怪2-1 + 开箱1 + 小怪2-2 + 老二 + 触发剧情
    s.ResetNpc(174.5634, 47.07522, 617.23, 15.0, "2区回起点拉NPC")
    s.Pull(157.53374, -110.133156, -35.194965, 2.0, "2-1前推1")
    s.Pull(235.64589, -109.452354, -73.71823, 0.8, "2-1前推2")
    s.Pull(157.53374, -110.133156, -35.194965, 2.0, "2-1防漏怪重复1")
    s.Pull(238.777, -109.392235, -70.75379, 1.0, "2-1防漏怪重复2")
    s.Fight(157.53374, -110.133156, -35.194965, 5.0, "小怪2-1")
    s.Chest(212.1071, -109.404915, -76.446625, 1.0, "道中宝箱1")
    s.ResetNpc(174.5634, 47.07522, 617.23, 15.0, "2-2前回起点拉NPC")
    s.Pull(279.92648, -107.992165, -130.1797, 2.0, "2-2前推1")
    s.Pull(281.8238, -101.96402, -188.22232, 1.0, "2-2前推2")
    s.Fight(279.92648, -107.992165, -130.1797, 5.0, "小怪2-2")
    s.ResetNpc(174.5634, 47.07522, 617.23, 15.0, "老二前回起点拉NPC")
    s.Boss(278.44394, -98.0, -290.90128, 15.0, "老二")
    s.Wait(241.30658, -106.30325, -336.29852, 1.0, "老二后触发剧情")

    -- 3区：小怪3-1 + 触发剧情 + 小怪3-2 + 开箱2 + 老三
    s.ResetNpc(174.5634, 47.07522, 617.23, 15.0, "3区回起点拉NPC")
    s.Pull(234.75383, -116.0437, -384.87265, 2.0, "3-1前推1")
    s.Pull(283.5165, -115.97899, -396.32974, 0.8, "3-1前推2")
    s.Pull(234.092, -116.0437, -389.79843, 2.0, "3-1保险重复1")
    s.Pull(286.40887, -115.97899, -394.37878, 0.8, "3-1保险重复2")
    s.Fight(234.92947, -116.0437, -381.9284, 5.0, "小怪3-1")
    s.ResetNpc(174.5634, 47.07522, 617.23, 15.0, "3-1后回起点拉NPC")
    s.Wait(277.9355, -115.97899, -437.81873, 1.0, "3区中段触发剧情")
    s.ResetNpc(174.5634, 47.07522, 617.23, 15.0, "3-2前回起点拉NPC")
    s.Pull(239.1748, -118.382, -491.42178, 5.0, "3-2前推1")
    s.Pull(281.43454, -115.97899, -562.88214, 1.2, "3-2前推2")
    s.Fight(237.72157, -118.48131, -486.32355, 5.0, "小怪3-2")
    s.Chest(220.19951, -118.481804, -461.34372, 1.0, "道中宝箱2")
    s.ResetNpc(174.5634, 47.07522, 617.23, 15.0, "老三前回起点拉NPC")
    s.Boss(281.23254, -115.0, -627.3333, 15.0, "老三")
end

-- ==================== 3. 通用底层（所有副本共用，不用动） ====================

local function log(msg)
    yield("/echo " .. msg)
end

local function safe(fn, fallback)
    local ok, res = pcall(fn)
    if ok and res ~= nil then return res end
    return fallback
end

local function getZone()     return safe(function() return Svc.ClientState.TerritoryType end, 0) end
local function cond(id)      return safe(function() return Svc.Condition[id] == true end, false) end
local function addonOk(n)    return safe(function() local a = Addons.GetAddon(n) return a ~= nil and a.Ready end, false) end
local function inCombat()    return cond(26) end
local function isDead()      return cond(2) end
local function isBusy()      return cond(35) or cond(45) or cond(51) end
local function isTpBlocked() return isBusy() or (Config.WaitMoveLock and cond(61)) end

local function objName(o)
    return safe(function()
        if not o or not o.Name then return nil end
        if o.Name.TextValue ~= nil then return tostring(o.Name.TextValue) end
        return tostring(o.Name)
    end, "未知目标")
end

local function objMaxHp(o)
    return safe(function()
        if type(o.MaxHp) == "number" then return o.MaxHp end
        return 0
    end, 0)
end

local function targetName()
    return safe(function()
        local t = Svc.Targets.Target
        if not t or not t.Name then return nil end
        if t.Name.TextValue ~= nil then return tostring(t.Name.TextValue) end
        return tostring(t.Name)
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

-- 优先走 Entity.Player，新版插件里 LocalPlayer 偶尔会读空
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

-- 水平 3 米、高差 12 米内就算落到位，给高空中转点留点自由落体余地
local function isNearPos(x, y, z)
    local p = getPlayerPos()
    if not p then return true end
    local dx, dy, dz = p.X - x, p.Y - y, p.Z - z
    return (dx * dx + dz * dz) <= 9.0 and math.abs(dy) <= 12.0
end

local function waitCanTp(timeout)
    if not isTpBlocked() then return true end
    log("[传送] 检测到管道/滑梯或过场禁传状态，先等状态结束再传...")
    local ok = waitUntil(function()
        return not isTpBlocked() or getZone() ~= Config.ZoneId or isDead()
    end, timeout, 0.3)
    if ok and getZone() == Config.ZoneId and not isDead() then
        yield("/wait 0.3")
        return true
    end
    return false
end

local function safeTp(x, y, z)
    if getZone() ~= Config.ZoneId then return false end
    local tries, busyCount = 0, 0
    while tries < 3 do
        if getZone() ~= Config.ZoneId or isDead() then return false end
        if isTpBlocked() then
            if busyCount >= 2 or not waitCanTp(15.0) then break end
            busyCount = busyCount + 1
        end
        tries = tries + 1
        yield(string.format("/stp %.4f %.4f %.4f %d", x, y, z, Config.ZoneId))
        yield("/wait 0.45")
        if isNearPos(x, y, z) then return true end
        -- 刚发完传送发现自己正好被吸进管道/进过场，不算失败，等状态解除重来
        if isTpBlocked() and busyCount < 2 then
            tries = tries - 1
        end
    end
    if getZone() ~= Config.ZoneId or isDead() then return false end
    log(string.format("[传送] 试了3次还没落到位 (离目标还有 %.1f米)，先硬着头皮往下走", math.sqrt(distSqTo(x, y, z))))
    return true
end

-- 拉怪点钉死坐标，偏出去 2.5 米就拽回来，期间遇到禁传状态不瞎刷
local function waitPinned(x, y, z, sec)
    local t, step = 0, 0.35
    while t < sec do
        if getZone() ~= Config.ZoneId or isDead() then return end
        if not isTpBlocked() and distSqTo(x, y, z) > 6.25 then
            yield(string.format("/stp %.4f %.4f %.4f %d", x, y, z, Config.ZoneId))
        end
        local dt = math.min(step, sec - t)
        if dt <= 0 then break end
        yield(string.format("/wait %.2f", dt))
        t = t + dt
    end
end

-- 亲信本里小队列表是空的，直接扫对象表里 SubKind == 9 的队友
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
            log(string.format("[队友] 亲信全传过来了 (%d/3, 等了 %.1f秒)", n, t))
            return
        end
        yield("/wait 0.3")
        t = t + 0.3
    end
    log(string.format("[队友] 等超时了只到了 %d/3，不等了先走", countTrustNpcs(15.0)))
end

local function waitClearAggro(timeout, settleSec)
    log("[拉脱] 等脱战清仇恨...")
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
    log("[修理] 自己动手修一下装备...")
    waitUntil(function() return not isBusy() and not inCombat() end, 5.0, 0.3)

    local cmds = { "/gaction 修理", "/通用技能 修理", "/gaction 修理" }
    for i = 1, 3 do
        if addonOk("Repair") then break end
        yield(cmds[i])
        waitUntil(function() return addonOk("Repair") end, 2.5, 0.2)
    end

    if not addonOk("Repair") then
        log("[修理] 修理窗口没弹出来，看一眼是不是骑着坐骑或者卡忙碌了")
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
        log(string.format("[修理] 自修没修完，还有 %d 件低于 %d%%，查一下暗物质够不够或生产等级", left, Config.RepairAt))
        return false
    end

    log("[修理] 自修搞定！")
    return true
end

local function repairByNpc()
    log("[修理] 找 " .. Config.NpcName .. " 修下装备...")
    waitUntil(function() return not isBusy() and not inCombat() end, 5.0, 0.3)

    if Config.UseTpLoad then
        yield("/tpload")
        yield("/wait 0.8")
    end

    yield("/target " .. Config.NpcName)
    yield("/wait 0.3")
    if not targetName() then
        log("[修理] 附近没找着【" .. Config.NpcName .. "】，修不了")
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
        log("[修理] 对上话了但没打开修理界面，检查一下 NpcMenuIndex 行号对不对")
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
        log(string.format("[修理] 找商人没修完，还有 %d 件低于 %d%%，看看是不是金币不够", left, Config.RepairAt))
        return false
    end

    log("[修理] 修完了，准备继续刷！")
    return true
end

local function autoRepair()
    local need, count = checkRepair(Config.RepairAt)
    if not need then
        log(string.format("[修理] 耐久都还在 %d%% 以上，直接排本", Config.RepairAt))
        return true
    end
    log(string.format("[修理] 有 %d 件装备耐久低于 %d%% 了，先修一下 (%s)", count, Config.RepairAt, Config.RepairMode))
    if Config.RepairMode == "npc" then return repairByNpc() end
    if Config.RepairMode == "self" then return repairBySelf() end
    log("[修理] RepairMode 填错了，只能写 npc 或者 self")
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
                local name, kind = objName(o), tostring(o.ObjectKind)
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

-- 飞到箱子 3 米内选中再调内置 Interact，本轮摸过的箱子记账，防重复绿装反复点
local function lootChests(maxDist, waitBefore, isMidChest)
    maxDist = maxDist or 25.0
    if waitBefore and waitBefore > 0 then
        yield(string.format("/wait %.2f", waitBefore))
    end

    for _ = 1, 6 do
        if getZone() ~= Config.ZoneId or isDead() then return end
        if isMidChest and inCombat() then
            log("[摸箱] 突然进战了，先不摸道中箱子了")
            return
        end

        local chest = findChest(maxDist, runLootedChests)
        if not chest then break end

        local pos = chest.Position
        local key = string.format("%.1f_%.1f_%.1f", pos.X, pos.Y, pos.Z)
        log(string.format("[摸箱] 顺手开个%s箱子...", isMidChest and "道中" or "Boss"))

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
            log("[摸箱] 试了两次都没凑到箱子脸上，不管了直接跳过")
        end
    end
end

-- 敌我判定：必须 SubKind == 5 且 o:IsHostile() == true；战斗中补锁再卡一道 InCombat 防跨紫线锁墙外小怪
local function isValidEnemyObj(o, requireInCombat)
    if not o then return false end
    local ok, basic = pcall(function()
        if o.IsTargetable ~= true or o.SubKind ~= 5 then return false end
        local kind = tostring(o.ObjectKind)
        if not (string.find(kind, "BattleNpc") or kind == "2") then return false end
        if o:IsHostile() ~= true then return false end
        if requireInCombat then
            local flags = tostring(o.StatusFlags)
            if not string.find(flags, "InCombat") then return false end
        end
        return true
    end)
    if not ok or basic ~= true then return false end
    local alive = true
    pcall(function()
        if o.IsDead == true or (type(o.CurrentHp) == "number" and o.CurrentHp <= 0) then
            alive = false
        end
    end)
    return alive
end

local function hasValidEnemyTarget(requireInCombat)
    local ok, t = pcall(function() return Svc.Targets.Target end)
    if not ok or not t then return false end
    return isValidEnemyObj(t, requireInCombat)
end

-- 360度扫敌不吃镜头朝向；开 Boss 时优先按 MaxHp 最高的挑，读不到血量上限自动按最近的挑
local function findNearestEnemy(maxDist, requireInCombat, preferMaxHp)
    local p = getPlayerPos()
    if not p then return nil, 0 end
    local maxDistSq = maxDist * maxDist
    local best, bestD2, bestHp = nil, maxDistSq, -1

    pcall(function()
        local len = Svc.Objects.Length
        if type(len) ~= "number" then return end
        for i = 0, len - 1 do
            local o = Svc.Objects[i]
            if o and o.Position and isValidEnemyObj(o, requireInCombat) then
                local pos = o.Position
                local dy = pos.Y - p.Y
                if math.abs(dy) <= 15.0 then
                    local dx, dz = pos.X - p.X, pos.Z - p.Z
                    local d2 = dx * dx + dy * dy + dz * dz
                    if d2 <= maxDistSq then
                        if preferMaxHp then
                            local hp = objMaxHp(o)
                            if best == nil or hp > bestHp or (hp == bestHp and d2 < bestD2) then
                                best, bestD2, bestHp = o, d2, hp
                            end
                        elseif best == nil or d2 < bestD2 then
                            best, bestD2 = o, d2
                        end
                    end
                end
            end
        end
    end)

    if best then return best, math.sqrt(bestD2) end
    return nil, 0
end

local function approachEnemy(enemy)
    local p = getPlayerPos()
    local e = enemy.Position
    if p and e then
        local dx, dz = e.X - p.X, e.Z - p.Z
        local hDist = math.sqrt(dx * dx + dz * dz)
        if hDist > 4.0 then
            local ratio = (hDist - 3.5) / hDist
            local tx = p.X + dx * ratio
            local tz = p.Z + dz * ratio
            local ty = (math.abs(e.Y - p.Y) <= 5.0) and p.Y or e.Y
            yield(string.format("/stp %.4f %.4f %.4f %d", tx, ty, tz, Config.ZoneId))
            yield("/wait 0.5")
        end
    end
    pcall(function() Svc.Targets.Target = enemy end)
    yield("/wait 0.2")
    pcall(function() Entity.Target:Interact() end)
end

-- 战斗中连续 1 秒没锁着正在打的怪，就静默帮忙补锁回来，绝不乱传抢走位
local function maintainCombatTarget(noTargetSec, scanRange, tag)
    if hasValidEnemyTarget(true) then return 0 end
    noTargetSec = noTargetSec + 0.5
    if noTargetSec >= 1.0 then
        local enemy = findNearestEnemy(scanRange, true, false)
        if enemy then
            log(string.format("%s 目标掉了，帮忙重新锁上: %s", tag, objName(enemy)))
            pcall(function() Svc.Targets.Target = enemy end)
            return 0
        end
    end
    return noTargetSec
end

local function waitCombat(engageTimeout, isBoss, note)
    local tag = isBoss and "[Boss]" or "[小怪]"
    local scanRange = isBoss and 30.0 or 25.0
    local retargetRange = isBoss and 40.0 or 30.0
    local lockDelay = isBoss and 0.8 or 0.5
    local approachDelay = isBoss and 2.5 or 1.5
    if note ~= "" then log(tag .. " 到了准备开打: " .. note) end

    local t = 0
    local triedLock, triedApproach, triedGaction = false, false, false
    local lastSeenName = nil

    while not inCombat() and t < engageTimeout do
        if isDead() or getZone() ~= Config.ZoneId then return "abort" end
        if t >= lockDelay then
            local enemy, dist = findNearestEnemy(scanRange, false, isBoss)
            if enemy then
                lastSeenName = objName(enemy)
                if not triedLock then
                    log(string.format("%s 锁上目标: %s (距 %.1f米)", tag, lastSeenName, dist))
                    pcall(function() Svc.Targets.Target = enemy end)
                    yield("/wait 0.2")
                    pcall(function() Entity.Target:Interact() end)
                    triedLock = true
                elseif not triedApproach and t >= approachDelay then
                    if isBoss then log(tag .. " 还没开上怪，贴脸过去开") end
                    approachEnemy(enemy)
                    triedApproach = true
                elseif isBoss and not triedGaction and t >= 5.0 then
                    pcall(function() Svc.Targets.Target = enemy end)
                    yield("/wait 0.2")
                    yield("/gaction 自动攻击")
                    triedGaction = true
                end
            end
        end
        yield("/wait 0.5")
        t = t + 0.5
    end

    if not inCombat() then
        if isDead() or getZone() ~= Config.ZoneId then return "abort" end
        if isBoss then
            if not lastSeenName then
                log(tag .. " 周围30米没看到Boss，八成是前面漏怪或没踩到触发点，原地停机不退本")
            else
                log(tag .. " 明明看到 " .. lastSeenName .. " 了但一直没进战，原地停机不退本，检查下ACR")
            end
            return "stop"
        end
        log(tag .. " 这波没进战（可能早清干净了），接着走")
        if Config.LootMidChests then
            lootChests(Config.MidChestRange, 0.3, true)
        end
        return "ok"
    end

    local noTargetSec = 0
    while inCombat() do
        if isDead() or getZone() ~= Config.ZoneId then
            log(tag .. " 人没了，这轮先作废")
            return "abort"
        end
        noTargetSec = maintainCombatTarget(noTargetSec, retargetRange, tag)
        yield("/wait 0.5")
    end

    -- 亲信本一死秒脱战，跳出战斗循环后补查一次防漏判
    if isDead() or getZone() ~= Config.ZoneId then
        log(tag .. " 人没了，这轮先作废")
        return "abort"
    end

    if isBoss then
        if Config.LootBossChest then
            log(tag .. " 放倒了，摸个箱子")
            lootChests(25.0, 1.5, false)
        else
            log(tag .. " 放倒了，不摸箱歇两秒")
            yield("/wait 2.0")
        end
    else
        yield("/wait 1.0")
        if isDead() or getZone() ~= Config.ZoneId then
            log(tag .. " 人没了，这轮先作废")
            return "abort"
        end
        noTargetSec = 0
        while inCombat() do
            if isDead() or getZone() ~= Config.ZoneId then
                log(tag .. " 人没了，这轮先作废")
                return "abort"
            end
            noTargetSec = maintainCombatTarget(noTargetSec, retargetRange, tag)
            yield("/wait 0.5")
        end
        if isDead() or getZone() ~= Config.ZoneId then
            log(tag .. " 人没了，这轮先作废")
            return "abort"
        end
        if Config.LootMidChests then
            lootChests(Config.MidChestRange, 0.3, true)
        end
    end
    return "ok"
end

-- -------------------- 进出副本 --------------------
local function queueDuty()
    log("[排本] 敲开剧情辅助器进本")
    if not addonOk("DawnStory") then
        yield("/send OEM_4")
    end
    if not waitUntil(function() return addonOk("DawnStory") end, 3.0, 0.2) then
        log("[排本] 面板没弹出来，看下游戏窗口是不是被切到后台了")
        return false
    end
    yield("/wait 0.8")

    for i = 1, 3 do
        if getZone() == Config.ZoneId or isBusy() or addonOk("ContentsFinderConfirm") then break end
        log(string.format("[排本] 点进入 (%d/3)", i))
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

    -- 读图最多等 25 秒，超时不强行往下跑，免得刚落地被当成打完了直接秒退
    if not waitUntil(function() return getZone() == Config.ZoneId and not isBusy() end, 25.0, 0.5) then
        log("[排本] 25秒还没读完图进本，这轮先等等再看")
        return false
    end
    yield("/wait 3.0")
    return true
end

local function leaveDuty()
    -- 万一是暴毙中止的，先等复活黑屏过完，免得把退本菜单吞掉
    if isDead() or isBusy() then
        waitUntil(function() return (not isDead() and not isBusy()) or getZone() ~= Config.ZoneId end, 15.0, 0.5)
        yield("/wait 1.0")
    end
    if getZone() ~= Config.ZoneId then
        waitUntil(function() return not isBusy() end, 25.0, 0.5)
        yield("/wait 2.0")
        return true
    end

    log("[退本] 这轮结束，退本撤人")
    for attempt = 1, 10 do
        if getZone() ~= Config.ZoneId then break end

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

        if waitUntil(function() return getZone() ~= Config.ZoneId end, 4.0, 0.4) then
            break
        end
        log(string.format("[退本] 还没退出来，第 %d 次重试...", attempt))
    end

    if getZone() == Config.ZoneId then
        log("[退本] 重试10次都没退出来，先停机省得傻站着")
        return false
    end

    waitUntil(function() return not isBusy() end, 25.0, 0.5)
    yield("/wait 2.0")
    return true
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
    waitUntil(function() return not isBusy() end, 10.0, 0.5)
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
            local status = waitCombat(p.sec, false, p.note)
            if status ~= "ok" then return status end
        elseif p.kind == "boss" then
            local status = waitCombat(p.sec, true, p.note)
            if status ~= "ok" then return status end
        elseif p.kind == "chest" then
            if Config.LootBossChest then
                lootChests(25.0, 0.5, false)
            end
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
    log("[脚本] 别忘了先在上面 Config 里填好副本的 ZoneId")
    return
end
if #plan == 0 then
    log("[脚本] Route 里还是空的，先填路线点位再跑")
    return
end

local stopAll = false

for run = 1, Config.MaxRuns do
    if stopAll then break end
    log(string.format("[脚本] ====== 第 %d / %d 轮 (%s) ======", run, Config.MaxRuns, Config.Name))

    local readyInDuty = (getZone() == Config.ZoneId)
    if not readyInDuty then
        if not autoRepair() then
            log("[脚本] 修理没搞定，先停手免得坏装进本")
            break
        end
        readyInDuty = queueDuty()
        if not readyInDuty then
            yield("/wait 2.0")
        end
    end

    if readyInDuty and getZone() == Config.ZoneId then
        local status = runRoute()
        if status == "stop" then
            stopAll = true
            break
        end
        if getZone() == Config.ZoneId then
            if not leaveDuty() then
                stopAll = true
                break
            end
        end
    end
end