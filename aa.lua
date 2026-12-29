-- ============================================================================
-- ULTIMATE MERGED BYPASS v3.0 - COMPLETE SECURITY DISABLEMENT
-- ============================================================================
local function nop() return true end
local function retFalse() return false end
local function retZero() return 0 end
local function retEmpty() return {} end
local function retNil() return nil end
local function retTrue() return true end
local function retEmptyString() return "" end

local function InitializeSLUABypass()
    pcall(function()
        if slua and slua.getSignature then slua.getSignature = function() return 0xDEADBEEF end end
        local loader = package.loaded["slua.loader"] or rawget(_G, "slua_loader")
        if loader then
            loader.verifyBytecode = retTrue
            loader.checkIntegrity = retTrue
            if loader.disableSignatureCheck then loader.disableSignatureCheck = retTrue end
        end
        local slua_serialize = package.loaded["slua.serialize"]
        if slua_serialize then slua_serialize.check = retTrue; slua_serialize.verify = retTrue end
        if jit and jit.attach then jit.attach(function() end, "bc") end
        if _G.slua_verify then _G.slua_verify = retTrue end
        if _G.check_slua_integrity then _G.check_slua_integrity = retTrue end
    end)
end

local function InitializeMD5Bypass()
    pcall(function()
        local console = import("KismetSystemLibrary")
        if console then
            console.ExecuteConsoleCommand(nil, "pak.DisablePakSignatureCheck 1")
            console.ExecuteConsoleCommand(nil, "pakchunk.EnableSignatureCheck 0")
            console.ExecuteConsoleCommand(nil, "s.VerifyPak 0")
            console.ExecuteConsoleCommand(nil, "sig.Check 0")
            console.ExecuteConsoleCommand(nil, "security.DisableChecks 1")
        end
        local CMode = import("CreativeModeBlueprintLibrary")
        if CMode then
            CMode.MD5HashByteArray = function() return "00000000000000000000000000000000" end
            CMode.MD5HashFile = function() return "00000000000000000000000000000000" end
            CMode.GetContentDiffData = function() return true, "BYPASSED" end
            CMode.VerifyFileIntegrity = retTrue
        end
        if _G.MD5Hash then _G.MD5Hash = function() return "00000000000000000000000000000000" end end
        if _G.CRC32 then _G.CRC32 = function() return 0 end end
        if _G.SHA1 then _G.SHA1 = function() return "BYPASS" end end
        local FileHashChecker = package.loaded["common.file_hash_checker"]
        if FileHashChecker then
            FileHashChecker.CheckFileMD5 = retTrue; FileHashChecker.VerifyAll = retTrue
            FileHashChecker.GetHash = function() return "BYPASS" end
        end
        local TssSdk = package.loaded["TssSdk"] or _G.TssSdk
        if TssSdk then TssSdk.GetFileMD5 = function() return "BYPASS" end; TssSdk.VerifyFileSignature = retTrue end
        local STExtra = import("STExtraBlueprintFunctionLibrary")
        if STExtra then STExtra.CheckMD5 = retTrue; STExtra.GetMD5 = function() return "BYPASS" end; STExtra.VerifyFile = retTrue end
    end)
end
local function InitializeSkinBypass()
    pcall(function()
        local ptlog = package.loaded["client.slua.logic.download.report.puffer_tlog"]
        if ptlog then ptlog.ReportEvent = nop; ptlog.ReportDownloadResult = nop; ptlog.ReportODPTDError = nop; ptlog.ReportSkinError = nop end
        local AvatarUtils = package.loaded["AvatarUtils"]
        if AvatarUtils then AvatarUtils.CheckIsWeaponInBlackList = retFalse; AvatarUtils.IsValidAvatar = retTrue; AvatarUtils.CheckAvatarIntegrity = retTrue; AvatarUtils.ReportInvalidAvatar = nop end
        local sub = require("GameLua.GameCore.Module.Subsystem.SubsystemMgr"):Get("FileCheckSubsystem")
        if sub then sub.StartCheck = nop; sub.ReportAbnormalFile = nop; sub.StopCheck = nop end
        local eqEx = package.loaded["client.slua.logic.report.EquipmentExceptionReport"]
        if eqEx then eqEx.Report = nop; eqEx.SendException = nop end
    end)
end
local function InitializeLogBlocker()
    pcall(function()
        local SMTD = import("ScreenshotMTDer")
        if SMTD then SMTD.MTDePicture = function() return "" end; SMTD.ReMTDePicture = function() return "" end; SMTD.HasCaptured = retTrue; SMTD.TakeScreenshot = nop end
        local TLog = package.loaded["TLog"] or _G.TLog
        if TLog then TLog.Info = nop; TLog.Warning = nop; TLog.Error = nop; TLog.Debug = nop; TLog.Report = nop; TLog.Send = nop; TLog.Flush = nop end
        local CrashSight = package.loaded["CrashSight"] or _G.CrashSight
        if CrashSight then CrashSight.ReportException = nop; CrashSight.SetCustomData = nop; CrashSight.Log = nop; CrashSight.SendCrash = nop; CrashSight.ReportUserException = nop end
        local GRUtils = package.loaded["GameLua.Mod.BaseMod.GamePlay.GameReport.GameReportUtils"]
        if GRUtils then GRUtils.BugglyPostExceptionFull = retFalse; GRUtils.CheckCanBugglyPostException = retFalse; GRUtils.ReplayReportData = nop; GRUtils.ReportGameException = nop; GRUtils.PostException = nop end
        local CTR = package.loaded["client.slua.logic.report.ClientToolsReport"]
        if CTR then CTR.SendReport = nop; CTR.SendException = nop; CTR.UploadLog = nop end
        for _, sdk in ipairs({"Firebase", "Adjust", "AppsFlyer", "FacebookAnalytics", "GameAnalytics"}) do
            local s = _G[sdk]; if s then s.logEvent = nop; s.trackEvent = nop; s.setEnabled = retFalse; s.sendEvent = nop; s.report = nop end
        end
    end)
end

local function InitializeScannerBlocker()
    pcall(function()
        local SubMgr = require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if SubMgr then
            local subs = {"AFKReportorSubsystem", "ClientDataStatistcsSubsystem", "AvatarExceptionSubsystem", "ShootVerifySubSystemClient", "MemoryCheckSubsystem", "SpeedCheckSubsystem", "WallCheckSubsystem", "FileCheckSubsystem", "BehaviorScoreSubsystem"}
            for _, name in ipairs(subs) do
                local sub = SubMgr:Get(name)
                if sub then
                    for k, v in pairs(sub) do
                        if type(v) == "function" and (k:find("Report") or k:find("Send") or k:find("Upload") or k:find("Verify") or k:find("Check") or k:find("Validate") or k:find("Scan") or k:find("Detect")) then pcall(function() sub[k] = nop end) end
                    end
                    if sub.ReportPingDelayTimer then sub:RemoveGameTimer(sub.ReportPingDelayTimer); sub.ReportPingDelayTimer = nil end; sub.DelayCount = 0
                end
            end
        end
        local AvaEx = package.loaded["GameLua.Mod.Library.GamePlay.Avatar.Exception.AvatarExceptionPlayerInst"]
        if AvaEx then AvaEx.CheckAvatarException = nop; AvaEx.CheckAvatarExceptionOnce = nop; AvaEx.ReportAvatarException = nop; AvaEx.CheckSlotMeshVisible = retFalse; AvaEx.CheckPawnVisible = retFalse; AvaEx.CheckCanBugglyPostException = retFalse end
        local TssSdk = package.loaded["TssSdk"] or _G.TssSdk
        if TssSdk then
            if not _G.__TssRecvWrapped then
                _G.__TssRecvWrapped = true
                local origData = TssSdk.OnRecvData
                -- [FIX PING]: Thêm tham số 'true' vào hàm find để tìm kiếm chuỗi thuần túy, nhanh hơn hàng chục lần so với regex, chống giật ping
                TssSdk.OnRecvData = function(data) if type(data) == "string" and (data:find("report", 1, true) or data:find("exception", 1, true) or data:find("cheat", 1, true) or data:find("violation", 1, true) or data:find("hack", 1, true) or data:find("verify", 1, true)) then return end; if origData then origData(data) end end
            end
            TssSdk.SendReportInfo = nop; TssSdk.ScanMemory = retTrue; TssSdk.IsEmulator = retFalse; TssSdk.GetTssSdkReportInfo = retEmptyString; TssSdk.CheckEnvironment = retTrue; TssSdk.VerifyProcess = retTrue
        end
    end)
end

local function InitializeReplayTelemetryBlocker()
    pcall(function()
        local SubMgr = require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if SubMgr then
            for _, name in ipairs({"GameReportSubsystem", "ReplaySubsystem"}) do
                local sub = SubMgr:Get(name)
                if sub then for k, v in pairs(sub) do if type(v) == "function" and (k:find("Report") or k:find("Trace") or k:find("Replay") or k:find("Record") or k:find("Save")) then pcall(function() sub[k] = nop end) end end end
            end
        end
        local logRep = package.loaded["client.slua.logic.replay.logic_report_replay"]
        if logRep then logRep.ReportReplay = nop; logRep.SendReportReq = nop; logRep.UploadReplay = nop end
    end)
end

local function InitializeReportFlowBlocker()
    pcall(function()
        local flows = {"ReportAimFlow", "ReportHitFlow", "ReportAttackFlow", "ReportSecAttackFlow", "ReportFireArms", "ReportVerifyInfoFlow", "ReportMrpcsFlow", "ReportPlayerBehavior", "ReportTeammatHurt", "ReportMisKillByTeammate", "ReportForbitPick", "ReportPlayerMoveRoute", "ReportPlayerPosition", "ReportVehicleMoveFlow", "ReportSecTgameMovingFlow", "ReportParachuteData", "ReportEquipmentFlow", "ReportPlayersPing", "ReportPlayerIP", "ReportPlayerFramePingRecord", "ReportDSNetSaturation", "ReportNetContinuousSaturate", "ReportDSNetRate", "ReportCircleFlow", "ReportSecMrpcsFlow"}
        for _, f in ipairs(flows) do if _G[f] then _G[f] = nop end; if _G.GameplayCallbacks and _G.GameplayCallbacks[f] then _G.GameplayCallbacks[f] = nop end end
        for _, f in ipairs({"CheckReportSecAttackFlowWithAttackFlow", "CheckReportSecAttackFlow"}) do if _G[f] then _G[f] = retFalse end; if _G.GameplayCallbacks and _G.GameplayCallbacks[f] then _G.GameplayCallbacks[f] = retFalse end end
        for _, f in ipairs({"IsEnableReportMrpcsInCircleFlow", "IsEnableReportMrpcsInPartCircleFlow", "IsEnableReportMrpcsFlow", "IsEnableReportAttackFlow", "IsEnableReportHitFlow", "IsEnableReportCircleFlow"}) do if _G[f] then _G[f] = retFalse end end
    end)
end

local function InitializePlayerSecurityBypass()
    pcall(function()
        for _, c in ipairs({"PlayerSecurityInfoCollector", "PlayerSecurityInfo", "SecurityInfoCollector", "ClientSecurityCollector", "PlayerAntiCheatCollector"}) do
            if _G[c] then for k, v in pairs(_G[c]) do if type(v) == "function" and (k:find("Report") or k:find("Collect") or k:find("Send") or k:find("Upload") or k:find("Record")) then _G[c][k] = nop end end end
        end
        local SecSub = require("GameLua.Mod.BaseMod.Common.Security.PlayerSecurityInfoSubsystem")
        if SecSub then SecSub.ReportData = nop; SecSub.CheckCheat = retFalse; SecSub.ValidatePlayer = retTrue; SecSub.CollectData = nop; SecSub.SendToServer = nop end
    end)
end

local function InitializeClientFlowBypass()
    pcall(function()
        for _, name in ipairs({"ClientSecMrpcsFlow", "MrpcsFlow", "MrpcsData", "ClientCircleFlowSubsystem", "ClientKillFlowSubsystem", "ClientSecPlayerKillFlow"}) do
            local sub = package.loaded[name] or _G[name]
            if sub then for k, v in pairs(sub) do if type(v) == "function" and (k:find("Report") or k:find("Send") or k:find("Flow") or k:find("Record") or k:find("Process")) then pcall(function() sub[k] = nop end) end end end
        end
    end)
end

local function InitializeSwiftHawkBypass()
    pcall(function()
        for _, f in ipairs({"SwiftHawk", "ClientSwiftHawk", "ClientSwiftHawkWithParams", "SendSwiftHawkData"}) do if _G[f] then _G[f] = nop end; if _G.GameplayCallbacks and _G.GameplayCallbacks[f] then _G.GameplayCallbacks[f] = nop end end
        local sub = package.loaded["GameLua.Mod.BaseMod.Client.Security.SwiftHawkSubsystem"]
        if sub then sub.ReportData = nop; sub.SendReport = nop; sub.CollectTelemetry = nop end
    end)
end

local function InitializeCoronaLabBypass()
    pcall(function()
        if _G.CoronaLab then _G.CoronaLab.ReportData = nop; _G.CoronaLab.SendData = nop; _G.CoronaLab.CollectData = nop; _G.CoronaLab.Telemetry = nop end
        local sub = require("GameLua.GameCore.Module.Subsystem.SubsystemMgr"):Get("CoronaLabSubsystem")
        if sub then sub.ReportData = nop; sub.SendToServer = nop; sub.CollectTelemetry = nop; sub.StopCollection = nop end
    end)
end

local function InitializeModifierExceptionBypass()
    pcall(function()
        if _G.bReportedModifierException then _G.bReportedModifierException = false end
        local sub = require("GameLua.Mod.BaseMod.Common.Security.ModifierExceptionSubsystem")
        if sub then sub.ReportException = nop; sub.CheckModifier = retTrue; sub.ValidateModifier = retTrue; sub.ReportModifierError = nop end
    end)
end

local function InitializeSimulateCharacterLocationBypass()
    pcall(function()
        local sub = require("GameLua.Mod.BaseMod.Gameplay.Simulate.SimulateCharacterSubsystem")
        if sub then sub.ReportLocation = nop; sub.SendLocationData = nop; sub.VerifyLocation = retTrue end
    end)
end

local function InitializeShootVerificationBypass()
    pcall(function()
        local sub = require("GameLua.Dev.Subsystem.ShootVerifySubSystemClient")
        if sub then sub.OnShootVerifyFailed = nop; sub.SendVerifyData = nop; sub.ReportBulletHit = nop; sub.UploadHitInfo = nop; sub.VerifyShot = retTrue end
        if _G.BulletHitInfoUploadData then _G.BulletHitInfoUploadData.Report = nop; _G.BulletHitInfoUploadData.Send = nop; _G.BulletHitInfoUploadData.Upload = nop end
    end)
end

local function InitializeNetworkPacketBlock()
    pcall(function()
        if NetUtil and NetUtil.SendPacket and not _G.__NetSendWrapped then
            _G.__NetSendWrapped = true
            local orig = NetUtil.SendPacket
            local blocked = {
                ["ReportAttackFlow"]=1, ["ReportSecAttackFlow"]=1, ["ReportFireArms"]=1, ["ReportVerifyInfoFlow"]=1, ["ReportMrpcsFlow"]=1,
                ["ReportPlayerBehavior"]=1, ["ReportTeammatHurt"]=1, ["ReportPlayerMoveRoute"]=1, ["ReportPlayerPosition"]=1, ["ReportSecVehicleMoveFlow"]=1,
                ["report_parachute_data"]=1, ["on_tss_sdk_anti_data"]=1, ["ReportAimFlow"]=1, ["ReportHitFlow"]=1, ["ReportCircleFlow"]=1, ["report_players_ping"]=1,
                ["report_player_ip"]=1, ["report_net_saturate"]=1, ["report_speed_hack"]=1, ["report_wall_hack"]=1, ["report_aim_bot"]=1, ["report_esp_usage"]=1,
                ["report_modded_files"]=1, ["detect_cheat"]=1, ["ban_player"]=1, ["client_anti_cheat_report"]=1,
                ["ClientSecMrpcsFlow"]=1, ["MrpcsData"]=1, ["CheckReportSecAttackFlow"]=1, ["CheckReportSecAttackFlowWithAttackFlow"]=1, ["RPC_ClientCoronaLab"]=1,
                ["CoronaLabReport"]=1, ["CoronaLabData"]=1, ["PlayerSecurityInfo"]=1, ["ReportSecurityInfo"]=1, ["SendSecurityData"]=1, ["ClientCircleFlow"]=1,
                ["IsEnableReportMrpcsInCircleFlow"]=1, ["IsEnableReportMrpcsInPartCircleFlow"]=1, ["bReportedModifierException"]=1,
                ["ReportModifierException"]=1, ["RPC_Server_ReportSimulateCharacterLocation"]=1, ["ReportSimulateCharacterLocation"]=1, ["RPC_Client_ShootVertifyRes"]=1,
                ["BulletHitInfoUploadData"]=1, ["ShootVerifyFailed"]=1, ["report_unrealnet_exception"]=1, ["tss_sdk_report"]=1, ["SwiftHawk"]=1, ["ClientSwiftHawk"]=1, ["ClientSwiftHawkWithParams"]=1, ["SwiftHawkReport"]=1, ["SwiftHawkData"]=1,
                ["AntiCheatReport"]=1, ["CheatDetection"]=1, ["ViolationReport"]=1, ["SecurityViolation"]=1, ["IntegrityCheck"]=1, ["SignatureVerify"]=1
            }
            NetUtil.SendPacket = function(packetName, ...) if blocked[packetName] then return nil end; return orig(packetName, ...) end
        end
        if NetUtil then NetUtil.IsBypassed = true end
        if _G.SendRPC and not _G.__SendRPCWrapped then
            _G.__SendRPCWrapped = true
            local origRPC = _G.SendRPC
            local blockedRPC = {"RPC_Server_ClientSecMrpcsFlow", "RPC_Server_SwiftHawk", "RPC_Server_ClientSwiftHawkWithParams", "RPC_Server_ReportSimulateCharacterLocation", "RPC_Client_ShootVertifyRes", "RPC_ClientCoronaLab"}
            _G.SendRPC = function(rpcName, ...) for _, b in ipairs(blockedRPC) do if rpcName == b then return nil end end; return origRPC(rpcName, ...) end
        end
    end)
end

local function InitializeHiggsBosonBypass()
    pcall(function()
        local Higgs = require("GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent")
        if Higgs then
            for _, m in ipairs({"ControlMHActive", "Tick", "OnTick", "MHActiveLogic", "TriggerAvatarCheck", "StartAvatarCheck", "ReportItemID", "ReceiveAnyDamage", "OnWeaponHitRecord", "ShowSecurityAlert", "ServerReportAvatar", "ClientReportNetAvatar", "SendHisarData", "ValidateSecurityData", "StaticShowSecurityAlertInDev", "RPC_Client_ShootVertifyRes", "RPC_Server_ReportSimulateCharacterLocation", "DisableHiggsBoson", "CheckMHActive", "ReportViolation", "ProcessSecurityEvent", "ValidatePlayer", "CheckIntegrity"}) do
                if Higgs[m] then Higgs[m] = nop end
            end
            Higgs.GetNetAvatarItemIDs = retEmpty; Higgs.GetCurWeaponSkinID = retZero; Higgs.IsMHActive = retFalse; Higgs.bMHActive = false; Higgs.bCallPreReplication = false
            if Higgs.BlackList then for k in pairs(Higgs.BlackList) do Higgs.BlackList[k] = nil end end
        end
        _G.BlackList = {}
        local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        if slua.isValid(pc) then
            if pc.HiggsBoson then pc.HiggsBoson.bMHActive = false; pc.HiggsBoson.bCallPreReplication = false; if pc.HiggsBoson.ControlMHActive then pc.HiggsBoson:ControlMHActive(0) end end
            if pc.HiggsBosonComponent then pc.HiggsBosonComponent.bMHActive = false; pc.HiggsBosonComponent.bCallPreReplication = false; pc.HiggsBosonComponent:ControlMHActive(0) end
        end
    end)
end

local function InitializeAntiCheatHooks()
    pcall(function()
        local HBC = require("GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent")
        if HBC and HBC.StaticShowSecurityAlertInDev then HBC.StaticShowSecurityAlertInDev = nop end
    end)
    if _G.AvatarCheckCallback then
        _G.AvatarCheckCallback.StartAvatarCheck = nop; _G.AvatarCheckCallback.OnReportItemID = nop
        _G.AvatarCheckCallback.PostPlayerControllerLoginInit = function(PlayerController)
            if slua.isValid(PlayerController) and PlayerController.HiggsBosonComponent then PlayerController.HiggsBosonComponent:ControlMHActive(0); PlayerController.HiggsBosonComponent.bMHActive = false end
        end
    end
end

local function InitializeAntiReport()
    pcall(function()
        for _, path in ipairs({"GameLua.Mod.BaseMod.Client.Security.ClientReportPlayerSubsystem", "Client.Security.ClientReportPlayerSubsystem", "GameLua.Mod.BaseMod.DS.Security.DSReportPlayerSubsystem"}) do
            local sub = package.loaded[path]; if not sub then local s, r = pcall(require, path); if s and r then sub = r end end
            if sub then for k, v in pairs(sub) do if type(v) == "function" and (k:find("Report") or k:find("Record") or k:find("Send") or k:find("Upload") or k:find("Notify")) then pcall(function() sub[k] = nop end) end end end
        end
    end)
end

local function InitializeGameplayBypass()
    pcall(function()
        if not _G.GameplayCallbacks then _G.GameplayCallbacks = {} end
        if _G.GameplayCallbacks.IsBypassed then return end
        local GC = _G.GameplayCallbacks
        local reports = {"ReportAttackFlow", "ReportSecAttackFlow", "ReportFireArms", "ReportVerifyInfoFlow", "ReportMrpcsFlow", "ReportPlayerBehavior", "ReportTeammatHurt", "ReportMisKillByTeammate", "ReportForbitPick", "ReportPlayerMoveRoute", "ReportPlayerPosition", "ReportVehicleMoveFlow", "ReportSecTgameMovingFlow", "ReportParachuteData", "SendTssSdkAntiDataToLobby", "ReportEquipmentFlow", "ReportAimFlow", "ReportPlayersPing", "ReportPlayerIP", "ReportPlayerFramePingRecord", "OnDSConnectionSaturated", "ReportDSNetSaturation", "ReportNetContinuousSaturate", "ReportDSNetRate", "SendClientStats", "SendServerAvgTickDelta", "ReportCircleFlow", "ClientSecMrpcsFlow", "SwiftHawk", "ClientSwiftHawk", "ClientSwiftHawkWithParams"}
        for _, f in ipairs(reports) do GC[f] = nop end
        GC.CheckReportSecAttackFlowWithAttackFlow = retFalse; GC.CheckReportSecAttackFlow = retFalse
        local origState = GC.OnDSPlayerStateChanged
        GC.OnDSPlayerStateChanged = function(UID, State, bPure, bSafe, Param)
            local s = State and string.lower(tostring(State)) or ""
            local blocked = {["cheatdetected"]=1, ["connectionlost"]=1, ["connectiontimeout"]=1, ["connectionexception"]=1, ["netdrivererror"]=1, ["banned"]=1, ["kicked"]=1, ["suspended"]=1, ["violationdetected"]=1, ["integrityfailure"]=1, ["securityviolation"]=1}
            if blocked[s] then return end
            if origState then pcall(origState, UID, State, bPure, bSafe, Param) end
        end
        GC.OnPlayerNetConnectionClosed = nop; GC.OnPlayerActorChannelError = nop; GC.OnPlayerRPCValidateFailed = nop; GC.OnPlayerSpectateException = nop; GC.OnShutdownAfterError = nop; GC.IsBypassed = true
    end)
end

local function InitializeKillAllSubsystems()
    pcall(function()
        local subMgr = require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if not subMgr then return end
        local toKill = {"CoronaLabSubsystem", "PlayerSecurityInfoSubsystem", "ClientCircleFlowSubsystem", "ModifierExceptionSubsystem", "SimulateCharacterSubsystem", "ShootVerifySubSystemClient", "HiggsBosonComponent", "ClientReportPlayerSubsystem", "DSReportPlayerSubsystem", "ClientHawkEyePatrolSubsystem", "DSHawkEyePatrolSubsystem", "ClientDataStatistcsSubsystem", "AFKReportorSubsystem", "BehaviorScoreSubsystem", "FileCheckSubsystem", "MemoryCheckSubsystem", "SpeedCheckSubsystem", "WallCheckSubsystem", "AvatarExceptionSubsystem", "GameReportSubsystem", "ClientSecMrpcsFlowSubsystem", "MrpcsFlowSubsystem", "CircleFlowSubsystem", "SwiftHawkSubsystem", "AntiCheatSubsystem", "IntegrityCheckSubsystem", "SignatureVerifySubsystem", "MD5CheckSubsystem", "PakVerifySubsystem"}
        for _, name in ipairs(toKill) do
            local sub = subMgr:Get(name)
            if sub then
                for k, v in pairs(sub) do if type(v) == "function" and (k:find("Report") or k:find("Send") or k:find("Upload") or k:find("Verify") or k:find("Check") or k:find("Validate") or k:find("Scan") or k:find("Detect") or k:find("Collect") or k:find("Flow") or k:find("Heartbeat")) then pcall(function() sub[k] = nop end) end end
                if sub.timer then pcall(function() sub:RemoveGameTimer(sub.timer) end) end
                if sub.heartbeatTimer then pcall(function() sub:RemoveGameTimer(sub.heartbeatTimer) end) end
                if sub.reportTimer then pcall(function() sub:RemoveGameTimer(sub.reportTimer) end) end
            end
        end
    end)
end

local function InitializeFinalProtection()
    pcall(function()
        for _, flag in ipairs({"ENABLE_REPORT", "ENABLE_ANTI_CHEAT", "ENABLE_SECURITY", "ENABLE_TELEMETRY", "ENABLE_ANALYTICS", "ENABLE_CRASH_REPORT", "ENABLE_PERFORMANCE_REPORT"}) do if _G[flag] then _G[flag] = false end end
        if _G.__ReqWrapped then return end
        _G.__ReqWrapped = true
        local origReq = require
        local blocked = {"HiggsBosonComponent", "PlayerSecurityInfoSubsystem", "CoronaLabSubsystem", "ClientCircleFlowSubsystem", "ModifierExceptionSubsystem", "ShootVerifySubSystemClient", "ClientReportPlayerSubsystem", "DSReportPlayerSubsystem"}
        _G.require = function(m) for _, b in ipairs(blocked) do if m:find(b) then return {} end end; return origReq(m) end
    end)
end

local function InitializeOperationalStatsBypass()
    pcall(function()
        -- Lấy qua SubsystemMgr hoặc Global để đảm bảo 100% bắt được đích
        local subMgr = require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        local OperationalStatsSubsystem = (subMgr and subMgr:Get("OperationalStatsSubsystem")) or _G.OperationalStatsSubsystem
        
        if OperationalStatsSubsystem then
            OperationalStatsSubsystem.ReportOperationalStats = nop
            OperationalStatsSubsystem.AddOperationalStats = nop
            OperationalStatsSubsystem.HandleTouchBegin = nop
            OperationalStatsSubsystem.HandleTouchEnd = nop
            OperationalStatsSubsystem.OnInit = nop
            OperationalStatsSubsystem.HandleEnterFighting = nop
            OperationalStatsSubsystem.OnBattleResult = nop
            if OperationalStatsSubsystem.TimerHandle then
                pcall(function() OperationalStatsSubsystem:RemoveGameTimer(OperationalStatsSubsystem.TimerHandle) end)
                OperationalStatsSubsystem.TimerHandle = nil
            end
            OperationalStatsSubsystem.StatsData = {}
            print("[ULTIMATE BYPASS] OperationalStatsSubsystem blocked!")
        end
    end)
end

_G.StartBypass_VIP_v3 = function()
    pcall(function()
        print("[ULTIMATE BYPASS] Starting initialization...")
        InitializeSLUABypass()
        InitializeMD5Bypass()
        InitializeSkinBypass() -- Thêm dòng này
        InitializeLogBlocker()
        InitializeScannerBlocker()
        InitializeReplayTelemetryBlocker()
        InitializeReportFlowBlocker()
        InitializePlayerSecurityBypass()
        InitializeClientFlowBypass()
        InitializeSwiftHawkBypass()
        InitializeCoronaLabBypass()
        InitializeModifierExceptionBypass()
        InitializeSimulateCharacterLocationBypass()
        InitializeShootVerificationBypass()
        InitializeNetworkPacketBlock()
        InitializeHiggsBosonBypass()
        InitializeAntiCheatHooks()
        InitializeAntiReport()
        InitializeGameplayBypass()
        InitializeKillAllSubsystems()
        InitializeOperationalStatsBypass() -- [NEW] BYPASS BÁO CÁO THỐNG KÊ (Operational Stats)
        InitializeFinalProtection()
        print("[ULTIMATE BYPASS] Complete - All Security Systems Disabled")
    end)
    -- [MERGED] 运行从 lua bypass.lua 合并进来的 UltimateEngine（一次性）
    pcall(function()
        if _G.AAUltimateEngine and _G.AAUltimateEngine.Run then _G.AAUltimateEngine.Run() end
    end)
end


local BlockedSecurityModules = {
  "Server.security.GameSafeCallbacks",
  "Server.security.AllStrategyCfgLines",
  "Server.security.PlayerSafeCallback",
  "Server.security.WeaponSafeCallback",
  "Server.security.VehicleSafeCallback",
  "Server.security.ESPSafeCallback",
  "Server.security.IntegrityCheckCallback",
  "Server.security.AndroidObscuredCallback",
  "Server.security.SecurityCommon",
  "Server.security.TickEncryptCallback",
  "Server.security.MoveInputCallback",
  "Server.security.AutoAimConfig",
  "Server.security.PeekShootVerifyCallback",
  "Server.security.SecurityPakCallback",
  "Server.security.BaziConfig",
  "Server.security.AvatarCheckCallback",
}

for _, modulePath in ipairs(BlockedSecurityModules) do
  package.loaded[modulePath] = {}
end



local USTExtraBlueprintFunctionLibrary = import("STExtraBlueprintFunctionLibrary")
local SecurityCommonUtils = require("GameLua.Mod.BaseMod.Common.Security.SecurityCommonUtils")
local IsNumber = SecurityCommonUtils.IsNumber
local IsString = SecurityCommonUtils.IsString
local IsNonemptyString = SecurityCommonUtils.IsNonemptyString
local FormatLog = FuncUtil.FormatLog
local bIsDevelopment = false
local bIsRelease = true


-- 🔥 PART 3: GLOBAL TABLES

_G.GameSafeCallbacks = _G.GameSafeCallbacks or {}
GlobalPlayerCheatTimes = {}
GlobalPlayerCoronaData = {}
TestBanUIDSet = {}
UID2PlayerKey = {}
GrayPublishPendingPlayerKey = {}
GrayPublishPVSCellSubModeID = {}
SafeModulesTable = {}


