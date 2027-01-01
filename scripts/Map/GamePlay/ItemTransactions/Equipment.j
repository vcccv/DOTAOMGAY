function XHYZR takes nothing returns nothing
	if BHYZR == false then
		call RegisterUnitAttackFunc("Hyzr", 1)	//回音战刃攻击
		set BHYZR = true
	endif
endfunction

function X7O takes nothing returns nothing
	if BV == false then
		call RegisterUnitAttackFunc("X8O", 1)	//雷神之锤and漩涡
		set BV = true
	endif
endfunction
function X9O takes nothing returns nothing
	if QX == false then
		call RegisterUnitAttackFunc("OVO", 0)	//压制之刃
		set QX = true
	endif
endfunction
function OEO takes nothing returns nothing
	if PX == false then
		call RegisterUnitAttackFunc("OXO", 0)	//净魂之刃
		set PX = true
	endif
endfunction
function OOO takes nothing returns nothing
	if MX == false then
		call RegisterUnitAttackFunc("ORO", 1)	//黯灭
		set MX = true
	endif
endfunction
function OOZ takes nothing returns nothing
	call RegisterUnitAttackFunc("OPL", 0)	//所有物品吸血 模拟
endfunction
function OIO takes nothing returns nothing
	if TX == false then
		call RegisterUnitAttackFunc("OAO", 3)	//淬毒之珠
		set TX = true
	endif
endfunction
function ONO takes nothing returns nothing
	if SX == false then
		call RegisterUnitAttackFunc("OBO", 2)	//斯嘉蒂之眼
		set SX = true
	endif
endfunction
function OCO takes nothing returns nothing
	if BE == false then
		call RegisterUnitAttackFunc("ODO", 2)	//白银之锋
		set BE = true
	endif
endfunction
function OFO takes nothing returns nothing
	if EV == false then
		call RegisterUnitAttackFunc("OGO", 0)	//祭品
		set EV = true
	endif
endfunction
function OHO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local player p = LoadPlayerHandle(HY, h, 0)
	local integer pid = GetPlayerId(p)
	local integer goldold = LoadInteger(HY, h, 0)
	local integer goldBonus = GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)
	local integer OJO = GetItemGoldCostById(LoadInteger(HY, h, 1))/ 2
	if OJO > 0 then
		call DisplayTimedTextToPlayer(p, 0, 0, 5, "出售刚刚购入的物品,额外返还  |cfffffa00" + I2S(OJO) + "|r 金钱.")
		call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) + OJO)
		call SaveInteger(ObjectHashTable,'ITEM', pid, 0)
		call SaveReal(ObjectHashTable,'ITEM', pid, .0)
	endif
	call PauseTimer(t)
	call DestroyTimer(t)
	call RemoveSavedHandle(OtherHashTable2,'ITEM', GetPlayerId(p))
	set t = null
endfunction
function OKO takes item it returns boolean
	return ItemRealId[GetItemIndexEx(it)]== ItemRealId[Item_RingOfHealth]
endfunction
function OLO takes player p, item it returns nothing
	local timer t
	local integer goldBonus
	local integer pid = GetPlayerId(p)
	if ItemRealId[GetItemIndexEx(it)]== LoadInteger(ObjectHashTable,'ITEM', pid) and GetGameTime()-LoadReal(ObjectHashTable,'ITEM', pid)< 10. and OKO(it) == false and HaveSavedHandle(OtherHashTable2,'ITEM', GetPlayerId(p)) == false then
		set t = CreateTimer()
		set goldBonus = GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)
		call TimerStart(t, 0, false, function OHO)
		call SavePlayerHandle(HY, GetHandleId(t), 0, p)
		call SaveInteger(HY, GetHandleId(t), 0, goldBonus)
		call SaveTimerHandle(OtherHashTable2,'ITEM', GetPlayerId(p), t)
		call SaveInteger(HY, GetHandleId(t), 1, GetItemTypeId(it))
		set t = null
	endif
endfunction



function QTUWW takes unit u, boolean WEWQQ returns nothing
	local real r = GetUnitState(u, UNIT_STATE_ATTACK1_RANGE) 
	if not IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) then
		if WEWQQ then
			if r < 90000 then
				//call Unit_Setrange(u, r + 90000)
			endif
		else
			if r > 90000 then
				//call Unit_Setrange(u, r -90000)
			endif
		endif
	endif
endfunction

function UYYEQ1 takes unit src, unit dst returns nothing
	local integer h = GetHandleId(src)
	if LoadReal(HY, h,'A3UC')< GetGameTime() or LoadReal(HY, h,'A3UC') == 0 then
		call QTUWW(src, false)
		call RemoveSavedReal(HY, h,'A3UC')
		call UnitRemoveAbility(src,'A3UC')
		call UnitRemoveAbility(src,'a3UC')
	else
		if GetUnitAbilityLevel(src,'A3UC')> 0 and dst != LoadUnitHandle(HY, h,'A3UC') then
			call UnitRemoveAbility(src,'A3UC')
			call UnitRemoveAbility(src,'a3UC')
			call QTUWW(src, false)
		elseif LoadInteger(HY, h,'A3UC')> 0 and dst == LoadUnitHandle(HY, h,'A3UC') then
			call UnitAddAbility(src,'A3UC')
			call QTUWW(src, true)
		endif
	endif
endfunction

function UYYEQ takes nothing returns nothing
	call UYYEQ1(DESource, DETarget)
endfunction
function QTUYW takes nothing returns nothing
	local integer h = GetHandleId(GetExpiredTimer())
	call UYYEQ1(LoadUnitHandle(HY, h, 0), null)
	call FlushChildHashtable(HY, GetHandleId(GetExpiredTimer()))
	call DestroyTimer(GetExpiredTimer())
endfunction
function QTUUW takes nothing returns nothing
	local integer h = TimerStartSingle(0, function QTUYW)
	call SaveUnitHandle(HY, h, 0, DESource)
endfunction
function UYYRQ takes nothing returns nothing
	local integer h = GetHandleId(DESource)
	local integer i = LoadInteger(HY, h,'A3UC')
	//	if i > 0 and LoadUnitHandle(HY, h,'A3UC') == T4 then
	if i > 0 then
		if i == 1 then
			call RemoveSavedInteger(HY, h,'A3UC')
			call RemoveSavedReal(HY, h,'A3UC')
			call QTUUW()
		else
			call SaveInteger(HY, h,'A3UC', i -1)
		endif
	elseif i > 0 then
	endif
endfunction
