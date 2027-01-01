function Q1X takes nothing returns nothing
	if GetUnitTypeId(GetFilterUnit())=='ntav' then
		if IsPlayerSentinel(GetOwningPlayer(GetFilterUnit())) then
			call CreateFogModifierTimedForPlayer(ScourgePlayers[0], 1, GetUnitX(GetFilterUnit()), GetUnitY(GetFilterUnit()), 400)
		else
			call CreateFogModifierTimedForPlayer(SentinelPlayers[0], 1, GetUnitX(GetFilterUnit()), GetUnitY(GetFilterUnit()), 400)
		endif
		call UnitRemoveAbility(GetFilterUnit(),'A1HX')
		call ShowUnit(GetFilterUnit(), false)
	elseif GetUnitTypeId(GetFilterUnit())=='n12C' then
		if LocalPlayer== GetOwningPlayer(GetFilterUnit()) then
			call SetUnitVertexColor(GetFilterUnit(), 255, 255, 255, 0)
		endif
	endif
endfunction
function HidePlayerTavern takes player p returns nothing
	local group g = AllocationGroup(11)
	call GroupEnumUnitsOfPlayer(g, p, Condition(function Q1X))
	call DeallocateGroup(g)
	set g = null
endfunction

globals
	boolean array PlayerTownPortalScrollInitialized
