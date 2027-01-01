// 有等级区分
function GetHeroSkillTip takes integer id, string s, integer level returns string
	return GetObjectName(id) + "[|cffffcc00" + s + "|r] - [|cffffcc00等级 " + I2S(level) + "|r]"
endfunction
function GetHeroSkillResearchTip takes integer id, string s returns string
    return "学习" + GetObjectName(id) + "[|cffffcc00" + s + "|r] - [|cffffcc00等级 %d|r]"
endfunction
// 没有等级
function GetUnitAbilityTip takes integer id, string s returns string
	return GetObjectName(id) + "[|cffffcc00" + s + "|r]"
endfunction


function SetAbilityHotKey takes unit u, integer id, integer hotkey, player p returns nothing
	local integer a = 1
	local integer i
	call SetUnitAbilityLevel(u, id, 4)
	if (LocalPlayer == p) then
		if LoadBoolean(LocalHashTable, id, KEY_USE_DOUBLECLICK_SPELL) then
			set i = YDWEGetUnitAbilityDataInteger(u, id, 1, 200)
			set KeyCanDoubleClickSpell[i] = KeyCanDoubleClickSpell[i] - 1
			set KeyCanDoubleClickSpell[hotkey] = KeyCanDoubleClickSpell[hotkey] + 1
			call SaveInteger(LocalHashTable, id, HotKeyStringHash, hotkey)
		endif
		set i = GetUnitAbilityLevel(u, id)
		call DisplayTextToPlayer(LocalPlayer, 0, 0, "修改技能" + GetObjectName(id) + "快捷键为" + "[|cffffcc00" + SubString(YDWEId2S(hotkey), 3, 4) + "|r]")
		call YDWESetUnitAbilityDataInteger(u, id, 1, 200, hotkey)
		call YDWESetUnitAbilityDataInteger(u, id, 1, 201, hotkey)
		call YDWESetUnitAbilityDataInteger(u, id, 1, 202, hotkey)
		call YDWESetUnitAbilityDataString(u, id, 1, 214, "学习" + GetObjectName(id) + "[|cffffcc00" + SubString(YDWEId2S(hotkey), 3, 4) + "|r] - [|cffffcc00等级 %d|r]")
		loop
		exitwhen a > i
			call YDWESetUnitAbilityDataString(u, id, a, 215, GetHeroSkillTip(id, Key2Str(hotkey), a))
			set a = a + 1
		endloop
	endif
endfunction
function SetExtraAbilityHotKey takes unit u, integer id, integer hotkey, player p returns nothing
	if (LocalPlayer == p) then
		call DisplayTextToPlayer(LocalPlayer, 0, 0, "修改 额外技能 " + GetObjectName(id) + "快捷键为" + "[|cffffcc00" + SubString(YDWEId2S(hotkey), 3, 4) + "|r]")
		call YDWESetUnitAbilityDataInteger(u, id, 1, 200, hotkey)
		call YDWESetUnitAbilityDataString(u, id, 1, 215, GetUnitAbilityTip(id, YDWEId2S(hotkey) ) )
	endif
endfunction
function SetPasAbilityHotKey takes unit u, integer id, integer hotkey, player p returns nothing
	if (p == LocalPlayer) then
		call DisplayTextToPlayer(LocalPlayer, 0, 0, "修改被动技能" + GetObjectName(id) + "学习快捷键为" + "[|cffffcc00" + SubString(YDWEId2S(hotkey), 3, 4) + "|r]")
		call YDWESetUnitAbilityDataInteger(u, id, 1, 202, hotkey)
		call YDWESetUnitAbilityDataString(u, id, 1, 214, "学习" + GetObjectName(id) + "[|cffffcc00" + SubString(YDWEId2S(hotkey), 3, 4) + "|r] - [|cffffcc00等级 %d|r]")
	endif
