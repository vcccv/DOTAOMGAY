function S6OCD takes nothing returns nothing
	local player p = GetTriggerPlayer()
	call ShowAbilityCd_Actions(p, false)
	//call Click_CheckBox_Nothing(p, 2)
endfunction
function S6O takes nothing returns nothing
	local player p = GetTriggerPlayer()
	call Q_X(p, false)
	//call Click_CheckBox_Nothing(p, 1)
endfunction
function LZSB takes nothing returns nothing
	local player p = GetTriggerPlayer()
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, GetPlayerName(p) + " 已开启了隐藏作弊码")
endfunction
function JUHUABUniubi takes nothing returns nothing
	set ShouSiJuHuaB = true
	call DestroyTimer(GetExpiredTimer())
endfunction
function JUHUANIUBI takes nothing returns nothing
	local timer t
	if ShouSiJuHuaB then
		set ShouSiJuHuaB = false
		call PlaySoundBJ(ShouSiJuHua)
		set t = CreateTimer()
		call TimerStart(t, 80.00, false, function JUHUABUniubi)
	endif
	set t = null
endfunction
function WOJIUPAO takes nothing returns nothing
	set JUHUABIEPAOB = true
	call DestroyTimer(GetExpiredTimer())
endfunction
function JUHUAZHANZU takes nothing returns nothing
	local timer t
	if JUHUABIEPAOB then
		set JUHUABIEPAOB = false
		call PlaySoundBJ(JUHUABIEPAO)
		set t = CreateTimer()
		call TimerStart(t, 80.00, false, function WOJIUPAO)
	endif
	set t = null
endfunction
function WOZAODEZHU takes nothing returns nothing
	set SHUIZAODEZHUAB = true
	call DestroyTimer(GetExpiredTimer())
endfunction
function ZHESHUIZAODEZHUA takes nothing returns nothing
	local timer t
	if SHUIZAODEZHUAB then
		set SHUIZAODEZHUAB = false
		call PlaySoundBJ(SHUIZAODEZHUA)
		set t = CreateTimer()
		call TimerStart(t, 80.00, false, function WOZAODEZHU)
	endif
	set t = null
endfunction
function BEJUHUACHILE takes nothing returns nothing
	set WEIGOUCHILEB = true
	call DestroyTimer(GetExpiredTimer())
endfunction
function GENGXINGRIZHI takes nothing returns nothing
	local timer t
	if WEIGOUCHILEB then
		set WEIGOUCHILEB = false
		call PlaySoundBJ(WEIGOUCHILE)
		set t = CreateTimer()
		call TimerStart(t, 80.00, false, function BEJUHUACHILE)
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "更新日志真的喂狗吃了")
	endif
	set t = null
	return
	if GetTriggerPlayer() == LocalPlayer and not IsReplayMode then
		set UpdateLogIsShow = true
		call DzFrameShow(UIFrame__UpdateLog, true)
	endif
endfunction

function BUJIN takes nothing returns nothing
	local player p = GetTriggerPlayer()
	call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, "不禁，再问自杀")
endfunction

function TYO takes nothing returns nothing
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "你的资产为 " + I2S(RI[GetPlayerId(GetTriggerPlayer())]))
endfunction