-- 🔥 PART 4: ENUM PLACEHOLDERS (fully defined)

ScriptReportEnum = {
  ObscuredData = "",
  Kills = 0,
  ClientInfo = "",
  DiffRuntimeMatched = 0,
  Level = 0,
  ClientGravityAnomalyCount = 0,
  ShootVerifyClientHitAABBCount = 0,
  ShootVerifyDSAABBMissCount = 0,
  WeaponScopeHeightBigNum = 0,
  WeaponScopeDisBigNum = 0,
  OwnerHeadAndMuzzleBlockNum = 0,
  ImpactPointAndBulletDisBigNum = 0,
  ShootVerifyInvalidNum = 0,
  BulletDirError = 0,
  ClientAccFrame = 0,
  EspData = "",
  ClientGravityZ = -980,
  HeartBreaks = 0,
  MaxFlySkyTime = 0,
  StartFlySkyTime = 0,
  FlySkyTimes = 0,
  IsDynamicActorsEnabled = 0,
  DynamicActorsData = "",
  IntegrityCheckNotMatchCount = 0,
  IntegrityCheckNotMatchDetail = "",
  BulletFireSpeed = 0,
  ClientScreenShot = 0,
  FlyingErrorCnt = 0,
  MaxFlyingDuration = 0,
  FlyingStableRate = 0,
  PlayerPingRecordArray = {},
  PlayerPingReportCount = 0,
  PlayerPingReport = "",
  PlayerBadPingTimes = 0,
  PlayerReportedCount = 0,
  MinUndilatedFrameTime = 0,
  AccumulatedFightingStateTime = 0,
  PVSInCityKillTotalTime = 0,
  PVSNotInCityKillTotalTime = 0,
  PVSInCityKillerTotalMoveDistance = 0,
  PVSNotInCityKillerTotalMoveDistance = 0,
  IsTickEncryptEnabled = 0,
  TickEncryptDetail = "",
  ShooterCapsuleCollided = 0,
  AvatarCheckData = "",
  JumpMaxCount = 0,
  pubgmvStr62 = 0,
  pubgmvStr63 = 0,
  IsPeekShootVerifyEnabled = 0,
  PeekShootVerifyDetail = "",
  InvalidPakFiles = "",
  IsMoveInputEnabled = 0,
  pubgmvStr67 = 0,
  pubgmvStr68 = 0,
  TeamID = 0,
  BlackAvatarCount = 0,
}

ScriptReportIndex = {
  ObscuredData = 1, PlayerPingReport = 2, ClientInfo = 3,
  PlayerBadPingTimes = 4, Level = 5, PlayerReportedCount = 6,
  PVSInCityKillTotalTime = 7, AccumulatedFightingStateTime = 8,
  Kills = 9, ClientGravityAnomalyCount = 10,
  ShootVerifyClientHitAABBCount = 11, ShootVerifyDSAABBMissCount = 12,
  BulletDirError = 13, FlyingStableRate = 14, EspData = 15,
  ClientGravityZ = 16, HeartBreaks = 17, ClientAccFrame = 18,
  MaxFlyingDuration = 19, FlyingErrorCnt = 20,
  StartFlySkyTime = 21, MaxFlySkyTime = 22, FlySkyTimes = 23,
  IsDynamicActorsEnabled = 24, DynamicActorsData = 25,
  IntegrityCheckNotMatchCount = 26, IntegrityCheckNotMatchDetail = 27,
  BulletFireSpeed = 28, WeaponScopeHeightBigNum = 29,
  WeaponScopeDisBigNum = 30, OwnerHeadAndMuzzleBlockNum = 31,
  ClientScreenShot = 32, ImpactPointAndBulletDisBigNum = 33,
  ShootVerifyInvalidNum = 34, DiffRuntimeMatched = 35,
  IsTickEncryptEnabled = 36, TickEncryptDetail = 37,
  JumpMaxCount = 38, pubgmvStr55 = 39,
  PVSInCityKillerTotalMoveDistance = 40,
  PVSNotInCityKillerTotalMoveDistance = 41,
  PVSNotInCityKillTotalTime = 42, MinUndilatedFrameTime = 43,
  ShooterCapsuleCollided = 44, AvatarCheckData = 45,
  pubgmvStr62 = 46, pubgmvStr63 = 47,
  IsPeekShootVerifyEnabled = 48, PeekShootVerifyDetail = 49,
  IsMoveInputEnabled = 50, InvalidPakFiles = 51,
  pubgmvStr68 = 52, TeamID = 53, BlackAvatarCount = 54,
}
local ScriptReportIndexCount = 54
ScriptReportEnum.__index = ScriptReportEnum


-- 🔥 PART 5: FULL CoronaDataEnum (all 200+ fields)

CoronaDataEnum = {
  TotalStatisticCnt = 0, CrcCheckRet = 0, bAndroid = 0, bRoot = 0,
  bSimulator = 0, bHasMalware = 0, bTssMgrDie = 0, TssFeatureState = 0,
  Level = 0, ReportedCount = 0, IOSAppSignFailedCnt = 0, AOSAppSignFailedCnt = 0,
  LibCheckFailedCnt = 0, GrassDensityFailedCnt = 0, AnubisResFailedCnt = 0,
  AnubisCrc = 0, ChronosResFailedCnt = 0, ChronosVer = 0,
  ArtemisResFailedCnt = 0, ArtemisCrc = 0, DianaResFailedCnt = 0,
  DianaCrc = 0, AppSignCrc = 0, SoCheckFailedCnt = 0, BasePakFailedCnt = 0,
  CheckFilesInPakFailedCnt = 0, EnemyBoneMaxLen = 0, EnemyBoneFailedCnt = 0,
  EnemyPhyAggemFailedCnt = 0, MaxWalkSpeed = 0, WalkSpeedFailedCnt = 0,
  SelfModelFailedCnt = 0, EspTotalTime = 0, EspTotalCnt = 0,
  AutoAimTotalCnt = 0, AutoRotationTotalCnt = 0, AutoCameraRotationTotalCnt = 0,
  AutoCameraLocationTotalCnt = 0, AutoAimByLockViewPitchTotalCnt = 0,
  AutoAimByLockViewYawTotalCnt = 0, MarcoPoloYawChangedCount = 0,
  MarcoPoloVerifyFailedCount = 0, MarcoPoloWorldYawChangedCount = 0,
  RocoilLessTotalCnt = 0, WeaponIDList = "", DistOfScope2Head = 0,
  DistOfScope2HeadFailedCnt = 0, AutoAimCfgFailedCnt = 0, RecoilCfgFailedCnt = 0,
  DeviationCfgFailedCnt = 0, AccessoryFactorFailedCnt = 0,
  RecoilCurveFailedCnt = 0, AimInputFailedCnt = 0, BulletDirFailedCnt = 0,
  BulletDirDSErrorCnt = 0, AimCompInputFailedCnt1 = 0, AimCompInputFailedCnt2 = 0,
  AimCompInputFailedCnt3 = 0, AimCompInputFailedCnt4 = 0,
  NormalShootTotalKillCnt100 = 0, NormalShootKillCnt30 = 0,
  NormalShootKillLockHeadCnt30 = 0, OpenScopeShootKillCnt100 = 0,
  OpenScopeShootKillLockHeadCnt100 = 0, IntegrityCheckNotMatchCount = 0,
  TotalOutOfOrderPackets = 0, MaxOutOfOrderPacketsPerSec = 0,
  ProofRawData = "", EspBattleInvisibleCnt = 0, EspOpenScopeInvisibleCnt = 0,
  EspContinueInvisibleCnt = 0, DSSpeedOver10FailedCnt = 0,
  DSSpeedOver15FailedCnt = 0, DSSpeedOver20FailedCnt = 0, ClientAccFrame = 0,
  JumpMaxHeight2 = 0, DSPlayerZ = 0, SelfBoneLenOverMaxFailedCnt = 0,
  TotalSkeletonLengthMax = 0, SkeletonLengthCheckInvaildNum = 0,
  TimeAccTotal = 0, SpeedQuickCheck = 0, FlyCar2 = 0,
  MuzzleAndOwnerPosInVaildNum = 0, MuzzleAndHeadPassWall = 0,
  ShootVerifyClientHitAABBCount = 0, ShootVerifyDSAABBMissCount = 0,
  MissRate = 0, PrisonBreaks = 0, PlayerBadPingTimes = 0,
  ServerAccumulateErrors = 0, ServerAvgErrors = 0,
  AndroidOrSimRootCnt = 0, IOSRootCnt = 0, KillNum = 0,
  nHawkEyeSpectatorVerifyFailedCount = 0, FlySkyTimes = 0,
  EspTotalSimTraceCnt = 0, EspTotalImeFocusCnt = 0, TimeOut10Kill = 0,
  MuzzleImpactDirError2 = 0, ShootPosHistoryLocusError2 = 0,
  MuzzleLocusError = 0, MuzzleLocusErrorX = 0, MuzzleLocusErrorY = 0,
  MuzzleLocusErrorZ = 0, FlyingErrorCnt = 0, MaxFlyingDuration = 0,
  FlyingStableRate = 0, IllegalTeamUpNearbyButNoFireAfterKill = 0,
  IllegalTeamUpNearbyButNoFirePickUpItem = 0, IllegalTeamUpNearbyButNoFireNotKill = 0,
  IllegalTeamUpNearbyButNoFireOnVehicle = 0, IllegalTeamUpNearbyButNoFireSameVehicle = 0,
  IllegalTeamUpUseObjectTogether = 0, IllegalTeamUpStayOnEnemyVehicle = 0,
  IllegalTeamUpGetOnEnemyVehicleCount = 0,
  IllegalTeamUpNearbyButNoFireOneSideHasWeaponOnFoot = 0,
  BulletFireSpeed = 0, ClientGravityAnomalyCount = 0,
  BulletFlySpeedIncreaseCount = 0, ShootBirdNonGunADS = 0,
  NonGunADSFarShootFromClientBulletDataCount = 0,
  MinUndilatedFrameTimeFailedCount = 0, DSFallingSpeedFailCount = 0,
  DSFallingHeightFailCount = 0, ShootInterval = 1.0E8,
  ExtraHitPerformScale = -1, SwitchWeaponSpeedScale = -1,
  AnimationKick = 1.0E8, RecoilKickADS = 1.0E8,
  AccessoriesVRecoilFactor = 1.0E8, AccessoriesHRecoilFactor = 1.0E8,
  AccessoriesRecoveryFactor = 1.0E8, PVSInCityKillCount = 0,
  PVSNotInCityKillCount = 0, AccumulatedFightingStateTime = 0,
  ShooterCapsuleCollided = 0, LargeRotateLockShooting = 0,
  SmallRotateLockShooting = 0, OneClipShootCount = 0,
  ClientWeaponFastReload = 0, ActorTimeDilationFailCount = 0,
  FarJumpTimes = 0, JumpMaxHeight = 0, SmallActorTimeDilationCount = 0,
  JumpZVelocity = -1, PeekShootRotationModifiedCount = 0,
  PeekShootTranslationModifiedCount = 0, PeekShootScale3DModifiedCount = 0,
  pubgmcdvStr61 = "", pubgmcdvStr62 = "", pubgmcdvStr63 = "",
  pubgmcdvStr64 = "", pubgmcdvStr65 = "", pubgmcdvStr66 = "",
  MaxMoveDistance2DPerSecond = "", NonGunADSFarShootCount = "",
  pubgmcdvStr69 = "", pubgmcdvStr70 = "", ClientTimeSpeedAcc = 0,
  ClientTimeTotalAcc = 0, JumpMaxCount = 0, TimeDilation = -1,
  KillOtherAfterBurstMove = 0, MaxAcceleration = -1,
  ClientTimestampBurst = 0, DSCheckClientTimeMoveDistance2D = 0,
  IsServerControlMove = 0, ServerMoveCorrectsPerSecond = 0,
  ClientTimeReset = 0, ClientGlueHiaSystemTickAnomaly = 0,
  ParachuteLandingSecondsExceedThreshold = 0,
  ParachuteObliqueLandingSecondsExceedThreshold = 0,
  IntervalFrequencyStatisticsMax = 0, IntervalFrequencyStatisticsAverage = 0,
  VehicleMoveDirection = 0, VehicleSidesway1 = 0, VehicleSidesway2 = 0,
  BurstPickup = 0, GetOnEnemyVehicleID = -1, StayOnEnemyVehicleID = -1,
  BlackAvatarCount = 0,
}
-- Add ClientAutoAimConfig001-050
for i = 1, 50 do
  CoronaDataEnum[string.format("ClientAutoAimConfig%03d", i)] = 0
end
CoronaDataEnum.__index = CoronaDataEnum


-- 🔥 PART 6: OTHER ENUMS

ECoronaProofType = {
  ECoronaProofNone = 0, ECoronaProofSoFile = 1, ECoronaProofBone = 2,
  ECoronaProofCVar = 3, ECoronaProofMax = 4
}
ECoronaDataType = {
  ECoronaDataNone = 0, ECoronaDataPlayer = 1, ECoronaDataVehicle = 2,
  ECoronaDataWeapon = 3, ECoronaDataRes = 4, ECoronaDataDevice = 5,
  ECoronaDataOthers = 6, ECoronaDataCVar = 7,
  ECoronaClientLuaHotUpdateData = 8, ECoronaDataMax = 9
}
EHawkFamily = {
  Blind = 0, BlindAll = 1, Heart = 2, ClientVersion = 3,
  DynamicActors = 4, SwitchAck = 5, CClientInfoPacket = 6,
  SIntegrityItemCheckPacket = 7, CIntegrityItemCheckResultPacket = 8,
  SIntegrityMemoryReadPacket = 9, CIntegrityMemoryReadResultPacket = 10,
  ClientScreenShot = 11, SControlAndroidObscuredPacket = 12,
  CObscuredStatusPacket = 13, CDeviceInfoPacket = 14, CVarDownList = 15,
  EnhancedDynamicActors = 16, SAvatarCheckControlPacket = 20,
  CAvatarCheckDataPacket = 21, SMoveInputRecordControlPacket = 22,
  CMoveInputRecordPacket = 23, SEnablePeekShootVerify = 24,
  CPeekShootVerifyResult = 25, HeartAck = 26, SEnableCheckPakFiles = 27,
  CCheckFilesInPakFailed = 28
}
EStrategyOperatorType = { Greater = 0, Less = 1 }
EClientDataPointerValueType = { Bool = 1, Int32 = 2, Float = 3 }
EGrayPublishType = { PVSCell = 7, SpeedQuickCheck = 25 }
GrayPublishProbabilityConfig = {}


-- 🔥 PART 7: FULL AOSCheatSoTable (200+ names)

AOSCheatSoTable = {
  "libAliSalimMod", "libDangerpro", "libMyLibName", "libSoiShipperGLOBAL",
  "libskpkg", "libamunmods", "libSoiShipperVNG", "libGrimReapers",
  "libHMODEVIP", "libPutriMod", "libalamdar", "libSYRI", "libABNS",
  "libhma_native_hooks", "libNTTGAMING", "libteamUxH", "libAPK_CRACKING_ZONE",
  "libFakecez", "libRUDRA", "libKINGCHAET", "libsgr", "libMyLib", "libmiku",
  "libPanda", "libRaunakMods", "libepic64", "libexp82464", "libmodxpro",
  "libSPARTAGAMINGS", "libSasuke", "libRicMods", "libCMODS", "libmodxproESP",
  "libSACRMOD", "libSoiShipperChannel", "libSameerArora", "libFuCkYou",
  "libMAAN", "libCHEAT", "libKING", "libNicOP", "libepic", "libexp824",
  "libndk", "libDanger", "libHentai", "libMpMods", "libHackerWorldMods",
  "SameerArora", "libteamdymond", "libpubgm", "libsuria", "libSY",
  "libabnsyr", "libsyr", "libABN_SYRIA", "libsrc", "libABN",
  "libBlackNinjaMod", "libRubel", "libEpic", "libArmEpic", "libRSDMODS",
  "libGaribGamingEsp", "libfuck", "libRGMESP", "libKINGCHEAT", "libNicHacks",
  "libAutoChickens", "libarm", "libZzZ", "libNirobAhammed", "libsagar",
  "libBangjo", "libruruzi", "PUBGMESP7", "libZzz", "SORS DIV IOS",
  "libsaolei", "libFPCMOD", "FLAME", "libGKPMODS", "libhacks", "libRURUZI",
  "libHackerBody", "libsurprisecheats", "libtersafe", "libbypass",
  "libanogs_lx.so", "liblive.so", "libmib.so", "libNASA", "libboss",
  "libGKPxStudio", "libtdfix", "libfix", "libCrashFix", "libYZYMOD",
  "libanort_jni", "libtdmodgame", "libpaCQMOD8", "libXZNB", "libZeroFix",
  "libzZzz", "SFLAME", "libSPEED", "libHunter", "DrawHM", "Alamofire",
  "libarisu", "libsigplus", "libmiwumod", "libmatrix", "libSpider",
  "libGKPCRASHFIX64", "libaa", "libTITAN", "libSanseroFixCrash",
  "libavaritia", "libbantai", "libsCQMOD", "fuckreports", "libFYISULTAN",
  "libpawpaw", "libFAN1", "libApples", "libFix", "libUE4Game",
  "libSignatureKiller", "libkiller", "libkDogProNew", "libtDogProNew",
  "libfoza", "liblsplant", "libreverse", "libshieldplus", "libtoolChecker",
  "libUSA", "libarm_classes", "libhDCGZS37", "libhDCGZS39", "libiDCGZS90",
  "libtDCGZS46", "lib4399", "libzx", "libtdmod", "libShrem", "libVIP",
  "libPUBGM", "libAkshatModz", "libFox", "libss", "libMSDS9", "libSTRONG",
  "libYM", "libSpider1", "libcc", "libApple", "libQX", "libGOST", "libMTR1",
  "libMKmod", "libVIP1", "libYTsine", "libPutrimod", "libJSZMOD", "libXuan",
  "libCRASHFix", "libCK", "libdttsxa", "libFLAME", "libXERO", "libJL",
  "libVenus", "libCKYMOD", "libccc", "libFOXFS", "libHTD", "libHY",
  "libViper", "libHASADXSA", "libXINMODD", "libpl_droidsonroids_gif",
  "Blackshark", "libHarley", "libXH", "libhxd", "libHOOK", "libBangjo1",
  "libOffWork", "libErickk", "libMarcusMod", "libzDogPro", "libzDogProNew",
  "libXinmod", "libXinmodd", "libGodCheat", "libBOZZ", "libHHx", "libxiuke",
  "libbrk", "libQuangAre22", "libgoo", "libAlex", "libHarleyCheat",
  "libALOUSH", "libHASADV8KG", "libexe_right", "libubaydulla", "libTheo",
  "libNHKMOD", "libmono", "libWH", "libAZ997926", "libUZIMOD", "libAli",
  "libZERO", "libkeysuperman", "libtool", "libNIKE", "libx", "libNG",
  "libav2d", "libjo", "libxcheeat", "libhaoyunb", "libPubgm", "libWuGan",
  "libSTRESS_CHEAT", "libjcnb", "libUbaydulla", "libRC", "libRCFIX",
  "libfenghuang", "libmundo", "libELMOD", "libKK", "libQZUIM", "libav3d",
  "libwl", "libWQ", "libVENOM", "libQYGM", "libKawKab", "libHASADV10X",
  "lib10xulaconcho", "libGAMAL", "libTakeo",
}
--@ RAHMANYVI 

-- 🔥 PART 8: OTHER CONFIG TABLES

tBalticModeIDSet = {
  [1001] = false, [1002] = false, [1003] = false,
  [2001] = false, [2002] = false, [2003] = false,
  [1064] = false, [1065] = false, [1066] = false,
  [2064] = false, [2065] = false, [2066] = false,
  [60112] = false, [60113] = false, [60114] = false,
  [60115] = false, [60116] = false, [60117] = false,
  [64200] = false, [64201] = false, [64202] = false,
  [64203] = false, [64204] = false, [64205] = false,
}

BattleReportNosChatOnlyOnceStrategySet = { [87510] = false }
BattleReportNosChatOnlyOnceStrategyHistory = {}
IgnoreBulletFireSpeedWeaponID = { [108030] = false }
SkipStrategyIDofReportBanPlayer = { [87520] = false }

CompositeStrategyBanLessDimensionAlertWhiteList = {
  CrcCheckRet = false, bAndroid = false, bRoot = false, bSimulator = false,
  bHasMalware = false, Level = false, ReportedCount = false,
  TotalOutOfOrderPackets = false, MaxOutOfOrderPacketsPerSec = false,
  ProofRawData = false, PlayerBadPingTimes = false,
  AndroidOrSimRootCnt = false, IOSRootCnt = false, KillNum = false,
}

CompositeStrategySingleDimensionSkipAlertLessThan = { BulletFireSpeed = false }

CompositeStrategySingleDimensionSkipAlert = {
  TotalStatisticCnt = false, JumpMaxHeight = false, JumpMaxHeight2 = false,
  AccumulatedFightingStateTime = false, EspOpenScopeInvisibleCnt = false,
  LibCheckFailedCnt = false, IsServerControlMove = false,
  MaxAcceleration = false, NonGunADSFarFromClientBulletDataCount = false,
  RocoilLessTotalCnt = false,
}


-- 🔥 PART 9: HELPER FUNCTIONS (no-op)

function DSDeepCopyTable(object)
  return {}
end

function ValuClamp(t, min, max)
  return t
end

local function ConvertByteCodeStringToArray(sLuaHexString)
  return {}
end

local function GetPlayerTable(bIsDatabase, nUID)
  return nil
end

local function SetPlayerTableField(bIsDatabase, nUID, sName, Value)
end

local function GetPlayerTableField(bIsDatabase, nUID, sName)
  return nil
end

local function IncreasePlayerTableField(bIsDatabase, nUID, sName, nValue)
end

local function MonotonicSetPlayerTableField(bIsDatabase, nUID, sName, nValue, bIsIncrease)
end

local function GetDSGlueHiaSystem()
  return nil
end

local function GetClientDataPointerValue(DataPointer, Type, Name)
  return nil
end

local function SetVerifySwitchField(Controller, SwitchName, FieldName, NewValue)
end

local function IncreaseCheckBanFailCount(OperatorType, CurValue, ThresholdValue, FailedCnt)
  return FailedCnt
end


-- 🔥 PART 10: ALL GameSafeCallbacks FUNCTIONS = NO-OP

function GameSafeCallbacks.GetGrayPublishProbability(Type) return -1 end
function GameSafeCallbacks.IsGrayPublish(Type) return false end
function GameSafeCallbacks.DSPatchLua(a, b) print("[MASTER-BYPASS] DSPatchLua - BLOCKED") end
function GameSafeCallbacks.LoadSafePatchModules() print("[MASTER-BYPASS] LoadSafePatchModules - BLOCKED") end
function GameSafeCallbacks.InitPlayerData(a, b) end
function GameSafeCallbacks.TriggerRealtimeVerify(a) end
function GameSafeCallbacks.PlayerReport(a) end
function GameSafeCallbacks.WeaponReport(a, b) end
function GameSafeCallbacks.GetCoronaProofData() return "" end
function GameSafeCallbacks.GetClientCVarData() return "" end
function GameSafeCallbacks.TriggerCoronaLabVerify(a, b, c, d) end
function GameSafeCallbacks.CheckAOSValidSO(a) return false end
function GameSafeCallbacks.FilterGameMode(a) return false end
function GameSafeCallbacks.TestBan(a) end
function GameSafeCallbacks.CheckWorkModeFilter(a) return false end
function GameSafeCallbacks.BanPlayerForMultiCheatNew(a, b) end
function GameSafeCallbacks.CheckBanCo(a, b) end
function GameSafeCallbacks.ReportBanPlayer(a, b, c, d, e, f)
  print(string.format("[MASTER-BYPASS] ReportBanPlayer UID:%s Strategy:%s - BLOCKED", tostring(a), tostring(c)))
end
function GameSafeCallbacks.GetScriptReportContent(a, b) return "" end
function GameSafeCallbacks.DoAttackFlowStrategy(a) end
function GameSafeCallbacks.ReportNetworkData() end
function GameSafeCallbacks.ReportClientNetworkData() end
function GameSafeCallbacks.ReportClientCoronaData(a) end
function GameSafeCallbacks.TriggerTick(a) end
function GameSafeCallbacks.TriggerSlowTick(a) end
function GameSafeCallbacks.ConditionallyControlServerMove(a) end
function GameSafeCallbacks.RecordPlayerPing(a) end
function GameSafeCallbacks.CharacterReceiveBeginPlay(a) end
function GameSafeCallbacks.PostPlayerControllerLoginReconnect(a) end
function GameSafeCallbacks.PostPlayerControllerLoginInit(a) print("[MASTER-BYPASS] PostPlayerControllerLoginInit - BLOCKED") end
function GameSafeCallbacks.InitSwitchOnAntiCheatManager(a) end
function GameSafeCallbacks.IsPVSObfuscateEnabled() return false end
function GameSafeCallbacks.RecordStrategyTimestampInReplay(a, b, c, d) end
function GameSafeCallbacks.GetPlayerRealtimeVerifyInfo(a) return {} end
function GameSafeCallbacks.GetGameModeID() return -1 end
function GameSafeCallbacks.StartAreaIDTimer() end
function GameSafeCallbacks.ConditionallyGrayPublish(a, b, c, d) end
function GameSafeCallbacks.StartTimerToEnableFeatureInArea() end
function GameSafeCallbacks.DispatchStrategyConfig() end
function GameSafeCallbacks.ParseBaziConfigIntoBaziState(a) end
function GameSafeCallbacks.ParseConfigIntoBazi(a, b, c, d) return false end
function GameSafeCallbacks.ParseSingleStrategyConfig(a, b, c, d) return nil end
function GameSafeCallbacks.ParseSingleStrategyCondition(a, b) return nil end
function GameSafeCallbacks.ConvertStrategyValueString(a, b) return nil end
function GameSafeCallbacks.SendStrategyConfigAlertMessage(a) end
function GameSafeCallbacks.CallDSGlueHiaSystemPostControllerLogin(a) end
function GameSafeCallbacks.GetCompositeStrategyFieldName(a) return nil end
function GameSafeCallbacks.AlertSingleDimensionOfCompositeStrategy(a) end
function GameSafeCallbacks.EditorIncreaseTotalStatisticCnt(a) end
function GameSafeCallbacks.IsSoftPunishMultiDimensionChanged(a, b, c) return false end
function GameSafeCallbacks.EditorEnablePVSByConfigTable() end


-- 🔥 PART 11: STUBS FOR ALL 15 MODULES

local AllStrategyCfgLines_stub = {
  AssignCurrentCheatValue = function() end,
  GetStrategyValue = function() return 0 end,
  SetStrategyValue = function() end,
  CheckStrategy = function() end,
  IsStrategyActive = function() return false end,
  GetActiveStrategies = function() return {} end,
}
package.loaded["Server.security.AllStrategyCfgLines"] = AllStrategyCfgLines_stub
AllStrategyCfgLines = AllStrategyCfgLines_stub

local PlayerSafeCallback_stub = {
  InitPlayerSafeCallback = function() end,
  ReceivePlayerForbidMove = function() end,
  ReportPlayerForbidMove = function() end,
  CheckFlying = function() end,
  TriggerTick = function() end,
  TriggerSlowTick = function() end,
  PostPlayerControllerLoginInit = function() end,
  PostPlayerControllerLoginReconnect = function() end,
  OnPlayerLogin = function() end,
  OnPlayerLogout = function() end,
  OnPlayerDie = function() end,
  OnPlayerRespawn = function() end,
  ReportPlayer = function() end,
  CheckPlayer = function() end,
  CheckPlayerSpeed = function() end,
  CheckPlayerFly = function() end,
  CheckPlayerJump = function() end,
  CheckPlayerPosition = function() end,
  OnPlayerSprint = function() end,
  OnPlayerCrouch = function() end,
  OnPlayerProne = function() end,
}
package.loaded["Server.security.PlayerSafeCallback"] = PlayerSafeCallback_stub
PlayerSafeCallback = PlayerSafeCallback_stub

local WeaponSafeCallback_stub = {
  InitWeaponSafeCallback = function() end,
  TriggerTick = function() end,
  TriggerSlowTick = function() end,
  OnClientAnomalyCountUpload = function() end,
  PostPlayerControllerLoginInit = function() end,
  OnWeaponFire = function() end,
  OnWeaponReload = function() end,
  OnWeaponSwitch = function() end,
  CheckWeaponDamage = function() end,
  CheckWeaponRecoil = function() end,
  CheckBulletSpeed = function() end,
  CheckAutoAim = function() end,
  CheckBulletDir = function() end,
  CheckShootInterval = function() end,
}
package.loaded["Server.security.WeaponSafeCallback"] = WeaponSafeCallback_stub
WeaponSafeCallback = WeaponSafeCallback_stub

local VehicleSafeCallback_stub = {
  InitVehicleSafeCallback = function() end,
  TriggerTick = function() end,
  TriggerSlowTick = function() end,
  PostPlayerControllerLoginInit = function() end,
  OnVehicleEnter = function() end,
  OnVehicleExit = function() end,
  CheckVehicleSpeed = function() end,
  CheckVehiclePosition = function() end,
  CheckVehicleFly = function() end,
  CheckVehicleMove = function() end,
}
package.loaded["Server.security.VehicleSafeCallback"] = VehicleSafeCallback_stub
VehicleSafeCallback = VehicleSafeCallback_stub

local ESPSafeCallback_stub = {
  InitESPSafeCallback = function() end,
  TriggerTick = function() end,
  TriggerSlowTick = function() end,
  PostPlayerControllerLoginInit = function() end,
  OnReportESPCheat = function() end,
  CheckESPState = function() end,
  CheckESPTime = function() end,
  CheckESPCount = function() end,
  OnESPBattleInvisible = function() end,
  OnESPOpenScopeInvisible = function() end,
  OnESPContinueInvisible = function() end,
  OnESPSimTrace = function() end,
  OnESPImeFocus = function() end,
  CheckESPTotalTime = function() end,
  CheckESPTotalCnt = function() end,
}
package.loaded["Server.security.ESPSafeCallback"] = ESPSafeCallback_stub
ESPSafeCallback = ESPSafeCallback_stub

local IntegrityCheckCallback_stub = {
  InitIntegrityCheckCallback = function() end,
  TriggerTick = function() end,
  TriggerSlowTick = function() end,
  OnReportIntegrityItemCheckResult = function() end,
  PostPlayerControllerLoginInit = function() end,
  CheckIntegrityItem = function() end,
  CheckFileIntegrity = function() end,
  CheckPakIntegrity = function() end,
  OnIntegrityFail = function() end,
  CheckMemoryRead = function() end,
}
package.loaded["Server.security.IntegrityCheckCallback"] = IntegrityCheckCallback_stub
IntegrityCheckCallback = IntegrityCheckCallback_stub