endfunction
function lua_GetButtonAbility takes integer i returns integer
	if i == 1 then
		return GetLocalAbilityId( 0, 2 )
	elseif i == 2 then
		return GetLocalAbilityId( 1, 2 )
	elseif i == 3 then
		return GetLocalAbilityId( 2, 2 )
	elseif i == 4 then
		return GetLocalAbilityId( 3, 2 )
	elseif i == 5 then
		return GetLocalAbilityId( 0, 1 )
	elseif i == 6 then
		return GetLocalAbilityId( 1, 1 )
	elseif i == 7 then
		return GetLocalAbilityId( 2, 1 )
	elseif i == 8 then
		return GetLocalAbilityId( 3, 1 )
	elseif i == 9 then
		return GetLocalAbilityId( 0, 0 )
	endif
	return 0
endfunction

function Loacl_SetUnitAbilityHotkey takes unit u, integer id, integer hotkey returns nothing
	local integer i = 200
	local boolean b = false
	loop
	exitwhen i > 202
		if YDWEGetUnitAbilityDataInteger(u, id, 1, i) != 0 then
			if YDWESetUnitAbilityDataInteger(u, id, 1, i, hotkey) then
				set b = true
			endif
		endif
		set i = i + 1
	endloop
	if YDWEGetUnitAbilityDataString(u, id, 2, 215) == "" then
		call YDWESetUnitAbilityDataString(u, id, 1, 215, GetUnitAbilityTip(id, Key2Str(hotkey) ) )
	else
		set i = 1
		loop
		exitwhen YDWEGetUnitAbilityDataString(u, id, i, 215) == ""
			call YDWESetUnitAbilityDataString(u, id, i, 215, GetHeroSkillTip(id, Key2Str(hotkey),i ) )
			set i = i + 1
		endloop
		call YDWESetUnitAbilityDataString(u, id, 1, 214, "学习" + GetObjectName(id) + "[|cffffcc00" + SubString(YDWEId2S(hotkey), 3, 4) + "|r] - [|cffffcc00等级 %d|r]")
	endif	
	if b then
		call DisplayTextToPlayer(LocalPlayer, 0, 0, "修改技能" + GetObjectName(id) + "快捷键为" + "[|cffffcc00" + SubString(YDWEId2S(hotkey), 3, 4) + "|r]")
		if LoadBoolean(LocalHashTable, id, KEY_USE_DOUBLECLICK_SPELL) then
			set i = YDWEGetUnitAbilityDataInteger(u, id, 1, 200)
			set KeyCanDoubleClickSpell[i] = KeyCanDoubleClickSpell[i] - 1
			set KeyCanDoubleClickSpell[hotkey] = KeyCanDoubleClickSpell[hotkey] + 1
			call SaveInteger(LocalHashTable, id, HotKeyStringHash, hotkey)
		endif
	else
		call DisplayTextToPlayer(LocalPlayer, 0, 0, "该技能没有快捷键。")
	endif
endfunction

function HKY_C takes player p returns nothing 
	local unit u = null
	local integer i = S2I(SubString(GetEventPlayerChatString(), 6, 8))
	local integer hotkey 
	if i < 1 or i > 9 then
		call DisplayTimedTextToPlayer(p, .5,-1., 10., "|cffffcc00错误的参数，技能按钮取值必须为1至11。|r")
		return
	endif
	if i > 9 then
		set hotkey = YDWES2Id(StringCase(SubString(GetEventPlayerChatString(), 9, 10), true))
	else
		set hotkey = YDWES2Id(StringCase(SubString(GetEventPlayerChatString(), 8, 9), true))
	endif
	if hotkey < 65 or hotkey > 90 then
		call DisplayTimedTextToPlayer(p, .5,-1., 10., "|cffffcc00错误的参数，快捷键的取值必须为26英文字母。|r")
		return
	endif
	set u = GetPlayerSelectedUnit()
	set i = lua_GetButtonAbility(i)
	if i == 0 or i == 'AHer' or i == 'Asel' or i == 'Asud' then
		call DisplayTimedTextToPlayer(p, .5,-1., 10., "|cffffcc00没有该技能，技能按钮的位置为\n9\n5 6 7 8\n1 2 3 4\n|r")
	else
		call Loacl_SetUnitAbilityHotkey(u, i, hotkey)
	endif
	set u = null
endfunction

function HKY takes nothing returns nothing
	if LocalPlayer == GetTriggerPlayer() then
		call HKY_C(LocalPlayer)
	endif