function DisplayGameInfo takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local string color = "|c006699CC"
	if Mode__DeathMatch then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Death Match" + "|r:		" + GetObjectName('n06Z'))
		call DisplayTimedTextToPlayer(p, 0, 0, 20, "							  " + GetObjectName('n06Y') + " " + I2S(IMinBJ(VWV, HeroTypeMaxCount -VYV + 1)) + " " + GetObjectName('n07C'))
	endif
	if Mode__RandomDraft then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Random Draft|r:				 你将在24个随机分配了技能的英雄中选取一个英雄")
	endif
	if Mode__MirrorDraft then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Mirror Draft|r:				 对楼双方获得同样的英雄 (玩家 1 对 6, 2 对 7……)")
	endif
	if Mode__AllPick then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "All Pick" + "|r:				 " + GetObjectName('n06V'))
	endif
	if Mode__SwitchOn then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Switch On" + "|r:				 " + "允许玩家通过 -switch 指令变更队伍。使用 - unlock 指令解锁遗留的装备.")
	endif
	if Mode__RandomDraft2 then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Random Draft" + "|r:				 " + GetObjectName('n072'))
	endif
	if Mode__SingleDraft then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Single Draft" + "|r:				 每位玩家随机分配相应数量的英雄")
	endif
	if Mode__RearmCombos then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Rearm combos" + "|r:				 解除部分技能的冲突限制")
	endif
	if Mode__AllRandom then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "All Random" + "|r:		  " + GetObjectName('n071'))
	endif
	if Mode__ShufflePlayers then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Shuffle Players" + "|r:	 " + GetObjectName('n07H'))
	endif
	if Mode__AllAgility then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "All Agility" + "|r:			 " + GetObjectName('n07L'))
	endif
	if Mode__AllStrength then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "All Strength" + "|r:		 " + GetObjectName('n07K'))
	endif
	if Mode__AllIntelligence then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "All Intelligence" + "|r:	" + GetObjectName('n07J'))
	endif
	if Mode__RangeOnly then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Range Only" + "|r:	" + GetObjectName('n0G4'))
	endif
	if Mode__MeleeOnly then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Melee Only" + "|r:	" + GetObjectName('n0G5'))
	endif
	if Mode__DuplicateMode then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Duplicate Mode" + "|r:   " + GetObjectName('n07I'))
	endif
	if Mode__ItemDrop then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Item Drop" + "|r:			 " + GetObjectName('n07F'))
	endif
	if Mode__NoPowerups then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "No Powerups" + "|r:		" + GetObjectName('n07M'))
	endif
	if Mode__SuperCreeps then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Super Creeps" + "|r:		" + GetObjectName('n07N'))
		call DisplayTimedTextToPlayer(p, 0, 0, 20, "							 " + GetObjectName('n07O'))
	endif
	if Mode__EasyMode then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Easy Mode" + "|r:		   " + GetObjectName('n07T'))
	endif
	if Mode__SameHero then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Same Hero" + "|r:		   " + GetObjectName('n07U') + " " +(PlayersName[GetPlayerId((HostPlayer))]) + "|r" + " " + GetObjectName('n07W'))
	endif
	if Mode__OnlyMid then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Only Mid" + "|r:		   " + GetObjectName('n080'))
	endif
	if Mode__NotBot then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "No Bot" + "|r:		   " + GetObjectName('n07V'))
	endif
	if Mode__NoMid then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "No Mid" + "|r:		   " + GetObjectName('n07S'))
	endif
	if Mode__NotTop then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "No Top" + "|r:		   " + GetObjectName('n07R'))
	endif
	if Mode__NoSwap then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "No Swap" + "|r:		   " + GetObjectName('n07X'))
	endif
	if Mode__NoRepick then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "No Repick" + "|r:		   " + GetObjectName('n07Q'))
	endif
	if Mode__PoolMode then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Pool Mode" + "|r:		   " + GetObjectName('n07Y'))
	endif
	if Mode__ObserverInfo then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Observer Info" + "|r:		   " + GetObjectName('n07Z'))
	endif
	if Mode__FastRespawn then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Fast Respawn" + "|r:		   " + GetObjectName('n0DP'))
	endif
	if Mode__ZoomMode then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Zoom mode" + "|r:		   " + GetObjectName('n0KI'))
	endif
	if Mode__UnlimitedLevel then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Unlimited Level" + "|r:		   英雄的等级上限提升至 ∞")
	endif
	if Mode__SeeSkills then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "See skills" + "|r:		   你能看见敌方选择的技能")
	endif
	if Mode__AntiBackdoor then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Antibackdoor" + "|r:		   当攻击塔时若被系统判定为偷塔则塔受到的伤害变为极小")
	endif
	if Mode__FiveSkills then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Five skills" + "|r:		   你可以选择第五个技能")
	endif
	if Mode__SixSkills then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Six skills" + "|r:		   你可以选择六个技能：四个普通技能、两个终极奥义")
	endif
	if Mode__FastNeutrals then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Fast neutrals" + "|r:		   游戏一开始即刷新野怪")
	endif
	if Mode__Draft20 then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Draft 20" + "|r:		   在所有酒馆中征召20名英雄用于技能及模型选择")
	endif
	if Mode__Draft30 then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Draft 30" + "|r:		   在所有酒馆中征召30名英雄用于技能及模型选择")
	endif
	if Mode__Draft40 then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Draft 40" + "|r:		   在所有酒馆中征召40名英雄用于技能及模型选择")
	endif
	if Mode__Draft50 then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Draft 50" + "|r:				在所有酒馆中征召50名英雄用于技能及模型选择")
	endif
	if Mode__OneSkill then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "One skill" + "|r:		   一个技能在同一队伍中只能选择一次")
	endif
	if Mode__BalanceOff then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Balance off" + "|r:		   关闭内置平衡模式")
	endif
	if Mode__RandomExtraAbilities then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Random extra abilities" + "|r:		   你的第五个和第六个技能是随机得到的")
	endif
	if Mode__LimitSkills3 then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Limit skills 3" + "|r:		   你最多能选择同一个英雄的3个技能，并且你只能最多选择1个控制技能，在BO(关闭平衡)模式下为2个，而你的队伍只能选择最多7个控制技能。")
	endif
	if Mode__LimitSkills then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Limit skills" + "|r:		   你最多能选择同一个英雄的2个技能，并且你只能最多选择1个控制技能，在BO(关闭平衡)模式下为2个，而你的队伍只能选择最多7个控制技能。")
	endif
	if Mode__FastFinish then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Fast Finish" + "|r:		   你可以使用 -ff 命令来投票游戏快速结束（其实是投降）也可以使用 -wff 命令来查看已投票情况")
	endif
	if Mode__AntiHack then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "Anti Hack|r:				 反开图作弊")
	endif
	if Mode__NoNeutrals then
		call DisplayTimedTextToPlayer(p, 0, 0, 20, color + "No Neutrals|r:				 不会刷新野怪")
	endif