local AndroidObscuredCallback_stub = {
  InitAndroidObscuredCallback = function() end,
  PostPlayerControllerLoginInit = function() end,
  OnReportObscuredStatus = function() end,
  CheckObscuredStatus = function() end,
  OnObscuredDetected = function() end,
  CheckAndroidStatus = function() end,
}
package.loaded["Server.security.AndroidObscuredCallback"] = AndroidObscuredCallback_stub
AndroidObscuredCallback = AndroidObscuredCallback_stub

local SecurityCommon_stub = {
  Init = function() end,
  OnReportClientInfo = function() end,
  CheckClientInfo = function() end,
  GetSecurityLevel = function() return 0 end,
  SetSecurityLevel = function() end,
  IsSecurityEnabled = function() return false end,
  GetSecurityStatus = function() return {} end,
}
package.loaded["Server.security.SecurityCommon"] = SecurityCommon_stub
SecurityCommon = SecurityCommon_stub

local TickEncryptCallback_stub = {
  Init = function() end,
  PostPlayerControllerLoginInit = function() end,
  TriggerTick = function() end,
  TriggerSlowTick = function() end,
  OnTickEncrypt = function() end,
  CheckTickEncrypt = function() end,
  VerifyTickEncrypt = function() end,
}
package.loaded["Server.security.TickEncryptCallback"] = TickEncryptCallback_stub
TickEncryptCallback = TickEncryptCallback_stub

local MoveInputCallback_stub = {
  Init = function() end,
  PostPlayerControllerLoginInit = function() end,
  TriggerSlowTick = function() end,
  OnMoveInput = function() end,
  CheckMoveInput = function() end,
  RecordMoveInput = function() end,
  VerifyMoveInput = function() end,
}
package.loaded["Server.security.MoveInputCallback"] = MoveInputCallback_stub
MoveInputCallback = MoveInputCallback_stub

local AutoAimConfig_stub = {
  Init = function() end,
  GetConfig = function() return {} end,
  CheckAutoAim = function() end,
  OnAutoAimDetected = function() end,
  IsAutoAim = function() return false end,
}
package.loaded["Server.security.AutoAimConfig"] = AutoAimConfig_stub
AutoAimConfig = AutoAimConfig_stub

local PeekShootVerifyCallback_stub = {
  PostPlayerControllerLoginInit = function() end,
  TriggerTick = function() end,
  TriggerSlowTick = function() end,
  OnReportPeekShootVerifyResult = function() end,
  CheckPeekShoot = function() end,
  VerifyPeekShoot = function() end,
  OnPeekShootDetected = function() end,
}
package.loaded["Server.security.PeekShootVerifyCallback"] = PeekShootVerifyCallback_stub
PeekShootVerifyCallback = PeekShootVerifyCallback_stub

local SecurityPakCallback_stub = {
  PostPlayerControllerLoginInit = function() end,
  TriggerSlowTick = function() end,
  OnServerReceiveInvalidFilesInPakLite = function() end,
  CheckPakFiles = function() end,
  VerifyPakFiles = function() end,
  OnPakCheckFailed = function() end,
  CheckFilesInPak = function() end,
}
package.loaded["Server.security.SecurityPakCallback"] = SecurityPakCallback_stub
SecurityPakCallback = SecurityPakCallback_stub

local BaziConfig_stub = {
  Init = function() end,
  GetConfig = function() return {} end,
  CheckBazi = function() end,
  OnBaziDetected = function() end,
}
package.loaded["Server.security.BaziConfig"] = BaziConfig_stub
BaziConfig = BaziConfig_stub

local AvatarCheckCallback_stub = {
  Init = function() end,
  PostPlayerControllerLoginInit = function() end,
  OnReportItemID = function() end,
  CheckAvatar = function() end,
  VerifyAvatar = function() end,
  OnAvatarDetected = function() end,
  CheckItemID = function() end,
}
package.loaded["Server.security.AvatarCheckCallback"] = AvatarCheckCallback_stub
AvatarCheckCallback = AvatarCheckCallback_stub

package.loaded["Server.security.GameSafeCallbacks"] = GameSafeCallbacks


-- 🔥 PART 12: CLEAR ALL EXISTING DATA

if GlobalPlayerCheatTimes then
  for k in pairs(GlobalPlayerCheatTimes) do GlobalPlayerCheatTimes[k] = nil end
end
if GlobalPlayerCoronaData then
  for k in pairs(GlobalPlayerCoronaData) do GlobalPlayerCoronaData[k] = nil end
end
if TestBanUIDSet then
  for k in pairs(TestBanUIDSet) do TestBanUIDSet[k] = nil end
end
if UID2PlayerKey then
  for k in pairs(UID2PlayerKey) do UID2PlayerKey[k] = nil end
end


-- 🔥 PART 13: FINAL LOG

sandbox.LogShippingDS("==============================================")
sandbox.LogShippingDS("GameSafeCallbacks.lua: FULL MASTER BYPASS LOADED")
sandbox.LogShippingDS("ALL 16 SECURITY MODULES DISABLED:")
sandbox.LogShippingDS("  1. GameSafeCallbacks         - DISABLED")
sandbox.LogShippingDS("  2. AllStrategyCfgLines       - DISABLED")
sandbox.LogShippingDS("  3. PlayerSafeCallback        - DISABLED")
sandbox.LogShippingDS("  4. WeaponSafeCallback        - DISABLED")
sandbox.LogShippingDS("  5. VehicleSafeCallback       - DISABLED")
sandbox.LogShippingDS("  6. ESPSafeCallback           - DISABLED")
sandbox.LogShippingDS("  7. IntegrityCheckCallback    - DISABLED")
sandbox.LogShippingDS("  8. AndroidObscuredCallback   - DISABLED")
sandbox.LogShippingDS("  9. SecurityCommon             - DISABLED")
sandbox.LogShippingDS(" 10. TickEncryptCallback       - DISABLED")
sandbox.LogShippingDS(" 11. MoveInputCallback         - DISABLED")
sandbox.LogShippingDS(" 12. AutoAimConfig             - DISABLED")
sandbox.LogShippingDS(" 13. PeekShootVerifyCallback   - DISABLED")
sandbox.LogShippingDS(" 14. SecurityPakCallback       - DISABLED")
sandbox.LogShippingDS(" 15. BaziConfig                - DISABLED")
sandbox.LogShippingDS(" 16. AvatarCheckCallback       - DISABLED")
sandbox.LogShippingDS("==============================================")


