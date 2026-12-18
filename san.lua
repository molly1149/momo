-- ============================================================================
-- san.lua — 多脚本共存仲裁层 (Multi-Script Arbitration Layer)
-- ----------------------------------------------------------------------------
-- 加载顺序: aa.lua -> bb.lua -> cc.lua -> san.lua  (本文件必须最后加载)
--
-- 解决: aa/bb/cc 同时加载时, 敌人数量多 -> 卡顿 / 闪退
--
-- 五个根因与对应处置:
--   [1] SetSluaTickListener 是单槽, bb 覆盖 cc -> 逐帧回调丢失或重复
--       处置: 接管为多路分发, 所有注册者都保留, 并强制去重 + 限频
--   [2] bb(240FPS, 每2s) 与 cc(60FPS, 每2s) 互踩 t.MaxFPS / r.FrameRateLimit
--       处置: 写入权收归唯一所有者, 另一方改成空转
--   [3] cc 的 ESP 有 0.5s/0.02s/0.1s 三条定时器 + 每帧回调, UpdateESPLight
--       实际以 "每帧 + 50Hz" 双跑
--       处置: 合并为单调度器, Light 降到 15Hz, 距离降到 5Hz
--   [4] PlayerMapMarker.GetAllCharacters 每次新建表并逐 Pawn tostring()
--       处置: 打补丁 -> 结果缓存 0.35s + 复用同一张表
--   [5] FastCar 默认开, MainLoop 逐帧 GetVehicle()+GetClass()+GetName()
--       处置: 车辆探测降到 10Hz 并缓存结果
--
-- 全部改动可逆, 出错时静默跳过, 不影响原脚本主要功能。
-- ============================================================================

-- ======================== 保护: 只执行一次 ========================
if _G.__SAN_ARB_LOADED then
    print("[SAN] already loaded, skip")
    return
end
_G.__SAN_ARB_LOADED = true

local TAG = "[SAN]"
local function note(msg) pcall(function() print(TAG .. " " .. tostring(msg)) end) end

-- 统一的单调时钟 (优先游戏真实时间, 回退 os.clock)
local function nowT()
    if _G.RealNow then
        local ok, v = pcall(_G.RealNow)
        if ok and type(v) == "number" then return v end
    end
    return os.clock()
end

-- ============================================================================
-- [1] SetSluaTickListener 多路分发
-- ----------------------------------------------------------------------------
-- UE 侧 SetSluaTickListener 只会保存最后一次注册的回调。
-- bb 与 cc 都想注册, 结果只有一个能活。
-- 这里把它包一层: 拦截所有 SetSluaTickListener 调用, 收到自己的注册表,
-- 然后只向引擎注册一个聚合回调。
-- 同时对回调做 per-callback 限频, 避免 bb 的 ipadTick 无节流跑满帧。
-- ============================================================================