endfunction

function VCR takes player p returns string
	local string s = PlayerOnlineStateString[GetPlayerId(p)]
	if PlayerOnlineStateString[GetPlayerId(p)]!= "Here"then
		return " |c00ff0303(" + GetObjectName('n089') + " at " + SubString(s, 10, StringLength(s)) + "|c00ff0303)|r"
	endif
	return " "
endfunction
function VDR takes nothing returns nothing
	local integer loop_i = 1
	local integer loop_max = 5
	local integer index
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 20, " ")
	if (IsPlayerScourge(GetTriggerPlayer())) then
		loop
		exitwhen loop_i > loop_max
			set index = GetPlayerId(SentinelPlayers[loop_i])
			if (PlayerHeroes[index]!= null) then
				call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 20, PlayerColorHex[index] +(PlayersName[GetPlayerId((SentinelPlayers[loop_i]))]) + "|r " + GetObjectName('n08M') + " " + GetUnitName(PlayerHeroes[index]) + " (" + GetObjectName('n08L') + " " + I2S(GetUnitLevel(PlayerHeroes[index])) + ")" + VCR(SentinelPlayers[loop_i]))
			endif
			set loop_i = loop_i + 1
		endloop
	else
		loop
		exitwhen loop_i > loop_max
			set index = GetPlayerId(ScourgePlayers[loop_i])
			if (PlayerHeroes[index]!= null) then
				call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 20, PlayerColorHex[index] +(PlayersName[GetPlayerId((ScourgePlayers[loop_i]))]) + "|r " + GetObjectName('n08M') + " " + GetUnitName(PlayerHeroes[index]) + " (" + GetObjectName('n08L') + " " + I2S(GetUnitLevel(PlayerHeroes[index])) + ")" + VCR(ScourgePlayers[loop_i]))
			endif
			set loop_i = loop_i + 1
		endloop
	endif
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 20, " ")
endfunction
function VFR takes unit u returns boolean
	return GetUnitTypeId(u)=='N01O' or GetUnitTypeId(u)=='N013' or GetUnitTypeId(u)=='N014' or GetUnitTypeId(u)=='N015'