endfunction
function FireRemnant_Hk takes unit u, integer id, integer hotkey, player p returns boolean
	local integer e
	if id == 'A2JR' then
		set e = 0
		loop
			if e == 0 then
				set id = 'A2JK'
			elseif e == 1 then
				set id = 'A2JQ'
			elseif e == 2 then
				set id = 'A2JP'
			elseif e == 3 then
				set id = 'A2JR'
			elseif e == 4 then
				set id = 'A2JO'
			endif
		exitwhen e > 4
			call UnitAddAbility(u, id)
			call SetAbilityHotKey(u, id, hotkey, p)
			call UnitRemoveAbility(u, id)
			set e = e + 1
		endloop
		return true
	endif
	return false
endfunction
function Ike_Sht takes player p, integer i, integer hotkey returns nothing
	local integer id = 0
	local integer a = 1
	local integer e = 1
	local integer pid = GetPlayerId(p)
	local integer AghanimID
	local boolean b1 = false
	local boolean b2 = false
	local integer IkeyID
	local integer f
	local unit u = CirclesUnit[GetPlayerId(p)]
	if HeroSkill_IsPassive[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]] then
		set id = HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]]
		if id != 0 then
			call UnitAddAbility(u, id)
			call SetPasAbilityHotKey(u, id, hotkey, p)
			call UnitRemoveAbility(u, id)
			if id == 'A088' then
				set id = 'A2KQ'
				call UnitAddAbility(u, id)
				call SetExtraAbilityHotKey(u, id, hotkey, p)
				call UnitRemoveAbility(u, id)
			endif
		endif
	else
		set id = HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]]
		if FireRemnant_Hk(u, id, hotkey, p) then
			set u = null
			return
		endif
		if id == 'A08Q' then
			set id = 'A08c'
			call UnitAddAbility(u, id)
			call SetAbilityHotKey(u, id, hotkey, p)
			call UnitRemoveAbility(u, id)
			set id = 'A08E'
			call UnitAddAbility(u, id)
			call SetAbilityHotKey(u, id, hotkey, p)
			call UnitRemoveAbility(u, id)
			set id = 'A08Q'
		endif
		set IkeyID = LoadInteger(ExtraHT, HTKEY_SWITCHING_SKILLS, id)
		set AghanimID = HeroSkill_SpecialId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]]
		if AghanimID != 0 then
			set b1 = true
		endif
		if IkeyID != 0 then
			set b2 = true
		endif
		if b1 or b2 then
			set f = 2
			if b1 and b2 then
				if LoadBoolean(ExtraHT, HTKEY_SWITCHING_SKILLS, id) then
					set f = 4
				endif
			endif
			if id == 'A2E5' then
				set f = 3
			endif
			loop
			exitwhen e > f
				if e == 1 then
					set id = HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]]
				elseif b2 then
					set id = IkeyID
				elseif b1 then
					set id = AghanimID 
				endif
				if e == 3 then
					set id = AghanimID 
				elseif e == 4 then
					set id = LoadInteger(ExtraHT, HTKEY_SWITCHING_SKILLS, AghanimID)	
				endif
				if id != 0 then
					call UnitAddAbility(u, id)
					call SetAbilityHotKey(u, id, hotkey, p)
					call UnitRemoveAbility(u, id)
				endif
				set e = e + 1
			endloop
		else
			if id != 0 then
				call UnitAddAbility(u, id)
				call SetAbilityHotKey(u, id, hotkey, p)
				call UnitRemoveAbility(u, id)
			endif
		endif
	endif
	set u = null
endfunction

function IKY takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer hotkey = YDWES2Id(StringCase(SubString(GetEventPlayerChatString(), 8, 9), true))
	local integer i = S2I(SubString(GetEventPlayerChatString(), 6, 7))
	if hotkey < 64 or hotkey > 91 then
		call InterfaceErrorForPlayer(p, "错误的参数，快捷键的取值必须为26英文字母。")
		return
	endif
	if i < 0 or i > (4 + ExtraSkillsCount) then
		call InterfaceErrorForPlayer(p, "错误的参数，技能编号的取值必须以-si面板中为准。")
		return
	endif
	call Ike_Sht(p, i, hotkey)
endfunction
