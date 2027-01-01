function TZO takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local boolean b = LoadBoolean(OtherHashTable, GetHandleId(p),'UIds')
	//call Click_CheckBox_Nothing(p, 18)
	if LocalPlayer == p then
		call GetSetupText("信使复活窗口", b)
	endif
	call SaveBoolean(OtherHashTable, GetHandleId(p),'UIds', not b)
endfunction
function T_O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer pid = GetPlayerId(p)
	//call Click_CheckBox_Nothing(p, 17)
	if LocalPlayer == p then
		call GetSetupText("快速清理", DisplayTextDuration[pid]== 10.)
	endif
	if DisplayTextDuration[pid]== 1. then
		//call DisplayTimedTextToPlayer(p, 0, 0, 3, "|c00aeae00 快速清理关闭|r - 所有死亡信息持续显示10秒.")
		set DisplayTextDuration[pid] = 10.
	else
		//call DisplayTimedTextToPlayer(p, 0, 0, 3, "|c00fcfa00 快速清理开启|r - 所有死亡信息持续显示1秒.")
		set DisplayTextDuration[pid] = 1.
	endif
endfunction
// function T0O takes nothing returns nothing
// 	call SaveBoolean(OtherHashTable, GetHandleId(GetTriggerPlayer()),'NSHK', true)
// 	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "|c00aeae00 无相同热键|r 模式关闭 - 你可以选择任意热键冲突的技能")
// endfunction

function SetCharges takes player p returns nothing
	local boolean b = LoadBoolean(OtherHashTable, GetHandleId(p),'OptC')
	call SaveBoolean(OtherHashTable, GetHandleId(p),'OptC', not b)
	if LocalPlayer == p then
		call GetSetupText("充能显示", b)
	endif
endfunction
function T2O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	call SetCharges(p)
	//call Click_CheckBox_Nothing(p, 3)
endfunction

function SetupDoubleClickSpell takes nothing returns nothing
    local player p = GetTriggerPlayer()
    local integer pid = GetPlayerId(p)
    local integer option = PlayerSettings.DOUBLE_TAP_ABILITY_TO_SELF_CAST
    local boolean enable = not PlayerSettings[pid].IsSettingEnable(option)
    // 聊天事件在所有客户端执行同一选项变更，只有本人更新界面和保存设置。
    call PlayerSettings[pid].EnableSetting(option, enable)
    if GetLocalPlayer() == p then
        call SettingsPanelCheckBoxSetActivatByIndex(option, enable)
        call GetSetupText("双击对己施法", enable)
    endif
endfunction


function T3O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer pid = GetPlayerId(p)
	set ZR[pid] = not ZR[pid]
	//call Click_CheckBox_Nothing(p, 14)
	if LocalPlayer == p then
		call GetSetupText("震动视角", ZR[pid])
	endif
endfunction
function T4O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer pid = GetPlayerId(p)
	if LocalPlayer == p then
		call GetSetupText("自动装置神符", XI[pid])
	endif
	set XI[pid] = not XI[pid]
	//call Click_CheckBox_Nothing(p, 8)
	//if XI[pid] then
	//	call DisplayTimedTextToPlayer(p, 0, 0, 5, "右键点击|cffff0000神符|r时|c0000FF00不会|r把神符装入瓶中")
	//else
	//	call DisplayTimedTextToPlayer(p, 0, 0, 5, "右键点击|cffff0000神符|r时|c0000FF00将会|r把神符装入瓶中")
	//endif

endfunction
function T5O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer pid = GetPlayerId(p)
	set JI[pid] = not JI[pid]
	if LocalPlayer == p then
		call GetSetupText("技能可见", JI[pid])
	endif