endfunction
// GetUnitSpiritBear
// function VGR takes unit u returns unit
// 	local integer h = GetHandleId(GetOwningPlayer(u))
// 	return(LoadUnitHandle(HY, h, 333))
// endfunction
function VHR takes nothing returns nothing
	local unit u
	local integer i = 0
	if (PlayerHeroes[GetPlayerId(GetTriggerPlayer())]== null) then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., GetObjectName('n08A'))
	else
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., GetUnitName(PlayerHeroes[GetPlayerId(GetTriggerPlayer())]) + " " + GetObjectName('n08N') + " " + I2S(R2I(.5 + GetHeroMoveSpeed(PlayerHeroes[GetPlayerId(GetTriggerPlayer())]))))
		// if VFR(PlayerHeroes[GetPlayerId(GetTriggerPlayer())]) then
		// 	set u = VGR(PlayerHeroes[GetPlayerId(GetTriggerPlayer())])
		// 	if u != null then
		// 		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., GetUnitName(u) + " " + GetObjectName('n08N') + " " + I2S(R2I(.5 + GetHeroMoveSpeed(u))))
		// 	endif
		// endif
	endif
	set u = null
endfunction
function YFO takes nothing returns nothing
	local unit u
	local integer i = 0
	local group g = AllocationGroup(107)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		// debug call SingleDebug(GetUnitName(u) + " ms = " + R2S(GetHeroMoveSpeed(u)))
		call GroupRemoveUnit(g, u)
	endloop
	call DeallocateGroup(g)
endfunction
function VJR takes nothing returns nothing
	local unit u
	local integer i = 0
	if (PlayerHeroes[GetPlayerId(GetTriggerPlayer())]== null) then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., GetObjectName('n08A'))
	else
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., GetUnitName(PlayerHeroes[GetPlayerId(GetTriggerPlayer())]) + " " + GetObjectName('n08N') + " " + I2S(R2I(.5 + GetHeroMoveSpeed(PlayerHeroes[GetPlayerId(GetTriggerPlayer())]))))
		// if VFR(PlayerHeroes[GetPlayerId(GetTriggerPlayer())]) then
		// 	set u = VGR(PlayerHeroes[GetPlayerId(GetTriggerPlayer())])
		// 	if u != null then
		// 		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., GetUnitName(u) + " " + GetObjectName('n08N') + " " + I2S(R2I(.5 + GetHeroMoveSpeed(u))))
		// 	endif
		// endif
		loop
		exitwhen i > 16
			set u = PlayerHeroes[i]
			if u != null and u != PlayerHeroes[GetPlayerId(GetTriggerPlayer())]and IsUnitAlly(u, GetTriggerPlayer()) then
				call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., GetUnitName(u) + " " + GetObjectName('n08N') + " " + I2S(R2I(.5 + GetHeroMoveSpeed(u))))
			endif
			set i = i + 1
		endloop
	endif
	set u = null
endfunction

function EBR takes nothing returns nothing
	local integer i = 1
	local player p
	local real ECR
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		if IsPlayerPlaying(p) then
			set ECR = SQ[GetPlayerId(p)]/(GetGameTime())* 60
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n084') + " " + R2S(ECR))
		endif
		set p = ScourgePlayers[i]
		if IsPlayerPlaying(p) then
			set ECR = SQ[GetPlayerId(p)]/(GetGameTime())* 60
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n084') + " " + R2S(ECR))
		endif
		set i = i + 1
	endloop
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., " ")
	set p = null
