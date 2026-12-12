-- ==========================================
-- 89级 星海潜航 (地图ID: 978) 闪击 Boss + 开箱 + 智能维修完整脚本
-- 需求工具：国服中文客户端/SomethingNeedDoing v15.20/XteleportOnline/Bossmod/任意ACR
-- 使用说明：
-- 1. 剧情辅助器快捷键需设为 [ (OEM_4)，并提前手动打开选中一次【星海深幽寻因星晶镜】
-- 2. 自修请自备暗物质，且确保角色未处于骑乘或忙碌状态
-- 3. NPC修需附近有维修NPC，在下方配置区把名字填好，并确认维修在第几项（菜单行号从0开始数）
-- ==========================================

-- ================= 用户自定义配置区 =================
local ZONE_ID = 978
local MAX_RUNS = 50                 -- 最大循环刷本次数

local REPAIR_THRESHOLD = 30         -- 耐久低于多少百分比时才修（默认 30%）
local REPAIR_MODE = "npc"           -- 修理模式："npc" = 找NPC修，"self" = 能工巧匠自修
local REPAIR_NPC_NAME = "杂用商人"  -- NPC模式下的目标名字（需站在该NPC附近）
local REPAIR_MENU_INDEX = 5         -- 维修选项在NPC菜单里的编号（从0开始数，第1项填0，第6项填5；纯修理工无菜单填0即可）
local USE_XTP_TPLOAD = false        -- 若担心退本位置偏移，可先在NPC旁输入 /tpsave，再把这里改成 true
-- ====================================================

local STEPS = {
    {-3.042543, 200.0, 598.62427, "wait", 2.0, "起点"},
    {-18.275734, 200.14601, 547.8678, "wait", 1.0, "1-1"},
    {-59.911766, 195.30182, 457.57556, "wait", 1.0, "1-2"},
    {-9.796925, 188.10738, 409.4267, "wait", 1.0, "1-3"},
    {40.437, 600.0, 455.24, "wait", 0.6, "一区高空中转"},
    {45.864113, 176.10704, 467.4126, "wait", 1.2, "1-4触发点"},
    {-3.042543, 200.0, 598.62427, "clear_aggro", 12.0, "飞回家清仇恨"},
    {-5.7527466, 600.0, 493.74884, "wait", 0.6, "老一高空中转"},
    {-5.7527466, 164.0, 493.74884, "wait_npc", 8.0, "老一门前等NPC"},
    {-6.5739765, 164.0, 458.62057, "boss", 12.0, "老一"},
    {20.462208, -183.94244, 433.74725, "wait_npc", 12.0, "转场等NPC"},
    {29.498077, -185.07697, 424.86896, "wait", 1.0, "2-1"},
    {37.028297, 600.0, 384.21573, "wait", 0.6, "高空中转"},
    {34.645508, -199.10323, 373.67786, "wait", 1.0, "落地"},
    {26.148499, -199.90564, 360.23688, "wait", 1.0, "2-2"},
    {16.392536, 600.0, 341.454, "wait", 0.6, "高空中转"},
    {-8.993842, -203.64384, 302.21606, "wait", 1.0, "落地"},
    {-14.293347, -206.55978, 291.73602, "wait", 1.0, "2-3"},
    {-15.463209, 600.0, 253.02655, "wait", 0.6, "高空中转"},
    {-13.814037, -210.94873, 244.25769, "wait", 1.0, "落地"},
    {-12.40956, -211.18945, 238.82448, "wait", 1.0, "2-4"},
    {-3.042543, 200.0, 598.62427, "clear_aggro", 12.0, "起点清仇恨"},
    {10.357671, -211.40504, 144.00778, "boss", 12.0, "老二"},
    {12.785394, -211.24995, 91.81955, "wait", 1.0, "出口1"},
    {12.785, -211.25, 84.82, "wait_npc", 5.0, "移动等NPC"},
    {12.785, -211.25, 84.82, "wait", 6.0, "等滑梯触发"},
    {11.472181, -211.95601, -113.89708, "wait_npc", 12.0, "三区起点"},
    {10.639242, -212.04, -122.05076, "wait_npc", 10.0, "三区前推"},
    {4.514698, -225.67004, -183.13907, "wait_npc", 10.0, "三区斜坡"},
    {19.727512, -228.4918, -188.6495, "wait", 1.0, "3-1"},
    {9.75448, -225.8491, -185.70082, "wait", 3.0, "调整点"},
    {-8.867052, -236.08556, -222.03229, "wait", 1.0, "下坡"},
    {-25.338074, 600.0, -271.52853, "wait", 0.6, "高空中转"},
    {-25.004383, -239.98763, -283.57333, "wait", 1.0, "3-2"},
    {-18.955883, -241.48947, -315.65247, "wait", 1.0, "下坡"},
    {-12.633379, 600.0, -363.15466, "wait", 0.6, "高空中转"},
    {-9.765751, -238.46112, -378.9256, "wait", 1.0, "原小怪点"},
    {-17.530365, -238.65349, -406.26227, "wait", 1.0, "拖2波怪"},
    {-19.246883, -238.76239, -417.82037, "wait", 1.0, "3-3"},
    {11.112543, -235.87373, -464.22455, "wait", 1.0, "老三门前"},
    {-3.042543, 200.0, 598.62427, "clear_aggro", 12.0, "回起点清仇恨"},
    {11.383139, -236.0, -496.88745, "boss", 12.0, "老三"}
}

local function GetZoneId()
    local ok, z = pcall(function()
        return Svc.ClientState.TerritoryType
    end)
    if ok and z ~= nil then
        return z
    end
    return 0
end

local function CheckCond(flag)
    local ok, val = pcall(function()
        return Svc.Condition[flag]
    end)
    return ok and (val == true)
end

local function IsAddonReady(name)
    local ok, res = pcall(function()
        local addon = Addons.GetAddon(name)
        return addon ~= nil and addon.Ready
    end)
    return ok and (res == true)
end

local function InCombat()
    return CheckCond(26)
end

local function IsDead()
    return CheckCond(2)
end

local function IsBusy()
    return CheckCond(35) or CheckCond(45) or CheckCond(51)
end

local function GetPlayerPos()
    local ok, pos = pcall(function()
        if Entity ~= nil and Entity.Player ~= nil and Entity.Player.Position ~= nil then
            return Entity.Player.Position
        end
        if Svc.Objects ~= nil and Svc.Objects.LocalPlayer ~= nil and Svc.Objects.LocalPlayer.Position ~= nil then
            return Svc.Objects.LocalPlayer.Position
        end
        return nil
    end)
    if ok then
        return pos
    end
    return nil
end

local function DistSqTo(x, y, z)
    local pPos = GetPlayerPos()
    if pPos == nil then
        return 0
    end
    local dx = pPos.X - x
    local dy = pPos.Y - y
    local dz = pPos.Z - z
    return dx * dx + dy * dy + dz * dz
end

local function IsNearPos(x, y, z)
    local pPos = GetPlayerPos()
    if pPos == nil then
        return true
    end
    local dx = pPos.X - x
    local dy = pPos.Y - y
    local dz = pPos.Z - z
    return (dx * dx + dz * dz) <= 9.0 and math.abs(dy) <= 12.0
end

local function SafeTeleport(x, y, z)
    if GetZoneId() ~= ZONE_ID then
        return false
    end
    for _ = 1, 3 do
        yield(string.format("/stp %.4f %.4f %.4f %d", x, y, z, ZONE_ID))
        yield("/wait 0.45")
        if IsNearPos(x, y, z) then
            return true
        end
    end
    yield(string.format("/echo [警告] 传送3次仍未落到位 (距目标 %.1f米)", math.sqrt(DistSqTo(x, y, z))))
    return true
end

local function WaitClearAggro(timeout)
    yield("/echo [路线] 已回起点，等待彻底脱战清仇恨...")
    local elapsed = 0
    while InCombat() and elapsed < timeout do
        if GetZoneId() ~= ZONE_ID or IsDead() then
            return
        end
        yield("/wait 0.3")
        elapsed = elapsed + 0.3
    end
    yield("/wait 1.0")
    yield("/echo [路线] 仇恨已清干净，继续前进")
end

local function CountNearbyTrustNPCs(maxDist)
    local pPos = GetPlayerPos()
    if pPos == nil then
        return 0
    end
    local maxDistSq = maxDist * maxDist
    local ok, count = pcall(function()
        local n = 0
        local len = Svc.Objects.Length
        if type(len) ~= "number" then
            return 0
        end
        for i = 0, len - 1 do
            local obj = Svc.Objects[i]
            if obj ~= nil and obj.SubKind == 9 then
                local kindStr = tostring(obj.ObjectKind)
                if string.find(kindStr, "BattleNpc") or kindStr == "2" then
                    local pos = obj.Position
                    if pos ~= nil then
                        local dx = pos.X - pPos.X
                        local dy = pos.Y - pPos.Y
                        local dz = pos.Z - pPos.Z
                        if (dx * dx + dy * dy + dz * dz) <= maxDistSq then
                            n = n + 1
                        end
                    end
                end
            end
        end
        return n
    end)
    if ok and type(count) == "number" then
        return count
    end
    return 0
end

local function WaitForTrustNPCs(timeout)
    local elapsed = 0
    while elapsed < timeout do
        if GetZoneId() ~= ZONE_ID or IsDead() then
            return
        end
        local nearCount = CountNearbyTrustNPCs(15.0)
        if nearCount >= 3 then
            yield(string.format("/echo [路线] 亲信NPC已到位 (%d/3, 耗时 %.1f秒)", nearCount, elapsed))
            return
        end
        yield("/wait 0.3")
        elapsed = elapsed + 0.3
    end
    yield(string.format("/echo [路线] 等待亲信NPC超时 (当前到位 %d/3)，继续执行", CountNearbyTrustNPCs(15.0)))
end

local function GetTargetName()
    local ok, name = pcall(function()
        local t = Svc.Targets.Target
        if t ~= nil and t.Name ~= nil then
            return tostring(t.Name)
        end
        return nil
    end)
    if ok then
        return name
    end
    return nil
end

local function GetTargetDistSq()
    local pPos = GetPlayerPos()
    if pPos == nil then
        return nil
    end
    local ok, d2 = pcall(function()
        local t = Svc.Targets.Target
        if t ~= nil and t.Position ~= nil then
            local dx = t.Position.X - pPos.X
            local dy = t.Position.Y - pPos.Y
            local dz = t.Position.Z - pPos.Z
            return dx * dx + dy * dy + dz * dz
        end
        return nil
    end)
    if ok then
        return d2
    end
    return nil
end

local function CheckNeedRepair(threshold)
    local ok, list = pcall(function()
        return Inventory.GetItemsInNeedOfRepairs(threshold)
    end)
    if ok and list ~= nil then
        local okC, count = pcall(function()
            return list.Count
        end)
        if okC and type(count) == "number" then
            return count > 0, count
        end
    end
    return false, 0
end

local function RepairBySelf()
    yield("/echo [阶段1] 正在执行能工巧匠自修...")

    local busyWait = 0
    while (IsBusy() or InCombat()) and busyWait < 5.0 do
        yield("/wait 0.3")
        busyWait = busyWait + 0.3
    end

    local cmds = { "/gaction 修理", "/通用技能 修理", "/gaction 修理" }
    for attempt = 1, 3 do
        if IsAddonReady("Repair") then
            break
        end
        yield(cmds[attempt])
        local t = 0
        while not IsAddonReady("Repair") and t < 2.5 do
            yield("/wait 0.2")
            t = t + 0.2
        end
    end

    if not IsAddonReady("Repair") then
        yield("/echo [阶段1] 未能打开修理面板，请检查是否骑乘/忙碌，或手动在聊天框试一下 /gaction 修理")
        return false
    end

    yield("/wait 0.3")
    yield("/callback Repair true 0")

    local tYes = 0
    while not IsAddonReady("SelectYesno") and tYes < 2.0 do
        local stillNeed = CheckNeedRepair(REPAIR_THRESHOLD)
        if not stillNeed then
            break
        end
        yield("/wait 0.2")
        tYes = tYes + 0.2
    end

    if IsAddonReady("SelectYesno") then
        yield("/callback SelectYesno true 0")
        yield("/wait 0.6")
    end

    local waitDone = 0
    while waitDone < 8.0 do
        local stillNeed = CheckNeedRepair(REPAIR_THRESHOLD)
        local casting = CheckCond(27)
        if not stillNeed and not casting and waitDone >= 0.9 then
            break
        end
        yield("/wait 0.3")
        waitDone = waitDone + 0.3
    end

    if IsAddonReady("Repair") then
        yield("/callback Repair true -1")
        yield("/wait 0.8")
    end

    local stillNeed, leftCount = CheckNeedRepair(REPAIR_THRESHOLD)
    if stillNeed then
        yield(string.format("/echo [阶段1] 自修未完成：仍有 %d 件装备低于 %d%%，请检查暗物质或生产职业等级", leftCount, REPAIR_THRESHOLD))
        return false
    end

    yield("/echo [阶段1] 自修完成并校验通过！")
    return true
end

local function RepairByNPC()
    yield("/echo [阶段1] 正在前往NPC修装备...")

    local busyWait = 0
    while (IsBusy() or InCombat()) and busyWait < 5.0 do
        yield("/wait 0.3")
        busyWait = busyWait + 0.3
    end

    if USE_XTP_TPLOAD then
        yield("/tpload")
        yield("/wait 0.8")
    end

    yield("/target " .. REPAIR_NPC_NAME)
    yield("/wait 0.3")

    local targetName = GetTargetName()
    if targetName == nil then
        yield("/echo [阶段1] 附近未找到【" .. REPAIR_NPC_NAME .. "】，无法完成修理")
        return false
    end

    yield("/ftptotar")
    yield("/wait 0.5")
    if not pcall(function() Entity.Target:Interact() end) then
        yield("/interact")
    end
    yield("/wait 0.8")

    local talkTry = 0
    while IsAddonReady("Talk") and talkTry < 3 do
        yield("/callback Talk true 0")
        yield("/wait 0.5")
        talkTry = talkTry + 1
    end

    if IsAddonReady("SelectIconString") then
        yield("/callback SelectIconString true " .. tostring(REPAIR_MENU_INDEX))
        yield("/wait 0.6")
    elseif IsAddonReady("SelectString") then
        yield("/callback SelectString true " .. tostring(REPAIR_MENU_INDEX))
        yield("/wait 0.6")
    end

    local t = 0
    while not IsAddonReady("Repair") and t < 3.0 do
        yield("/wait 0.2")
        t = t + 0.2
    end

    if not IsAddonReady("Repair") then
        yield("/echo [阶段1] 已对话但未能打开修理面板，请检查 REPAIR_MENU_INDEX 行号")
        return false
    end

    yield("/wait 0.3")
    yield("/callback Repair true 0")

    local tYes = 0
    while not IsAddonReady("SelectYesno") and tYes < 2.0 do
        local stillNeed = CheckNeedRepair(REPAIR_THRESHOLD)
        if not stillNeed then
            break
        end
        yield("/wait 0.2")
        tYes = tYes + 0.2
    end

    if IsAddonReady("SelectYesno") then
        yield("/callback SelectYesno true 0")
        yield("/wait 0.6")
    end

    local waitDone = 0
    while waitDone < 5.0 do
        local stillNeed = CheckNeedRepair(REPAIR_THRESHOLD)
        if not stillNeed and waitDone >= 0.6 then
            break
        end
        yield("/wait 0.3")
        waitDone = waitDone + 0.3
    end

    if IsAddonReady("Repair") then
        yield("/callback Repair true -1")
        yield("/wait 0.8")
    end

    local stillNeed, leftCount = CheckNeedRepair(REPAIR_THRESHOLD)
    if stillNeed then
        yield(string.format("/echo [阶段1] NPC修理未完成：仍有 %d 件装备低于 %d%%，请检查金币或菜单设置", leftCount, REPAIR_THRESHOLD))
        return false
    end

    yield("/echo [阶段1] NPC修理完成并校验通过！")
    return true
end

local function AutoRepair()
    local need, count = CheckNeedRepair(REPAIR_THRESHOLD)
    if not need then
        yield(string.format("/echo [阶段1] 所有装备耐久均高于 %d%%，直接排本", REPAIR_THRESHOLD))
        return true
    end

    yield(string.format("/echo [阶段1] 检测到 %d 件装备耐久低于 %d%%，触发修理（模式：%s）", count, REPAIR_THRESHOLD, REPAIR_MODE))
    if REPAIR_MODE == "npc" then
        return RepairByNPC()
    elseif REPAIR_MODE == "self" then
        return RepairBySelf()
    else
        yield("/echo [阶段1] REPAIR_MODE 配置有误，请填写 npc 或 self")
        return false
    end
end

local RUN_LOOTED_CHESTS = {}

local function IsChestOpenable(obj)
    local ok, val = pcall(function()
        return obj ~= nil and obj.IsTargetable == true
    end)
    return ok and val
end

local function FindNearbyChest(maxDist, skipKeys)
    local pPos = GetPlayerPos()
    if pPos == nil then
        return nil
    end
    local bestObj = nil
    local bestDistSq = maxDist * maxDist
    pcall(function()
        local len = Svc.Objects.Length
        if type(len) ~= "number" then
            return
        end
        for i = 0, len - 1 do
            local obj = Svc.Objects[i]
            if obj ~= nil and obj.Name ~= nil and obj.Position ~= nil then
                local name = tostring(obj.Name)
                local kind = tostring(obj.ObjectKind)
                local isChest = string.find(name, "宝箱") or string.find(kind, "Treasure") or kind == "6"
                if isChest and IsChestOpenable(obj) then
                    local pos = obj.Position
                    local dy = pos.Y - pPos.Y
                    if math.abs(dy) <= 15.0 then
                        local key = string.format("%.1f_%.1f_%.1f", pos.X, pos.Y, pos.Z)
                        if not (skipKeys and skipKeys[key]) then
                            local dx = pos.X - pPos.X
                            local dz = pos.Z - pPos.Z
                            local d2 = dx * dx + dy * dy + dz * dz
                            if d2 <= bestDistSq then
                                bestDistSq = d2
                                bestObj = obj
                            end
                        end
                    end
                end
            end
        end
    end)
    return bestObj
end

local function LootNearbyChests()
    yield("/wait 1.5")
    for _ = 1, 4 do
        if GetZoneId() ~= ZONE_ID or IsDead() then
            return
        end
        local chest = FindNearbyChest(25.0, RUN_LOOTED_CHESTS)
        if chest == nil then
            break
        end

        local pos = chest.Position
        local key = string.format("%.1f_%.1f_%.1f", pos.X, pos.Y, pos.Z)
        yield("/echo [宝箱] 开启Boss宝箱...")

        local interacted = false
        for _ = 1, 2 do
            yield(string.format("/stp %.4f %.4f %.4f %d", pos.X, pos.Y, pos.Z, ZONE_ID))
            yield("/wait 0.8")

            if DistSqTo(pos.X, pos.Y, pos.Z) <= 9.0 then
                local okTarget = pcall(function()
                    Svc.Targets.Target = chest
                end)
                if not okTarget then
                    yield("/target 宝箱")
                end
                yield("/wait 0.3")

                local tName = GetTargetName()
                if tName ~= nil and string.find(tName, "宝箱") then
                    local okInt = pcall(function()
                        Entity.Target:Interact()
                    end)
                    if okInt then
                        yield("/wait 1.0")
                        interacted = true
                        break
                    end
                end
            end
        end

        RUN_LOOTED_CHESTS[key] = true
        if not interacted then
            yield("/echo [宝箱] 两次未能靠近或选中该宝箱，跳过")
        end
    end
end

local function HandleBoss(waitSec, label)
    yield("/echo [阶段] 已抵达 " .. label .. " 身前，准备开打")
    if not InCombat() then
        pcall(function() Svc.Targets.Target = nil end)
    end

    local waited = 0
    local triedTp = false
    while not InCombat() and waited < waitSec do
        if IsDead() or GetZoneId() ~= ZONE_ID then
            return "abort"
        end
        if waited >= 1.0 then
            if GetTargetDistSq() == nil then
                yield("/targetenemy")
                yield("/wait 0.2")
            end
            local d2 = GetTargetDistSq()
            if d2 ~= nil then
                if not triedTp and waited >= 2.5 and d2 <= 1225.0 then
                    yield("/ftptotar")
                    yield("/wait 0.3")
                    triedTp = true
                end
                yield("/ac 自动攻击")
            end
        end
        yield("/wait 0.5")
        waited = waited + 0.5
    end

    if not InCombat() then
        yield("/echo [阶段] 警告：" .. label .. " 未触发战斗，已原地停机（不退本），请检查位置或是否卡触发")
        return "stop"
    end

    while InCombat() do
        if IsDead() then
            yield("/echo [阶段] 角色阵亡，中止本轮")
            return "abort"
        end
        if GetZoneId() ~= ZONE_ID then
            return "abort"
        end
        yield("/wait 0.5")
    end

    yield("/echo [阶段] " .. label .. " 已击杀，搜索宝箱")
    LootNearbyChests()
    return "ok"
end

local function LeaveDuty()
    yield("/echo [阶段4] 本轮结束，准备退本")
    if not IsAddonReady("ContentsFinderMenu") then
        yield("/任务搜索器")
    end
    local t = 0
    while not IsAddonReady("ContentsFinderMenu") and t < 3.0 do
        yield("/wait 0.2")
        t = t + 0.2
    end
    if IsAddonReady("ContentsFinderMenu") then
        yield("/callback ContentsFinderMenu true 0")
        yield("/wait 0.5")
        if IsAddonReady("SelectYesno") then
            yield("/callback SelectYesno true 0")
        end
    end
    while GetZoneId() == ZONE_ID or IsBusy() do
        yield("/wait 0.5")
    end
    yield("/wait 2.0")
end

local function QueueDutySupport()
    yield("/echo [阶段2] 打开剧情辅助器排本")
    if not IsAddonReady("DawnStory") then
        yield("/send OEM_4")
    end

    local t = 0
    while not IsAddonReady("DawnStory") and t < 3.0 do
        yield("/wait 0.2")
        t = t + 0.2
    end

    if not IsAddonReady("DawnStory") then
        yield("/echo [阶段2] 面板未能打开，请激活游戏窗口")
        return
    end

    yield("/wait 0.8")

    for retry = 1, 3 do
        if GetZoneId() == ZONE_ID or IsBusy() or IsAddonReady("ContentsFinderConfirm") then
            break
        end
        yield(string.format("/echo [阶段2] 第 %d 次尝试点击进入...", retry))
        yield("/callback DawnStory true 14")
        yield("/wait 1.5")
    end

    if IsAddonReady("ContentsFinderConfirm") then
        yield("/echo [阶段2] 识别到参战确认框，点击参加")
        yield("/wait 0.5")
        yield("/callback ContentsFinderConfirm true 8")
        yield("/wait 0.8")
        if IsAddonReady("ContentsFinderConfirm") then
            yield("/callback ContentsFinderConfirm true 0")
        end
    end

    local waitZone = 0
    while (GetZoneId() ~= ZONE_ID or IsBusy()) and waitZone < 20.0 do
        yield("/wait 0.5")
        waitZone = waitZone + 0.5
    end
    yield("/wait 3.0")
end

local stopAll = false

for run = 1, MAX_RUNS do
    if stopAll then
        break
    end
    yield(string.format("/echo [脚本] ====== 开始第 %d / %d 轮 ======", run, MAX_RUNS))

    if GetZoneId() ~= ZONE_ID then
        local repairOk = AutoRepair()
        if not repairOk then
            yield("/echo [脚本] 修理未完成，已自动停止脚本，避免打断修理或坏装进本！")
            break
        end
        QueueDutySupport()
    end

    if GetZoneId() == ZONE_ID then
        RUN_LOOTED_CHESTS = {}
        yield("/echo [阶段3] 已在副本内，开始执行路线")
        for idx, step in ipairs(STEPS) do
            if GetZoneId() ~= ZONE_ID or IsDead() then
                break
            end
            local x, y, z, action, sec, remark = step[1], step[2], step[3], step[4], step[5], step[6]
            yield(string.format("/echo [路线 %d/%d] %s", idx, #STEPS, remark))

            SafeTeleport(x, y, z)

            if action == "wait" then
                yield("/wait " .. tostring(sec))
            elseif action == "clear_aggro" then
                WaitClearAggro(sec)
            elseif action == "wait_npc" then
                WaitForTrustNPCs(sec)
            elseif action == "boss" then
                local status = HandleBoss(sec, remark)
                if status == "stop" then
                    stopAll = true
                    break
                elseif status ~= "ok" then
                    break
                end
            end
        end
    end

    if stopAll then
        break
    end

    if GetZoneId() == ZONE_ID then
        LeaveDuty()
    end
end