endfunction
function T6O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	if GetEventPlayerChatString() == "-sddon" then
		//call DisplayTimedTextToPlayer(p, .0, .0, 10., "|cffff0000[SDD] |r" + "|c006699CC" + "显示伤害值已 |c0000FF00开启|r" + "|c006699CC" + "." + "|r")
		set EnableMapSetup__ShowDamageTextTag[GetPlayerId(p)] = true
		//call Set_CheckBox_Nothing(p, 15, true)
	else
		//call DisplayTimedTextToPlayer(p, .0, .0, 10., "|cffff0000[SDD] |r" + "|c006699CC" + "显示伤害值已 |c0000FF00关闭|r" + "|c006699CC" + "." + "|r")
		set EnableMapSetup__ShowDamageTextTag[GetPlayerId(p)] = false
		//call Set_CheckBox_Nothing(p, 15, false)
	endif
	if LocalPlayer == p then
		call GetSetupText("显示伤害值", EnableMapSetup__ShowDamageTextTag[GetPlayerId(p)])
	endif
endfunction
// function T7O takes nothing returns nothing
// 	local integer pid = GetPlayerId(GetTriggerPlayer())
// 	if GetUnitAbilityLevel(PlayerHeroes[pid],'A0AK')> 0 or GetUnitAbilityLevel(PlayerHeroes[pid],'A1FY')> 0 then
// 		if GetUnitAbilityLevel(PlayerHeroes[pid],'A1WF') == 0 then
// 			call UnitAddPermanentAbility(PlayerHeroes[pid],'A1WF')
// 		else
// 			call UnitRemoveAbility(PlayerHeroes[pid],'A1WF')
// 		endif
// 	endif
// endfunction
function T8O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local boolean CD = LoadBoolean(ObjectHashTable, GetHandleId(p), 4)
	if CD then
		call DisplayTimedTextToPlayer(p, .0, .0, 10., "被动技能内置冷却时间显示已 |c00FF0000关闭|r")
		call SaveBoolean(ObjectHashTable, GetHandleId(p), 4, false)
	else
		call DisplayTimedTextToPlayer(p, .0, .0, 10., "被动技能内置冷却时间显示已 |c00FF0000开启|r")
		call SaveBoolean(ObjectHashTable, GetHandleId(p), 4, true)
	endif
endfunction

function V2R takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer x = GetPlayerId(p)
	if GetEventPlayerChatString() == "-don"or GetEventPlayerChatString() == "-deathon"then
		//call Set_CheckBox_Nothing(p, 18, true)
		set F4V[x] = true
		call GetSetupText("复活计时器窗口", true)
		//call DisplayTimedTextToPlayer(p, 0, 0, 10, GetObjectName('n08W'))
	else
		//call Set_CheckBox_Nothing(p, 18, false)
		set F4V[x] = false
		call GetSetupText("复活计时器窗口", false)
		//call DisplayTimedTextToPlayer(p, 0, 0, 10, GetObjectName('n08X'))
	endif
endfunction
function V3R takes nothing returns nothing
	if (GetEventPlayerChatString() == "-showdeny") then
		set F6V[GetPlayerId(GetTriggerPlayer())] = true
	else
		set F6V[GetPlayerId(GetTriggerPlayer())] = false
	endif
endfunction
function V4R takes nothing returns nothing
	call InterfaceErrorForPlayer(GetTriggerPlayer(), GetObjectName('n0HG'))
endfunction
function V5R takes nothing returns nothing
	local player p = GetTriggerPlayer()
	call ForceRemovePlayer(AllPlayerForce, p)
	call GetSetupText(GetObjectName('n08U'), true)
	//call Set_CheckBox_Nothing(p, 12, true)
endfunction
function V6R takes nothing returns nothing
	local player p = GetTriggerPlayer()
	call ForceAddPlayer(AllPlayerForce, p)
	call GetSetupText(GetObjectName('n08U'), false)
	//call Set_CheckBox_Nothing(p, 12, false)
endfunction