endfunction

function E1R takes nothing returns boolean
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., "额外经验/金钱加成总计：" + I2S(PlayerExpBonus[GetPlayerId(GetTriggerPlayer())]) + "/" + I2S(PlayerGoldBonus[GetPlayerId(GetTriggerPlayer())]))
	return false
endfunction
function E4R takes nothing returns boolean
	local player p = GetTriggerPlayer()
	local integer pid = GetPlayerId(p)
	local integer h = GetHandleId(p)
	local integer i
	local integer k
	if HGV > 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0LO') + ": " + I2S(HGV))
	endif
	if LoadInteger(OtherHashTable, h,'DUEL')> 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., "决斗: " + I2S(LoadInteger(OtherHashTable, h,'DUEL')) + " 次胜利, " + I2S(LoadInteger(OtherHashTable, h,'DDUE')) + " 点攻击力")
	endif
	if LoadInteger(ObjectHashTable, h,'A0O3')> 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0GQ') + " " + I2S(LoadInteger(ObjectHashTable, h,'A0O3')))
	endif
	set i = LoadInteger(OtherHashTable, h,'ARRH')
	set k = LoadInteger(OtherHashTable, h,'ARRS')
	if k > 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0GM') + " " + R2S(I2R(i)/ I2R(k)* 100 ) + "% (" + I2S(i) + "/" + I2S(k) + ")")
	endif
	if LoadInteger(OtherHashTable, pid,'MC_T')> 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0JH') + " " + I2S(LoadInteger(OtherHashTable, pid,'MC_T')))
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0JM') + " " + I2S(LoadInteger(OtherHashTable, pid,'MC_2') + LoadInteger(OtherHashTable, pid,'MC_3') + LoadInteger(OtherHashTable, pid,'MC_4')) + " (" + I2S((LoadInteger(OtherHashTable, pid,'MC_2') + LoadInteger(OtherHashTable, pid,'MC_3') + LoadInteger(OtherHashTable, pid,'MC_4'))* 100 / LoadInteger(OtherHashTable, pid,'MC_T')) + "%)")
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0JL') + " " + I2S(LoadInteger(OtherHashTable, pid,'MC_2')) + " (" + I2S( 100 * LoadInteger(OtherHashTable, pid,'MC_2')/ LoadInteger(OtherHashTable, pid,'MC_T')) + "%)")
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0JK') + " " + I2S(LoadInteger(OtherHashTable, pid,'MC_3')) + " (" + I2S( 100 * LoadInteger(OtherHashTable, pid,'MC_3')/ LoadInteger(OtherHashTable, pid,'MC_T')) + "%)")
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0JJ') + " " + I2S(LoadInteger(OtherHashTable, pid,'MC_4')) + " (" + I2S( 100 * LoadInteger(OtherHashTable, pid,'MC_4')/ LoadInteger(OtherHashTable, pid,'MC_T')) + "%)")
	endif
	if JZV[pid]> 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0HM') + " " + I2S(JZV[pid]))
	endif
	call NecromasteryShowSouls.evaluate(p, PlayerHeroes[pid])
	if LoadInteger(ObjectHashTable, GetHandleId(PlayerHeroes[pid]),'A06D')> 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., "腐肉堆积祭品数: " + I2S(SI[pid]))
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n09R') + " " + I2S(LoadInteger(ObjectHashTable, GetHandleId(PlayerHeroes[pid]),'A06D')) + " " + GetObjectName('n09S'))
	endif
	set i = LoadInteger(OtherHashTable, h,'HK_H')
	set k = LoadInteger(OtherHashTable, h,'HK_T')
	if k > 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0EL') + " " + R2S(I2R(i)/ I2R(k)* 100 ) + "% (" + I2S(i) + "/" + I2S(k) + ")")
	endif
	if HHV[pid]> 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 10, "通过追踪术获得的额外金钱: " + I2S(HHV[pid]))
	endif
	return false
endfunction
