function XBO takes nothing returns nothing
	if IsPickingHero and TimerGetRemaining(NK)> 0 and((IsPlayerSentinel(GetTriggerPlayer()) and CK[0]> 0) or(IsPlayerScourge(GetTriggerPlayer()) and CK[1]> 0)) then
		if IsPlayerSentinel(GetTriggerPlayer()) then
			set CK[0] = CK[0]-1
			if IsUnitDeath(HR) then
				call KillUnit(JR)
			else
				call KillUnit(HR)
			endif
		else
			set CK[1] = CK[1]-1
			if IsUnitDeath(KR) then
				call KillUnit(LR)
			else
				call KillUnit(KR)
			endif
		endif
		call ExecuteFunc("XCO")
		call DisplayTimedTextToPlayer(LocalPlayer, .0, .0, DisplayTextDuration[LocalPlayerId], PlayerColorHex[GetPlayerId(GetTriggerPlayer())] + GetPlayerName(GetTriggerPlayer()) + "|r" + " 增加了45秒的选择时间.")
	endif
endfunction

function XCO takes nothing returns nothing
	local integer i = R2I(TimerGetRemaining(NK))
	call TimerStart(NK, i + 45, false, function SMO)
endfunction
function UEO takes player p returns nothing
	local integer UXO
	local integer ZKE
	local integer i
	local integer te
	if IsPickingHero then
		if GetGameTime()> JN[GetPlayerId(p)] then
			if GS == false then
				call DisplayTimedTextToPlayer(p, .0, .0, 10., "|cff99ccff" + "你现在还不能使用这个命令." + "|r")
			else
				if FP[GetPlayerId(p)] then
					call DisplayTimedTextToPlayer(p, .0, .0, 10., "|cff99ccff" + "你已经将你的所有技能选择完毕." + "|r")
				else
					set JN[GetPlayerId(p)] = GetGameTime() + 4
					set i = GetPlayerId(p)
					loop
					exitwhen FP[i]
						if MainModeName =="sd" or MainModeName =="md" then
							loop
								set UXO = UIE(GetRandomInt(1, MAX_HERO_INDEX))
							exitwhen(DP[i * MAX_HERO_INDEX + UXO]and ZQ[UXO]== false)
							endloop
							set ZKE =(UXO * 4)-4
							set ZKE = ZKE + GetRandomInt(1, 4)
							call SaveInteger(HY,'0REA','0PID', i)
							call SaveInteger(HY,'0REA','0SID', ZKE)
							call SaveBoolean(HY,'0REA','000B', false)
							call ExecuteFunc("SPO")
						else
							loop
								set ZKE =(GetRandomInt(1, MAX_HERO_INDEX * 4))
								set te = UIE((ZKE + 3)/ 4)
							exitwhen(ZQ[te]== false and GetPlayerTechMaxAllowed(p, HeroListTypeId[te])> 0)
							endloop
							call SaveInteger(HY,'0REA','0PID', i)
							call SaveInteger(HY,'0REA','0SID', ZKE)
							call SaveBoolean(HY,'0REA','000B', false)
							call ExecuteFunc("SPO")
						endif
					endloop
					call DisplayTimedTextToPlayer(p, .0, .0, 10., "|cff99ccff" + "你现在准备好了，你剩下的技能将随机选择." + "|r")
					call ExecuteFunc("SQO")
				endif
			endif
		else
			call DisplayTimedTextToPlayer(p, .0, .0, 10., "|cff99ccff这条命令你使用得太频繁了，请稍后。|r")
		endif
	endif
endfunction
function UOO takes nothing returns nothing
	call UEO(GetTriggerPlayer())
endfunction
function XGO takes nothing returns nothing
	call UEO(TempPlayer)
endfunction

function UIO takes nothing returns nothing
	if not IsPickingHero and MainModeName != "md" then
		call ExecuteFunc("UAO")
	endif
endfunction
function UNO takes nothing returns nothing
	if not IsPickingHero then
		call ExecuteFunc("UBO")
	endif
endfunction

function Y4O takes nothing returns nothing
	local integer playerIndex = GetPlayerId(GetTriggerPlayer())
	local integer i = S2I(SubString(GetEventPlayerChatString(), 2, 3))
	if i == 0 then
		set i = S2I(SubString(GetEventPlayerChatString(), 3, 4))
	endif
	if IsPickingHero then
		if GetGameTime()> HN[playerIndex] + 2 then
			if i < 7 and i > 0 then
				set HN[playerIndex] = GetGameTime()
				call RIR(playerIndex, PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + i])
				set FP[playerIndex] = false
			else
				call InterfaceErrorForPlayer(GetTriggerPlayer(), "Wrong index, try [1-6]")
			endif
		else
			call InterfaceErrorForPlayer(GetTriggerPlayer(), "Do not spam. Try later.")
		endif
	endif
endfunction
function reset_choice takes player p, boolean b returns nothing
	local integer id = GetPlayerId(p)
	if IsPickingHero then
		if b or GetGameTime()> HN[id] + 2 then
			set HN[id] = GetGameTime()
			call RIR(id, PlayerSkillIndices[id * MAX_SKILL_SLOTS + 1])
			call RIR(id, PlayerSkillIndices[id * MAX_SKILL_SLOTS + 2])
			call RIR(id, PlayerSkillIndices[id * MAX_SKILL_SLOTS + 3])
			call RIR(id, PlayerSkillIndices[id * MAX_SKILL_SLOTS + 4])
			call RIR(id, PlayerSkillIndices[id * MAX_SKILL_SLOTS + 5])
			call RIR(id, PlayerSkillIndices[id * MAX_SKILL_SLOTS + 6])
			set FP[id] = false
		else
			call InterfaceErrorForPlayer(p, "Do not spam. Try later.")
		endif
	endif
endfunction
function RAR takes nothing returns nothing
	call reset_choice(GetTriggerPlayer(), false)
endfunction