endglobals
// 选择了一个英雄
function PlayerChooseHeroUnit takes unit whichUnit returns boolean
	local player whichPlayer = GetOwningPlayer(whichUnit)
	local real x
	local real y
	local region r = null
	local trigger t
	local integer i
	local integer playerId = GetPlayerId(whichPlayer)
	local integer id
	local string message = ""
	set r = CreateRegion()
	if LOD_DEBUGMODE then // 如果是debug模式 就满级满钱
		call SetHeroLevel(whichUnit, 25, false)
		call SetPlayerState(whichPlayer, PLAYER_STATE_RESOURCE_GOLD, 100000)
	endif
	// debug call SingleDebug( GetUnitName( whichUnit ) + " 已入场" )
	// 禁用两个光法的技能和战争咆哮
	// call SetPlayerAbilityAvailable(whichPlayer,SPIRIT_FORM_BLINDING_LIGHT_ABILITY_ID, false)
	// call SetPlayerAbilityAvailable(whichPlayer,SPIRIT_FORM_RECALL_ABILITY_ID, false)
	// call SetPlayerAbilityAvailable(whichPlayer,'A34C', false)
	// call SetPlayerAbilityAvailable(whichPlayer,'A344', false)

	call UnitAddTownPortalScrollAbility(whichUnit)
	if not PlayerTownPortalScrollInitialized[playerId] then
		call UnitAddTownPortalScrollCharges(whichUnit, 3)
	endif
	//========================================================================
	// 似乎是添加工程升级技能 让其可以学习?
	if MainModeName =="ap" then
		call AddHeroSkills(whichUnit, whichPlayer)
	elseif MainModeName =="sd" then
		call AddHeroSkills(whichUnit, whichPlayer)
	elseif MainModeName =="md" then
		call AddHeroSkills(whichUnit, whichPlayer)
	elseif MainModeName =="ar" then // 全部随机 特殊处理
		call SaveUnitHandle(HY,'hRUT', 1, whichUnit)
		call ExecuteFunc("Q7X")
		call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "|cff99ccff你的技能:|r")
		set i = 1
		set message = GetPlayerName(whichPlayer) + ": "
		loop
			set id = PlayerSkillIndices[playerId * MAX_SKILL_SLOTS + i]
			if id > 600 then
				call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "	" + GetObjectName(HeroSkill_BaseId[id]) + "|cffffcc00 (Invoker)|r")
			else
				if i == 4 or i == 6 then
					call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "	" + "|c00ff0303" + GetObjectName(HeroSkill_BaseId[id]) + "|r" + "|cffffcc00" + " (" + GetObjectName(HeroListTypeId[(id + 3)/ 4]) + ")" + "|r")
					set message = message + GetObjectName(HeroSkill_BaseId[id]) + ", "
				else
					call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "	" + GetObjectName(HeroSkill_BaseId[id]) + "|cffffcc00" + " (" + GetObjectName(HeroListTypeId[(id + 3)/ 4]) + ")" + "|r")
					set message = message + GetObjectName(HeroSkill_BaseId[id]) + ", "
				endif
			endif
			set i = i + 1
		exitwhen i > 4 + ExtraSkillsCount
		endloop
	elseif MainModeName =="rd"then // 随机征召 rd ? 憨批模式罢了 不好维护
		call AddHeroSkills(whichUnit, whichPlayer)
		call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "|cff99ccff你的技能:|r")
		set i = 1
		loop
			set id = PlayerSkillIndices[playerId * MAX_SKILL_SLOTS + i]
			if i == 4 or i == 6 then
				call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "	" + "|c00ff0303" + GetObjectName(HeroSkill_BaseId[id]) + "|r" + "|cffffcc00" + " (" + GetObjectName(HeroListTypeId[(id + 3)/ 4]) + ")" + "|r")
			else
				call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "	" + GetObjectName(HeroSkill_BaseId[id]) + "|cffffcc00" + " (" + GetObjectName(HeroListTypeId[(id + 3)/ 4]) + ")" + "|r")
			endif
			set i = i + 1
		exitwhen i > 4 + ExtraSkillsCount
		endloop
	endif
	//========================================================================
	// 非死亡竞赛刷新买活
	if not Mode__DeathMatch then
		call KTX(whichPlayer)
	endif
	// 如果所有人都选择了英雄 7秒后移除酒馆视野
	if not IsChooseHeroEnd and(PlayerHeroes[GetPlayerId(SentinelPlayers[1])]!= null and PlayerHeroes[GetPlayerId(SentinelPlayers[2])]!= null and PlayerHeroes[GetPlayerId(SentinelPlayers[3])]!= null and PlayerHeroes[GetPlayerId(SentinelPlayers[4])]!= null and PlayerHeroes[GetPlayerId(SentinelPlayers[5])]!= null and PlayerHeroes[GetPlayerId(ScourgePlayers[1])]!= null and PlayerHeroes[GetPlayerId(ScourgePlayers[2])]!= null and PlayerHeroes[GetPlayerId(ScourgePlayers[3])]!= null and PlayerHeroes[GetPlayerId(ScourgePlayers[4])]!= null and PlayerHeroes[GetPlayerId(ScourgePlayers[5])]!= null) then
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, 7, false)
		call TriggerAddCondition(t, Condition(function P8X))
		set t = null
	endif
	set M2[GetPlayerId(GetOwningPlayer((whichUnit)))] = false

	call RegionAddRect(r, Rect(-7584., 6176.,-6304., 7552.))
	// 如果是在泉水? 设置下随机位置
	if IsPlayerSentinel(whichPlayer) then
		if IsUnitInRegion(r, whichUnit) then
			set x = GetRandomReal(GetRectMinX(gg_rct_SentinelRevivalPoint), GetRectMaxX(gg_rct_SentinelRevivalPoint))
			set y = GetRandomReal(GetRectMinY(gg_rct_SentinelRevivalPoint), GetRectMaxY(gg_rct_SentinelRevivalPoint))
		else
			set x = GetUnitX(whichUnit)
			set y = GetUnitY(whichUnit)
		endif
	else
		if IsUnitInRegion(r, whichUnit) then
			set x = GetRandomReal(GetRectMinX(gg_rct_ScourgeRevivalPoint), GetRectMaxX(gg_rct_ScourgeRevivalPoint))
			set y = GetRandomReal(GetRectMinY(gg_rct_ScourgeRevivalPoint), GetRectMaxY(gg_rct_ScourgeRevivalPoint))
		else
			set x = GetUnitX(whichUnit)
			set y = GetUnitY(whichUnit)
		endif
	endif

	set AY[playerId] = true
	// GVJ = rd   v4不知道什么东西
	if /*not Mode__RandomDraft2 and*/ not V4 then
		call PanCameraToTimedForPlayer(whichPlayer, x, y, 0)
	endif
	call ClearSelectionForPlayer(whichPlayer)
	call SelectUnitAddForPlayer(whichUnit, whichPlayer)
	call SetUnitX(whichUnit, x)
	call SetUnitY(whichUnit, y)
	set PlayerHeroes[playerId] = whichUnit
	set PlayerHeroTypeId[playerId] = GetUnitTypeId(whichUnit)
	call SaveInteger(HY, playerId,'hHid', GetUnitPointValue(whichUnit))
	call StoreDrCacheDataToPlayer(whichPlayer, "9", PlayerHeroTypeId[playerId])
	call XUX(whichPlayer) // 设置科技 意味不明
	call SaveBoolean(HY,(GetHandleId(whichUnit)), 85,(true))
	
	if not Mode__DuplicateMode and not IsPickingHero and not X3 then
		set YQ[GetUnitPointValue(whichUnit)] = true
		set ZQ[GetUnitPointValue(whichUnit)] = true
		call XSX(GetUnitTypeId(whichUnit))
	endif

	// 死亡竞赛的特殊操作
	if Mode__DeathMatch then
		
		call L8X(whichUnit) // 刷新一下单位?
		// 分开判断两个队伍稳妥点
		if IsPlayerSentinel(whichPlayer) then // 如果单位复活 那就增加生命值
			set TeamHeroUseLivesCount[0] = TeamHeroUseLivesCount[0] + 1
		endif
		if IsPlayerScourge(whichPlayer) then
			set TeamHeroUseLivesCount[1] = TeamHeroUseLivesCount[1] + 1
		endif
		set PlayerHeroReincarnCount[playerId] = PlayerHeroReincarnCount[playerId] + 1
		if PlayerHeroReincarnCount[playerId] > 1 and whichUnit != PlayerLastHero[playerId] then
			// 似乎是为了继承血精石充能 但没写完
			call MIX(PlayerLastHero[playerId])

			// 继承单位等级
			call SetHeroLevelAndXP(whichUnit, GetHeroLevel(PlayerLastHero[playerId])-1, false, GetHeroXP(PlayerLastHero[playerId]))
			// 继承物品
			call SyncHeroItems(PlayerLastHero[playerId], whichUnit)
			// 继承物品后立即更新破碎物品
			call UnitUpdateDamagedItems(whichUnit, true)

			// 继承回城卷轴
			call SetUnitTownPortalScrollCharges(whichUnit, GetUnitTownPortalScrollCharges(PlayerLastHero[playerId]))
			call SetUnitTownPortalScrollCooldown(whichUnit, GetUnitTownPortalScrollCooldown(PlayerLastHero[playerId]))

			// 阿哈利姆福佑
			if IsUnitAghanimBlessed(PlayerLastHero[playerId]) then
				call UnitAddAghanimBlessing(whichUnit)
			endif
			// 炼金升级
			if IsUnitAghanimGifted(PlayerLastHero[playerId]) then
				call UnitAddAghanimGiftable(whichUnit)
			endif
			// 银月
			if GetUnitAbilityLevel(PlayerLastHero[playerId], MOON_SHARD_CONSUMED_ABILITY_ID) > 0 then
                call UnitAddPermanentAbility(whichUnit, MOON_SHARD_CONSUMED_ABILITY_ID)
            endif

			set ZQ[GetUnitPointValue(PlayerLastHero[playerId])] = false
			// 分开判断两个队伍稳妥点
			if IsPlayerSentinel(whichPlayer) then
				call FlushChildHashtable(ObjectHashTable,'SPL0'+ playerId)
			endif
			if IsPlayerScourge(whichPlayer) then
				call FlushChildHashtable(ObjectHashTable,'SPLH'+ playerId)
			endif
			// 移除上一个英雄
			call EXRemoveHero(PlayerLastHero[playerId])
		endif
	endif

	if not Mode__SameHero or whichPlayer == HostPlayer then
		if (KS[playerId]and not Mode__SameHero) then
			call P7X(whichPlayer, GetObjectName('n0D5') + " " + GetUnitName(whichUnit) + ".")
		elseif ((FT[playerId]and not Mode__DeathMatch ) or Mode__AllRandom or OT) then
			call P7X(whichPlayer, GetObjectName('n0D3') + " " + GetUnitName(whichUnit) + ".")
		else
			call P7X(whichPlayer, GetObjectName('n0D2') + " " + GetUnitName(whichUnit) + ".")
		endif
	endif
	
	if IsNoHeroLimit then // 移除区域指示器 推测是英雄购买者
		call KillPlayerAllZoneIndicator(whichPlayer)
	endif
	if (Mode__RandomDraft2 or V4) and IsNoHeroLimit then
		call KillPlayerAllZoneIndicator(whichPlayer)
	endif
	// 让能量圈可用
	call EnableCircle(whichPlayer)

	set IN[playerId] = true // 吞噬技能提示
	if GetUnitAbilityLevel(whichUnit,'Y253')> 0 then
		call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 15, "|c00ff0000通过吞噬技能获得的被动将会自动隐藏。|r")
	endif

	// 被动晕眩技能提示
	if IsPlayerSkillPickedByIndex(whichPlayer, 311) or IsPlayerSkillPickedByIndex(whichPlayer, 263) or IsPlayerSkillPickedByIndex(whichPlayer, 275) then
		call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 10., " ")
		call DisplayTimedTextToPlayer(whichPlayer, 0, 0, 10., "|c00ff0303" + GetObjectName('n0G3') + "|r")
	endif
	if not HaveSavedBoolean(HY, 600 + GetUnitPointValue(whichUnit), 87) then
		call SaveBoolean(HY,(600 + GetUnitPointValue(whichUnit)), 87,(true))
	endif
	// 设置英雄名称
	if not NeedHideHeroNames[LocalPlayerId] then
		call SetPlayerName(whichPlayer,(PlayersName[playerId]) + " (" + GetHeroName(PlayerHeroes[playerId]) + ")")
	endif
	if Mode__MirrorDraft or Mode__SingleDraft then
		call HidePlayerTavern(whichPlayer)
	endif
	call UnitUpdateCommonAttackDamageBonus(whichUnit) // 同步决斗的额外攻击力
	call RemoveRegion(r)
	set r = null
	//set whichUnit = null
	set whichPlayer = null
	set t = null
	return false
endfunction

function Q8X takes nothing returns boolean
	return ((IsUnitType(GetSoldUnit(), UNIT_TYPE_HERO)))
endfunction

function Q9X takes nothing returns nothing
	local unit heroUnit   = GetSoldUnit()
	local unit tavernUnit = GetSellingUnit()
	local player p = GetOwningPlayer(heroUnit)
	if IsPickingHero then
		call PlayerPickHero(heroUnit, GetPlayerId(p), tavernUnit)
		return
	endif
	call XUX(p)
	set heroUnit = null
	set tavernUnit = null
endfunction