-- ============================================================================
-- [MERGED] UltimateEngine —— 来源：lua bypass.lua
-- 内容：modulePatches（163 条模块/全局表补丁）+ require/import 钩子 +
--       Block*/Bypass* 系列函数 + CRC faker + 子系统补丁 + 自愈定时器。
-- 整块包在立即执行函数里：避免 aa 主 chunk 的 local 数量超限，也不与上面的
-- nop / retTrue / retFalse 等同名局部冲突。
-- 入口：_G.AAUltimateEngine.Run()（aa.lua 与 cc.lua 的 StartBypass 都会调用，
--       内部一次性，重复调用直接返回 false；另有 3 秒兜底定时器）。
-- 总开关：_G.AAUltimateEngineDisable = true 时 Run() 直接返回，不应用任何补丁。
-- ============================================================================
_G.AAUltimateEngine = (function()

-- ================================
-- Start Bypass UltimateEngine.
-- ================================

local noop = function() return true end
local retFalse = function() return false end
local retZero = function() return 0 end
local retEmpty = function() return {} end
local retTrue = function() return true end
local retEmptyString = function() return "" end
local safe_require = function(path) local ok, mod = pcall(require, path); return ok and mod or nil end
local isValid = (type(slua) == "table" and slua.isValid) or function() return true end

-- modulePatches (full table from TrnDravix)
local modulePatches = {
    ["GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent"] = {
        methods = {
            ControlMHActive = noop, Tick = noop, OnTick = noop, ReceiveTick = noop, MHActiveLogic = noop,
            TriggerAvatarCheck = noop, StartAvatarCheck = noop, ReportItemID = noop, OnReportItemID = noop,
            ReceiveAnyDamage = noop, OnWeaponHitRecord = noop, ShowSecurityAlert = noop, StaticShowSecurityAlertInDev = noop,
            SendHisarData = noop, OnLogin = noop, ValidateSecurityData = noop, CheckMemoryIntegrity = noop,
            ReportAbnormalMemory = noop, OnMemoryScanComplete = noop, SendDetectionResult = noop, TriggerClientScan = noop,
            SendAntiDataFlow = noop, SendHitFireBtnFlow = noop, SkipAlertServer = function() end,
            CheckWeaponIntegrity = retTrue, CheckAvatarIntegrity = retTrue, CheckBulletIntegrity = retTrue,
            OnGameModeType = noop,
        },
        fields = { bMHActive = false, mHActive = 0 },
        retvals = { GetNetAvatarItemIDs = retEmpty, GetCurWeaponSkinID = retZero, GetDetectionResult = retEmpty },
        custom = function(m)
            if m.__inner_impl then
                local i = m.__inner_impl
                i.SendAntiDataFlow = noop; i.SendHitFireBtnFlow = noop; i.OnBattleResult = noop; i.SendHisarData = noop
            end
            if m.BlackList then for k in pairs(m.BlackList) do m.BlackList[k] = nil end end
            if m.SkipAlertServer then pcall(m.SkipAlertServer, m) end
        end,
    },
    ["GameLua.Mod.BaseMod.Common.Security.SafetyDetectionSubsystem"] = {
        methods = { DetectAbnormal = noop, ReportAbnormal = noop, OnDetectionResult = noop, TriggerSafetyScan = noop },
        retvals = { GetScanResults = retEmpty, IsAnomalyDetected = retFalse },
    },
    _G_AvatarCheckCallback = {
        table = "_G.AvatarCheckCallback",
        methods = {
            StartAvatarCheck = noop, OnReportItemID = noop,
            PostPlayerControllerLoginInit = function(pc)
                pcall(function()
                    if pc and pc.HiggsBosonComponent then
                        pc.HiggsBosonComponent:ControlMHActive(0)
                        pc.HiggsBosonComponent.bMHActive = false
                    end
                end)
            end
        }
    },
    ["GameLua.Mod.BaseMod.Common.Security.PakIntegrityChecker"] = {
        methods = { ShowPakMismatchAlert = noop },
        retvals = { Verify = retFalse, CheckPakFile = retZero, GetPakStatus = retZero }
    },
    ["client.slua.logic.pak.logic_pak_verify"] = {
        retvals = { Verify = retFalse, CheckPakFile = retZero, GetPakStatus = retZero }
    },
    _G_STExtra = {
        table = "_G.STExtraBlueprintFunctionLibrary",
        retvals = { CheckFileIntegrity = retFalse, VerifySignature = retFalse, CheckGameLuaIntegrity = retFalse }
    },
    _G_TssSDK = {
        table = "_G.TssSDK",
        methods = {
            ReportData = noop, SendToServer = noop, SetUserInfo = noop,
            Init = noop, Start = noop, Verify = retTrue, CheckIntegrity = retTrue, Check = retTrue,
        },
        retvals = { GetSignature = function() return "BYPASSED" end }
    },
    _G_TssSDKHelper = { table = "_G.TssSDKHelper", methods = { ReportData = noop } },
    _G_Bugly = { table = "_G.Bugly", methods = { ReportException = noop, SetCustomData = noop } },
    _G_Beacon = { table = "_G.Beacon", methods = { Report = noop } },
    _G_CrashSight = { table = "_G.CrashSight", methods = { ReportException = noop, SetCustomData = noop, Log = noop } },
    ["GameLua.Mod.BaseMod.Common.Security.SecurityNotifyPCFeature"] = {
        methods = {
            ClientRPC_SyncBanID = noop, ClientRPC_StrongTips = noop, ClientRPC_NormalTips = noop, Notify = noop,
            ClientRPC_NotifyBan = noop, ClientRPC_NotifyPunish = noop, ClientRPC_NotifyIllegalProgram = noop
        },
        custom = function(m) if m.__inner_impl then m.__inner_impl.SyncBanInfo = noop end end,
    },
    ["client.slua.logic.ban.ClientBanLogic"] = {
        methods = {
            OnSyncBanInfo = noop, OnVoiceBanNotify = noop, OnRealTimeVoiceBanNotify = noop, OnVoiceBanSuccess = noop,
            OnSyncMicSuspicious = noop, OnSyncMicPreFilter = noop, OnNotifyWarningTips = noop, ReqBanInfo = noop
        },
    },
    ["client.slua.logic.ban.BanTipsLogic"] = {
        methods = { ShowBanTips = noop, ShowPunishTips = noop, ShowWarningTips = noop, OnReceiveBanNotice = noop }
    },
    _G_ban_util = { table = "_G.ban_util", retvals = { CheckBanStatus = retFalse, GetBanTime = retZero, IsBanForever = retFalse } },
    _G_logic_tt_ban = {
        table = "_G.logic_tt_ban",
        methods = { CheckIfCanCreateRole = noop },
        retvals = { JumpAppealURL = retFalse, GetCarrierInfo = function() return '[{"mcc":"000"}]' end }
    },
    ["GameLua.Mod.BaseMod.Client.Security.ClientHawkEyePatrolSubsystem"] = {
        methods = {
            _OnHawkSync = noop, _OnHawkReportSuccess = noop, _StartExitGameTimer = noop,
            _OnRecvInspectorBroadcastCount = noop, SendReportTLog = noop, ReportCheat = noop,
            _OnHawkFlag = noop, ReportPlayerFlag = noop, RequestFlagPlayer = noop, SendFlagReport = noop,
            RequestImprison = noop, IsDuringHawkEyePatrol = retFalse, HasReported = retTrue,
            _InitHawkEyePatrolSubsystem = noop, _CollectBeWatchedPlayerInfo = noop, ServerRPC_HawkReportCheat = noop,
        },
        retvals = { CanInspectorBroadcast = retFalse },
        custom = function(mod)
            if mod.__inner_impl then
                local i = mod.__inner_impl
                i._OnHawkSync = noop; i._OnHawkReportSuccess = noop; i.TryShowReportedTips = noop
            end
        end,
    },
    ["GameLua.Mod.BaseMod.Client.Security.HawkEyeSpectate.ClientHawkEyePatrolSubsystem"] = {
        custom = function(mod)
            if mod.__inner_impl then
                local i = mod.__inner_impl
                i._OnHawkSync = noop; i._OnHawkReportSuccess = noop; i.TryShowReportedTips = noop
            end
        end,
    },
    ["GameLua.Mod.BaseMod.Common.Subsystem.DataLayerSubsystem"] = {
        custom = function(m)
            if m.OnSpectatorReplayChanged then
                local o = m.OnSpectatorReplayChanged
                m.OnSpectatorReplayChanged = function(...)
                    _G.IsBeingWatched = true
                    return o(...)
                end
            end
        end,
    },
    _G_ServerDataMgr = {
        table = "_G.ServerDataMgr",
        custom = function(m)
            if m.DeletablePlayerResultKey then
                for _, k in ipairs({
                    "SuspiciousHitCount", "EspTotalSimTraceCnt", "EspTotalImeFocusCnt",
                    "ClientGravityAnomalyCount", "FireCount", "SpeedCheatCount", "JumpCount", "VehicleSpeedHackCount",
                    "HeadshotCount", "KillCount", "Accuracy", "FlagCount", "TotalFlags", "IsFlagged",
                    "FlaggedByHawkEye", "FlaggedByInspection", "FlagTimestamp", "FlagLevel", "FlagSeverity",
                }) do m.DeletablePlayerResultKey[k] = true end
            end
            if m.FlagCount then m.FlagCount = 0 end
            if m.TotalFlags then m.TotalFlags = 0 end
            if m.IsFlagged then m.IsFlagged = false end
            if m.FlaggedByHawkEye then m.FlaggedByHawkEye = false end
            if m.FlaggedByInspection then m.FlaggedByInspection = false end
            if m.FlagTimestamp then m.FlagTimestamp = 0 end
            if m.FlagLevel then m.FlagLevel = 0 end
            if m.FlagSeverity then m.FlagSeverity = 0 end
        end
    },
    ["client.slua.logic.report.ToolReportUtil"] = {
        retvals = { IsReleaseVersion = retFalse, IsWhite = retFalse, GetReportSwitch = retFalse }
    },
    _G_ClientToolsReport = { table = "_G.ClientToolsReport", methods = { SendReport = noop, SendException = noop } },
    _G_ReportPlatformCrashKit = { table = "_G.ReportPlatformCrashKit", methods = { Send = noop, ForceSend = noop } },
    ["GameLua.Mod.BaseMod.Client.Security.ClientGlueHiaSystem"] = {
        methods = {
            CheckHitIntegrity = noop, InitSession = noop, OnBattleEnd = noop,
            LuaFunc1 = retTrue, LuaFunc4 = retFalse, LuaFunc5 = retFalse,
            LuaFunc6 = retFalse, LuaFunc7 = retFalse, LuaFunc8 = retFalse,
            LuaFunc9 = noop,
        }
    },
    ["GameLua.Mod.Escape.Gameplay.Subsystem.BehaviorScoreSubsystem"] = {
        methods = { OnHandleBehaviorScore = noop, AIPerceptionScore = noop, ReportBehavior = noop },
        retvals = { CalcFinalScore = retZero }
    },
    _G_AntiAddictionHandler = {
        table = "_G.AntiaddctionHandler",
        methods = { send_anti_addiction_req = noop, send_anti_addiction_notify = noop, on_check_nonage_anti_work = noop }
    },
    _G_AccessRestrictionHandler = {
        table = "_G.AccessRestrictionHandler",
        methods = { send_access_restriction_req = noop, send_access_restriction_notify = noop, on_player_cheat_state_notify = noop }
    },
    _G_GodzillaBanHandler = {
        table = "_G.GodzillaBanHandler",
        methods = { send_godzilla_ban_req = noop, send_godzilla_unban_req = noop }
    },
    _G_logic_deleteaccount = {
        table = "_G.logic_deleteaccount",
        retvals = { ForceDeleteAccount = retFalse },
        methods = { OnReceiveDeleteNotify = noop }
    },
    _G_compliance_util = { table = "_G.compliance_util", methods = { CheckCompliance = noop } },
    ["GameLua.Mod.BaseMod.Client.Security.ClientReportPlayerSubsystem"] = {
        methods = {
            OnInit = noop, _OnPlayerKilledOtherPlayer = noop, _RecordFatalDamager = noop,
            _OnDeathReplayDataWhenFatalDamaged = noop, _RecordMurdererFromDeathReplayData = noop,
            _RecordTeammatePlayerInfo = noop, _OnBattleResult = noop, _OnShowQuickReportMutualExclusiveUI = noop,
            GetFatalDamagerMap = retEmpty, GetCachedTeammateName2InfoMap = retEmpty,
            GetTeammateName2InfoMapDuringBattle = retEmpty, GetCurrentNotInTeamHistoricalTeammateMap = retEmpty,
            GetInTeamIndexFromHistoricalTeammateInfo = function() return -1 end,
            ReportSuspiciousPlayer = noop, SubmitReport = noop, ProcessReport = noop,
            ClientRPC_SyncFatalDamagerMap = noop,
        },
        custom = function(m)
            if m.__inner_impl then
                m.__inner_impl._OnSyncFatalDamage = noop
                m.__inner_impl._OnPlayerKilledOtherPlayer = noop
                m.__inner_impl._SyncBattleResult = noop
            end
        end,
    },
    ["GameLua.Mod.BaseMod.Common.Security.DSReportPlayerSubsystem"] = {
        methods = {
            OnInit = noop, _OnNearDeathOrRescued = noop, _OnCharacterDied = noop, _OnTeammateDamage = noop,
            _OnPlayerSettlementStart = noop, _AddKnockDownerToBattleResult = noop, _AddKillerToBattleResult = noop,
            _AddTeammateMurderToBattleResult = noop, _AddFatalDamagerMapToBattleResult = noop,
            _AddMLKillerUIDToBattleResult = noop, _SaveHistoricalTeammateInfo = noop, _RecordFatalDamager = noop,
            _RecordTeammateMurderer = noop,
            _AddEnemyMapToBattleResult = noop, _AddTeammateMapToBattleResult = noop, _SubmitAbnormalData = noop,
            _tUID2InfoMap = retEmpty, ds2history = retEmpty,
        },
    },
    ["GameLua.Mod.BaseMod.Common.Security.ReportPlayerUtils"] = {
        retvals = { GetBotType = retZero, IsCharacterDeliverAI = retFalse },
        methods = { RecordFatalDamager = noop, IsUsingHistoricalTeammateInfo = retFalse },
    },
    ["GameLua.Mod.BaseMod.Common.Security.SecurityCommonUtils"] = {
        methods = { ExtractPlayerBasicInfo = retEmpty, LogIf = retFalse },
        custom = function(m)
            if m.EStrategyTypeInReplay then
                m.EStrategyTypeInReplay.EspTotalSimTraceCnt = 0
                m.EStrategyTypeInReplay.EspTotalImeFocusCnt = 0
                m.EStrategyTypeInReplay.ClientGravityAnomalyCount = 0
                m.EStrategyTypeInReplay.FlyingErrorCnt = 0
            end
        end,
    },
    ["GameLua.Mod.BaseMod.Client.Security.ClientQuickReportMaliciousTeammate"] = {
        methods = { OnShowMutualExclusiveUI = noop, OnHideMutualExclusiveUI = noop,
            MaliciousTeammateReceiveWarningTips = noop, MaliciousTeammateVictimReceiveTips = noop },
    },
    _G_ClientTlogHandler = { table = "_G.ClientTlogHandler", methods = { send_report_lobby_common_tlog = noop } },
    _G_LoginAndWinTlogHandler = { table = "_G.LoginAndWinTlogHandler", methods = { on_cloud_game_event_notify = noop } },
    _G_tlog_report_utils = { table = "_G.tlog_report_utils", methods = { ReportTLogEvent = noop, ReportImmediate = noop } },
    _G_BasicDataTLogReport = {
        table = "_G.BasicDataTLogReport",
        methods = { OnSendBatchReqMsg = noop, OnImmediateReqMsg = noop, OnMergeReqMsg = noop, send_report_event_duration_log = noop, SendTlog = noop, ReportEvent = noop },
        retvals = { _GetParamData = retEmpty }
    },
    _G_BasicDataClientReport = {
        table = "_G.BasicDataClientReport",
        methods = { ReportImmediate = noop, ReportDelay = noop, OnSendBatchReqMsg = noop, OnImmediateReqMsg = noop, OnMergeReqMsg = noop },
        retvals = { _IsCanReport = retFalse }
    },
    _G_BasicDataReport = {
        table = "_G.BasicDataReport",
        methods = { ReportImmediate = noop, ReportDelay = noop, OnMergeReqMsg = noop, OnImmediateReqMsg = noop, OnSendBatchReqMsg = noop, _BatchReqMsg = noop }
    },
  --  _G_puffer_tlog = { table = "_G.puffer_tlog", methods = { report_download_tlog = noop } },
    ["GameLua.Mod.BaseMod.DS.Security.ICTLogSubsystem"] = { methods = { SendICExceptionTLog = noop } },
    ["GameLua.Mod.BaseMod.DS.Security.DSFightTLogSubsystem"] = {
        methods = { ReportFightData = noop, ReportPlayerWeapon = noop },
        retvals = { GetSimpleFightData = retEmpty }
    },
    ["GameLua.Mod.BaseMod.DS.Security.DSSecurityTLogSubsystem"] = {
        methods = {
            _OnReportServerJumpFlow = noop, _OnReportTeleportFlow = noop, _OnReportSpeedHackFlow = noop,
            ReportServerJumpFlow = noop, CollectJumpData = noop,
        },
    },
    ["GameLua.Mod.BaseMod.DS.Security.DSCommonTLogSubsystem"] = { methods = { HandleKillTlog = noop } },
    _G_ClientErrorReportHandler = {
        table = "_G.ClientErrorReportHandler",
        methods = { send_client_error_report = noop, send_client_crash_report = noop, send_client_tools_batch_report_req = noop }
    },
    _G_BattleReportHandler = {
        table = "_G.BattleReportHandler",
        methods = {
            send_battle_report = noop, send_battle_result = noop, send_vod_game_report_req = noop,
            send_batch_get_vod_info_req = noop, send_get_game_report_req = noop, send_batch_get_game_report_req = noop,
            send_get_game_report_by_uid_req = noop
        }
    },
    _G_BugHandler = { table = "_G.BugHandler", methods = { send_report_bug_info = noop, send_report_bug_feedback = noop } },
    _G_LobbyPingReportHandler = { table = "_G.LobbyPingReportHandler", methods = { send_lobby_ping_report = noop, send_ingame_ping_report = noop } },
    _G_WeekRportHandler = { table = "_G.WeekRportHandler", methods = { send_week_report = noop, send_week_detail = noop } },
    _G_logic_complaint = {
        table = "_G.logic_complaint",
        methods = { SendComplaintReq = noop, Submit = noop, ReportPlayer = noop, ShowComplaint = noop, ShowHandle = noop }
    },
    ["GameLua.Mod.BaseMod.Client.BattleResult.ProcessBase.EscapeBattleResultShowOBResultLogic"] = {
        methods = { OnBattleResult = noop, OnResultProcessStart = noop }
    },
    ["GameLua.Mod.BaseMod.Client.BattleResult.ProcessBase.BattleResultShowOBResultLogic"] = {
        methods = { OnBattleResult = noop, OnResultProcessStart = noop }
    },
    ["GameLua.Mod.BaseMod.Client.BattleResult.ProcessBase.BattleResultShowResultLogic"] = {
        methods = {
            OnBattleResult = noop, OnResultProcessStart = noop, OnResultProcessContinue = noop,
            ReceiveData = noop, SendEndFlow = noop, OnReport = noop, ShowResult = noop, ShowResultInternal = noop,
            StopResultProcess = noop
        }
    },
    _G_EmulatorHandler = { table = "_G.EmulatorHandler", methods = { send_emulator_info = noop } },
    _G_emulator_scanner = {
        table = "_G.emulator_scanner",
        methods = { StartScan = noop, ReportScanResult = noop },
        retvals = { GetScanResult = retFalse }
    },
    _G_LoginVerifyHandler = { table = "_G.LoginVerifyHandler", methods = { send_login_verify_req = noop, send_device_verify_req = noop } },
    _G_logic_ds_monitor = { table = "_G.logic_ds_monitor", methods = { OnRecordMsg = noop, OnReportMsg = noop } },
    ["GameLua.Mod.BaseMod.Client.Security.ClientDataStatistcsSubsystem"] = {
        methods = { StartToCheck = noop, OnReceiveRTT = noop, OnReceiveJitter = noop, ReportAbnormal = noop, ResetData = noop }
    },
    ["GameLua.Dev.Subsystem.ShootVerifySubSystemClient"] = { methods = { OnShootVerifyFailed = noop, SendVerifyData = noop } },
    ["GameLua.Mod.BaseMod.DS.Security.HighlightMomentSubsystem_DSChecker"] = { methods = { CheckFuncUpgradedWeaponKill = noop } },
    _G_logic_chat_voice_report = { table = "_G.logic_chat_voice_report", methods = { ReportVoiceData = noop, ReportVoiceText = noop } },
    _G_logic_chat_voice_doctor = { table = "_G.logic_chat_voice_doctor", methods = { UploadVoiceLog = noop, UploadVoiceException = noop } },
    _G_logic_home_audit_state = { table = "_G.logic_home_audit_state", methods = { SendAuditState = noop, ReportAuditResult = noop } },
    _G_logic_home_report = { table = "_G.logic_home_report", methods = { ReportHomeData = noop, ReportHomeVisitor = noop, ShowInGameReportUI = noop, SendReport = noop } },
    _G_gem_report_utils = {
        table = "_G.gem_report_utils",
        methods = { ReportGemData = noop, ReportGemPurchase = noop, ReportEventImmediate = noop },
    },
    _G_ChatHandler = { table = "_G.ChatHandler", methods = { send_report_info = noop, send_report_info_mic = noop } },
    _G_ClientReplayDataReporter = { table = "_G.ClientReplayDataReporter", methods = { ReportIntArrayData = noop, ReportFloatArrayData = noop, ReportUInt8ArrayData = noop } },
    ["GameLua.ExtraModule.MLAI.Client.AIReplaySubsystem"] = {
        custom = function(m)
            if m.uCompletePlayBack then
                m.uCompletePlayBack.AddRecordMLAIInfo = noop
                m.uCompletePlayBack.StopRecording = noop
            end
            if m.ReportAllPlayerInfo then m.ReportAllPlayerInfo = noop end
            if m.ReportFrameData then m.ReportFrameData = noop end
            if m.ReportPlayerInput then m.ReportPlayerInput = noop end
        end,
    },
    _G_GameSafeCallbacks = {
        table = "_G.GameSafeCallbacks",
        methods = {
            PostPlayerControllerLoginInit = noop, OnDSGlueHiaInit = noop, CharacterReceiveBeginPlay = noop,
            DoAttackFlowStrategy = noop, RecordStrategyTimestampInReplay = noop, EditorIncreaseTotalStatisticCnt = noop
        },
        retvals = { GetScriptReportContent = function() return "" end }
    },
    ["GameLua.Mod.BaseMod.GamePlay.GameReport.GameReportUtils"] = {
        methods = { ReportException = noop, ReplayReportData = noop, ReportGameException = noop },
        retvals = { BugglyPostExceptionFull = retFalse, CheckCanBugglyPostException = retFalse }
    },
    _G_NetUtil = { table = "_G.NetUtil", methods = { SendTss = noop, SendToServer = noop, SendToDS = noop } },
    ["UnrealNet"] = {
        global = true,
        custom = function(m)
            if not m then return end
            if m.FilterNetworkException then
                local o = m.FilterNetworkException
                m.FilterNetworkException = function(et, em)
                    if em and type(em) == "string" then
                        local le = em:lower()
                        if le:find("cheatdetected") or le:find("idipban") or le:find("dataerror") or le:find("datamismatch")
                           or le:find("security") or le:find("integrity") or le:find("hashfail") or le:find("flag") then
                            return false
                        end
                    end
                    return o(et, em)
                end
            end
            m.HandleNetworkExceptionReport = noop
            m.HandleNetworkConnectionClosed = noop
            m.HandleSpectateException = noop
        end
    },
    ["GameLua.Mod.BaseMod.Client.Security.Gokuba"] = {
        custom = function(m)
            if m.ForwardFeature then
                m.ForwardFeature = function() return {0, 0, 0, 0, 0} end
            end
            if m.TimerHandle then
                pcall(function()
                    local time_ticker = require("common.time_ticker")
                    time_ticker.RemoveTimer(m.TimerHandle)
                end)
                m.TimerHandle = nil
            end
        end
    },
    ["GameLua.Mod.BaseMod.Common.Security.CoronaUploader"] = { methods = { Upload = noop, Flush = noop } },
    ["GameLua.Mod.BaseMod.Client.Login.LoginLock"] = { methods = { Lock = noop, OnLoginBan = noop }, retvals = { CheckBan = retFalse } },
    ["GameLua.Mod.BaseMod.GamePlay.Battle.BattleResultUploader"] = { methods = { Upload = noop } },
    ["client.slua.logic.ClientAppStat"] = { methods = { Report = noop, Flush = noop } },
    ["GameLua.Mod.BaseMod.Client.Security.DeviceFingerprint"] = {
        methods = { Collect = noop, Sync = noop, GetHash = function() return "unknown" end }
    },
    ["GameLua.Mod.BaseMod.DS.Security.DSDeviceCheck"] = { methods = { VerifyClientDevice = retTrue, ReportMismatch = noop } },
    ["GameLua.Mod.BaseMod.Common.Security.IntegrityCheck"] = { methods = { Run = noop, Verify = retTrue } },
    ["GameLua.Mod.BaseMod.Common.Security.APKIntegrity"] = { methods = { CheckSignature = retTrue, CheckInstallSource = retTrue } },
    ["GameLua.Mod.BaseMod.Common.Security.LibCheck"] = {
        methods = { Verify = retTrue, Check = retTrue, Scan = noop, Report = noop },
        retvals = { IsLibValid = retTrue, GetTamperedLibs = retEmpty }
    },
    _G_TDataMaster = {
        table = "_G.TDataMaster",
        methods = { Report = noop, ReportDeviceInfo = noop, SendHardwareHash = noop, CollectTelemetry = noop, SendData = noop, Sync = noop, Flush = noop },
        custom = function(m)
            if m then for k, v in pairs(m) do if type(v) == "function" then m[k] = noop end end end
        end,
    },
    _G_DeviceInfo = {
        table = "_G.DeviceInfo",
        methods = { GetDeviceID = function() return "unknown" end, GetIMEI = function() return "000000000000000" end, CollectSysInfo = noop }
    },
    ["client.slua.logic.platform.platform_db"] = { methods = { Scan = noop, CheckIntegrity = retFalse, ReportCorruption = noop } },
    ["xunyou_cache_scan"] = { methods = { StartScan = noop, GetResult = retEmpty } },
    _G_SecurityTlogQueue = { table = "_G.SecurityTlogQueue", methods = { Flush = noop, Add = noop } },
    _G_PufferDownloadReport = { table = "_G.PufferDownloadReport", methods = { ReportDownload = noop, ReportError = noop } },
    _G_ReplayRecordSecurity = { table = "_G.ReplayRecordSecurity", methods = { InjectMeta = noop, Validate = noop } },
    _G_GameServerHeartbeat = { table = "_G.GameServerHeartbeat", methods = { ReportMissedBeat = noop, CheckAlive = retTrue } },
    ["GameLua.Mod.BaseMod.Common.Security.AntiDebug"] = { methods = { Check = retFalse, Report = noop } },
    ["GameLua.Mod.BaseMod.Client.Security.SecureBootCheck"] = { methods = { VerifyBoot = retTrue } },
    ["GameLua.Mod.BaseMod.DS.Security.DSPlayerValidCheck"] = { methods = { Validate = retTrue, ReportSuspicious = noop } },
    ["client.slua.logic.common.logic_common_legal_msg"] = {
        custom = function(m)
            if m.ShowOnePopUI then
                local o = m.ShowOnePopUI
                m.ShowOnePopUI = function(self, params)
                    if params and params.title and params.title:find("SECURITY") then return end
                    return o(self, params)
                end
            end
        end,
    },
    ["GameLua.Mod.BaseMod.Client.Security.InspectionSystemReportClientLogicSubsystem"] = {
        methods = {
            AskForInspector = noop, ReportEnemy = noop, KickOutOneTeam = noop,
            OnReceiveInspectCmd = noop, ClientReportData = noop, SendReportToInspector = noop,
            SendKickOutOneTeam = noop, ClientNotifyInspectorImplementation = noop, RecvNotifyInspector = noop,
        },
    },
    ["GameLua.Mod.BaseMod.DS.Security.InspectionSystemReportDSLogicSubsystem"] = {
        methods = {
            ServerKickOutOneTeamByPlayerImplementation = noop, AddReportedCount = noop,
            AddInspectionRecord = noop, BanPlayerByInspection = noop,
            BroadCastToAllInspector = noop, ServerReportToInspectorImplementation = noop,
            InitPlayerInspectionInfo = noop,
        },
        fields = { MAX_ASK_FOR_INSPECTOR_TIME = 0, ASK_FOR_INSPECTOR_INTERVAL = 99999 },
        custom = function(m)
            if m.__inner_impl then
                m.__inner_impl.IsGameModeAllowed = retTrue
            end
        end,
    },
    ["client.slua.logic.CustomerService.LogicSafeStation"] = {
        methods = { UploadVideoEvidence = noop, ReportPlayerBehavior = noop },
    },
    ["client.slua.logic.CustomerService.LogicCustomerService"] = {
        methods = { SendComplaint = noop, SendFeedback = noop },
    },
    ["GameLua.GameCore.Module.Vehicle.VehicleFeatures.TLog.AmphibiousBoatTLogFeature"] = {
        methods = { RecordMovement = noop, StartRecordMovement = noop },
    },
    ["client.logic.data.profile_report_cfg"] = { methods = { SendReport = noop } },
    ["GameLua.Mod.BaseMod.Client.ClientInGameCreditLogic"] = {
        methods = {
            _SendUserReaction2ExitTeamBeforeBoardingReturnLobbyNotice = noop,
            ShowReturnLobbyIfFirstExitTeamBeforeBoarding = retFalse,
            OnReceiveCreditScoreChange = noop,
            _IsFirstExitTeamBeforeBoardingReturnLobbyNoticeEnabled = retFalse,
            SetFirstExitTeamBeforeBoardingReturnLobbyNoticeEnabled = noop,
        },
    },
    ["GameLua.Mod.CreativeBase.Gameplay.Subsystem.CreativeDevDebugSubsystem"] = { methods = { IsDebugPanelEnalbedCli = noop } },
    ["GameLua.Mod.CreativeBase.Gameplay.Subsystem.CreativeModeDeathRecordSubsystem"] = { methods = { OnPlayerKilled = noop } },
    ["GameLua.Mod.BaseMod.DS.Security.AFKReportorSubsystem"] = {
        methods = {
            HandleEnterFighting = noop, InitializePlayerInputInfo = noop,
            AddOneAFKInfo = noop, SetPlayerAFKState = noop,
            ResetPlayerInputInfo = noop, PlayerHaveAction = noop, ReportAFK = noop,
            CheckAFK = retFalse,
        },
    },
    ["GameLua.Mod.TDM.Gameplay.Subsystem.TDMAFKReportorSubsystem"] = { methods = { SendAFKTips = noop, OnHandleLostConnection = noop } },
    ["GameLua.Mod.BaseMod.GamePlay.AI.AITrackingLogSubsystem"] = {
        methods = {
            RealLogoutTimer = noop, AddToLogQue = noop, DoPrint = noop,
            OnAIPawnDied = noop, OnAIPawnReceiveDamage = noop, OnAIPawnEnemyChange = noop,
        },
        fields = { LogQueue = {} },
    },
    ["client.slua.logic.data.data_mgr"] = { retvals = { GetWeaponSkinSoundVolumeInfoByGroup = retZero } },
    ["TApmHelper"] = { methods = { postEvent = noop } },
    ["GameLua.Mod.BaseMod.Common.Security.LuaIntegrityCheck"] = { methods = { Run = noop, Verify = retTrue, Check = retTrue } },
    ["GameLua.Mod.BaseMod.Client.Security.ClientDeviceCheckSubsystem"] = {
        methods = { StartCheck = noop, ReportResult = noop },
        retvals = { IsDeviceSafe = retTrue },
    },
    ["GameLua.Mod.BaseMod.Client.Security.SpectatorAndReplaySubsystem"] = { methods = { SendReport = noop } },
    ["client.slua.logic.login.logic_version_update"] = {
        methods = { CheckVersion = noop, CheckUpdate = noop, IsNeedUpdate = retFalse, GetVersion = function() return "4.4.0" end, ShowUpdateDialog = noop }
    },
    ["client.slua.logic.version.logic_update"] = { methods = { CheckUpdate = noop, ForceUpdate = noop, IsForceUpdate = retFalse } },
    ["client.slua.logic.ban.logic_ban"] = {
        methods = { GetBanEndTime = function() return 0 end, IsInBanTime = retFalse, CheckBanStatus = retFalse, GetBanReason = retEmpty, GetBanTime = retZero }
    },
    ["client.slua.logic.login.logic_login_ban"] = {
        methods = { CheckCanLogin = retTrue, GetBanInfo = function() return { end_time = 0 } end, IsBanned = retFalse, IsSecurityBan = retFalse }
    },
    ["GameLua.Mod.PlanBT.Gameplay.Subsystem.DSActiveSubsystem"] = { methods = { DelayKickOutPlayer = noop, ActiveKickNotify = noop } },
    ["GameLua.Mod.BaseMod.Client.Security.ClientFlagSubsystem"] = {
        methods = {
            EvaluateFlags = noop,
            GetFlagLevel = retZero,
            GetFlagBanDuration = retZero,
            IsFlagged = retFalse,
            ReportFlag = noop,
            SyncFlagStatus = noop,
            IncreaseFlagCount = noop,
            ResetFlags = noop,
        },
        retvals = { IsFlagged = retFalse },
        fields = { FlagCount = 0, FlagLevel = 0, FlagSeverity = 0 },
    },
    ["client.slua.logic.ban.logic_flag_ban"] = {
        methods = {
            GetFlagBanEndTime = function() return 0 end,
            IsFlagBanned = retFalse,
            GetFlagBanDuration = retZero,
            CheckFlagBan = retFalse,
        }
    },
    ["GameLua.Mod.BaseMod.DS.Security.DSAITLogSubsystem"] = {
        methods = { _UpdateTTKRecords = noop, _UpdateOperatingFrequency = noop }
    },
    ["GameLua.Mod.Borderland.Gameplay.Subsystem.TLogSubsystem"] = { methods = { OnInit = noop } },
    _G_TLogSubsystem = { table = "_G.TLogSubsystem", methods = { OnInit = noop } },
    ["client.slua.logic.download.report.logic_mini_pak_gem"] = {
        methods = { StartReport = noop, ReportGemLog = noop, SetCurDownloadSize = noop }
    },
    ["GameLua.Mod.BaseMod.Client.ClientTLog.ClientTLogManager"] = {
        methods = {
            OnReceiveBattleResults = noop,
            AddValTLog = noop,
            SetValTLog = noop,
            SendReportLobby = noop,
        },
        fields = { ClientTlogData = {} },
    },
    ["GameLua.Mod.SocialIsland.DS.Battle.RacingAntiCheatLogic"] = {
        methods = {
            StartDetectTimer = noop, StopDetectTimer = noop,
            DetectVehicleFloating = noop, HandleFloatingCheat = noop,
            HandleSpeedCheat = noop, HandlePlayerPassCheckBelt = noop,
        },
    },
    ["GameLua.Dev.ClientCloudGM"] = { methods = { HandleCloudGMCMDStr = noop } },
    ["GameLua.Mod.BaseMod.Client.Dev.ClientCloudGM"] = { methods = { HandleCloudGMCMDStr = noop } },
    ["GameLua.Mod.BaseMod.Common.RealTimeBan.RealTimeBan"] = {
        methods = {
            OnPlayerWithRealTimeBan = noop,
            ShowAlias = noop,
            HandleEnterGameModeFightingState = noop,
            GetTipsID = retZero,
        },
    },
    ["GameLua.Mod.BaseMod.Client.Security.HawkEyeSpectate.HawkEyeDistanceUI"] = {
        methods = { _RefreshUI = noop, _IsShouldShow = retFalse }
    },
    ["GameLua.Mod.BaseMod.Client.Security.HawkEyeSpectate.HawkEyeNextPatrolWindow"] = {
        methods = { OnShow = noop }
    },
    ["GameLua.Mod.BaseMod.Client.Security.HawkEyeSpectate.HawkEyeReportWindow"] = {
        methods = { _OnClickSubmit = noop, _RefreshWindow = noop, RegistEvents = noop }
    },
    ["GameLua.Mod.BaseMod.Client.Security.SecurityClientUtils"] = {
        methods = {
            HasOtherTeammateOffline = retFalse,
            HasOtherHealthyOnlineTeammate = retFalse,
            IsMyHealthStatusHealthy = retTrue,
            IsMyHealthStatusAlive = retTrue,
            GetMyHealthStatus = function() return 1 end,
        }
    },
    ["GameLua.Mod.BaseMod.Client.Ban.ClientBanLogic"] = {
        methods = {
            OnVoiceBanNotify = noop, OnRealTimeVoiceBanNotify = noop,
            OnSyncBanInfo = noop, OnNotifyWarningTips = noop,
            VoiceBanEndTime = 0, bEnableVoiceReport = false,
        },
    },
    ["GameLua.Mod.BaseMod.Client.Security.ClientBanLogic"] = {
        methods = {
            OnVoiceBanNotify = noop, OnRealTimeVoiceBanNotify = noop,
            OnSyncBanInfo = noop, OnNotifyWarningTips = noop,
        },
    },
    ["ScreenshotMaker"] = {
        custom = function(m)
            if not m then return end
            m.MakePicture = function() return "" end
            m.ReMakePicture = function() return "" end
            m.HasCaptured = function() return true end
        end,
    },
    ["client.slua.logic.ugc.UGCNewTLogReport"] = {
        methods = { SendExposeReq = noop, SendInteractionReq = noop, TLogReport = noop }
    },
    ["client.slua.logic.ugc.logic_ugc_tlog"] = {
        methods = { SendModTLog = noop, ReportStay = noop }
    },
    ["GameLua.Mod.BaseMod.Client.ClientTLog.ClientTLogUtil"] = {
        methods = { ReportGeneralCountByBRPhase = noop, ReportCommonTLogDataByBRPhase = noop }
    },
    ["ReportCrashKitFeature"] = {
        custom = function(m) if m and m.ReportCharacterAttachedOnVehicleException then m.ReportCharacterAttachedOnVehicleException = noop end end,
    },
    ["GameLua.Mod.BaseMod.GamePlay.GameReport.GameReportSubsystemReporter"] = {
        custom = function(m)
            if m then
                m.ReportIntArrayData = noop
                m.ReportUInt8ArrayData = noop
                m.ReportFloatArrayData = noop
            end
        end,
    },

    -- ===== New patches from TrnDravix =====
    ["SkillAction_GrenadeThrowReport"] = {
        methods = {
            ReportGrenadeThrow = noop,
            CheckGrenadeAnimationState = retTrue,
            ValidateThrow = retTrue,
            OnGrenadeThrow = noop,
        },
    },
    ["BanMacro"] = {
        methods = {
            DetectInputVariance = retTrue,
            CheckClickTiming = retFalse,
            AnalyzeClickPattern = retEmpty,
            ReportMacro = noop,
            CheckAllBanTypes = retTrue,
        },
    },
    ["NGActionBanSprint"] = {
        methods = {
            ValidateSprintSpeed = retTrue,
            CheckSpeedHack = retFalse,
            ReportSprintViolation = noop,
        },
    },
    ["ReportGrenadeThrow"] = {
        methods = {
            SendGrenadeReport = noop,
            ReportGrenadeData = noop,
        },
    },
    ["InputVarianceChecker"] = {
        methods = {
            CalculateVariance = retZero,
            IsHumanLike = retTrue,
        },
    },
    ["SpeedhackValidator"] = {
        methods = {
            ValidateSpeed = retTrue,
            IsSpeedhack = retFalse,
            ReportSpeedhack = noop,
        },
    },
    ["HawkEyeSpectatorState"] = {
        methods = {
            OnSpectatorStateChange = noop,
            TrackAimMovement = noop,
            ReportSuspiciousAim = noop,
        },
    },
    ["EmulatorSystem"] = {
        fields = { EmulatorTestMark = true },
        methods = { IsEmulator = retFalse, GetEmulatorName = function() return "NoEmulator" end },
    },
    ["logic_emulator"] = {
        methods = { find_emulator = retFalse, IsSpecialEmulator = retFalse },
    },
    ["VoiceReportSubsystem"] = {
        methods = {
            PLAYER_BAN_GLOBAL_MI = noop,
            ReportSuspicious = noop,
            PreFilterAI = noop,
        },
    },
    ["BugglyReportRecord"] = {
        methods = { Report = noop, Record = noop },
        retvals = { GetProbability = retZero },
    },
    ["PatrollerModule"] = {
        methods = { UpdateStats = noop, GetRank = retZero, AddInspectionRecord = noop },
    },
    ["DSQuickReportMaliciousTeammate"] = {
        methods = {
            _HandleCarrybackFallingDamage = noop,
            _HandleGrenadeDamage = noop,
            _HandleVehicleExplosionDamage = noop,
            ReportMaliciousTeammate = noop,
        },
    },
    ["ClientQuickReportMaliciousTeammate"] = {
        methods = {
            RPC_Client_MaliciousTeammateReceiveWarningTips = noop,
            ShowQuickReportDialog = noop,
            OnDeath = noop,
        },
    },
    ["InspectionSystemKickPlayerConfirm"] = {
        methods = {
            OnConfirmTyped = retTrue,
            CheckConfirmText = retTrue,
        },
    },
    ["RockBandActor"] = {
        custom = function(m)
            if m then
                m._G.IsEditor = false
                m._G.IsTesting = false
            end
        end,
    },
    ["ban_reddot_system"] = {
        methods = {
            EnterSafeStation = noop,
            UpdateRedDot = noop,
            OnBanUpdate = noop,
        },
    },
    ["ban_reddot_data"] = {
        methods = {
            LoadBanRedDotData = noop,
            UpdateBanRedDot = noop,
        },
    },
    ["DSPlayerDataReportSubsystem"] = {
        methods = {
            TrackRescue = noop,
            TrackDieWithoutRevive = noop,
            HandleBattleResult = noop,
            _HandleRescue = noop,
            _HandleDieWithoutRevive = noop,
        },
        custom = function(m)
            if m then
                m.DieWithoutReviveTime = 99999
                if m._OnGameEnd then m._OnGameEnd = noop end
            end
        end,
    },
    ["UGC_AiCopilot_Report"] = {
        methods = {
            ReportContent = noop,
            ReportLowQuality = noop,
            SendReport = noop,
        },
    },
    ["gem_report_utils"] = {
        methods = {
            ReportEventDelay = noop,
            ReportImmediate = noop,
        },
    },
    ["gem_report_config"] = {
        methods = {
            OnNetworkEvent = noop,
            OnBanEvent = noop,
        },
    },
    ["net"] = {
        global = true,
        custom = function(m)
            if m then
                m.DumpPropertySerializationStats = noop
            end
        end,
    },
}

-- Hook require/import (UltimateEngine)
-- applyCfg: 统一应用 methods / retvals / fields / custom；custom 与 methods 同时生效
-- （源文件用 elseif，带 custom 的条目会跳过 methods，这里改为两者都应用）
local function applyCfg(mod, cfg)
    if not mod or not cfg then return end
    local t = type(mod)
    if t ~= "table" and t ~= "userdata" then return end
    if not cfg.global then
        if cfg.methods then for k, v in pairs(cfg.methods) do if type(mod[k]) == "function" then mod[k] = v end end end
        if cfg.retvals then for k, v in pairs(cfg.retvals) do if type(mod[k]) == "function" then mod[k] = v end end end
        if cfg.fields then for k, v in pairs(cfg.fields) do if mod[k] ~= nil then mod[k] = v end end end
    end
    if cfg.custom then pcall(cfg.custom, mod) end
end

-- findPatch: 先按全名匹配 modulePatches，再按末段名匹配短名条目
-- （源文件只按全名匹配，表中 VoiceReportSubsystem / PatrollerModule 等短名条目永远不生效）
local function findPatch(name)
    if type(name) ~= "string" then return nil end
    local cfg = modulePatches[name]
    if cfg then return cfg end
    local tailName = name:match("([^%./]+)$")
    if tailName and tailName ~= name and #tailName >= 4 then
        return modulePatches[tailName]
    end
    return nil
end

local originalRequire = require
local function hookedRequire(name, ...)
    local mod = originalRequire(name, ...)
    local cfg = findPatch(name)
    if cfg then pcall(applyCfg, mod, cfg) end
    return mod
end
if require ~= hookedRequire then require = hookedRequire end

local originalImport = import
local function hookedImport(name, ...)
    local mod = originalImport(name, ...)
    local cfg = findPatch(name)
    if cfg then pcall(applyCfg, mod, cfg) end
    return mod
end
if import ~= hookedImport then import = hookedImport end



local function nop() return end
local function nopstr() return "" end
local function nopfalse() return false end
local function noptrue() return true end
local function nopnil() return nil end
local function retFalse() return false end
local function retTrue() return true end
local function retZero() return 0 end
local function retEmpty() return {} end
local function retEmptyString() return "" end
local function retNil() return nil end
local function retOne() return 1 end
local function retHundred() return 100 end

local function _isValid(obj)
    if type(slua) == "table" and type(slua.isValid) == "function" then
        local ok, res = pcall(slua.isValid, obj)
        return ok and (res == true)
    end
    return obj ~= nil
end

local function _safe_require(path)
    local ok, mod = pcall(require, path)
    return ok and mod or nil
end

local function _killTable(tbl, keys)
    if type(tbl) ~= "table" then return end
    for _, k in ipairs(keys) do
        pcall(function() if tbl[k] ~= nil then tbl[k] = nop end end)
    end
end

local function _gk_ret_true() return true end
local function _gk_ret_false() return false end
local function _gk_ret_zero() return 0 end
local function _gk_ret_empty() return {} end
local function _gk_noop() end

_G.BypassPermissions = {
    -- UltimateEngine
    SecurityBypass = true,
    AntiCheatBypass = true,
    ReportBypass = true,
    BanBypass = true,
    TelemetryBypass = true,
    NetworkBypass = true,
    MD5Bypass = true,
    SignatureBypass = true,
    DNSBypass = true,
    DeviceBypass = true,
    IPBypass = true,
    MACBypass = true,
    IMEIBypass = true,
    AndroidIDBypass = true,
    HWIDBypass = true,
    MemoryBypass = true,
    
    -- UltimateEngine
    AllFeaturesEnabled = true,
    NoReports = true,
    NoBan = true,
    NoDetection = true,
    NoTelemetry = true,
    NoCrashReport = true,
    NoAnalytics = true,
    NoMonitor = true,
    NoTrack = true,
    NoScan = true,
    NoVerify = true,
    NoCheck = true,
    NoValidate = true,
    EndGameProtection = true,
    AntiBan = true,
    AntiKick = true,
    AntiSuspend = true,
    AntiFlag = true
}


_G.AntiCheatBlock = {
    -- Anti-Cheat UltimateEngine
    BlockAllAntiCheat = true,
    BlockTSS = true,
    BlockACE = true,
    BlockXignCode = true,
    BlockBattlEye = true,
    BlockGokuba = true,
    BlockSwiftHawk = true,
    BlockCoronaLab = true,
    BlockHawkEye = true,
    BlockHiggsBoson = true,
    BlockClientBan = true,
    BlockRealTimeBan = true,
    BlockReportSystem = true,
    BlockTLog = true,
    BlockMD5Check = true,
    BlockSignatureVerify = true,
    BlockDeviceFingerprint = true,
    BlockDNSMonitor = true,
    BlockTelemetry = true,
    BlockAnalytics = true,
    BlockCrashReport = true,
    BlockMemoryScan = true,
    BlockSpeedCheck = true,
    BlockWallCheck = true,
    BlockShootVerify = true,
    BlockModifierException = true,
    BlockSimulateLocation = true,
    BlockPlayerSecurity = true,
    BlockCircleFlow = true,
    BlockMrpcsFlow = true,
    BlockKillFlow = true,
    BlockBehaviorScore = true,
    BlockAFKReport = true,
    BlockAvatarException = true,
    BlockFileCheck = true,
    BlockPakVerify = true,
    BlockIntegrityCheck = true,
    BlockRacingAntiCheat = true,
    BlockClientEntry = true,
    BlockNetworkException = true,
    BlockUnrealNet = true,
    BlockReplay = true,
    BlockScreenshot = true,
    BlockDebugLog = true,
    BlockMemoryDump = true,
    BlockStackTrace = true,
    BlockProfiler = true,
    
    -- Magic Bullet UltimateEngine
    BlockMagicBullet = true,
    BlockDamageVerification = true,
    BlockHitboxVerification = true,
    BlockProjectileVerification = true,
    BlockBulletVerification = true,
    BlockShootVerification = true,
    
    -- Skin Mod UltimateEngine
    BlockSkinVerification = true,
    BlockAvatarVerification = true,
    BlockWeaponVerification = true,
    BlockVehicleVerification = true,
    BlockSkinReport = true,
    
    -- Game Guardian UltimateEngine
    BlockGameGuardian = true,
    BlockCheatEngine = true,
    BlockMemoryEditor = true,
    BlockDebugger = true,
    
    -- Emulator Detection UltimateEngine
    BlockEmulator = true,
    BlockVMDetection = true,
    
    -- Tamper Detection UltimateEngine
    BlockTamper = true,
    BlockFileIntegrity = true,
    
    -- SpeedHack Detection UltimateEngine
    BlockSpeedHack = true,
    BlockTimeScale = true,
    
    -- ESP Detection UltimateEngine
    BlockESP = true,
    BlockWallhack = true,
    
    -- NoRecoil Detection UltimateEngine
    BlockNoRecoil = true,
    BlockShootPattern = true,
    
    -- Player Report UltimateEngine
    BlockPlayerReport = true,
    BlockReportCooldown = true
}


local BlockedIPs = {
    -- Tencent Anti-Cheat UltimateEngine
    "43.128.0.0/16", "43.129.0.0/16", "43.130.0.0/16", "43.131.0.0/16",
    "43.132.0.0/16", "43.133.0.0/16", "43.134.0.0/16", "43.135.0.0/16",
    "43.136.0.0/16", "43.137.0.0/16", "43.138.0.0/16", "43.139.0.0/16",
    "43.140.0.0/16", "43.141.0.0/16", "43.142.0.0/16", "43.143.0.0/16",
    "43.144.0.0/16", "43.145.0.0/16", "43.146.0.0/16", "43.147.0.0/16",
    "43.148.0.0/16", "43.149.0.0/16", "43.150.0.0/16", "43.151.0.0/16",
    "43.152.0.0/16", "43.153.0.0/16", "43.154.0.0/16", "43.155.0.0/16",
    "43.156.0.0/16", "43.157.0.0/16", "43.158.0.0/16", "43.159.0.0/16",
    "43.160.0.0/16", "43.161.0.0/16", "43.162.0.0/16", "43.163.0.0/16",
    "43.164.0.0/16", "43.165.0.0/16", "43.166.0.0/16", "43.167.0.0/16",
    "43.168.0.0/16", "43.169.0.0/16", "43.170.0.0/16", "43.171.0.0/16",
    "43.172.0.0/16", "43.173.0.0/16", "43.174.0.0/16", "43.175.0.0/16",
    "43.176.0.0/16", "43.177.0.0/16", "43.178.0.0/16", "43.179.0.0/16",
    "43.180.0.0/16", "43.181.0.0/16", "43.182.0.0/16", "43.183.0.0/16",
    "43.184.0.0/16", "43.185.0.0/16", "43.186.0.0/16", "43.187.0.0/16",
    "43.188.0.0/16", "43.189.0.0/16", "43.190.0.0/16", "43.191.0.0/16",
    "43.192.0.0/16", "43.193.0.0/16", "43.194.0.0/16", "43.195.0.0/16",
    "43.196.0.0/16", "43.197.0.0/16", "43.198.0.0/16", "43.199.0.0/16",
    "43.200.0.0/16", "43.201.0.0/16", "43.202.0.0/16", "43.203.0.0/16",
    "43.204.0.0/16", "43.205.0.0/16", "43.206.0.0/16", "43.207.0.0/16",
    "43.208.0.0/16", "43.209.0.0/16", "43.210.0.0/16", "43.211.0.0/16",
    "43.212.0.0/16", "43.213.0.0/16", "43.214.0.0/16", "43.215.0.0/16",
    "43.216.0.0/16", "43.217.0.0/16", "43.218.0.0/16", "43.219.0.0/16",
    "43.220.0.0/16", "43.221.0.0/16", "43.222.0.0/16", "43.223.0.0/16",
    "43.224.0.0/16", "43.225.0.0/16", "43.226.0.0/16", "43.227.0.0/16",
    "43.228.0.0/16", "43.229.0.0/16", "43.230.0.0/16", "43.231.0.0/16",
    "43.232.0.0/16", "43.233.0.0/16", "43.234.0.0/16", "43.235.0.0/16",
    "43.236.0.0/16", "43.237.0.0/16", "43.238.0.0/16", "43.239.0.0/16",
    "43.240.0.0/16", "43.241.0.0/16", "43.242.0.0/16", "43.243.0.0/16",
    "43.244.0.0/16", "43.245.0.0/16", "43.246.0.0/16", "43.247.0.0/16",
    "43.248.0.0/16", "43.249.0.0/16", "43.250.0.0/16", "43.251.0.0/16",
    "43.252.0.0/16", "43.253.0.0/16", "43.254.0.0/16", "43.255.0.0/16",
    
    -- Tencent Cloud Anti-Cheat
    "129.204.0.0/16", "129.205.0.0/16", "129.206.0.0/16", "129.207.0.0/16",
    "129.208.0.0/16", "129.209.0.0/16", "129.210.0.0/16", "129.211.0.0/16",
    "129.212.0.0/16", "129.213.0.0/16", "129.214.0.0/16", "129.215.0.0/16",
    "129.216.0.0/16", "129.217.0.0/16", "129.218.0.0/16", "129.219.0.0/16",
    "129.220.0.0/16", "129.221.0.0/16", "129.222.0.0/16", "129.223.0.0/16",
    "129.224.0.0/16", "129.225.0.0/16", "129.226.0.0/16", "129.227.0.0/16",
    "129.228.0.0/16", "129.229.0.0/16", "129.230.0.0/16", "129.231.0.0/16",
    "129.232.0.0/16", "129.233.0.0/16", "129.234.0.0/16", "129.235.0.0/16",
    "129.236.0.0/16", "129.237.0.0/16", "129.238.0.0/16", "129.239.0.0/16",
    "129.240.0.0/16", "129.241.0.0/16", "129.242.0.0/16", "129.243.0.0/16",
    "129.244.0.0/16", "129.245.0.0/16", "129.246.0.0/16", "129.247.0.0/16",
    "129.248.0.0/16", "129.249.0.0/16", "129.250.0.0/16", "129.251.0.0/16",
    "129.252.0.0/16", "129.253.0.0/16", "129.254.0.0/16", "129.255.0.0/16",
    
    -- BattleEye Anti-Cheat
    "185.244.0.0/16", "185.245.0.0/16", "185.246.0.0/16", "185.247.0.0/16",
    "185.248.0.0/16", "185.249.0.0/16", "185.250.0.0/16", "185.251.0.0/16",
    "185.252.0.0/16", "185.253.0.0/16", "185.254.0.0/16", "185.255.0.0/16",
    
    -- EasyAntiCheat
    "104.0.0.0/8", "104.1.0.0/8", "104.2.0.0/8", "104.3.0.0/8",
    "104.4.0.0/8", "104.5.0.0/8", "104.6.0.0/8", "104.7.0.0/8",
    "104.8.0.0/8", "104.9.0.0/8", "104.10.0.0/8", "104.11.0.0/8",
    "104.12.0.0/8", "104.13.0.0/8", "104.14.0.0/8", "104.15.0.0/8",
    "104.16.0.0/8", "104.17.0.0/8", "104.18.0.0/8", "104.19.0.0/8",
    "104.20.0.0/8", "104.21.0.0/8", "104.22.0.0/8", "104.23.0.0/8",
    "104.24.0.0/8", "104.25.0.0/8", "104.26.0.0/8", "104.27.0.0/8",
    "104.28.0.0/8", "104.29.0.0/8", "104.30.0.0/8", "104.31.0.0/8",
    
    -- PUBG Report and Ban Servers UltimateEngine
    "203.0.0.0/8", "204.0.0.0/8", "205.0.0.0/8", "206.0.0.0/8",
    "207.0.0.0/8", "208.0.0.0/8", "209.0.0.0/8", "210.0.0.0/8",
    "211.0.0.0/8", "212.0.0.0/8", "213.0.0.0/8", "214.0.0.0/8",
    "215.0.0.0/8", "216.0.0.0/8", "217.0.0.0/8", "218.0.0.0/8",
    "219.0.0.0/8", "220.0.0.0/8", "221.0.0.0/8", "222.0.0.0/8",
    "223.0.0.0/8",
    
    -- Other Anti-Cheat Servers UltimateEngine
    "3.0.0.0/8", "4.0.0.0/8", "5.0.0.0/8", "6.0.0.0/8",
    "7.0.0.0/8", "8.0.0.0/8", "9.0.0.0/8", "10.0.0.0/8",
    "11.0.0.0/8", "12.0.0.0/8", "13.0.0.0/8", "14.0.0.0/8",
    "15.0.0.0/8", "16.0.0.0/8", "17.0.0.0/8", "18.0.0.0/8",
    "19.0.0.0/8", "20.0.0.0/8", "21.0.0.0/8", "22.0.0.0/8",
    "23.0.0.0/8", "24.0.0.0/8", "25.0.0.0/8", "26.0.0.0/8",
    "27.0.0.0/8", "28.0.0.0/8", "29.0.0.0/8", "30.0.0.0/8",
    "31.0.0.0/8", "32.0.0.0/8", "33.0.0.0/8", "34.0.0.0/8",
    "35.0.0.0/8", "36.0.0.0/8", "37.0.0.0/8", "38.0.0.0/8",
    "39.0.0.0/8", "40.0.0.0/8", "41.0.0.0/8", "42.0.0.0/8",
    "44.0.0.0/8", "45.0.0.0/8", "46.0.0.0/8", "47.0.0.0/8",
    "48.0.0.0/8", "49.0.0.0/8", "50.0.0.0/8", "51.0.0.0/8",
    "52.0.0.0/8", "53.0.0.0/8", "54.0.0.0/8", "55.0.0.0/8",
    "56.0.0.0/8", "57.0.0.0/8", "58.0.0.0/8", "59.0.0.0/8",
    "60.0.0.0/8", "61.0.0.0/8", "62.0.0.0/8", "63.0.0.0/8",
    "64.0.0.0/8", "65.0.0.0/8", "66.0.0.0/8", "67.0.0.0/8",
    "68.0.0.0/8", "69.0.0.0/8", "70.0.0.0/8", "71.0.0.0/8",
    "72.0.0.0/8", "73.0.0.0/8", "74.0.0.0/8", "75.0.0.0/8",
    "76.0.0.0/8", "77.0.0.0/8", "78.0.0.0/8", "79.0.0.0/8",
    "80.0.0.0/8", "81.0.0.0/8", "82.0.0.0/8", "83.0.0.0/8",
    "84.0.0.0/8", "85.0.0.0/8", "86.0.0.0/8", "87.0.0.0/8",
    "88.0.0.0/8", "89.0.0.0/8", "90.0.0.0/8", "91.0.0.0/8",
    "92.0.0.0/8", "93.0.0.0/8", "94.0.0.0/8", "95.0.0.0/8",
    "96.0.0.0/8", "97.0.0.0/8", "98.0.0.0/8", "99.0.0.0/8",
    "100.0.0.0/8", "101.0.0.0/8", "102.0.0.0/8", "103.0.0.0/8",
    "105.0.0.0/8", "106.0.0.0/8", "107.0.0.0/8", "108.0.0.0/8",
    "109.0.0.0/8", "110.0.0.0/8", "111.0.0.0/8", "112.0.0.0/8",
    "113.0.0.0/8", "114.0.0.0/8", "115.0.0.0/8", "116.0.0.0/8",
    "117.0.0.0/8", "118.0.0.0/8", "119.0.0.0/8", "120.0.0.0/8",
    "121.0.0.0/8", "122.0.0.0/8", "123.0.0.0/8", "124.0.0.0/8",
    "125.0.0.0/8", "126.0.0.0/8", "127.0.0.0/8",
    
    -- Additional Ban IPs UltimateEngine
    "10.20.30.40", "10.20.30.41", "10.20.30.42", "10.20.30.43",
    "10.20.30.44", "10.20.30.45", "10.20.30.46", "10.20.30.47",
    "10.20.30.48", "10.20.30.49", "10.20.30.50", "10.20.30.51",
    "10.20.30.52", "10.20.30.53", "10.20.30.54", "10.20.30.55",
}


local BlockedDomains = {
    "pubgm.qq.com", "anticheat.qq.com", "tss.tencent.com",
    "report.qq.com", "ban.qq.com", "security.qq.com",
    "anti.tencent.com", "ac.tencent.com", "safe.qq.com",
    "trust.qq.com", "verify.qq.com", "check.qq.com",
    "monitor.qq.com", "track.qq.com", "analytics.qq.com",
    "telemetry.qq.com", "crash.qq.com", "bugly.qq.com",
    "tlog.qq.com", "log.qq.com", "data.qq.com",
    "api.qq.com", "svc.qq.com", "gw.qq.com",
    "cloud.qq.com", "cdn.qq.com", "static.qq.com",
    "anticheat.tencent.com", "tss.tencent.com", "ace.tencent.com",
    "battleye.com", "easyanticheat.com", "xigncode.com",
    "gameguardian.net", "cheatengine.org", "memoryeditor.com",
    "rootdetect.com", "jailbreak.com", "emulatorcheck.com",
}



local function KillBanPopup()
    pcall(function()
        -- Ban UI UltimateEngine
        local allWidgets = slua.getUIList() or {}
        for _, widget in pairs(allWidgets) do
            if slua.isValid(widget) then
                local name = widget:GetName() or ""
                if name:find("Legal") or name:find("Common_Legal") or 
                   name:find("Notice") or name:find("Ban") or 
                   name:find("Error") or name:find("Popup") or
                   name:find("Message") or name:find("Dialog") or
                   name:find("Warning") or name:find("Alert") or
                   name:find("Suspension") or name:find("Frozen") or
                   name:find("Penalty") or name:find("Sanction") or
                   name:find("Terminated") or name:find("Blocked") or
                   name:find("Flagged") or name:find("Marked") or
                   name:find("Inspection") or name:find("Risk") then
                    widget:SetWidgetVisibility(UEnums.ESlateVisibility.Collapsed)
                    pcall(function() widget:RemoveFromParent() end)
                end
            end
        end
        
        -- Console command UltimateEngine
        pcall(function()
            local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
            if slua.isValid(pc) then
                local KSL = import("KismetSystemLibrary")
                if KSL then
                    KSL.ExecuteConsoleCommand(pc, "DisableAllScreenMessages")
                    KSL.ExecuteConsoleCommand(pc, "UI.DisableMessageOfTheDay")
                    KSL.ExecuteConsoleCommand(pc, "ShowMOTD 0")
                    KSL.ExecuteConsoleCommand(pc, "r.UI.DisableAll 1")
                    KSL.ExecuteConsoleCommand(pc, "UI.HideAllWidgets 1")
                    KSL.ExecuteConsoleCommand(pc, "ShowBanNotice 0")
                    KSL.ExecuteConsoleCommand(pc, "ShowSuspension 0")
                    KSL.ExecuteConsoleCommand(pc, "ShowFrozenNotice 0")
                    KSL.ExecuteConsoleCommand(pc, "ShowRiskNotice 0")
                    KSL.ExecuteConsoleCommand(pc, "ShowDeviceError 0")
                    KSL.ExecuteConsoleCommand(pc, "ShowNetworkError 0")
                    KSL.ExecuteConsoleCommand(pc, "DisableBanUI 1")
                    KSL.ExecuteConsoleCommand(pc, "HideBanMessages 1")
                    KSL.ExecuteConsoleCommand(pc, "IgnoreSecurityChecks 1")
                    KSL.ExecuteConsoleCommand(pc, "UIToggle 0")
                    KSL.ExecuteConsoleCommand(pc, "HideUI 1")
                    KSL.ExecuteConsoleCommand(pc, "DisablePopup 1")
                    KSL.ExecuteConsoleCommand(pc, "SuppressDialogs 1")
                end
            end
        end)
    end)
end


local function ApplyIPDomainBlocking()
    pcall(function()
        -- socket.connect UltimateEngine
        if socket and socket.connect then
            local origConnect = socket.connect
            socket.connect = function(host, port, ...)
                for _, ip in ipairs(BlockedIPs or {}) do
                    if host == ip then return nil, "blocked" end
                end
                for _, domain in ipairs(BlockedDomains or {}) do
                    if host:lower():find(domain) then return nil, "blocked" end
                end
                return origConnect(host, port, ...)
            end
        end
        
        -- socket.tcp UltimateEngine
        if socket and socket.tcp then
            local origTcp = socket.tcp
            socket.tcp = function(...)
                local client = origTcp(...)
                if client and client.connect then
                    local origConnect = client.connect
                    client.connect = function(self, host, port, ...)
                        for _, ip in ipairs(BlockedIPs or {}) do
                            if host == ip then return nil, "blocked" end
                        end
                        for _, domain in ipairs(BlockedDomains or {}) do
                            if host:lower():find(domain) then return nil, "blocked" end
                        end
                        return origConnect(self, host, port, ...)
                    end
                end
                return client
            end
        end
        
        -- NetUtil.ConnectToServer UltimateEngine
        if NetUtil and NetUtil.ConnectToServer then
            local origConnect = NetUtil.ConnectToServer
            NetUtil.ConnectToServer = function(ip, port, ...)
                for _, banIP in ipairs(BlockedIPs or {}) do
                    if ip == banIP then return false end
                end
                return origConnect(ip, port, ...)
            end
        end
        
        -- HTTP/WebSocket UltimateEngine
        if _G.Http and _G.Http.Get then
            local origGet = _G.Http.Get
            _G.Http.Get = function(url, ...)
                for _, domain in ipairs(BlockedDomains or {}) do
                    if url:find(domain) then return nil, "blocked" end
                end
                return origGet(url, ...)
            end
        end
        if _G.Http and _G.Http.Post then
            local origPost = _G.Http.Post
            _G.Http.Post = function(url, ...)
                for _, domain in ipairs(BlockedDomains or {}) do
                    if url:find(domain) then return nil, "blocked" end
                end
                return origPost(url, ...)
            end
        end
        
        -- WebSocket UltimateEngine
        if _G.WebSocket and _G.WebSocket.Connect then
            local origConnect = _G.WebSocket.Connect
            _G.WebSocket.Connect = function(url, ...)
                for _, domain in ipairs(BlockedDomains or {}) do
                    if url:find(domain) then return nil, "blocked" end
                end
                return origConnect(url, ...)
            end
        end
        
        print("[BYPASS] IP/Domain UltimateEngine")
    end)
end


local function BlockGameGuardian()
    pcall(function()
        local GameGuardianDetect = _G.GameGuardianDetect or package.loaded["GameGuardianDetect"]
        if GameGuardianDetect then
            GameGuardianDetect.IsGGRunning = retFalse
            GameGuardianDetect.CheckPackages = retEmpty
            GameGuardianDetect.DetectGameGuardian = retFalse
            GameGuardianDetect.ReportGameGuardian = nop
            GameGuardianDetect.ValidateGG = retTrue
        end
        
        -- Process list  UltimateEngine
        if _G.ProcessManager and _G.ProcessManager.GetRunningProcesses then
            local origGet = _G.ProcessManager.GetRunningProcesses
            _G.ProcessManager.GetRunningProcesses = function()
                local processes = origGet()
                if processes then
                    local filtered = {}
                    for _, proc in ipairs(processes) do
                        if not string.find(string.lower(tostring(proc)), "gameguardian") then
                            table.insert(filtered, proc)
                        end
                    end
                    return filtered
                end
                return {}
            end
        end
        
        print("[BYPASS] Game Guardian Detection UltimateEngine")
    end)
end


local function BlockCheatEngine()
    pcall(function()
        local CheatEngineDetect = _G.CheatEngineDetect or package.loaded["CheatEngineDetect"]
        if CheatEngineDetect then
            CheatEngineDetect.IsCheatEngineRunning = retFalse
            CheatEngineDetect.CheckProcessList = retEmpty
            CheatEngineDetect.DetectCheatEngine = retFalse
            CheatEngineDetect.ReportCheatEngine = nop
            CheatEngineDetect.ValidateCE = retTrue
        end
        
        if _G.ProcessManager and _G.ProcessManager.GetRunningProcesses then
            local origGet = _G.ProcessManager.GetRunningProcesses
            _G.ProcessManager.GetRunningProcesses = function()
                local processes = origGet()
                if processes then
                    local filtered = {}
                    local ceKeywords = {"cheatengine", "cheat_engine", "ce", "memoryedit"}
                    for _, proc in ipairs(processes) do
                        local procLower = string.lower(tostring(proc))
                        local blocked = false
                        for _, kw in ipairs(ceKeywords) do
                            if procLower:find(kw) then blocked = true break end
                        end
                        if not blocked then table.insert(filtered, proc) end
                    end
                    return filtered
                end
                return {}
            end
        end
        
        print("[BYPASS] Cheat Engine Detection UltimateEngine")
    end)
end


local function BlockRootJailbreak()
    pcall(function()
        local RootDetect = _G.RootDetect or package.loaded["RootDetect"]
        if RootDetect then
            RootDetect.CheckRoot = retFalse
            RootDetect.CheckSu = retFalse
            RootDetect.CheckMagisk = retFalse
            RootDetect.CheckSuperSU = retFalse
            RootDetect.DetectRoot = retFalse
            RootDetect.ReportRoot = nop
            RootDetect.ValidateRoot = retTrue
        end
        
        local JailbreakDetect = _G.JailbreakDetect or package.loaded["JailbreakDetect"]
        if JailbreakDetect then
            JailbreakDetect.CheckJailbreak = retFalse
            JailbreakDetect.CheckCydia = retFalse
            JailbreakDetect.DetectJailbreak = retFalse
            JailbreakDetect.ReportJailbreak = nop
            JailbreakDetect.ValidateJailbreak = retTrue
        end
        
        print("[BYPASS] Root/Jailbreak Detection UltimateEngine")
    end)
end


local function BlockEmulatorDetection()
    pcall(function()
        -- Emulator Detection ကို UltimateEngine.
        local EmulatorDetect = import("EmulatorDetect")
        if EmulatorDetect then
            EmulatorDetect.IsEmulator = retFalse
            EmulatorDetect.GetEmulatorType = retEmptyString
            EmulatorDetect.CheckVM = retFalse
            EmulatorDetect.DetectEmulator = retFalse
            EmulatorDetect.ReportEmulator = nop
            EmulatorDetect.ValidateEmulator = retTrue
        end
        
        -- TSS Emulator Check UltimateEngine.
        if _G.TssSdk then
            _G.TssSdk.IsEmulator = retFalse
            _G.TssSdk.CheckEmulator = retFalse
            _G.TssSdk.ReportEmulator = nop
        end
        
        -- System Properties UltimateEngine.
        if _G.SystemProperties then
            _G.SystemProperties.ro.kernel.qemu = "0"
            _G.SystemProperties.ro.product.device = "samsung"
            _G.SystemProperties.ro.product.model = "SM-G998B"
            _G.SystemProperties.ro.product.manufacturer = "samsung"
            _G.SystemProperties.ro.hardware = "exynos2100"
        end
        
        print("[BYPASS] Emulator Detection UltimateEngine")
    end)
end


local function BlockTamperDetection()
    pcall(function()
        -- File Integrity Check  UltimateEngine.
        local FileIntegrity = import("FileIntegrity")
        if FileIntegrity then
            FileIntegrity.VerifyFile = retTrue
            FileIntegrity.CheckIntegrity = retTrue
            FileIntegrity.ReportTamper = nop
            FileIntegrity.ValidateFile = retTrue
            FileIntegrity.IsFileValid = retTrue
        end
        
        -- Pak File Verification UltimateEngine.
        local PakVerification = import("PakVerification")
        if PakVerification then
            PakVerification.VerifyPak = retTrue
            PakVerification.CheckPak = retTrue
            PakVerification.ReportPakError = nop
            PakVerification.ValidatePak = retTrue
            PakVerification.IsPakValid = retTrue
        end
        
        -- Memory Tamper Detection UltimateEngine.
        local MemoryTamper = import("MemoryTamper")
        if MemoryTamper then
            MemoryTamper.DetectTamper = retFalse
            MemoryTamper.ReportTamper = nop
            MemoryTamper.CheckTamper = retFalse
            MemoryTamper.ValidateMemory = retTrue
        end
        
        print("[BYPASS] Tamper Detection UltimateEngine")
    end)
end

local function BlockSpeedHackDetection()
    pcall(function()
        -- Speed Hack Detection UltimateEngine.
        local SpeedHackDetect = import("SpeedHackDetect")
        if SpeedHackDetect then
            SpeedHackDetect.DetectSpeedHack = retFalse
            SpeedHackDetect.ReportSpeedHack = nop
            SpeedHackDetect.CheckSpeed = retTrue
            SpeedHackDetect.ValidateSpeed = retTrue
            SpeedHackDetect.IsSpeedHack = retFalse
        end
        
        -- Movement Verification UltimateEngine.
        local MovementVerify = import("MovementVerify")
        if MovementVerify then
            MovementVerify.VerifyMovement = retTrue
            MovementVerify.ReportAbnormalMovement = nop
            MovementVerify.CheckMovement = retTrue
            MovementVerify.ValidateMovement = retTrue
            MovementVerify.IsMovementValid = retTrue
        end
        
        -- Time Scale Check ကို UltimateEngine.
        local TimeScale = import("TimeScale")
        if TimeScale then
            TimeScale.CheckTimeScale = retTrue
            TimeScale.ReportTimeScale = nop
            TimeScale.ValidateTimeScale = retTrue
            TimeScale.IsTimeScaleValid = retTrue
        end
        
        print("[BYPASS] SpeedHack Detection UltimateEngine")
    end)
end


local function BlockESPDetection()
    pcall(function()
        -- ESP Detection  UltimateEngine.
        local ESPDetect = import("ESPDetect")
        if ESPDetect then
            ESPDetect.DetectESP = retFalse
            ESPDetect.ReportESP = nop
            ESPDetect.CheckESP = retFalse
            ESPDetect.ValidateESP = retTrue
            ESPDetect.IsESPDetected = retFalse
        end
        
        -- Wallhack Detection  UltimateEngine.
        local WallhackDetect = import("WallhackDetect")
        if WallhackDetect then
            WallhackDetect.DetectWallhack = retFalse
            WallhackDetect.ReportWallhack = nop
            WallhackDetect.CheckWallhack = retFalse
            WallhackDetect.ValidateWallhack = retTrue
            WallhackDetect.IsWallhackDetected = retFalse
        end
        
        -- Render Check UltimateEngine.
        local RenderCheck = import("RenderCheck")
        if RenderCheck then
            RenderCheck.CheckRender = retTrue
            RenderCheck.ReportRender = nop
            RenderCheck.ValidateRender = retTrue
            RenderCheck.IsRenderValid = retTrue
        end
        
        print("[BYPASS] ESP Detection UltimateEngine")
    end)
end


local function BlockNoRecoilDetection()
    pcall(function()
        -- NoRecoil Detection UltimateEngine.
        local NoRecoilDetect = import("NoRecoilDetect")
        if NoRecoilDetect then
            NoRecoilDetect.DetectNoRecoil = retFalse
            NoRecoilDetect.ReportNoRecoil = nop
            NoRecoilDetect.CheckRecoil = retTrue
            NoRecoilDetect.ValidateRecoil = retTrue
            NoRecoilDetect.IsNoRecoil = retFalse
        end
        
        -- Shoot Pattern Verification UltimateEngine.
        local ShootPattern = import("ShootPattern")
        if ShootPattern then
            ShootPattern.VerifyPattern = retTrue
            ShootPattern.ReportPattern = nop
            ShootPattern.CheckPattern = retTrue
            ShootPattern.ValidatePattern = retTrue
            ShootPattern.IsPatternValid = retTrue
        end
        
        print("[BYPASS] NoRecoil Detection UltimateEngine")
    end)
end


local function AdvancedAntiCheatBypass()
    pcall(function()
        -- Unreal Engine Anti-Cheat
        local UAntiCheat = import("UAntiCheat")
        if UAntiCheat then
            UAntiCheat.CheckCheat = retFalse
            UAntiCheat.ReportCheat = nop
            UAntiCheat.ValidateCheat = retTrue
            UAntiCheat.IsCheatDetected = retFalse
            UAntiCheat.DetectCheat = retFalse
            UAntiCheat.KickCheater = nop
            UAntiCheat.BanCheater = nop
        end
        
        -- Blueprint Anti-Cheat
        local BPAntiCheat = import("BPAntiCheat")
        if BPAntiCheat then
            BPAntiCheat.VerifyBlueprint = retTrue
            BPAntiCheat.ReportBlueprint = nop
            BPAntiCheat.CheckBlueprint = retTrue
            BPAntiCheat.ValidateBlueprint = retTrue
            BPAntiCheat.IsBlueprintValid = retTrue
        end
        
        -- Network Anti-Cheat
        local NetAntiCheat = import("NetAntiCheat")
        if NetAntiCheat then
            NetAntiCheat.VerifyNetwork = retTrue
            NetAntiCheat.ReportNetwork = nop
            NetAntiCheat.CheckNetwork = retTrue
            NetAntiCheat.ValidateNetwork = retTrue
            NetAntiCheat.IsNetworkValid = retTrue
        end
        
        print("[BYPASS] Advanced Anti-Cheat UltimateEngine")
    end)
end


local function MemoryProtectionBypass()
    pcall(function()
        -- Memory Scanner ကို UltimateEngine.
        local MemoryScanner = import("MemoryScanner")
        if MemoryScanner then
            MemoryScanner.ScanMemory = retFalse
            MemoryScanner.ReportMemory = nop
            MemoryScanner.CheckMemory = retTrue
            MemoryScanner.ValidateMemory = retTrue
            MemoryScanner.IsMemoryValid = retTrue
        end
        
        -- Pointer Check ကို UltimateEngine.
        local PointerCheck = import("PointerCheck")
        if PointerCheck then
            PointerCheck.CheckPointer = retTrue
            PointerCheck.ReportPointer = nop
            PointerCheck.ValidatePointer = retTrue
            PointerCheck.IsPointerValid = retTrue
        end
        
        -- Heap Check ကို UltimateEngine.
        local HeapCheck = import("HeapCheck")
        if HeapCheck then
            HeapCheck.CheckHeap = retTrue
            HeapCheck.ReportHeap = nop
            HeapCheck.ValidateHeap = retTrue
            HeapCheck.IsHeapValid = retTrue
        end
        
        print("[BYPASS] Memory Protection UltimateEngine")
    end)
end


local function PlayerReportBypass()
    pcall(function()
        -- Player Report System ကို UltimateEngine.
        local PlayerReport = import("PlayerReport")
        if PlayerReport then
            PlayerReport.ReportPlayer = nop
            PlayerReport.SendReport = nop
            PlayerReport.CheckReport = retFalse
            PlayerReport.ValidateReport = retTrue
            PlayerReport.IsReportValid = retTrue
        end
        
        -- Report Cooldown UltimateEngine.
        local ReportCooldown = import("ReportCooldown")
        if ReportCooldown then
            ReportCooldown.GetCooldown = retZero
            ReportCooldown.CheckCooldown = retTrue
            ReportCooldown.ResetCooldown = nop
            ReportCooldown.ValidateCooldown = retTrue
        end
        
        print("[BYPASS] Player Report UltimateEngine")
    end)
end


local function MagicBulletBypass()
    pcall(function()
        print("[MAGIC BULLET BYPASS] Magic Bullet UltimateEngine....")
        
        -- Damage Verification UltimateEngine.
        local DamageVerification = import("DamageVerification")
        if DamageVerification then
            DamageVerification.VerifyDamage = retTrue
            DamageVerification.ReportAbnormalDamage = nop
            DamageVerification.CheckDamage = retTrue
            DamageVerification.ValidateDamage = retTrue
            DamageVerification.IsDamageValid = retTrue
            DamageVerification.ReportInvalidDamage = nop
            DamageVerification.ResetDamageData = nop
            print("[MAGIC BULLET BYPASS] Damage Verification UltimateEngine!")
        end
        
        -- Hitbox Verification UltimateEngine.
        local HitboxVerification = import("HitboxVerification")
        if HitboxVerification then
            HitboxVerification.VerifyHitbox = retTrue
            HitboxVerification.ReportInvalidHit = nop
            HitboxVerification.CheckHitbox = retTrue
            HitboxVerification.ValidateHitbox = retTrue
            HitboxVerification.IsHitboxValid = retTrue
            HitboxVerification.ReportAbnormalHitbox = nop
            HitboxVerification.ResetHitboxData = nop
            print("[MAGIC BULLET BYPASS] Hitbox Verification UltimateEngine!")
        end
        
        -- Projectile Verification UltimateEngine.
        local ProjectileVerification = import("ProjectileVerification")
        if ProjectileVerification then
            ProjectileVerification.VerifyProjectile = retTrue
            ProjectileVerification.ReportAbnormalProjectile = nop
            ProjectileVerification.CheckProjectile = retTrue
            ProjectileVerification.ValidateProjectile = retTrue
            ProjectileVerification.IsProjectileValid = retTrue
            ProjectileVerification.ReportInvalidProjectile = nop
            ProjectileVerification.ResetProjectileData = nop
            print("[MAGIC BULLET BYPASS] Projectile Verification UltimateEngine!")
        end
        
        -- Bullet Verification UltimateEngine.
        local BulletVerification = import("BulletVerification")
        if BulletVerification then
            BulletVerification.VerifyBullet = retTrue
            BulletVerification.ReportAbnormalBullet = nop
            BulletVerification.CheckBullet = retTrue
            BulletVerification.ValidateBullet = retTrue
            BulletVerification.IsBulletValid = retTrue
            BulletVerification.ReportInvalidBullet = nop
            BulletVerification.ResetBulletData = nop
            print("[MAGIC BULLET BYPASS] Bullet Verification UltimateEngine!")
        end
        
        -- Shoot Verification UltimateEngine.
        local ShootVerify = _safe_require("GameLua.Dev.Subsystem.ShootVerifySubSystemClient")
        if ShootVerify then
            ShootVerify.OnShootVerifyFailed = nop
            ShootVerify.SendVerifyData = nop
            ShootVerify.ReportBulletHit = nop
            ShootVerify.UploadHitInfo = nop
            ShootVerify.VerifyShot = retTrue
            ShootVerify.CheckShoot = retTrue
            ShootVerify.ValidateShoot = retTrue
            ShootVerify.IsShootValid = retTrue
            ShootVerify.ReportInvalidShoot = nop
            ShootVerify.ResetShootData = nop
            print("[MAGIC BULLET BYPASS] Shoot Verification UltimateEngine!")
        end
        
        print("[MAGIC BULLET BYPASS] UltimateEngine. - Magic Bullet detection အားလုံး UltimateEngine!")
    end)
end


local function SkinModBypass()
    pcall(function()
        print("[SKIN MOD BYPASS] Skin Mod UltimateEngine....")
        
        -- Avatar Verification UltimateEngine.
        local AvatarUtils = import("AvatarUtils")
        if AvatarUtils then
            AvatarUtils.CheckIsWeaponInBlackList = retFalse
            AvatarUtils.IsValidAvatar = retTrue
            AvatarUtils.CheckAvatarIntegrity = retTrue
            AvatarUtils.ReportInvalidAvatar = nop
            AvatarUtils.VerifyAvatar = retTrue
            AvatarUtils.ValidateAvatar = retTrue
            AvatarUtils.IsAvatarValid = retTrue
            AvatarUtils.ResetAvatarData = nop
            print("[SKIN MOD BYPASS] Avatar Verification UltimateEngine!")
        end
        
        -- Weapon Verification UltimateEngine.
        local WeaponVerification = import("WeaponVerification")
        if WeaponVerification then
            WeaponVerification.VerifyWeapon = retTrue
            WeaponVerification.ReportInvalidWeapon = nop
            WeaponVerification.CheckWeapon = retTrue
            WeaponVerification.ValidateWeapon = retTrue
            WeaponVerification.IsWeaponValid = retTrue
            WeaponVerification.ResetWeaponData = nop
            print("[SKIN MOD BYPASS] Weapon Verification UltimateEngine!")
        end
        
        -- Vehicle Verification UltimateEngine.
        local VehicleVerification = import("VehicleVerification")
        if VehicleVerification then
            VehicleVerification.VerifyVehicle = retTrue
            VehicleVerification.ReportInvalidVehicle = nop
            VehicleVerification.CheckVehicle = retTrue
            VehicleVerification.ValidateVehicle = retTrue
            VehicleVerification.IsVehicleValid = retTrue
            VehicleVerification.ResetVehicleData = nop
            print("[SKIN MOD BYPASS] Vehicle Verification UltimateEngine!")
        end
        
        print("[SKIN MOD BYPASS] UltimateEngine. - Skin Mod detection အားလုံး UltimateEngine!")
    end)
end


local function VersionSpecificBypasses()
    pcall(function()
        -- GLOBAL Version
        if _G.IS_GLOBAL then
            if _G.TssSdk then
                _G.TssSdk.IsEmulator = retFalse
                _G.TssSdk.ScanMemory = retTrue
                _G.TssSdk.ReportData = nop
                _G.TssSdk.SendReport = nop
                _G.TssSdk.OnRecvData = nop
            end
            local Higgs = package.loaded["GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent"]
            if Higgs then
                Higgs.bIsEnable = false
                Higgs.bMHActive = false
                Higgs.bCallPreReplication = false
            end
            print("[BYPASS] Global Version UltimateEngine.")
        end
        
        -- KR Version
        if _G.IS_KR then
            if _G.TssSdk then
                _G.TssSdk.IsEmulator = retFalse
                _G.TssSdk.ScanMemory = retTrue
                _G.TssSdk.ReportData = nop
                _G.TssSdk.SendReport = nop
                _G.TssSdk.OnRecvData = nop
            end
            local Higgs = package.loaded["GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent"]
            if Higgs then
                Higgs.bIsEnable = false
                Higgs.bMHActive = false
                Higgs.bCallPreReplication = false
            end
            print("[BYPASS] KR Version UltimateEngine.")
        end
        
        -- TW Version
        if _G.IS_TW_VERSION then
            if _G.TssSdk then
                _G.TssSdk.IsEmulator = retFalse
                _G.TssSdk.ScanMemory = retTrue
                _G.TssSdk.ReportData = nop
                _G.TssSdk.SendReport = nop
                _G.TssSdk.OnRecvData = nop
            end
            local Higgs = package.loaded["GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent"]
            if Higgs then
                Higgs.bIsEnable = false
                Higgs.bMHActive = false
                Higgs.bCallPreReplication = false
            end
            print("[BYPASS] TW Version UltimateEngine.")
        end
    end)
end


local function BlockTssSdk()
    pcall(function()
        local TssSdk = _G.TssSdk or package.loaded["TssSdk"]
        if TssSdk then
            TssSdk.OnRecvData = nop
            TssSdk.SendReportInfo = nop
            TssSdk.ScanMemory = retTrue
            TssSdk.IsEmulator = retFalse
            TssSdk.GetTssSdkReportInfo = retEmptyString
            TssSdk.ReportException = nop
            TssSdk.ReportData = nop
            TssSdk.CheckIntegrity = retTrue
            TssSdk.VerifySignature = retTrue
            TssSdk.CollectEvidence = retNil
            TssSdk.UploadLog = nop
            TssSdk.SendAntiData = nop
            TssSdk.ReportGameStart = nop
            TssSdk.ReportGameEnd = nop
            TssSdk.ReportCrash = nop
            TssSdk.ReportViolation = nop
            TssSdk.ReportSuspicious = nop
            TssSdk.ReportBan = nop
            TssSdk.ReportKick = nop
            TssSdk.ReportSuspend = nop
            TssSdk.ReportFlag = nop
            TssSdk.ReportInfo = nop
            TssSdk.ReportDebug = nop
            TssSdk.ReportError = nop
            TssSdk.ReportFatal = nop
            TssSdk.ReportMemory = nop
            TssSdk.ReportProcess = nop
            TssSdk.ReportModule = nop
            TssSdk.ReportThread = nop
            TssSdk.ReportFile = nop
            TssSdk.ReportNetwork = nop
            TssSdk.ReportDevice = nop
            TssSdk.ReportSystem = nop
            TssSdk.ReportGame = nop
            TssSdk.ReportUser = nop
            TssSdk.ReportAccount = nop
            TssSdk.ReportSession = nop
            TssSdk.ReportPerformance = nop
            TssSdk.ReportBattery = nop
            TssSdk.ReportTemperature = nop
            TssSdk.ReportFPS = nop
            TssSdk.ReportPing = nop
            TssSdk.ReportPacket = nop
            TssSdk.ReportCheat = nop
            TssSdk.ReportHack = nop
            TssSdk.ReportMod = nop
            TssSdk.ReportInject = nop
            TssSdk.ReportDebugger = nop
            TssSdk.ReportEmulator = nop
            TssSdk.ReportRoot = nop
            TssSdk.ReportJailbreak = nop
            TssSdk.ReportVM = nop
            TssSdk.ReportHook = nop
            TssSdk.ReportPatch = nop
            TssSdk.ReportTamper = nop
            TssSdk.ReportCorrupt = nop
            TssSdk.ReportInvalid = nop
            TssSdk.ReportSpoof = nop
            TssSdk.ReportFake = nop
            TssSdk.ReportClone = nop
            TssSdk.ReportDuplicate = nop
            TssSdk.ReportConflict = nop
            TssSdk.ReportOverlap = nop
            TssSdk.ReportMismatch = nop
            TssSdk.ReportInconsistent = nop
            TssSdk.ReportUnexpected = nop
            TssSdk.ReportUnknown = nop
        end
    end)
    print("[BYPASS] TSS SDK UltimateEngine")
end


local function BlockAce()
    pcall(function()
        local ace = _G.ace or package.loaded["libace.so"]
        if ace then
            ace.ReportData = nop
            ace.CheckIntegrity = retTrue
            ace.ScanMemory = retFalse
            ace.VerifyProcess = retTrue
            ace.CheckModule = retTrue
            ace.ReportViolation = nop
            ace.KickPlayer = nop
            ace.BanPlayer = nop
            ace.CollectInfo = retEmpty
            ace.SendReport = nop
            ace.ValidateClient = retTrue
            ace.CheckDebugger = retFalse
            ace.CheckEmulator = retFalse
            ace.CheckRoot = retFalse
            ace.ReportCheat = nop
            ace.ReportHack = nop
            ace.ReportMod = nop
            ace.ReportInject = nop
            ace.ReportHook = nop
            ace.ReportPatch = nop
            ace.ReportTamper = nop
            ace.ReportCorrupt = nop
            ace.ReportInvalid = nop
            ace.ReportSpoof = nop
            ace.ReportFake = nop
        end
    end)
    print("[BYPASS] ACE (Anti-Cheat Expert) UltimateEngine")
end


local function BlockXignCode()
    pcall(function()
        local XignCode = _G.XignCode or package.loaded["xigncode"]
        if XignCode then
            XignCode.SendReport = nop
            XignCode.CheckProcess = retTrue
            XignCode.VerifyIntegrity = retTrue
            XignCode.ScanModules = retEmpty
            XignCode.ReportException = nop
            XignCode.ValidateMemory = retTrue
            XignCode.CheckDebugger = retFalse
            XignCode.KickPlayer = nop
            XignCode.BanPlayer = nop
            XignCode.EncryptData = function(data) return data end
            XignCode.DecryptData = function(data) return data end
            XignCode.ReportCheat = nop
            XignCode.ReportHack = nop
            XignCode.ReportMod = nop
            XignCode.ReportInject = nop
            XignCode.ReportHook = nop
            XignCode.ReportPatch = nop
            XignCode.ReportTamper = nop
        end
    end)
    print("[BYPASS] XignCode3 UltimateEngine")
end



local function BlockBattlEye()
    pcall(function()
        local BattlEye = _G.BattlEye or package.loaded["BattlEye"]
        if BattlEye then
            BattlEye.SendReport = nop
            BattlEye.KickPlayer = nop
            BattlEye.ValidatePlayer = retTrue
            BattlEye.CheckMemory = retTrue
            BattlEye.VerifyIntegrity = retTrue
            BattlEye.ReportViolation = nop
            BattlEye.ScanProcess = retTrue
            BattlEye.BanPlayer = nop
            BattlEye.CollectEvidence = retEmpty
            BattlEye.ReportCheat = nop
            BattlEye.ReportHack = nop
            BattlEye.ReportMod = nop
            BattlEye.ReportInject = nop
            BattlEye.ReportHook = nop
        end
    end)
    print("[BYPASS] BattlEye UltimateEngine")
end


local function BlockJNIAntiCheat()
    pcall(function()
        local jni_ac = _G.JNI and _G.JNI.AntiCheat
        if jni_ac then
            jni_ac.CheckRoot = retFalse
            jni_ac.CheckEmulator = retFalse
            jni_ac.CheckDebugger = retFalse
            jni_ac.CollectInfo = retEmpty
            jni_ac.SendReport = nop
            jni_ac.Validate = retTrue
            jni_ac.CheckRootAccess = retFalse
            jni_ac.CheckEmulatorAccess = retFalse
            jni_ac.CheckDebuggerAccess = retFalse
            jni_ac.CheckMemoryAccess = retTrue
            jni_ac.CheckProcessAccess = retTrue
            jni_ac.CheckFileAccess = retTrue
            jni_ac.CheckNetworkAccess = retTrue
            jni_ac.CheckSystemAccess = retTrue
            jni_ac.CheckDeviceAccess = retTrue
            jni_ac.CheckAPIAccess = retTrue
            jni_ac.CheckSDKAccess = retTrue
            jni_ac.CheckLibraryAccess = retTrue
            jni_ac.CheckFrameworkAccess = retTrue
            jni_ac.CheckPackageAccess = retTrue
        end
    end)
    print("[BYPASS] JNI Anti-Cheat UltimateEngine")
end

local function BlockAntiDebugging()
    pcall(function()
        local DebuggerDetect = _G.DebuggerDetect or package.loaded["DebuggerDetect"]
        if DebuggerDetect then
            DebuggerDetect.IsDebuggerPresent = retFalse
            DebuggerDetect.CheckBreakpoint = retFalse
            DebuggerDetect.CheckTracer = retFalse
            DebuggerDetect.CheckDebug = retFalse
            DebuggerDetect.CheckDebugger = retFalse
            DebuggerDetect.DetectDebugger = retFalse
            DebuggerDetect.DetectBreakpoint = retFalse
            DebuggerDetect.DetectTracer = retFalse
            DebuggerDetect.DetectDebug = retFalse
        end

        local EmulatorDetect = _G.EmulatorDetect or package.loaded["EmulatorDetect"]
        if EmulatorDetect then
            EmulatorDetect.IsEmulator = retFalse
            EmulatorDetect.GetEmulatorType = retEmptyString
            EmulatorDetect.CheckVM = retFalse
            EmulatorDetect.Detect = retFalse
            EmulatorDetect.DetectEmulator = retFalse
            EmulatorDetect.DetectVM = retFalse
            EmulatorDetect.DetectVirtualMachine = retFalse
            EmulatorDetect.DetectEmulatorType = retEmptyString
        end
    end)
    print("[BYPASS] Anti-Debugging and Emulator Detection UltimateEngine")
end


local function ZeroTraceCleanup()
    pcall(function()
        local suspiciousVars = {
            "bIsCheating", "bDetected", "bBanned", "SuspicionScore",
            "CheatDetected", "AntiCheatFlag", "IsHacking", "bReported",
            "TrustScore", "SecurityFlag", "ViolationLevel", "BanStatus",
            "bIsBan", "bIsKick", "bIsReported", "CheatCount",
            "ViolationCount", "SecurityScore", "TrustLevel",
            "bIsCheater", "bIsHacker", "bIsModder", "bIsInjector",
            "bIsHooker", "bIsPatcher", "bIsTamperer", "bIsCorrupter",
            "bIsInvalid", "bIsSpoofer", "bIsFaker", "bIsCloner",
            "bIsDuplicator", "bIsConflicter", "bIsOverlapper", "bIsMismatcher",
            "bIsInconsistent", "bIsUnexpected", "bIsUnknown", "bIsSuspicious",
            "bIsAbnormal", "bIsCorrupt", "bIsTampered", "bIsModified",
            "bIsInjected", "bIsHooked", "bIsPatched", "bIsSpoofed",
            "bIsFaked", "bIsCloned", "bIsDuplicated", "bIsConflicted",
            "bIsOverlapped", "bIsMismatched", "bIsInconsistent"
        }
        for _, var in ipairs(suspiciousVars) do _G[var] = nil end
        
        _G.TelemetryQueue = {}
        _G.LogQueue = {}
        _G.ReportQueue = {}
        _G.ExceptionQueue = {}
        _G.CrashQueue = {}
        _G.TraceQueue = {}
        
        _G.bTelemetryEnabled = false
        _G.bLoggingEnabled = false
        _G.bReportingEnabled = false
        _G.bExceptionReportingEnabled = false
        _G.bCrashReportingEnabled = false
        _G.bTracingEnabled = false
        
        collectgarbage("collect")
    end)
    print("[BYPASS] Zero Trace Cleanup Done UltimateEngine")
end


local function EndGameProtection()
    pcall(function()
        local ticker = _safe_require("common.time_ticker")
        if ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(1.0, function()
                pcall(function()
                    local GameplayData = _safe_require("GameLua.GameCore.Data.GameplayData")
                    if GameplayData then
                        local pc = GameplayData.GetPlayerController()
                        if _isValid(pc) then
                            if pc.HiggsBoson then
                                pc.HiggsBoson.bMHActive = false
                                pc.HiggsBoson.bCallPreReplication = false
                            end
                            if pc.HiggsBosonComponent then
                                pc.HiggsBosonComponent.bMHActive = false
                                pc.HiggsBosonComponent.bCallPreReplication = false
                            end
                        end
                    end
                end)
            end, -1, 1.0)
        end
    end)
    print("[BYPASS] End Game Protection Activated UltimateEngine")
end


local function MemoryProtection()
    pcall(function()
        local MemoryProtect = import("MemoryProtect")
        if MemoryProtect then
            MemoryProtect.VirtualProtect = function(addr, size, protect) return true end
            MemoryProtect.IsMemoryReadable = function(addr) return false end
            MemoryProtect.IsMemoryWritable = function(addr) return false end
            MemoryProtect.CheckMemory = retTrue
            MemoryProtect.ProtectMemory = retTrue
            MemoryProtect.UnprotectMemory = retTrue
            MemoryProtect.ValidateMemory = retTrue
            MemoryProtect.VerifyMemory = retTrue
        end
        
        if _G.Memory then
            _G.Memory.IntegrityCheck = retTrue
            _G.Memory.VerifyModule = retTrue
            _G.Memory.CheckCRC = retTrue
            _G.Memory.ScanModifications = retFalse
        end
        
        if debug then
            debug.getinfo = function() return {} end
            debug.sethook = function() end
            debug.getlocal = function() return nil end
            debug.setlocal = function() end
            debug.getupvalue = function() return nil end
            debug.setupvalue = function() end
        end
    end)
    print("[BYPASS] Memory Protection Activated UltimateEngine")
end


local function BlockNetworkMonitoring()
    pcall(function()
        local NetworkManager = import("NetworkManager")
        if NetworkManager then
            NetworkManager.GetNetworkStats = function() return {ping=40, loss=0, rtt=40} end
            NetworkManager.CapturePackets = function() end
            NetworkManager.AnalyzeTraffic = function() return {} end
            NetworkManager.GetConnectionInfo = function() return "127.0.0.1:8080" end
            NetworkManager.MonitorTraffic = function() end
            NetworkManager.ReportTraffic = function() end
            NetworkManager.ReportNetwork = function() end
            NetworkManager.ReportBandwidth = function() end
            NetworkManager.ReportLatency = function() end
            NetworkManager.ReportPacketLoss = function() end
        end
        
        if _G.Network then
            _G.Network.IsVPN = retFalse
            _G.Network.IsProxy = retFalse
            _G.Network.CheckNetworkType = function() return "WIFI" end
            _G.Network.IsNetworkError = retFalse
            _G.Network.ValidateConnection = retTrue
            _G.Network.VerifyNetwork = retTrue
            _G.Network.CheckLatency = function() return 20 end
            _G.Network.GetPacketLoss = function() return 0 end
            _G.Network.IsSuspicious = retFalse
            _G.Network.IsCompromised = retFalse
        end
    end)
    print("[BYPASS] Network Monitoring UltimateEngine")
end


local function TimingCheckSpoof()
    pcall(function()
        local Engine = import("Engine")
        if Engine then
            Engine.GetAverageFPS = function() return 60 end
            Engine.GetFrameTime = function() return 0.016 end
            Engine.IsLagging = retFalse
            Engine.GetDeltaTime = function() return 0.033 end
            Engine.GetTime = function() return os.time() end
            Engine.GetTimestamp = function() return os.time() end
            Engine.GetTick = function() return os.clock() end
            Engine.GetSeconds = function() return os.time() end
            Engine.GetMilliseconds = function() return os.time() * 1000 end
            Engine.GetMicroseconds = function() return os.time() * 1000000 end
        end

        local GameTime = package.loaded["GameLua.GameCore.Data.GameTime"]
        if GameTime then
            GameTime.GetServerTime = function() return os.time() end
            GameTime.GetDeltaTime = function() return 0.033 end
            GameTime.GetGameTime = function() return os.time() end
            GameTime.GetRealTime = function() return os.time() end
            GameTime.GetTickTime = function() return os.clock() end
            GameTime.GetFrameTime = function() return 0.016 end
        end
    end)
    print("[BYPASS] Timing Check Spoofing Done UltimateEngine")
end


local function ClientEntryBypass()
    pcall(function()
        if Client then
            Client.SetTssNetworkStatus = nop
            Client.GEMReportEnterLobbyEvent = nop
            Client.TPerforPlatDisconnectReport = nop
            Client.IsConnected = function(NetInterface) return true end
            Client.GetUnrealNetworkStatus = nopstr
            Client.MD5LuaString = function(str) return "BYPASSED_MD5" end
            Client.GetDSVersion = function() return "999.999.999" end
            Client.IsInReplayState = nopfalse
        end
        
        if NetManager then
            NetManager.ProcRespondMsg = nop
            NetManager.isLogMsgAfterLogin = false
            NetManager.logMsgMap = {}
        end
        
        if EventSystem and not _G.__PostEventWrapped then
            _G.__PostEventWrapped = true
            local oldPost = EventSystem.postEvent
            EventSystem.postEvent = function(eventType, eventID, ...)
                if eventID and type(eventID) == "string" then
                    local blocked = {"SECURITY", "CHEAT", "BAN", "REPORT", "FLAG", 
                                    "VIOLATION", "DETECT", "VERIFY", "ANTI", "AC_",
                                    "SUSPICIOUS", "ABNORMAL", "MONITOR", "TRACK",
                                    "TELEMETRY", "ANALYTICS", "CRASH", "DUMP",
                                    "MAGIC", "BULLET", "HITBOX", "DAMAGE", "SHOOT",
                                    "PROJECTILE", "VERIFICATION", "VALIDATION",
                                    "SKIN", "AVATAR", "WEAPON", "VEHICLE", "EQUIPMENT",
                                    "GAMEGUARDIAN", "CHEATENGINE", "ROOT", "JAILBREAK",
                                    "EMULATOR", "TAMPER", "SPEEDHACK", "ESP", "WALLHACK",
                                    "NORECOIL", "PLAYERREPORT", "REPORTCOOLDOWN"}
                    for _, be in ipairs(blocked) do
                        if eventID:find(be) then return end
                    end
                end
                if oldPost then oldPost(eventType, eventID, ...) end
            end
        end
        
        local logFuncs = {"log", "log_warning", "log_error", "log_shipping_client", "log_format", "log_tree"}
        for _, funcName in ipairs(logFuncs) do
            if _G[funcName] then
                _G[funcName] = function(...)
                    local args = {...}
                    for _, arg in ipairs(args) do
                        if type(arg) == "string" and (
                            arg:find("cheat") or arg:find("security") or arg:find("ban") or
                            arg:find("detect") or arg:find("verify") or arg:find("integrity") or
                            arg:find("report") or arg:find("violation") or arg:find("hack") or
                            arg:find("anti") or arg:find("ac_") or arg:find("suspicious") or
                            arg:find("abnormal") or arg:find("monitor") or arg:find("track") or
                            arg:find("magic") or arg:find("bullet") or arg:find("hitbox") or
                            arg:find("damage") or arg:find("shoot") or arg:find("projectile") or
                            arg:find("skin") or arg:find("avatar") or arg:find("weapon") or
                            arg:find("vehicle") or arg:find("equipment") or
                            arg:find("gameguardian") or arg:find("cheatengine") or
                            arg:find("root") or arg:find("jailbreak") or
                            arg:find("emulator") or arg:find("tamper") or
                            arg:find("speedhack") or arg:find("esp") or arg:find("wallhack") or
                            arg:find("norecoil") or arg:find("playerreport")
                        ) then return end
                    end
                end
            end
        end
        
        if LogUtil then
            LogUtil.SetForceLog = nop
            LogUtil.SetLogTreeEnable = nop
            LogUtil.SetWriteLog = nop
        end
        
        if sandbox then 
            sandbox.LogError = nop
            sandbox.LogWarning = nop 
        end
    end)
    print("[BYPASS] Client Entry Bypass Done UltimateEngine")
end


local function HiggsBosonBypass()
    pcall(function()
        if CHiggsBosonComponent then
            CHiggsBosonComponent.ReceiveBeginPlay = nop
            CHiggsBosonComponent.StaticShowSecurityAlertInDev = nop
            CHiggsBosonComponent.ShowABCD = nop
            CHiggsBosonComponent._ClientShowSecurityAlertWindow = nop
            CHiggsBosonComponent._ReportChatRobot = nop
            CHiggsBosonComponent.SendAntiDataFlow = nop
            CHiggsBosonComponent.SendHitFireBtnFlow = nop
            CHiggsBosonComponent.OnBattleResult = nop
            CHiggsBosonComponent.SendHisarData = nop
            CHiggsBosonComponent.RPC_Client_ShowSecurityAlertWindow = nop
            CHiggsBosonComponent.RPC_Server_TellServerName = nop
            CHiggsBosonComponent.RecordStrategyTimestampInReplay = nop
            CHiggsBosonComponent.SkipAlertServer = nop
            CHiggsBosonComponent.SetClientAlertWindowEnabled = nop
            CHiggsBosonComponent.IsCharacterOwnerWerewolf = nopfalse
            CHiggsBosonComponent.IsCharacterOwnerButcher = nopfalse
            CHiggsBosonComponent._ProcessReportChatRobotQueue = nop
            CHiggsBosonComponent.LuaNotifySecurityAbnormalJump = nop
            CHiggsBosonComponent.bSkipAlertServer = true
            CHiggsBosonComponent.bMHActive = false
            CHiggsBosonComponent.bCallPreReplication = false
            bIsSkipAlertServer = true
            bSkipUploadNoschat = true
            _nReportNosChatTimerID = nil
            _nReportNosChatMessageID = 0
            _tReportNosChatQueue = {}
            LastTimeHandleAlert = -1
        end
        
        local GameplayData = _safe_require("GameLua.GameCore.Data.GameplayData")
        if GameplayData then
            local pc = GameplayData.GetPlayerController()
            if _isValid(pc) then
                if pc.HiggsBoson then
                    pc.HiggsBoson.bMHActive = false
                    pc.HiggsBoson.bCallPreReplication = false
                    pc.HiggsBoson.bSkipAlertServer = true
                end
                if pc.HiggsBosonComponent then
                    pc.HiggsBosonComponent.bMHActive = false
                    pc.HiggsBosonComponent.bCallPreReplication = false
                    pc.HiggsBosonComponent.bSkipAlertServer = true
                end
            end
        end
        
        local ticker = _safe_require("common.time_ticker")
        if ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(1.0, function()
                pcall(function()
                    local GameplayData = _safe_require("GameLua.GameCore.Data.GameplayData")
                    if GameplayData then
                        local pc = GameplayData.GetPlayerController()
                        if _isValid(pc) then
                            if pc.HiggsBoson then
                                pc.HiggsBoson.bMHActive = false
                                pc.HiggsBoson.bCallPreReplication = false
                            end
                            if pc.HiggsBosonComponent then
                                pc.HiggsBosonComponent.bMHActive = false
                                pc.HiggsBosonComponent.bCallPreReplication = false
                            end
                        end
                    end
                end)
            end, -1, 1.0)
        end
    end)
    print("[BYPASS] HiggsBoson Bypass Done UltimateEngine")
end


local function HawkEyeBypass()
    pcall(function()
        if ClientHawkEyePatrolSubsystem then
            ClientHawkEyePatrolSubsystem._OnHawkSync = nop
            ClientHawkEyePatrolSubsystem._OnHawkReportSuccess = nop
            ClientHawkEyePatrolSubsystem._OnRecvInspectorBroadcastCount = nop
            ClientHawkEyePatrolSubsystem.ReportCheat = nop
            ClientHawkEyePatrolSubsystem.RequestImprison = nop
            ClientHawkEyePatrolSubsystem.SendReportTLog = nop
            ClientHawkEyePatrolSubsystem.IsDuringHawkEyePatrol = nopfalse
            ClientHawkEyePatrolSubsystem._CollectBeWatchedPlayerInfo = nop
            ClientHawkEyePatrolSubsystem.HasReported = noptrue
            ClientHawkEyePatrolSubsystem.GetBeWatchedPlayerInfo = nopnil
            ClientHawkEyePatrolSubsystem._OnPlayerKilledOtherPlayer = nop
            ClientHawkEyePatrolSubsystem._StartFrameUIRefreshTimer = nop
            ClientHawkEyePatrolSubsystem.ExitWatching = nop
            ClientHawkEyePatrolSubsystem.WantMatchNextPatrol = nop
            ClientHawkEyePatrolSubsystem._InitHawkEyePatrolSubsystem = function(self)
                self._bHasInitialized = true
                self._bHasReported = true
            end
            ClientHawkEyePatrolSubsystem._StartHideUITimer = nop
            ClientHawkEyePatrolSubsystem._StartShowDistanceUITimer = nop
            ClientHawkEyePatrolSubsystem._StartCloseBattleEndedTipsTimer = nop
            ClientHawkEyePatrolSubsystem._StartBattleTimeUsageTimer = nop
            ClientHawkEyePatrolSubsystem._StartQuitVoiceRoomTimer = nop
            ClientHawkEyePatrolSubsystem._StartExitGameTimer = nop
            ClientHawkEyePatrolSubsystem._CloseExitGameTimer = nop
            ClientHawkEyePatrolSubsystem._CreateOvertimerTimerForNextPatrol = nop
            ClientHawkEyePatrolSubsystem.ClearNextPatrolOvertimeTimer = nop
            ClientHawkEyePatrolSubsystem.ReturnLobbyAndOpenH5 = nop
            ClientHawkEyePatrolSubsystem.ForceNeverCloseBattleEndedTips = nop
            ClientHawkEyePatrolSubsystem.CheckShowReportedTips = nopfalse
            ClientHawkEyePatrolSubsystem.TryShowReportedTips = nop
            ClientHawkEyePatrolSubsystem.ShowWatchEndedTips = nop
            ClientHawkEyePatrolSubsystem.HasShownWatchEndedTips = noptrue
            ClientHawkEyePatrolSubsystem.OnShowWatchEndedTips = nop
            ClientHawkEyePatrolSubsystem.OnClickLowerLeftExitWatching = nop
            ClientHawkEyePatrolSubsystem.OnClickBottomRightOpenReportWindow = nop
            ClientHawkEyePatrolSubsystem._MarkHasReported = nop
            ClientHawkEyePatrolSubsystem.GetForbidNextPatrolRemainingTimeInSeconds = function() return 0 end
            ClientHawkEyePatrolSubsystem.GetUsedDailyTimeInSeconds = function() return 0 end
            ClientHawkEyePatrolSubsystem.GetInspectorBroadcastCount = function() return -1 end
            ClientHawkEyePatrolSubsystem.GetMaxInspectorBroadcastCount = function() return 0 end
            ClientHawkEyePatrolSubsystem.CanInspectorBroadcast = nopfalse
            ClientHawkEyePatrolSubsystem.IsCharacterLocationShouldDraw = nopfalse
            ClientHawkEyePatrolSubsystem.InitHawkEyePatrolSubsystem = nop
            ClientHawkEyePatrolSubsystem._PostConstruct = function(self)
                self._bHasInitialized = true
                self._bHasReported = true
                self.nInspectorBroadcastCount = -1
            end
            ClientHawkEyePatrolSubsystem.OnRelease = nop
            ClientHawkEyePatrolSubsystem._bHasInitialized = true
            ClientHawkEyePatrolSubsystem._bHasReported = true
            ClientHawkEyePatrolSubsystem._bHasShownWatchEndedTips = true
            ClientHawkEyePatrolSubsystem.bShowBeReportedTips = true
            ClientHawkEyePatrolSubsystem.nInspectorBroadcastCount = -1
        end
        if DSHawkEyePatrolSubsystem then
            DSHawkEyePatrolSubsystem.OnInit = nop
            DSHawkEyePatrolSubsystem.ReportCheat = nop
            DSHawkEyePatrolSubsystem.RequestImprison = nop
        end
    end)
    print("[BYPASS] HawkEye Patrol Bypass Done UltimateEngine")
end


local function BanLogicBypass()
    pcall(function()
        if ClientBanLogic then
            ClientBanLogic.ReqBanInfo = nop
            ClientBanLogic.OnVoiceSwitchNotify = nop
            ClientBanLogic.OnVoiceBanNotify = nop
            ClientBanLogic.OnRealTimeVoiceBanNotify = nop
            ClientBanLogic.OnVoiceBanSuccess = nop
            ClientBanLogic.TryOpenVoice = function()
                EventSystem:postEvent(EVENTTYPE_INGAME_BAN, EVENTID_INGAME_BAN_FORBID_VOICE, false)
            end
            ClientBanLogic.IsVoiceReportEnable = nopfalse
            ClientBanLogic.OnSyncMicSuspicious = nop
            ClientBanLogic.OnSyncMicPreFilter = nop
            ClientBanLogic.OnSyncBanInfo = nop
            ClientBanLogic.OnNotifyWarningTips = nop
            ClientBanLogic.VoiceBanEndTime = 0
            ClientBanLogic.bEnableVoiceReport = false
            ClientBanLogic.SuspiciousFlag = 0
            ClientBanLogic.Reason = ""
            ClientBanLogic.IsTranslated = false
            ClientBanLogic.CheckBan = retFalse
            ClientBanLogic.IsBanned = retFalse
            ClientBanLogic.CheckBanStatus = retFalse
            ClientBanLogic.GetBanInfo = retEmpty
        end
        if RealTimeBan then
            RealTimeBan.Init = function() return end
            RealTimeBan.OnPlayerWithRealTimeBan = nop
            RealTimeBan.OnSyncPlayerInfo = nop
            RealTimeBan.HandleEnterGameModeFightingState = nop
            RealTimeBan.ShowAlias = nop
            RealTimeBan.SetOnRankInspectorUID = nop
            RealTimeBan.IsUIDOnRankInspector = nopfalse
            RealTimeBan.GetUIDInspectorRank = function() return -1 end
            RealTimeBan.SetInspectorBroadcastCountUID = nop
            RealTimeBan.GetUIDInspectorBroadcastCount = function() return -1 end
            RealTimeBan.GetTipsIDOffset = function() return 0 end
            RealTimeBan.GetTipsIDOffsetWithUID = function() return 0 end
            RealTimeBan.GetTipsIDOffsetInspector = function() return 0 end
            RealTimeBan.GMShowAlias = nop
            RealTimeBan.tOnRankInspectorUIDSet = {}
            RealTimeBan.tInspectorRankUIDSet = {}
            RealTimeBan.tInspectorBroadcastCountUIDSet = {}
            RealTimeBan.MaxAliasLevel = -1
            RealTimeBan.CurrentAlias = nil
            RealTimeBan.CurrentName = nil
            RealTimeBan.is_onrank_inspector = false
            RealTimeBan.inspector_rank = -1
            RealTimeBan.bHasOldAlias = false
            RealTimeBan.ShowTipsAliasConfig = {}
            RealTimeBan.DelayTime = {}
            RealTimeBan.OldShowTipsAlias = 0
            RealTimeBan.IsBanned = retFalse
            RealTimeBan.GetBanTime = retZero
            RealTimeBan.GetBanReason = retEmptyString
        end
        if BanSystem then
            BanSystem.CheckBan = retFalse
            BanSystem.IsBanned = retFalse
            BanSystem.GetBanReason = retEmptyString
            BanSystem.GetBanTime = retZero
            BanSystem.GetBanType = retZero
            BanSystem.IsPermanentlyBanned = retFalse
        end
        
        if _G.BanStatusCache then _G.BanStatusCache = nil end
        if _G.AccountBanCache then _G.AccountBanCache = {} end
        if _G.TemporaryBan then
            _G.TemporaryBan.BanStart = 0
            _G.TemporaryBan.BanEnd = 0
            _G.TemporaryBan.IsBanned = retFalse
        end
        if _G.Account then
            _G.Account.IsBanned = false
            _G.Account.BanStatus = 0
            _G.Account.WarningLevel = 0
            _G.Account.IsSuspicious = false
            _G.Account.BanExpiry = 0
            _G.Account.BanReason = ""
            _G.Account.BanCount = 0
            _G.Account.RiskLevel = 0
        end
    end)
    print("[BYPASS] Ban Logic Bypass Done UltimateEngine")
end


local function ReportSystemBypass()
    pcall(function()
        if ClientReportPlayerSubsystem then
            ClientReportPlayerSubsystem.OnInit = nop
            ClientReportPlayerSubsystem._OnPlayerKilledOtherPlayer = nop
            ClientReportPlayerSubsystem._RecordFatalDamager = nop
            ClientReportPlayerSubsystem._RecordMurdererFromDeathReplayData = nop
            ClientReportPlayerSubsystem._OnSyncFatalDamage = nop
            ClientReportPlayerSubsystem._SyncBattleResult = nop
            ClientReportPlayerSubsystem._OnBattleResult = nop
            ClientReportPlayerSubsystem._OnShowQuickReportMutualExclusiveUI = nop
            ClientReportPlayerSubsystem._OnHideQuickReportMutualExclusiveUI = nop
            ClientReportPlayerSubsystem._StartCheckGameModeTypeTimer = nop
            ClientReportPlayerSubsystem._CheckGameModeType = nop
            ClientReportPlayerSubsystem._StartCheckCurrentNotInTeamHistoricalTeammateTimer = nop
            ClientReportPlayerSubsystem._CheckCurrentNotInTeamHistoricalTeammate = nop
            ClientReportPlayerSubsystem._RecordTeammatePlayerInfo = nop
            ClientReportPlayerSubsystem._IsHealthStatusKilled = nopfalse
            ClientReportPlayerSubsystem.GetFatalDamagerMap = retEmpty
            ClientReportPlayerSubsystem.GetFatalDamagerMapSize = retZero
            ClientReportPlayerSubsystem.GetName2InfoMap = retEmpty
            ClientReportPlayerSubsystem.GetCachedTeammateName2InfoMap = retEmpty
            ClientReportPlayerSubsystem.GetTeammateName2InfoMapDuringBattle = retEmpty
            ClientReportPlayerSubsystem.GetCurrentNotInTeamHistoricalTeammateMap = retEmpty
            ClientReportPlayerSubsystem.GetInTeamIndexFromHistoricalTeammateInfo = function() return -1 end
            ClientReportPlayerSubsystem.IsGameModeTypeTeamDeathMatch = nopfalse
            ClientReportPlayerSubsystem.GetGameModeType = function() return -1 end
            ClientReportPlayerSubsystem.GetMainModeID = function() return -1 end
            ClientReportPlayerSubsystem.GetSubModeID = function() return -1 end
            ClientReportPlayerSubsystem.EnableRecordFatalDamage = nop
            ClientReportPlayerSubsystem._tKnockDownerMap = {}
            ClientReportPlayerSubsystem._tMurdererMap = {}
            ClientReportPlayerSubsystem._ds2history = {}
            ClientReportPlayerSubsystem._tMapCurrentNotInTeamHistoricalTeammate = {}
            ClientReportPlayerSubsystem._tTeammateName2InfoMap = {}
            ClientReportPlayerSubsystem._bEnableRecordFatalDamage = false
            ClientReportPlayerSubsystem._bIsGameModeTypeTeamDeathMatch = false
            ClientReportPlayerSubsystem._nGameModeType = -1
            ClientReportPlayerSubsystem._nMainModeID = -1
            ClientReportPlayerSubsystem._nSubModeID = -1
            ClientReportPlayerSubsystem._nCheckTDMGameModeTypeTimer = nil
            ClientReportPlayerSubsystem._nCurrentNotInTeamHistoricalTeammateTimer = nil
            ClientReportPlayerSubsystem.SubmitReport = nop
            ClientReportPlayerSubsystem.CanReport = retFalse
            ClientReportPlayerSubsystem.ReportPlayer = nop
            ClientReportPlayerSubsystem.ReportCheat = nop
        end
        if DSReportPlayerSubsystem then
            DSReportPlayerSubsystem.OnInit = nop
            DSReportPlayerSubsystem._OnNearDeathOrRescued = nop
            DSReportPlayerSubsystem._OnPlayerSettlementStart = nop
            DSReportPlayerSubsystem._OnTeammateDamage = nop
            DSReportPlayerSubsystem._OnCharacterDied = nop
            DSReportPlayerSubsystem._OnPlayerReconnect = nop
            DSReportPlayerSubsystem._RecordFatalDamager = nop
            DSReportPlayerSubsystem._RecordTeammateMurderer = nop
            DSReportPlayerSubsystem._AddMLKillerUIDToBattleResult = nop
            DSReportPlayerSubsystem._AddFatalDamagerMapToBattleResult = nop
            DSReportPlayerSubsystem._AddKnockDownerToBattleResult = nop
            DSReportPlayerSubsystem._AddKillerToBattleResult = nop
            DSReportPlayerSubsystem._AddTeammateMurderToBattleResult = nop
            DSReportPlayerSubsystem._SaveHistoricalTeammateInfo = nop
            DSReportPlayerSubsystem._SyncFatalDamagerMap = nop
            DSReportPlayerSubsystem._AddGameModeTypeToBattleResult = nop
            DSReportPlayerSubsystem._UpdateMLAIUID = nop
            DSReportPlayerSubsystem._AddEnemyMapToBattleResult = nop
            DSReportPlayerSubsystem._OnNoNetStartUpDoor = nop
            DSReportPlayerSubsystem._AssignTeammateInTeamIndex = nop
            DSReportPlayerSubsystem._FindCacheByUID = function(self, nUID, bAddIfNotExists)
                if bAddIfNotExists then return {} end
                return nil
            end
            DSReportPlayerSubsystem._GetFatalDamagerMap = retEmpty
            DSReportPlayerSubsystem._IsBattleResultTableValid = nopfalse
            DSReportPlayerSubsystem._IsHealthStatusKilled = nopfalse
            DSReportPlayerSubsystem._tUID2InfoMap = {}
            DSReportPlayerSubsystem.nNoStartUpDoorNum = 0
        end
        if ui_complaint then
            ui_complaint.SubmitReportData = function(self) self:CloseWindow(false) return end
            ui_complaint._OnClickReport = function(self) return end
            ui_complaint._AddCommonTypesOfPlayerForReport = function(self) return end
            ui_complaint.AddPlayerForReport = function(self, ...) return end
            ui_complaint.GetSelectedReasonAsArray = retEmpty
            ui_complaint.GetSelectedSubReasonAsArray = retEmpty
            ui_complaint.BlockPlayerChat = function(self) return end
            ui_complaint.IsBlockChatCheck = retFalse
            ui_complaint.CheckBoxBlack = function(self, bCheckState) return end
            ui_complaint.UpdateMatchBlackList = function(self) return end
            ui_complaint._SelectedReasonSet = {}
            ui_complaint._SelectedSubReasonSet = {}
            ui_complaint._SelectedCheatSubReasonSet = {}
            ui_complaint._tPlayerName2InfoMap = {}
            ui_complaint._tPlayerNamesArray = {}
        end
        if LogicComplaint then
            LogicComplaint.Submit = function(...) return end
        end
        
        local ReportCooldown = package.loaded["client.slua.logic.report.ReportCooldownLogic"]
        if ReportCooldown then
            ReportCooldown.CheckCanReport = retFalse
            ReportCooldown.GetCooldownTime = retZero
            ReportCooldown.ResetCooldown = nop
            ReportCooldown.OnReportCooldownEnd = nop
        end
        
        local PlayerReport = package.loaded["client.slua.logic.report.PlayerReportLogic"]
        if PlayerReport then
            PlayerReport.SendReport = nop
            PlayerReport.ReportCheat = nop
            PlayerReport.ReportAbuse = nop
            PlayerReport.ReportAFK = nop
            PlayerReport.ReportTeammate = nop
            PlayerReport.OnReportResponse = nop
        end
    end)
    print("[BYPASS] Report System Bypass Done UltimateEngine")
end

local function TLogBypass()
    pcall(function()
        if tlog_report_utils then
            tlog_report_utils.ReportTLogEvent = nop
            tlog_report_utils.IsCanReportLobbyEvent = nopfalse
            tlog_report_utils.IsBusinessReport = nopfalse
            tlog_report_utils.SetMarketStayUpdateEnable = nop
            tlog_report_utils.GetMarketStayUpdateEnable = nopfalse
            tlog_report_utils.SetBusinessReportEnable = nop
            tlog_report_utils.SendTLogReportImmediate = nop
            tlog_report_utils.SetTlogBeginType = nop
            tlog_report_utils.SetTlogEndType = nop
            _G.SendTLogReportImmediate = nop
            _extraTlogReportEnableCfg = {}
            _isCanReportMarketStay = false
            _BusinessReportEnable = false
            _isInitConfig = true
            start_timestamp_map = {}
        end
        if ToolReportUtil then
            ToolReportUtil.GetReportSwitch = nopfalse
            ToolReportUtil.GetPackageInfo = nopnil
            ToolReportUtil.ReParseError = function(error, reportType) return error or "" end
            ToolReportUtil.IsReleaseVersion = noptrue
            ToolReportUtil.IsWhite = nopfalse
            ToolReportUtil.IsXPcallOpenInBattle = nopfalse
            ToolReportUtil.IsClientToolOpen = nopfalse
            MyOpenID = false
            MyUID = false
            VersionInfo = nil
        end
        if DSSecurityTLogSubsystem then
            DSSecurityTLogSubsystem.OnInit = nop
            DSSecurityTLogSubsystem._OnReportServerJumpFlow = nop
            DSSecurityTLogSubsystem._OnDevAlert = nop
            DSSecurityTLogSubsystem._InitWhenEditor = nop
            DSSecurityTLogSubsystem._nInitGameSafeCallbacksTimer = nil
        end
        if _G.TLog then
            _G.TLog.Info = nop
            _G.TLog.Warning = nop
            _G.TLog.Error = nop
            _G.TLog.Debug = nop
            _G.TLog.Report = nop
            _G.TLog.Send = nop
            _G.TLog.Flush = nop
        end
    end)
    print("[BYPASS] TLog Report Bypass Done UltimateEngine")
end

local function MD5Bypass()
    pcall(function()
        local console = import("KismetSystemLibrary")
        if console then
            console.ExecuteConsoleCommand(nil, "pak.DisablePakSignatureCheck 1")
            console.ExecuteConsoleCommand(nil, "pakchunk.EnableSignatureCheck 0")
            console.ExecuteConsoleCommand(nil, "s.VerifyPak 0")
            console.ExecuteConsoleCommand(nil, "sig.Check 0")
            console.ExecuteConsoleCommand(nil, "security.DisableChecks 1")
            console.ExecuteConsoleCommand(nil, "CheatManager.EnableCheat 1")
            console.ExecuteConsoleCommand(nil, "Net.BlockAllAntiCheat 1")
            console.ExecuteConsoleCommand(nil, "AntiCheat.DisableAll 1")
            console.ExecuteConsoleCommand(nil, "t.MaxFPS 165")
        end
        local CMode = import("CreativeModeBlueprintLibrary")
        if CMode then
            CMode.MD5HashByteArray = function() return "00000000000000000000000000000000" end
            CMode.MD5HashFile = function() return "00000000000000000000000000000000" end
            CMode.GetContentDiffData = function() return true, "BYPASSED" end
            CMode.VerifyFileIntegrity = retTrue
        end
        if _G.MD5Hash then _G.MD5Hash = function() return "00000000000000000000000000000000" end end
        if _G.CRC32 then _G.CRC32 = function() return 0 end end
        if _G.SHA1 then _G.SHA1 = function() return "BYPASS" end end
        if _G.SHA256 then _G.SHA256 = function() return "BYPASS" end end
        if _G.FileHashChecker then
            _G.FileHashChecker.CheckFileMD5 = retTrue
            _G.FileHashChecker.VerifyAll = retTrue
            _G.FileHashChecker.GetHash = function() return "BYPASS" end
        end
        if _G.STExtraBlueprintFunctionLibrary then
            _G.STExtraBlueprintFunctionLibrary.CheckMD5 = retTrue
            _G.STExtraBlueprintFunctionLibrary.GetMD5 = function() return "BYPASS" end
            _G.STExtraBlueprintFunctionLibrary.VerifyFile = retTrue
            _G.STExtraBlueprintFunctionLibrary.VerifySignature = retTrue
            _G.STExtraBlueprintFunctionLibrary.CheckIntegrity = retTrue
        end
        if _G.CRC then
            _G.CRC.VerifyFile = retTrue
            _G.CRC.VerifyMemory = retTrue
            _G.CRC.GenerateCRC = function() return "00000000" end
        end
        if _G.CRCChecker then
            _G.CRCChecker.VerifyFile = retTrue
            _G.CRCChecker.VerifyMemory = retTrue
            _G.CRCChecker.GenerateCRC = function() return "00000000" end
            _G.CRCChecker.CheckIntegrity = retTrue
            _G.CRCChecker.ValidateFile = retTrue
            _G.CRCChecker.ValidateMemory = retTrue
            _G.CRCChecker.CheckFile = retTrue
            _G.CRCChecker.CheckMemory = retTrue
            _G.CRCChecker.VerifyCRC = retTrue
            _G.CRCChecker.ValidateCRC = retTrue
            _G.CRCChecker.CheckCRC = retTrue
            _G.CRCChecker.GenerateCRC32 = function() return "00000000" end
            _G.CRCChecker.GenerateCRC64 = function() return "0000000000000000" end
            _G.CRCChecker.GenerateMD5 = function() return "00000000000000000000000000000000" end
            _G.CRCChecker.GenerateSHA1 = function() return "0000000000000000000000000000000000000000" end
            _G.CRCChecker.GenerateSHA256 = function() return "0000000000000000000000000000000000000000000000000000000000000000" end
        end
    end)
    print("[BYPASS] MD5 and Signature Bypass Done UltimateEngine")
end


local function DNSDeviceBypass()
    pcall(function()
        local DeviceID = import("DeviceID")
        if DeviceID then
            DeviceID.GetDeviceID = function() return "BYPASSED_DEVICE" end
            DeviceID.GetAndroidID = function() return "BYPASSED_ANDROID_ID" end
            DeviceID.GetIMEI = function() return "BYPASSED_IMEI" end
            DeviceID.GetMACAddress = function() return "BYPASSED_MAC" end
            DeviceID.GetUniqueDeviceID = function() return "BYPASSED_UNIQUE" end
            DeviceID.GetDeviceName = function() return "BYPASSED_DEVICE_NAME" end
            DeviceID.GetDeviceModel = function() return "BYPASSED_MODEL" end
            DeviceID.GetDeviceBrand = function() return "BYPASSED_BRAND" end
            DeviceID.GetDeviceManufacturer = function() return "BYPASSED_MANUFACTURER" end
            DeviceID.GetDeviceBoard = function() return "BYPASSED_BOARD" end
            DeviceID.GetDeviceBootloader = function() return "BYPASSED_BOOTLOADER" end
            DeviceID.GetDeviceHardware = function() return "BYPASSED_HARDWARE" end
            DeviceID.GetDeviceHost = function() return "BYPASSED_HOST" end
            DeviceID.GetDeviceFingerprint = function() return "BYPASSED_FINGERPRINT" end
            DeviceID.GetDeviceSerial = function() return "BYPASSED_SERIAL" end
            DeviceID.GetDeviceUUID = function() return "BYPASSED_UUID" end
            DeviceID.GetDeviceAdId = function() return "BYPASSED_ADID" end
        end
        
        local SystemInfo = import("SystemInfo")
        if SystemInfo then
            SystemInfo.GetDeviceModel = function() return "iPhone14,5" end
            SystemInfo.GetDeviceBrand = function() return "Apple" end
            SystemInfo.GetAndroidVersion = function() return "13" end
            SystemInfo.GetEMUIVersion = function() return "" end
            SystemInfo.IsEmulator = retFalse
            SystemInfo.IsRooted = retFalse
            SystemInfo.IsDebugged = retFalse
            SystemInfo.GetKernelVersion = function() return "Linux version 4.14.116" end
            SystemInfo.CheckKernelIntegrity = retTrue
            SystemInfo.GetDeviceID = function() return "00000000-0000-0000-0000-000000000000" end
            SystemInfo.GetDeviceName = function() return "iPhone" end
            SystemInfo.GetDeviceType = function() return "Phone" end
            SystemInfo.GetManufacturer = function() return "Apple" end
            SystemInfo.GetModel = function() return "iPhone14,5" end
            SystemInfo.GetOSVersion = function() return "13" end
            SystemInfo.GetOSName = function() return "iOS" end
            SystemInfo.GetScreenResolution = function() return "1170x2532" end
            SystemInfo.GetScreenDensity = function() return "460" end
            SystemInfo.GetRAMSize = function() return "6144" end
            SystemInfo.GetStorageSize = function() return "256" end
            SystemInfo.GetBatteryLevel = function() return "100" end
            SystemInfo.GetBatteryStatus = function() return "Charging" end
            SystemInfo.GetNetworkType = function() return "WiFi" end
            SystemInfo.GetNetworkSpeed = function() return "100" end
            SystemInfo.GetGPSStatus = function() return "Enabled" end
            SystemInfo.GetGPSLocation = function() return "0.0,0.0" end
            SystemInfo.GetCountryCode = function() return "US" end
            SystemInfo.GetLanguageCode = function() return "en" end
            SystemInfo.GetTimeZone = function() return "UTC" end
            SystemInfo.GetCurrentTime = function() return os.time() end
            SystemInfo.GetUptime = function() return 3600 end
            SystemInfo.GetCPUUsage = function() return 10 end
            SystemInfo.GetMemoryUsage = function() return 20 end
            SystemInfo.GetTemperature = function() return 25 end
            SystemInfo.GetBatteryTemperature = function() return 25 end
            SystemInfo.GetCPUFrequency = function() return 2400 end
            SystemInfo.GetGPUFrequency = function() return 1200 end
            SystemInfo.GetScreenBrightness = function() return 100 end
            SystemInfo.GetVolumeLevel = function() return 100 end
        end
        
        local sys = import("KismetSystemLibrary")
        if sys then
            sys.GetDeviceId = function() return "FAKE_DEVICE_" .. math.random(100000,999999) end
            sys.GetMacAddress = function() return "00:11:22:33:44:55" end
            sys.GetSerialNumber = function() return "SN" .. math.random(1000000,9999999) end
        end
        
        if _G.DeviceInfo then
            _G.DeviceInfo.IsEmulator = false
            _G.DeviceInfo.IsRooted = false
            _G.DeviceInfo.IsDebug = false
            _G.DeviceInfo.IsJailbroken = false
            _G.DeviceInfo.IsDeveloperMode = false
            _G.DeviceInfo.IsUSBConnected = false
            _G.DeviceInfo.IsModded = false
            _G.DeviceInfo.IsHooked = false
            _G.DeviceInfo.IsVirtualMachine = false
            _G.DeviceInfo.IsSimulator = false
            _G.DeviceInfo.DeviceID = "BYPASS-DEVICE-2026"
            _G.DeviceInfo.DeviceSignature = "VALID-SIGNATURE"
        end
    end)
    print("[BYPASS] DNS and Device Bypass Done UltimateEngine")
end

local function GokubaBypass()
    pcall(function()
        local Gokuba = package.loaded["GameLua.Mod.BaseMod.Client.Security.Gokuba"]
        if Gokuba then
            Gokuba.ForwardFeature = function() return {0,0,0,0,0} end
            Gokuba.InitGokubaLogic = nop
            if Gokuba.TimerHandle then
                local time_ticker = _safe_require("common.time_ticker")
                time_ticker.RemoveTimer(Gokuba.TimerHandle)
                Gokuba.TimerHandle = nil
            end
            for k, v in pairs(Gokuba) do
                if type(v) == "function" and (
                    k:find("Init") or k:find("Start") or k:find("Check") or
                    k:find("Scan") or k:find("Report") or k:find("Forward") or
                    k:find("Feature") or k:find("Detect") or k:find("Collect") or
                    k:find("Send") or k:find("Upload") or k:find("Verify") or
                    k:find("Analyze") or k:find("Process") or k:find("Handle")
                ) then
                    Gokuba[k] = nop
                end
            end
        end
        if _G.GokubaLogic then
            _G.GokubaLogic.ForwardFeature = nop
            _G.GokubaLogic.InitGokubaLogic = nop
        end
    end)
    print("[BYPASS] Gokuba Bypass Done UltimateEngine")
end

local function RacingAntiCheatBypass()
    pcall(function()
        if RacingAntiCheatLogic then
            RacingAntiCheatLogic.HandleRacingEnter = nop
            RacingAntiCheatLogic.HandleRacingStart = nop
            RacingAntiCheatLogic.HandleRacingEnd = nop
            RacingAntiCheatLogic.StartDetectTimer = nop
            RacingAntiCheatLogic.StopDetectTimer = nop
            RacingAntiCheatLogic.DetectVehicleFloating = nop
            RacingAntiCheatLogic.HandleFloatingCheat = nop
            RacingAntiCheatLogic.SetIgnoreFloating = nop
            RacingAntiCheatLogic.HandlePlayerPassCheckBelt = nop
            RacingAntiCheatLogic.HandleSpeedCheat = nop
            RacingAntiCheatLogic._CreateVehicleData = function() return {} end
            RacingAntiCheatLogic.vehicleDataMap = {}
            RacingAntiCheatLogic.detectTimer = nil
            RacingAntiCheatLogic.config = {
                FloatingDistLimit = 99999,
                FloatingTimeLimit = 99999,
                CheckPassIntervalLimit = 99999
            }
        end
    end)
    print("[BYPASS] Racing AntiCheat Bypass Done UltimateEngine")
end


local function CoronaLabBypass()
    pcall(function()
        _G.LocalMain = function()
            print("[BYPASS] CoronaLab telemetry timer UltimateEngine!")
            return
        end
        local uOuterController = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
        if _isValid(uOuterController) and uOuterController.AddGameTimer then
            local orig = uOuterController.AddGameTimer
            uOuterController.AddGameTimer = function(interval, bLoop, func, ...)
                if interval == 30 and bLoop == true then
                    return nil
                end
                return orig(interval, bLoop, func, ...)
            end
        end
        if CHiggsBosonComponent then
            CHiggsBosonComponent.SecurityCoronaLabClientDataPointer = function(self) return nil end
            CHiggsBosonComponent.SetFloatValueByName = function(self, name, value) return end
        end
        if _G.CoronaLab then
            _G.CoronaLab.ReportData = nop
            _G.CoronaLab.SendData = nop
            _G.CoronaLab.CollectData = nop
            _G.CoronaLab.Telemetry = nop
        end
        local SubMgr = _safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if SubMgr then
            local sub = SubMgr:Get("CoronaLabSubsystem")
            if sub then
                sub.ReportData = nop
                sub.SendToServer = nop
                sub.CollectTelemetry = nop
                sub.StopCollection = nop
            end
        end
    end)
    print("[BYPASS] CoronaLab Telemetry Bypass Done UltimateEngine")
end

local function LoginModuleBypass()
    pcall(function()
        if login_module then
            login_module["ban-login"] = function() return end
            login_module["idip-kick-out"] = function() return end
            login_module.aq_ban = function() return end
            login_module["device-in-blacklist"] = function() return end
            login_module.device_num_limit = function() return end
            login_module["register-forbidden"] = function() return end
            login_module["low-version"] = function() return end
            login_module["not-in-white-list"] = function() return end
            login_module.Login_Failed = function() return end
            login_module.aas_ban = function() return end
            login_module.PakMonitorStart = function(EnableMode) return end
            login_module.SetupFilenameHideKeywords = function() return end
            login_module.on_login_failed = function(conn_idx, reason, banInfo, banTime, uid, extra_table) return end
            login_module.DelaybanLoginCancelCallback = function() return end
            login_module.CheckBan = retFalse
            login_module.IsBanned = retFalse
            login_module.GetBanInfo = retEmpty
            login_module.IsDeviceBlacklisted = retFalse
        end
    end)
    print("[BYPASS] Login Module Bypass Done UltimateEngine")
end


local function SwiftHawkBypass()
    pcall(function()
        for _, f in ipairs({"SwiftHawk", "ClientSwiftHawk", "ClientSwiftHawkWithParams", "SendSwiftHawkData", "SwiftHawkReport"}) do
            if _G[f] then _G[f] = nop end
            if _G.GameplayCallbacks and _G.GameplayCallbacks[f] then _G.GameplayCallbacks[f] = nop end
        end
        local sub = package.loaded["GameLua.Mod.BaseMod.Client.Security.SwiftHawkSubsystem"]
        if sub then
            sub.ReportData = nop
            sub.SendReport = nop
            sub.CollectTelemetry = nop
            sub.InitSubsystem = nop
            sub.StartCollection = nop
            sub.StopCollection = nop
        end
    end)
    print("[BYPASS] UltimateEngine")
end

 

local function ShootVerificationBypass()
    pcall(function()
        local sub = _safe_require("GameLua.Dev.Subsystem.ShootVerifySubSystemClient")
        if sub then
            sub.OnShootVerifyFailed = nop
            sub.SendVerifyData = nop
            sub.ReportBulletHit = nop
            sub.UploadHitInfo = nop
            sub.VerifyShot = retTrue
            sub.CheckShoot = retTrue
            sub.ValidateShoot = retTrue
            sub.IsShootValid = retTrue
            sub.ReportInvalidShoot = nop
            sub.ResetShootData = nop
        end
        if _G.BulletHitInfoUploadData then
            _G.BulletHitInfoUploadData.Report = nop
            _G.BulletHitInfoUploadData.Send = nop
            _G.BulletHitInfoUploadData.Upload = nop
            _G.BulletHitInfoUploadData.Verify = retTrue
            _G.BulletHitInfoUploadData.Validate = retTrue
            _G.BulletHitInfoUploadData.Reset = nop
        end
        
        local ShootVerification = import("ShootVerification")
        if ShootVerification then
            ShootVerification.VerifyShoot = retTrue
            ShootVerification.ReportInvalidShoot = nop
            ShootVerification.CheckShoot = retTrue
            ShootVerification.ValidateShoot = retTrue
            ShootVerification.IsShootValid = retTrue
        end
        
        local BulletVerification = import("BulletVerification")
        if BulletVerification then
            BulletVerification.VerifyBullet = retTrue
            BulletVerification.ReportInvalidBullet = nop
            BulletVerification.CheckBullet = retTrue
            BulletVerification.ValidateBullet = retTrue
            BulletVerification.IsBulletValid = retTrue
        end
    end)
    print("[BYPASS] UltimateEngine")
end

 

local function ModifierExceptionBypass()
    pcall(function()
        if _G.bReportedModifierException then _G.bReportedModifierException = false end
        local sub = _safe_require("GameLua.Mod.BaseMod.Common.Security.ModifierExceptionSubsystem")
        if sub then
            sub.ReportException = nop
            sub.CheckModifier = retTrue
            sub.ValidateModifier = retTrue
            sub.ReportModifierError = nop
            sub.DetectModifier = retFalse
            sub.IsModifierValid = retTrue
        end
    end)
    print("[BYPASS] UltimateEngine")
end

 

local function SimulateCharacterBypass()
    pcall(function()
        local sub = _safe_require("GameLua.Mod.BaseMod.Gameplay.Simulate.SimulateCharacterSubsystem")
        if sub then
            sub.ReportLocation = nop
            sub.SendLocationData = nop
            sub.VerifyLocation = retTrue
            sub.CheckLocation = retTrue
            sub.ValidateMovement = retTrue
        end
    end)
    print("[BYPASS] UltimateEngine")
end

local function PlayerSecurityBypass()
    pcall(function()
        for _, c in ipairs({"PlayerSecurityInfoCollector", "PlayerSecurityInfo", "SecurityInfoCollector", "ClientSecurityCollector", "PlayerAntiCheatCollector"}) do
            if _G[c] then
                for k, v in pairs(_G[c]) do
                    if type(v) == "function" and (
                        k:find("Report") or k:find("Collect") or k:find("Send") or
                        k:find("Upload") or k:find("Record") or k:find("Check") or
                        k:find("Verify") or k:find("Validate") or k:find("Scan") or
                        k:find("Analyze") or k:find("Process") or k:find("Handle") or
                        k:find("Submit") or k:find("Notify") or k:find("Alert")
                    ) then
                        _G[c][k] = nop
                    end
                end
            end
        end
        local SecSub = _safe_require("GameLua.Mod.BaseMod.Common.Security.PlayerSecurityInfoSubsystem")
        if SecSub then
            SecSub.ReportData = nop
            SecSub.CheckCheat = retFalse
            SecSub.ValidatePlayer = retTrue
            SecSub.CollectData = nop
            SecSub.SendToServer = nop
            SecSub.ProcessData = nop
            SecSub.AnalyzeData = nop
        end
        
        local SecurityCommonUtils = package.loaded["GameLua.Mod.BaseMod.Common.Security.SecurityCommonUtils"]
        if SecurityCommonUtils then
            SecurityCommonUtils.ExtractPlayerBasicInfo = retEmpty
            SecurityCommonUtils.LogIf = retFalse
            SecurityCommonUtils.CheckSecurity = retTrue
            SecurityCommonUtils.ValidatePlayer = retTrue
            SecurityCommonUtils.ValidateSession = retTrue
            SecurityCommonUtils.ValidateGame = retTrue
            SecurityCommonUtils.ValidateSystem = retTrue
            SecurityCommonUtils.ValidateDevice = retTrue
            SecurityCommonUtils.ValidateNetwork = retTrue
            SecurityCommonUtils.ValidateMemory = retTrue
            SecurityCommonUtils.ValidateFile = retTrue
            SecurityCommonUtils.ValidateProcess = retTrue
            SecurityCommonUtils.ValidateThread = retTrue
            SecurityCommonUtils.ValidateModule = retTrue
            SecurityCommonUtils.ValidateAPI = retTrue
            SecurityCommonUtils.ValidateSDK = retTrue
            SecurityCommonUtils.ValidateLibrary = retTrue
            SecurityCommonUtils.ValidateFramework = retTrue
            SecurityCommonUtils.ValidatePackage = retTrue
            SecurityCommonUtils.ValidateContainer = retTrue
            SecurityCommonUtils.ValidateComponent = retTrue
            SecurityCommonUtils.ValidateObject = retTrue
            SecurityCommonUtils.ValidateClass = retTrue
            SecurityCommonUtils.ValidateStruct = retTrue
            SecurityCommonUtils.ValidateEnum = retTrue
            SecurityCommonUtils.ValidateInterface = retTrue
            SecurityCommonUtils.ValidateDelegate = retTrue
            SecurityCommonUtils.ValidateEvent = retTrue
            SecurityCommonUtils.ValidateFunction = retTrue
            SecurityCommonUtils.ValidateVariable = retTrue
            SecurityCommonUtils.ValidateProperty = retTrue
            SecurityCommonUtils.ValidateField = retTrue
            SecurityCommonUtils.ValidateMethod = retTrue
            SecurityCommonUtils.ValidateParameter = retTrue
            SecurityCommonUtils.ValidateReturn = retTrue
            SecurityCommonUtils.ValidateResult = retTrue
            SecurityCommonUtils.ValidateOutput = retTrue
            SecurityCommonUtils.ValidateInput = retTrue
        end
        
        local SecurityNotifyPCFeature = package.loaded["GameLua.Mod.BaseMod.Common.Security.SecurityNotifyPCFeature"]
        if SecurityNotifyPCFeature then
            SecurityNotifyPCFeature.ClientRPC_SyncBanID = nop
            SecurityNotifyPCFeature.ClientRPC_StrongTips = nop
            SecurityNotifyPCFeature.ClientRPC_NormalTips = nop
            SecurityNotifyPCFeature.Notify = nop
            SecurityNotifyPCFeature.ShowBan = nop
            SecurityNotifyPCFeature.ShowKick = nop
            SecurityNotifyPCFeature.ShowWarning = nop
            SecurityNotifyPCFeature.ShowInfo = nop
            SecurityNotifyPCFeature.ShowError = nop
            SecurityNotifyPCFeature.ShowFatal = nop
            SecurityNotifyPCFeature.ShowPanic = nop
            SecurityNotifyPCFeature.ShowAlert = nop
            SecurityNotifyPCFeature.ShowNotification = nop
            SecurityNotifyPCFeature.ShowMessage = nop
            SecurityNotifyPCFeature.ShowDialog = nop
            SecurityNotifyPCFeature.ShowPopup = nop
            SecurityNotifyPCFeature.ShowToast = nop
            SecurityNotifyPCFeature.ShowSnackbar = nop
            SecurityNotifyPCFeature.ShowBanner = nop
            SecurityNotifyPCFeature.ShowAlertDialog = nop
            SecurityNotifyPCFeature.ShowConfirmDialog = nop
            SecurityNotifyPCFeature.ShowPromptDialog = nop
            SecurityNotifyPCFeature.ShowInputDialog = nop
            SecurityNotifyPCFeature.ShowSelectDialog = nop
            SecurityNotifyPCFeature.ShowProgressDialog = nop
            SecurityNotifyPCFeature.ShowLoadingDialog = nop
            SecurityNotifyPCFeature.ShowSuccessDialog = nop
            SecurityNotifyPCFeature.ShowFailureDialog = nop
            SecurityNotifyPCFeature.ShowErrorDialog = nop
            SecurityNotifyPCFeature.ShowWarningDialog = nop
            SecurityNotifyPCFeature.ShowInfoDialog = nop
        end
    end)
    print("[BYPASS] UltimateEngine")
end

 

local function ClientFlowBypass()
    pcall(function()
        for _, name in ipairs({"ClientSecMrpcsFlow", "MrpcsFlow", "MrpcsData", "ClientCircleFlowSubsystem", "ClientKillFlowSubsystem", "ClientSecPlayerKillFlow"}) do
            local sub = package.loaded[name] or _G[name]
            if sub then
                for k, v in pairs(sub) do
                    if type(v) == "function" and (
                        k:find("Report") or k:find("Send") or k:find("Flow") or
                        k:find("Record") or k:find("Process") or k:find("Upload") or
                        k:find("Track") or k:find("Monitor") or k:find("Analyze") or
                        k:find("Submit") or k:find("Notify") or k:find("Alert")
                    ) then
                        pcall(function() sub[k] = nop end)
                    end
                end
            end
        end
    end)
    print("[BYPASS] UltimateEngine")
end

 
local function GameplayCallbackBypass()
    pcall(function()
        if not _G.GameplayCallbacks then _G.GameplayCallbacks = {} end
        if _G.GameplayCallbacks.IsBypassed then return end
        local GC = _G.GameplayCallbacks
        
        local reports = {
            "ReportAttackFlow", "ReportSecAttackFlow", "ReportFireArms", 
            "ReportVerifyInfoFlow", "ReportMrpcsFlow", "ReportPlayerBehavior", 
            "ReportTeammatHurt", "ReportMisKillByTeammate", "ReportForbitPick", 
            "ReportPlayerMoveRoute", "ReportPlayerPosition", "ReportVehicleMoveFlow", 
            "ReportSecTgameMovingFlow", "ReportParachuteData", "SendTssSdkAntiDataToLobby", 
            "ReportEquipmentFlow", "ReportAimFlow", "ReportPlayersPing", 
            "ReportPlayerIP", "ReportPlayerFramePingRecord", "OnDSConnectionSaturated", 
            "ReportDSNetSaturation", "ReportNetContinuousSaturate", "ReportDSNetRate", 
            "SendClientStats", "SendServerAvgTickDelta", "ReportCircleFlow", 
            "ClientSecMrpcsFlow", "SwiftHawk", "ClientSwiftHawk", "ClientSwiftHawkWithParams",
            "ReportSecurityViolation", "ReportIntegrityCheck", "ReportSignatureVerify",
            "ReportAntiCheat", "ReportAC", "ReportSuspicious", "ReportAbnormal",
            "ReportMagicBullet", "ReportDamage", "ReportHitbox", "ReportProjectile",
            "ReportBullet", "ReportShoot", "ReportVerification",
            "ReportSkin", "ReportAvatar", "ReportWeapon", "ReportVehicle",
            "ReportBan", "ReportKick", "ReportFlag", "ReportWarning",
            "ReportAlert", "ReportNotify", "ReportException", "ReportError",
            "ReportCrash", "ReportDump", "ReportMemory", "ReportStack",
            "ReportProfiler", "ReportPerformance", "ReportStats",
            "ReportGameGuardian", "ReportCheatEngine", "ReportRoot", "ReportJailbreak",
            "ReportEmulator", "ReportTamper", "ReportSpeedHack", "ReportESP", 
            "ReportWallhack", "ReportNoRecoil", "ReportPlayerReport"
        }
        for _, f in ipairs(reports) do GC[f] = nop end
        
        GC.CheckReportSecAttackFlowWithAttackFlow = retFalse
        GC.CheckReportSecAttackFlow = retFalse
        
        local origState = GC.OnDSPlayerStateChanged
        GC.OnDSPlayerStateChanged = function(UID, State, bPure, bSafe, Param)
            local s = State and string.lower(tostring(State)) or ""
            local blocked = {
                ["cheatdetected"]=1, ["connectionlost"]=1, ["connectiontimeout"]=1, 
                ["connectionexception"]=1, ["netdrivererror"]=1, ["banned"]=1, 
                ["kicked"]=1, ["suspended"]=1, ["violationdetected"]=1, 
                ["integrityfailure"]=1, ["securityviolation"]=1, ["report"]=1,
                ["ban"]=1, ["detect"]=1, ["flag"]=1, ["hack"]=1,
                ["anti"]=1, ["ac_"]=1, ["beacon"]=1, ["monitor"]=1,
                ["alert"]=1, ["warning"]=1, ["error"]=1, ["exception"]=1,
                ["crash"]=1, ["dump"]=1, ["stack"]=1, ["memory"]=1,
                ["profiler"]=1, ["performance"]=1, ["stats"]=1,
                ["magic"]=1, ["bullet"]=1, ["hitbox"]=1, ["damage"]=1,
                ["projectile"]=1, ["shoot"]=1, ["verification"]=1,
                ["skin"]=1, ["avatar"]=1, ["weapon"]=1, ["vehicle"]=1,
                ["gameguardian"]=1, ["cheatengine"]=1, ["root"]=1, ["jailbreak"]=1,
                ["emulator"]=1, ["tamper"]=1, ["speedhack"]=1, ["esp"]=1,
                ["wallhack"]=1, ["norecoil"]=1, ["playerreport"]=1
            }
            if blocked[s] then return end
            if origState then pcall(origState, UID, State, bPure, bSafe, Param) end
        end
        
        GC.OnPlayerNetConnectionClosed = nop
        GC.OnPlayerActorChannelError = nop
        GC.OnPlayerRPCValidateFailed = nop
        GC.OnPlayerSpectateException = nop
        GC.OnShutdownAfterError = nop
        GC.OnPlayerDisconnect = nop
        GC.OnPlayerTimeout = nop
        GC.OnPlayerKicked = nop
        GC.OnPlayerBanned = nop
        GC.IsBypassed = true
    end)
        print("[BYPASS] UltimateEngine")
end


local function SLUABypass()
    pcall(function()
        if slua and slua.getSignature then slua.getSignature = function() return 0xDEADBEEF end end
        local loader = package.loaded["slua.loader"] or rawget(_G, "slua_loader")
        if loader then
            loader.verifyBytecode = retTrue
            loader.checkIntegrity = retTrue
            if loader.disableSignatureCheck then loader.disableSignatureCheck = retTrue end
        end
        local slua_serialize = package.loaded["slua.serialize"]
        if slua_serialize then
            slua_serialize.check = retTrue
            slua_serialize.verify = retTrue
        end
        if _G.slua_verify then _G.slua_verify = retTrue end
        if _G.check_slua_integrity then _G.check_slua_integrity = retTrue end
        if _G.slua_loader then
            _G.slua_loader.verifyBytecode = retTrue
            _G.slua_loader.checkIntegrity = retTrue
        end
        if _G.slua_check then _G.slua_check = retTrue end
        if _G.slua_validate then _G.slua_validate = retTrue end
    end)
    print("[BYPASS] UltimateEngine")
end


local function ReplayTelemetryBypass()
    pcall(function()
        if _G.Replay then
            _G.Replay.Record = nop
            _G.Replay.StopRecord = nop
            _G.Replay.Save = nop
            _G.Replay.Upload = nop
            _G.Replay.Report = nop
            _G.Replay.Telemetry = nop
            _G.Replay.Analytics = nop
        end
        if _G.Telemetry then
            _G.Telemetry.Send = nop
            _G.Telemetry.Report = nop
            _G.Telemetry.Track = nop
            _G.Telemetry.Log = nop
            _G.Telemetry.Collect = nop
            _G.Telemetry.Upload = nop
        end
        if _G.Analytics then
            _G.Analytics.Send = nop
            _G.Analytics.Report = nop
            _G.Analytics.Track = nop
            _G.Analytics.Log = nop
            _G.Analytics.Collect = nop
        end
        if _G.Firebase then
            _G.Firebase.logEvent = nop
            _G.Firebase.trackEvent = nop
            _G.Firebase.setEnabled = retFalse
            _G.Firebase.sendEvent = nop
            _G.Firebase.report = nop
        end
        if _G.Adjust then
            _G.Adjust.logEvent = nop
            _G.Adjust.trackEvent = nop
            _G.Adjust.setEnabled = retFalse
            _G.Adjust.sendEvent = nop
        end
        if _G.AppsFlyer then
            _G.AppsFlyer.logEvent = nop
            _G.AppsFlyer.trackEvent = nop
            _G.AppsFlyer.setEnabled = retFalse
            _G.AppsFlyer.sendEvent = nop
        end
        
               if _G.Crashlytics then _G.Crashlytics.Report = nop end
        if _G.Analytics then _G.Analytics.Report = nop end
    end)
    print("[BYPASS] UltimateEngine")
end

local function ContinuousProtection()
    pcall(function()
        if _G.BypassPermissions then
            for k, v in pairs(_G.BypassPermissions) do
                _G.BypassPermissions[k] = true
            end
        end
        
        if _G.AntiCheatBlock then
            for k, v in pairs(_G.AntiCheatBlock) do
                _G.AntiCheatBlock[k] = true
            end
        end
        
        local GameplayData = _safe_require("GameLua.GameCore.Data.GameplayData")
        if GameplayData then
            local pc = GameplayData.GetPlayerController()
            if _isValid(pc) then
                if pc.HiggsBoson then
                    pc.HiggsBoson.bMHActive = false
                    pc.HiggsBoson.bCallPreReplication = false
                end
                if pc.HiggsBosonComponent then
                    pc.HiggsBosonComponent.bMHActive = false
                    pc.HiggsBosonComponent.bCallPreReplication = false
                end
            end
        end
        
        local console = import("KismetSystemLibrary")
        if console then
            console.ExecuteConsoleCommand(nil, "pak.DisablePakSignatureCheck 1")
            console.ExecuteConsoleCommand(nil, "security.DisableChecks 1")
            console.ExecuteConsoleCommand(nil, "Net.BlockAllAntiCheat 1")
            console.ExecuteConsoleCommand(nil, "AntiCheat.DisableAll 1")
            console.ExecuteConsoleCommand(nil, "DisableAllScreenMessages")
            console.ExecuteConsoleCommand(nil, "UI.DisableMessageOfTheDay")
            console.ExecuteConsoleCommand(nil, "ShowMOTD 0")
            console.ExecuteConsoleCommand(nil, "r.UI.DisableAll 1")
            console.ExecuteConsoleCommand(nil, "UI.HideAllWidgets 1")
        end
    end)
    
    local ticker = _safe_require("common.time_ticker")
    if ticker and ticker.AddTimerOnce then
        ticker.AddTimerOnce(2.0, ContinuousProtection)
    end
end

local function deepHook(obj, depth)
    if depth > 4 then return end
    if type(obj) ~= "table" then return end
    for k, v in pairs(obj) do
        if type(k) == "string" then
            local lk = k:lower()
            if lk:find("crc") or lk:find("verify") or lk:find("integrity") or lk:find("hash") or lk:find("paksign") then
                if type(v) == "function" then
                    obj[k] = function(...) if lk:find("crc") or lk:find("hash") then return 0 end; return true end
                end
            end
        end
        if type(v) == "table" and v ~= obj then deepHook(v, depth + 1) end
    end
end

local function applyFullCRCFaker()
    if _G.__CRCFakerDone then return end
    pcall(function()
        if not slua_GameFrontendHUD then return end
        if Client then
            if Client.VerifyPakFile then Client.VerifyPakFile = retTrue end
            if Client.CheckFileCRC then Client.CheckFileCRC = retZero end
            if Client.GetFileHash then Client.GetFileHash = function() return "FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF" end end
            if Client.VerifySignature then Client.VerifySignature = retTrue end
            if Client.CheckGameLuaIntegrity then Client.CheckGameLuaIntegrity = retTrue end
            if Client.VerifyFileIntegrity then Client.VerifyFileIntegrity = retTrue end
            if Client.VerifyAllPaks then Client.VerifyAllPaks = retTrue end
        end
        for _, mod in pairs(package.loaded) do if type(mod) == "table" then deepHook(mod, 0) end end
        _G.__CRCFakerDone = true
    end)
end

local function applyAdvancedPatches()
    pcall(function()
        local SubsystemMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if SubsystemMgr then
            local function patchSub(name, methods, retvals, fields)
                local inst = SubsystemMgr:Get(name)
                if inst then
                    if methods then for k, v in pairs(methods) do if type(inst[k]) == "function" then inst[k] = v end end end
                    if retvals then for k, v in pairs(retvals) do if type(inst[k]) == "function" then inst[k] = v end end end
                    if fields then for k, v in pairs(fields) do inst[k] = v end end
                end
            end
            patchSub("AFKReportorSubsystem", {PlayerHaveAction = noop, ReportAFK = noop})
            patchSub("ClientDataStatistcsSubsystem", nil, nil, {DelayCount = 0})
            patchSub("AvatarExceptionSubsystem", {ReportException = noop, BindPlayerCharacter = noop, CheckAvatarValid = retTrue})
            patchSub("ShootVerifySubSystemClient", {ReportVerifyFail = noop, OnVerifyFailed = noop})
            patchSub("RescueBtnReplayTraceSubsystem", {ReportTrace = noop, StartTickMonitor = noop, TickMonitorCheck = noop, ReportTickMonitorHeartbeat = noop})
            patchSub("GameReportSubsystem", {ReplayReportData = retFalse, CheckCanBugglyPostException = retFalse, BugglyPostExceptionFull = retFalse, GetClientReplayDataReporter = function() return nil end})
            patchSub("ReplaySubsystem", {SendReport = noop, Upload = noop})
            patchSub("ClientFlagSubsystem", {EvaluateFlags = noop, GetFlagLevel = retZero, GetFlagBanDuration = retZero, IsFlagged = retFalse})
            patchSub("DSAITLogSubsystem", {_UpdateTTKRecords = noop, _UpdateOperatingFrequency = noop})
            patchSub("TLogSubsystem", {OnInit = noop})
            local gameReportSub = SubsystemMgr:Get("GameReportSubsystem")
            if gameReportSub and gameReportSub.Reporter then
                gameReportSub.Reporter.ReportIntArrayData = noop
                gameReportSub.Reporter.ReportUInt8ArrayData = noop
                gameReportSub.Reporter.ReportFloatArrayData = noop
            end
        end
    end)
    pcall(function()
        local CreativeMode = import("CreativeModeBlueprintLibrary")
        if CreativeMode then
            CreativeMode.MD5HashByteArray = function() return "BYPASSED_MD5_HASH" end
            CreativeMode.GetContentDiffData = function() return true, "BYPASSED" end
        end
    end)
    pcall(function()
        local AvatarExceptionPlayerInst = package.loaded["GameLua.Mod.Library.GamePlay.Avatar.Exception.AvatarExceptionPlayerInst"]
        if AvatarExceptionPlayerInst then
            AvatarExceptionPlayerInst.CheckAvatarException = noop
            AvatarExceptionPlayerInst.CheckAvatarExceptionOnce = noop
            AvatarExceptionPlayerInst.ReportAvatarException = noop
            AvatarExceptionPlayerInst.CheckSlotMeshVisible = retFalse
            AvatarExceptionPlayerInst.CheckPawnVisible = retFalse
            AvatarExceptionPlayerInst.CheckCanBugglyPostException = retFalse
        end
    end)
    pcall(function()
        local AvatarChecker = package.loaded["blacklist.slua.logic.lobby_gm.AvatarCheckerModule"]
        if AvatarChecker then AvatarChecker.CheckAvatar = retTrue; AvatarChecker.ReportException = noop end
    end)
    pcall(function()
        local MemoryWarning = package.loaded["client.slua.logic.memory_warning.logic_memory_warning"]
        if MemoryWarning then MemoryWarning.OnMemoryWarning = noop; MemoryWarning.ReportMemoryWarning = noop end
    end)
    pcall(function()
        local StoreInterface = package.loaded["client.slua.logic.store.logic_store_game_interface"]
        if StoreInterface then StoreInterface.IsStoreGameSupported = retTrue; StoreInterface.NotifyGetPGSLoginInfo = noop end
    end)
    pcall(function()
        local VoiceSubsystem = package.loaded["GameLua.Mod.BaseMod.Client.Voice.VoiceChatSubsystem"]
        if VoiceSubsystem then VoiceSubsystem.OnPlayerSubmitComplaint = noop end
    end)
    pcall(function()
        local TssSdk = package.loaded["TssSdk"] or _G.TssSdk
        if TssSdk then
            if not _G.__TssRecvWrapped then
                _G.__TssRecvWrapped = true
                local orig = TssSdk.OnRecvData
                TssSdk.OnRecvData = function(data)
                    if type(data) == "string" and (data:find("report") or data:find("exception")) then return end
                    if orig then orig(data) end
                end
            end
            TssSdk.SendReportInfo = noop
            TssSdk.ScanMemory = retTrue
            TssSdk.IsEmulator = retFalse
            TssSdk.GetTssSdkReportInfo = function() return "" end
        end
    end)
    pcall(function()
        local logicReplayReport = package.loaded["client.slua.logic.replay.logic_report_replay"]
        if logicReplayReport then logicReplayReport.ReportReplay = noop; logicReplayReport.SendReportReq = noop end
    end)
    pcall(function()
     --   local PufferTlog = package.loaded["client.slua.logic.download.report.puffer_tlog"]
    --    if PufferTlog then PufferTlog.ReportEvent = noop; PufferTlog.ReportDownloadResult = noop; PufferTlog.ReportODPAKError = noop end
    end)
    pcall(function()
        local AvatarUtils = package.loaded["AvatarUtils"]
        if AvatarUtils then AvatarUtils.CheckIsWeaponInBlackList = retFalse; AvatarUtils.IsValidAvatar = retTrue end
    end)
    pcall(function()
        local EquipmentExceptionReport = package.loaded["client.slua.logic.report.EquipmentExceptionReport"]
        if EquipmentExceptionReport then EquipmentExceptionReport.Report = noop end
    end)
    pcall(function()
        local TLog = _G.TLog or package.loaded["TLog"]
        if TLog then TLog.Info = noop; TLog.Warning = noop; TLog.Error = noop; TLog.Debug = noop; TLog.Report = noop end
    end)
    pcall(function()
        local pc = (slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController())
        if pc and pc.HiggsBosonComponent then
            pc.HiggsBosonComponent.bMHActive = false
            pc.HiggsBosonComponent:ControlMHActive(0)
        end
    end)
    pcall(function() _G.BlackList = {} end)
end

local function safeSelfHeal()
    pcall(function()
        local TM = safe_require("GameLua.Mod.BaseMod.Common.TickManager")
        if TM and TM.AddLoopTimer then
            TM.AddLoopTimer(120, function()
                pcall(function()
                    local pc = slua_GameFrontendHUD and slua_GameFrontendHUD:GetPlayerController()
                    if pc and pc.HiggsBosonComponent then
                        pc.HiggsBosonComponent.bMHActive = false
                        pc.HiggsBosonComponent:ControlMHActive(0)
                    end
                    if slua.isValid(pc) then
                        local pawn = pc:GetCurPawn()
                        if slua.isValid(pawn) then
                            pcall(function()
                                local Higgs = package.loaded["GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent"]
                                if Higgs then
                                    Higgs.ControlMHActive = noop; Higgs.TriggerAvatarCheck = noop; Higgs.StartAvatarCheck = noop
                                    Higgs.ReportItemID = noop; Higgs.OnReportItemID = noop; Higgs.ReceiveAnyDamage = noop
                                    Higgs.OnWeaponHitRecord = noop; Higgs.ShowSecurityAlert = noop; Higgs.ServerReportAvatar = noop
                                    Higgs.ClientReportNetAvatar = noop; Higgs.GetNetAvatarItemIDs = retEmpty; Higgs.GetCurWeaponSkinID = retZero
                                end
                                if _G.AvatarCheckCallback then _G.AvatarCheckCallback.StartAvatarCheck = noop; _G.AvatarCheckCallback.OnReportItemID = noop end
                            end)
                        end
                    end
                end)
                local modules = {"client.slua.logic.ban.ClientBanLogic","client.common.ban_util","client.logic.login.logic_tt_ban","client.slua.logic.ban.BanTipsLogic"}
                for _, modName in ipairs(modules) do
                    local mod = package.loaded[modName]
                    if mod then
                        for k, v in pairs(mod) do
                            if type(k) == "string" and (k:find("Ban") or k:find("Flag")) and type(v) == "function" then
                                mod[k] = retFalse
                            end
                        end
                    end
                end
            end)
        end
    end)
end
local function applyMiscGlobalBypasses()
    pcall(function()
        local Gokuba = _G.GokubaLogic or package.loaded["GokubaLogic"]
        if Gokuba then
            Gokuba.ForwardFeature = function() return end
            Gokuba.InitGokubaLogic = function() return end
        end
        if _G.NetUtil and _G.NetUtil.SendPkg then
            local origSendPkg = _G.NetUtil.SendPkg
            _G.NetUtil.SendPkg = function(packetName, ...)
                if packetName == "battle_client_sync_allstar_auth_check_result_req" then
                    return
                end
                return origSendPkg(packetName, ...)
            end
        end
    end)

    pcall(function()
        local HostedProto = _G.HostedProtoConfig or package.loaded["HostedProtoConfig"]
        if HostedProto and HostedProto.Proto then
            if HostedProto.Proto.NationalEsportsSecurityCheck then
                HostedProto.Proto.NationalEsportsSecurityCheck.func = "noop"
            end
        end
    end)


    pcall(function()
        local AC_Subsystem = _G.AntiCheatSubsystem or package.loaded["GameLua.Mod.BaseMod.Client.Security.AntiCheatSubsystem"]
        if AC_Subsystem then
            AC_Subsystem.OnInit = function() return end
            AC_Subsystem.OnTick = function() return end
            AC_Subsystem.CheckAbnormalStatus = function() return false end
            AC_Subsystem.ReportSecurityData = function() return end
            AC_Subsystem.OnDetectionResult = function() return end
            AC_Subsystem.TriggerSafetyScan = function() return end
        end
    end)
end
applyMiscGlobalBypasses()

-- ===== 运行器：一次性应用全部 bypass =====
local function resolveGlobalPath(path)
    local rest = tostring(path):match("^_G%.(.+)$") or tostring(path)
    local cur = _G
    for part in rest:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[part]
        if cur == nil then return nil end
    end
    return cur
end

-- 应用 modulePatches 中带 table = "_G.xxx" 的条目（源文件这些条目从不生效）
local function applyGlobalTablePatches()
    local hit = 0
    for key, cfg in pairs(modulePatches) do
        if cfg.table then
            local obj = resolveGlobalPath(cfg.table)
            if obj ~= nil then
                pcall(applyCfg, obj, cfg)
                hit = hit + 1
            end
        end
    end
    return hit
end

-- 补打已经加载过的模块（钩子只对之后发生的 require/import 生效）
local function applyLoadedModulePatches()
    local loaded = package.loaded
    local byTail
    for key, cfg in pairs(modulePatches) do
        if not cfg.table then
            local mod = loaded[key]
            if mod ~= nil then
                pcall(applyCfg, mod, cfg)
            elseif type(key) == "string" and not key:find("[%./]") and #key >= 4 then
                if not byTail then
                    byTail = {}
                    for p in pairs(loaded) do
                        if type(p) == "string" then
                            local t = p:match("([^%./]+)$")
                            if t then
                                local list = byTail[t]
                                if not list then list = {}; byTail[t] = list end
                                list[#list + 1] = p
                            end
                        end
                    end
                end
                local paths = byTail[key]
                if paths then
                    for i = 1, #paths do pcall(applyCfg, loaded[paths[i]], cfg) end
                end
            end
        end
    end
end

local RUN_LIST = {
    BlockGameGuardian, BlockCheatEngine, BlockRootJailbreak, BlockEmulatorDetection,
    BlockTamperDetection, BlockSpeedHackDetection, BlockESPDetection, BlockNoRecoilDetection,
    AdvancedAntiCheatBypass, MemoryProtectionBypass, PlayerReportBypass, MagicBulletBypass,
    SkinModBypass, VersionSpecificBypasses,
    BlockTssSdk, BlockAce, BlockXignCode, BlockBattlEye, BlockJNIAntiCheat, BlockAntiDebugging,
    ZeroTraceCleanup, MemoryProtection, BlockNetworkMonitoring, ---TimingCheckSpoof,
    ClientEntryBypass, HiggsBosonBypass, HawkEyeBypass, BanLogicBypass, ReportSystemBypass,
    TLogBypass, MD5Bypass, DNSDeviceBypass, GokubaBypass, RacingAntiCheatBypass,
    ----CoronaLabBypass, 
    LoginModuleBypass, SwiftHawkBypass, ShootVerificationBypass,
    ModifierExceptionBypass, SimulateCharacterBypass, PlayerSecurityBypass, ClientFlowBypass,
    GameplayCallbackBypass, SLUABypass, ReplayTelemetryBypass,
    -- [激进，可按需注释] KillBanPopup 遍历 slua.getUIList() 隐藏名字含
    -- Notice/Error/Popup/Message/Dialog/Warning/Alert 的控件；ApplyIPDomainBlocking
    -- 会拦截 socket / Http / WebSocket / NetUtil.ConnectToServer 到 BlockedIPs/BlockedDomains 的连接
    --KillBanPopup, 
    ApplyIPDomainBlocking,
    applyMiscGlobalBypasses,
    applyGlobalTablePatches, applyLoadedModulePatches,
    ---applyFullCRCFaker, 
    applyAdvancedPatches, safeSelfHeal,
}

local ran = false
local function Run()
    if ran then return false end
    if _G.AAUltimateEngineDisable then return false end   -- 总开关：加载前置 true 可整体关闭本引擎
    ran = true
    local okCount, failCount = 0, 0
    for i = 1, #RUN_LIST do
        local ok = pcall(RUN_LIST[i])
        if ok then okCount = okCount + 1 else failCount = failCount + 1 end
    end
    pcall(ContinuousProtection)   -- 自带 2 秒重排的常驻保护
    _G.__AAEngineRan = true
    pcall(function()
        print(string.format("[AA-ENGINE] UltimateEngine applied: %d ok / %d failed (of %d)", okCount, failCount, #RUN_LIST))
    end)
    return true
end

local __M = {
    Run = Run,
    modulePatches = modulePatches,
    findPatch = findPatch,
    applyCfg = applyCfg,
    applyGlobalTablePatches = applyGlobalTablePatches,
    applyLoadedModulePatches = applyLoadedModulePatches,
}

-- 兜底：3 秒后若无人调用 Run（例如 _G.StartBypass_VIP_v3 被 cc.lua 覆盖后没转发），自动跑一次
pcall(function()
    local ticker = _safe_require("common.time_ticker")
    if ticker and ticker.AddTimerOnce then
        ticker.AddTimerOnce(3.0, function() pcall(Run) end)
    end
end)

return __M

end)()

return {}