function ERR takes nothing returns nothing
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n090'))
	set NeedHideHeroNames[GetPlayerId(GetTriggerPlayer())] = true
	if LocalPlayer== GetTriggerPlayer() then
		call SetPlayerName(SentinelPlayers[1], PlayersName[GetPlayerId(SentinelPlayers[1])])
		call SetPlayerName(SentinelPlayers[2], PlayersName[GetPlayerId(SentinelPlayers[2])])
		call SetPlayerName(SentinelPlayers[3], PlayersName[GetPlayerId(SentinelPlayers[3])])
		call SetPlayerName(SentinelPlayers[4], PlayersName[GetPlayerId(SentinelPlayers[4])])
		call SetPlayerName(SentinelPlayers[5], PlayersName[GetPlayerId(SentinelPlayers[5])])
		call SetPlayerName(ScourgePlayers[1], PlayersName[GetPlayerId(ScourgePlayers[1])])
		call SetPlayerName(ScourgePlayers[2], PlayersName[GetPlayerId(ScourgePlayers[2])])
		call SetPlayerName(ScourgePlayers[3], PlayersName[GetPlayerId(ScourgePlayers[3])])
		call SetPlayerName(ScourgePlayers[4], PlayersName[GetPlayerId(ScourgePlayers[4])])
		call SetPlayerName(ScourgePlayers[5], PlayersName[GetPlayerId(ScourgePlayers[5])])
	endif
endfunction
function EIR takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer id = GetPlayerId(p)
	//call Click_CheckBox_Nothing(p, 11)
	if T3[id] then
		set T3[id] = false
		call DisplayTimedTextToPlayer(p, 0, 0, 10, GetObjectName('n08T'))
	else
		set T3[id] = true
		call DisplayTimedTextToPlayer(p, 0, 0, 10, GetObjectName('n091'))
	endif
endfunction
//-si
function EAR takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer id = GetPlayerId(p)
	//set IsPlayersEnableItemInfo[id] = ( IsPlayersEnableSkillInfo[id] and Setup_ItemInfo[id] ) //-ii
	set IsPlayersEnableSkillInfo[id] = not IsPlayersEnableSkillInfo[id] // -si
	//set Setup_SkillInfo[id] = IsPlayersEnableSkillInfo[id]
	//if LocalPlayer == p then
	//	call DzFrameSetEnable(OptionCheckBoxs[5], not IsPlayersEnableSkillInfo[id])
	//	if not IsPlayersEnableSkillInfo[id] and Setup_ItemInfo[id] then
	//		call DzFrameSetEnable(OptionCheckBoxs[4], false)
	//	elseif IsPlayersEnableSkillInfo[id] then
	//		call DzFrameSetEnable(OptionCheckBoxs[4], true)
	//	endif
	//	call DzFrameShow( OptionCheckBoxsHighLight[4], IsPlayersEnableSkillInfo[id] )
	//	set IsMenuOptionCheckBoxEnabled[4] = IsPlayersEnableSkillInfo[id]
	//endif
endfunction
//-ii
function ENR takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer id = GetPlayerId(p)
	//set IsPlayersEnableSkillInfo[id] = ( IsPlayersEnableItemInfo[id] and Setup_SkillInfo[id] ) //-si
	set IsPlayersEnableItemInfo[id] = not IsPlayersEnableItemInfo[id] //-ii
	//set Setup_ItemInfo[id] = IsPlayersEnableItemInfo[id]
	//if LocalPlayer == p then
	//	call DzFrameSetEnable(OptionCheckBoxs[4], not IsPlayersEnableItemInfo[id])
	//	if not IsPlayersEnableItemInfo[id] and Setup_SkillInfo[id] then
	//		call DzFrameSetEnable(OptionCheckBoxs[5], false)
	//	elseif IsPlayersEnableItemInfo[id] then
	//		call DzFrameSetEnable(OptionCheckBoxs[5], true)
	//	endif
	//	call DzFrameShow( OptionCheckBoxsHighLight[5], IsPlayersEnableItemInfo[id] )
	//	set IsMenuOptionCheckBoxEnabled[5] = IsPlayersEnableItemInfo[id]
	//endif
endfunction

function EDR takes nothing returns nothing
	call B4X(GetTriggerPlayer())
	if GetTriggerEventId() == EVENT_PLAYER_END_CINEMATIC then
		return
	endif
	set BR[GetPlayerId(GetTriggerPlayer())] = BR[GetPlayerId(GetTriggerPlayer())] + 1
	if (BR[GetPlayerId(GetTriggerPlayer())]== 1) then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "Use command |c00ff0505-fc|r to reduce the duration of kill messages")
	endif
endfunction