do
    local SAN = _G.__SAN_TICK
    if not SAN then
        SAN = { subs = {}, order = {}, forward = nil, installed = false }
        _G.__SAN_TICK = SAN
    end

    -- 聚合回调: 顺序执行每个订阅者, 单个出错不影响其他
    -- 每个订阅者带 minInterval, 0 表示逐帧
    local function dispatch(dt)
        local list = SAN.order
        local t = nowT()
        for i = 1, #list do
            local sub = list[i]
            if sub and sub.on then
                local due = (sub.minInterval <= 0) or (t - (sub.last or 0) >= sub.minInterval)
                if due then
                    sub.last = t
                    -- 直接 pcall 避免额外闭包分配
                    pcall(sub.fn, dt)
                end
            end
        end
        -- 原生 forward (引擎原有监听器) 兜底
        local fw = SAN.forward
        if fw then pcall(fw, dt) end
    end

    -- 去重: 同一 id 只保留一个
    local function addSub(id, fn, minInterval)
        if type(fn) ~= "function" then return false end
        if SAN.subs[id] then
            SAN.subs[id].fn = fn
            SAN.subs[id].minInterval = minInterval or 0
            return true
        end
        local rec = { id = id, fn = fn, minInterval = minInterval or 0, last = 0, on = true }
        SAN.subs[id] = rec
        SAN.order[#SAN.order + 1] = rec
        return true
    end

    local function removeSub(id)
        local rec = SAN.subs[id]
        if not rec then return false end
        rec.on = false
        SAN.subs[id] = nil
        for i = #SAN.order, 1, -1 do
            if SAN.order[i] == rec then table.remove(SAN.order, i) break end
        end
        return true
    end

    SAN.addSub, SAN.removeSub = addSub, removeSub

    -- 安装: 包住 hud.SetSluaTickListener
    local function install()
        if SAN.installed then return true end

        -- 尝试两种宿主写法
        local hud = nil
        pcall(function() hud = require("game_frontend_hud") end)
        if not hud then hud = slua_GameFrontendHUD end
        if not hud then return false end

        local orig = hud.SetSluaTickListener
        if type(orig) ~= "function" then return false end

        -- 记录引擎原有监听器, 由 dispatch 兜底转发
        hud.SetSluaTickListener = function(self, fn)
            if type(fn) == "function" then
                -- 无法分辨来源, 统一作为 forward; 但注意 bb/cc 会重复注册
                -- 用 fn 的 toString 去重, 避免同一函数被叠加多次
                local sig = tostring(fn)
                SAN.forwardSigs = SAN.forwardSigs or {}
                if SAN.forwardSigs[sig] then
                    return true
                end
                SAN.forwardSigs[sig] = true
                SAN.forward = fn
            end
            return true
        end

        -- 向引擎注册聚合回调 (只一次)
        local ok, res = pcall(orig, hud, dispatch)
        if ok and res == false then
            -- 某些版本要求 self 显式传入
            ok, res = pcall(orig, dispatch)
        end
        if ok then
            SAN.installed = true
            note("tick listener multiplexed (installed)")
            return true
        end
        return false
    end

    SAN.install = install

    -- 预置已知的两个订阅者, 让它们进仲裁表而不是互相覆盖
    -- cc 的逐帧入口 (自瞄 + ESP 灯) : 逐帧
    -- 注意: cc 的 MWFrameTick 内部会自己再调一次 marker.UpdateESPLight,
    -- 而 UpdateESPLight 在 [3] 里已被限频, 所以这里直接转发即可, 不会双跑。
    addSub("cc.MWFrameTick", function(dt)
        if _G.MWFrameTick then pcall(_G.MWFrameTick, dt) end
    end, 0)

    -- bb 的 iPad 视图入口 : 33ms (比原来逐帧省 2/3 调用)
    addSub("bb.ipadTick", function(dt)
        if _G.MODS_ApplyIpadView then pcall(_G.MODS_ApplyIpadView) end
    end, 0.033)

    install()

    -- 若上面 install 失败 (hud 还没就绪), 延时重试
    if not SAN.installed then
        local tryCount = 0
        local function retry()
            tryCount = tryCount + 1
            if install() or tryCount >= 20 then return end
            pcall(function()
                require("common.time_ticker").AddTimerOnce(0.5, retry)
            end)
        end
        pcall(function()
            require("common.time_ticker").AddTimerOnce(0.5, retry)
        end)
    end
end

-- ============================================================================
-- [2] FPS 写入权仲裁
-- ----------------------------------------------------------------------------
-- bb._G.MODS_FPSEnforce : 每 2s 写 t.MaxFPS = 240
-- cc.MWPerfProfile.Tick : 每 2s 写 t.MaxFPS = PerfTargetFPS (默认 60)
-- 两者互相覆盖 -> 帧率上限在 60 和 240 之间跳动 -> 渲染器反复重建
--
-- 处置: 指定唯一所有者。
--   OWNER = "cc"  -> bb 的 enforce 变成空转, 由 cc 统一管理 (推荐, 可降画质)
--   OWNER = "bb"  -> cc 的 ApplyFPS 变成空转, 由 bb 固定 240 (不降画质)
--   OWNER = "max" -> 取两者较大值, 只写一次 (折中, 不降画质也不抖)
-- ============================================================================
do
    local FPS_OWNER = "max"     -- 改成 "cc" / "bb" / "max"

    local lastWritten, lastAt = nil, 0

    local function readCVar(name)
        local lib = import("STExtraBlueprintFunctionLibrary")
        if not lib or not lib.GetConsoleVariableFloatValue then return nil end
        local ok, v = pcall(lib.GetConsoleVariableFloatValue, name)
        if ok and type(v) == "number" and v == v and math.abs(v) < math.huge then return v end
        return nil
    end

    local function writeCVar(name, value)
        if math.abs((readCVar(name) or -1) - value) < 0.5 then return true end
        local gi = nil
        pcall(function()
            if slua_GameFrontendHUD then gi = slua_GameFrontendHUD:GetGameInstance() end
        end)
        if not gi or not gi.ExecuteCMD then
            pcall(function() gi = require("client.common.ui_util").GetGameInstance() end)
        end
        if not gi or not gi.ExecuteCMD then return false end
        pcall(gi.ExecuteCMD, gi, name, tostring(value))
        return true
    end

    -- 统一的 FPS 决策
    local function decide()
        local bbCfg = _G.LexusConfig or {}
        local ccCfg = _G.MWConfig or {}
        local bbOn = bbCfg.UnlockFPS == true
        local ccOn = (ccCfg.PerfMode == true or ccCfg.PerfMode == 1)

        local bbFPS = 240                                              -- bb 固定值
        local ccFPS = tonumber(ccCfg.PerfTargetFPS) or 60

        if FPS_OWNER == "bb" then
            if bbOn then return bbFPS end
            if ccOn then return ccFPS end
            return nil
        elseif FPS_OWNER == "cc" then
            if ccOn then return ccFPS end
            if bbOn then return bbFPS end
            return nil
        else -- "max"
            if bbOn and ccOn then return math.max(bbFPS, ccFPS) end
            if bbOn then return bbFPS end
            if ccOn then return ccFPS end
            return nil
        end
    end

    -- 每 2s 校准一次 (原来两方都是 2s, 这里合成一次)
    local function arbitrate()
        local target = decide()
        if not target then return end
        local t = nowT()
        if t - lastAt < 1.5 then return end
        lastAt = t
        -- 只在值真的变了才写, 避免无意义的 RT 重建
        if lastWritten and math.abs(lastWritten - target) < 0.5 then
            -- 值没变, 但仍检查是否被外部改回去了
            local cur = readCVar("t.MaxFPS")
            if cur and math.abs(cur - target) < 0.5 then return end
        end
        lastWritten = target
        writeCVar("t.MaxFPS", target)
        writeCVar("r.FrameRateLimit", target)
    end

    -- 屏蔽 bb 的 enforce (让它空转, 由本层接管)
    if FPS_OWNER ~= "bb" then
        if _G.MODS_FPSEnforce then
            _G.__SAN_ORIG_FPSEnforce = _G.__SAN_ORIG_FPSEnforce or _G.MODS_FPSEnforce
            _G.MODS_FPSEnforce = function() end
            note("bb MODS_FPSEnforce -> noop")
        end
    end

    -- 屏蔽 cc 的 ApplyFPS (让 bb 独占) -- 仅当 OWNER == "bb"
    if FPS_OWNER == "bb" then
        local P = _G.MWPerfProfile
        if P and type(P.ApplyFPS) == "function" and not P.__sanPatched then
            P.__sanPatched = true
            P.ApplyFPS = function() end
            note("cc MWPerfProfile.ApplyFPS -> noop")
        end
    end

    -- 启动校准循环
    pcall(function()
        local ticker = require("common.time_ticker")
        if ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(2.0, function() pcall(arbitrate) end, -1, 2.0)
            note("FPS arbitration started, owner=" .. FPS_OWNER)
        end
    end)
end

-- ============================================================================
-- [3] ESP 定时器合并 + 降频
-- ----------------------------------------------------------------------------
-- 原状 (cc):
--   pc:AddGameTimer(0.5,  ScanAndUpdate)     -> 2Hz  全量枚举角色
--   pc:AddGameTimer(0.02, UpdateESPLight)    -> 50Hz
--   pc:AddGameTimer(0.1,  UpdateESPDistances) -> 10Hz
--   加上 MWFrameTick 每帧又调一次 UpdateESPLight
-- 等于 UpdateESPLight 实际 "50次/秒 + 每帧 1 次"
--
-- 处置:
--   * 把 UpdateESPLight 强制节流到 15Hz (画面基本看不出差别, 但省 70% 调用)
--   * 把 UpdateESPDistances 节流到 5Hz (距离文字 0.2s 更新足够)
--   * ScanAndUpdate 仍保持 2Hz, 但加节流保护, 防止敌人多时连发
-- ============================================================================
do
    local ESP_TEST_HZ = 15          -- 灯光/描边刷新
    local ESP_DIST_HZ = 5           -- 距离文字刷新
    local ESP_SCAN_MIN = 0.30       -- 全量扫描最小间隔(秒)

    local PMM = _G.PlayerMapMarker
    if PMM then
        -- --- 3.1 UpdateESPLight 节流 ---
        -- 通过 __sanLightHz 让 [6] 的自适应降载也能改这个频率
        local origLight = PMM.UpdateESPLight
        if type(origLight) == "function" and not PMM.__sanLightPatched then
            PMM.__sanLightPatched = true
            local last = 0
            PMM.UpdateESPLight = function(...)
                local hz = PMM.__sanLightHz or ESP_TEST_HZ
                local t = nowT()
                if t - last < (1.0 / hz) then return end
                last = t
                return origLight(...)
            end
            note(string.format("UpdateESPLight throttled -> %dHz", ESP_TEST_HZ))
        end

        -- --- 3.2 UpdateESPDistances 节流 ---
        local origDist = PMM.UpdateESPDistances
        if type(origDist) == "function" and not PMM.__sanDistPatched then
            PMM.__sanDistPatched = true
            local last = 0
            PMM.UpdateESPDistances = function(...)
                local hz = PMM.__sanDistHz or ESP_DIST_HZ
                local t = nowT()
                if t - last < (1.0 / hz) then return end
                last = t
                return origDist(...)
            end
            note(string.format("UpdateESPDistances throttled -> %dHz", ESP_DIST_HZ))
        end

        -- --- 3.3 ScanAndUpdate 防重入 + 最小间隔 ---
        local origScan = PMM.ScanAndUpdate
        if type(origScan) == "function" and not PMM.__sanScanPatched then
            PMM.__sanScanPatched = true
            local last, busy = 0, false
            PMM.ScanAndUpdate = function(...)
                if busy then return 0 end
                local t = nowT()
                if t - last < ESP_SCAN_MIN then return 0 end
                last = t
                busy = true
                local ok, r = pcall(origScan, ...)
                busy = false
                if ok then return r end
                return 0
            end
            note("ScanAndUpdate reentry-guarded")
        end
    end

    -- --- 3.4 第二套箭头 ESP 降频 (cc 内 ESP.ScanAndUpdate, 2Hz) ---
    local ESP2 = _G.__MWESPArrow
    if ESP2 and type(ESP2) == "table" and type(ESP2.ScanAndUpdate) == "function"
       and not ESP2.__sanPatched then
        ESP2.__sanPatched = true
        local orig = ESP2.ScanAndUpdate
        local last = 0
        ESP2.ScanAndUpdate = function(...)
            local t = nowT()
            if t - last < 0.30 then return end
            last = t
            return orig(...)
        end
        note("arrow ESP throttled -> ~3.3Hz")
    end

    -- --- 3.5 物品 ESP 分帧预算收紧 (敌人多时把 CPU 让给战斗) ---
    local IP = _G.MWItemESP
    if IP and type(IP) == "table" and not IP.__sanPatched then
        IP.__sanPatched = true
        -- 原本 TimeBudget 0.002 / JobBudget 8, 收到 0.0012 / 4
        if type(IP.TimeBudget) == "number" then IP.TimeBudget = math.min(IP.TimeBudget, 0.0012) end
        if type(IP.JobBudget) == "number" then IP.JobBudget = math.min(IP.JobBudget, 4) end
        -- 物品标签上限从 80 降到 40 (人多时屏幕本来也塞不下)
        if type(_G.ItemESP_MaxLabels) == "number" then _G.ItemESP_MaxLabels = 40 end
        note("item ESP budget tightened")
    end
end

-- ============================================================================
-- [4] GetAllCharacters 缓存 + 复用表
-- ----------------------------------------------------------------------------
-- cc:6560 PlayerMapMarker.GetAllCharacters 每次:
--   AllChars = {}                       <- 新表分配
--   Game:GetAllPlayerPawns()            <- native 全量枚举
--   逐 Pawn tostring(Pawn) 做 key        <- 每 Pawn 一次字符串分配
-- 每 0.5s 一次, 20 个敌人就是 20 次 tostring + 1 次全量枚举。
--
-- 处置: 缓存 0.35s, 复用同一张结果表 (调用方都是 pairs 遍历, 不会保留引用)
-- ============================================================================
do
    local PMM = _G.PlayerMapMarker
    if PMM and type(PMM.GetAllCharacters) == "function" and not PMM.__sanCharsPatched then
        PMM.__sanCharsPatched = true

        local origGet = PMM.GetAllCharacters
        local CACHE_TTL = 0.35
        local cache, cacheAt = nil, 0
        local result = {}   -- 复用的结果表

        PMM.GetAllCharacters = function(...)
            local t = nowT()
            if cache and (t - cacheAt) < CACHE_TTL then
                return cache
            end
            local ok, fresh = pcall(origGet, ...)
            if not ok or type(fresh) ~= "table" then
                -- 失败时保留上一帧数据, 避免 ESP 整片消失导致重建
                return cache or result
            end

            -- 复用结果表, 只做增量覆盖, 减少 GC
            for k in pairs(result) do result[k] = nil end
            for k, v in pairs(fresh) do result[k] = v end

            cache, cacheAt = result, t
            return result
        end
        note("GetAllCharacters cached 0.35s")
    end
end

-- ============================================================================
-- [5] FastCar 车辆探测降频
-- ----------------------------------------------------------------------------
-- cc MainLoop 逐帧: localPlayer:GetVehicle() -> GetClass() -> GetName()
--                 -> string.find("VH_Tank")
-- GetName 是 native 字符串 marshal, 逐帧成本最高。
-- 处置: 缓存车辆分类结果 0.1s, 命中缓存则跳过整段。
-- ============================================================================
do
    local VehClassCache = { char = nil, at = 0, isTank = false, isHeli = false, veh = nil }

    -- 提供快速判定函数, 供外部替换使用
    local function fastVehInfo(pl)
        if not pl then return nil end
        local t = nowT()
        if VehClassCache.char == pl and (t - VehClassCache.at) < 0.1 then
            return VehClassCache.veh, VehClassCache.isTank, VehClassCache.isHeli
        end

        local veh = nil
        pcall(function()
            veh = pl.CurrentVehicle
            if not veh and type(pl.GetVehicle) == "function" then veh = pl:GetVehicle() end
        end)

        local isTank, isHeli = false, false
        if veh then
            pcall(function()
                local nm = nil
                if type(veh.GetClass) == "function" then
                    local c = veh:GetClass()
                    if c and type(c.GetName) == "function" then nm = c:GetName() end
                end
                if nm and nm ~= "" then
                    isTank = (nm:find("VH_Tank") ~= nil) or (nm:find("Leopard") ~= nil)
                    isHeli = (nm:find("Heli") ~= nil) or (nm:find("Helicopter") ~= nil)
                end
            end)
            -- 只有在真正需要判断时才走 MWIsHeli
            if not isTank and not isHeli and _G.MWIsHeli then
                local ok, r = pcall(_G.MWIsHeli, veh)
                if ok then isHeli = r and true or false end
            end
        end

        VehClassCache.char, VehClassCache.at = pl, t
        VehClassCache.veh, VehClassCache.isTank, VehClassCache.isHeli = veh, isTank, isHeli
        return veh, isTank, isHeli
    end

    _G.__SAN_FastVehInfo = fastVehInfo

    -- 为什么不直接替换 cc 的 MainLoop 车辆分支:
    --   MainLoop 是 chunk-local, 外部拿不到; 若给 Actor.GetName 打缓存桩,
    --   同一对象换车后 0.1s 内会返回旧类名, 反而让 FastCar 判断错误。
    -- 折中: 只在 MWIsHeli 这一层加缓存 (它只做类型判定, 不参与显示)。
    local heliCache = setmetatable({}, { __mode = "k" })
    if _G.MWIsHeli and type(_G.MWIsHeli) == "function" and not _G.__sanHeliPatched then
        _G.__sanHeliPatched = true
        local origHeli = _G.MWIsHeli
        _G.MWIsHeli = function(veh, ...)
            if not veh then return false end
            local t = nowT()
            local hit = heliCache[veh]
            if hit and (t - hit.at) < 0.2 then return hit.v end
            local ok, v = pcall(origHeli, veh, ...)
            if ok then heliCache[veh] = { v = v and true or false, at = t } end
            return ok and v
        end
        note("MWIsHeli cached 0.2s")
    end
end

-- ============================================================================
-- [6] 额外保险: 敌人数量高时的自适应降载
-- ----------------------------------------------------------------------------
-- 当同屏角色数超过阈值时, 进一步压低 ESP 刷新率与物品 ESP 预算,
-- 避免 20+ 敌人同框时出现长时间掉帧。
-- ============================================================================
do
    local HIGH_COUNT = 12
    local lastAdjust = 0
    local mode = "normal"     -- normal / low

    local function countChars()
        local PMM = _G.PlayerMapMarker
        if not PMM or type(PMM.GetAllCharacters) ~= "function" then return 0 end
        local ok, t = pcall(PMM.GetAllCharacters)
        if not ok or type(t) ~= "table" then return 0 end
        local n = 0
        for _ in pairs(t) do n = n + 1 end
        return n
    end

    local function adjust()
        local t = nowT()
        if t - lastAdjust < 3.0 then return end
        lastAdjust = t

        local n = countChars()
        local want = (n >= HIGH_COUNT) and "low" or "normal"
        if want == mode then return end
        mode = want

        local PMM = _G.PlayerMapMarker
        if want == "low" then
            -- 拥挤场景: Light 8Hz, 距离 3Hz, 物品预算再砍一半
            if PMM then
                PMM.__sanLightHz = 8
                PMM.__sanDistHz = 3
            end
            local IP = _G.MWItemESP
            if IP then
                IP.TimeBudget = 0.0008
                IP.JobBudget = 2
            end
            _G.ItemESP_MaxLabels = 25
            note("high enemy count (" .. n .. ") -> low mode")
        else
            if PMM then
                PMM.__sanLightHz = nil
                PMM.__sanDistHz = nil
            end
            local IP = _G.MWItemESP
            if IP then
                IP.TimeBudget = 0.0012
                IP.JobBudget = 4
            end
            _G.ItemESP_MaxLabels = 40
            note("normal mode (" .. n .. " chars)")
        end
    end

    pcall(function()
        local ticker = require("common.time_ticker")
        if ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(3.0, function() pcall(adjust) end, -1, 3.0)
        end
    end)
end

-- ============================================================================
-- [7] 崩溃兜底: 拦截 ESP 热路径的 nil 索引
-- ----------------------------------------------------------------------------
-- 部分闪退来自 UpdateESP 内部对已销毁 Actor 的属性读取。
-- 这里给 PlayerMapMarker 的关键方法加一层 pcall 包裹。
-- ============================================================================
do
    local PMM = _G.PlayerMapMarker
    if PMM and not PMM.__sanGuardPatched then
        PMM.__sanGuardPatched = true
        local guards = {
            "UpdateESP", "UpdateBox", "UpdateESPHealth", "UpdateESPPositionWithPC",
            "UpdateSnapLine", "AddWeaponIconToESP", "ApplyTeamColor", "UpdateESPText",
        }
        for _, name in ipairs(guards) do
            local orig = PMM[name]
            if type(orig) == "function" and not rawget(PMM, "__sanG_" .. name) then
                rawset(PMM, "__sanG_" .. name, true)
                PMM[name] = function(...)
                    local ok, a, b = pcall(orig, ...)
                    if ok then return a, b end
                    return nil
                end
            end
        end
        note("ESP hot paths guarded")
    end
end

note("arbitration layer ready")
return true
