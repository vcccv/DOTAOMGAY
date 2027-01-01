function impale_fly takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit target = LoadUnitHandle(HY, h, 73)
	local integer c = GetTriggerEvalCount(t)
	if c < 26 then
		if IsUnitModelFlying(target) == false then
			call SetUnitFlyHeight(target, 375 - (c -13)*(c -13) , 0)
		endif
	else
		call PauseUnit(target, false)
		if IsUnitModelFlying(target) == false then
			call SetUnitFlyHeight(target, GetUnitDefaultFlyHeight(target), 0)
		endif
		call UnitDamageTargetEx((LoadUnitHandle(HY, h, 2)), target, 1,(LoadReal(HY, h, 20)))
		call CommonUnitAddStun(target,(LoadReal(HY, h, 57)), false)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set target = null
	return false
endfunction
function OnImpaleHitUnit takes unit target, unit u, real dur, real d, real r returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call PauseUnit(target, true)
	if IsUnitModelFlying(target) == false then
		call UnitAddAbility(target,'Amrf')
		call UnitRemoveAbility(target,'Amrf')
	endif
	call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\Impale\\ImpaleHitTarget.mdl", GetUnitX(target), GetUnitY(target)))
	call SaveUnitHandle(HY, h, 73,((target)))
	call SaveUnitHandle(HY, h, 2,(u))
	call SaveReal(HY, h, 20,((d)* 1.))
	call SaveReal(HY, h, 57,((dur)* 1.))
	call TriggerRegisterTimerEvent(t, .02 / .52 * r, true)
	call TriggerAddCondition(t, Condition(function impale_fly))
	set t = null
endfunction

function OnImpaleUpdate takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local real x1 =(LoadReal(HY, h, 64))
	local real y1 =(LoadReal(HY, h, 65))
	local real x2 =(LoadReal(HY, h, 66))
	local real y2 =(LoadReal(HY, h, 67))
	local real w =(LoadReal(HY, h, 68))
	local real speed =(LoadReal(HY, h, 44))
	local real a = Atan2(y2 -y1, x2 -x1)
	local group g1 = LoadGroupHandle(HY, h, 22)
	local group g2 = AllocationGroup(4)
	local real IMX = speed * .0625
	local real F6X =(LoadReal(HY, h, 71))
	local real F7X =(LoadReal(HY, h, 72))
	local real F8X =(LoadReal(HY, h, 70))
	local unit firstUnit
	if IMX > GetDistanceBetween(x1, y1, x2, y2) then
		set x1 = x2
		set y1 = y2
	else
		set x1 = x1 + IMX * Cos(a)
		set y1 = y1 + IMX * Sin(a)
	endif
	set TempUnit = LoadUnitHandle(HY, h, 2)
	set TempReal1 = LoadReal(HY, h, 20)
	set TempReal2 = LoadReal(HY, h, 57)
	set TempReal3 = LoadReal(HY, h, 63)
	set DK = g1
	call GroupEnumUnitsInArea(g2, x1, y1, w, null)
	loop
		set firstUnit = FirstOfGroup(g2)
		exitwhen firstUnit == null
		call GroupRemoveUnit(g2, firstUnit)
		// 存活 非建筑 非守卫 敌对
		if not IsUnitMagicImmune(firstUnit) and IsUnitEnemy(TempUnit, GetOwningPlayer(firstUnit)) and IsAliveNotStrucNotWard(firstUnit) then
			if not IsUnitInGroup(firstUnit, DK) and LoadInteger(HY, GetHandleId(firstUnit), 4253) != 1 then
				call GroupAddUnit(DK, firstUnit)
				call OnImpaleHitUnit(firstUnit, TempUnit, TempReal2, TempReal1, TempReal3)
			endif
		endif
	endloop
	set firstUnit = null
	call DeallocateGroup(g2)
	if GetDistanceBetween(x1, y1, F6X, F7X)>= F8X then
		call SaveReal(HY, h, 71,((x1)* 1.))
		call SaveReal(HY, h, 72,((y1)* 1.))
		call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\Impale\\ImpaleMissTarget.mdl", x1, y1))
	endif
	call SaveReal(HY, h, 64,((x1)* 1.))
	call SaveReal(HY, h, 65,((y1)* 1.))
	if x1 == x2 and y1 == y2 then
		if (LoadBoolean(HY, h, 69)) then
			call DeallocateGroup(g1)
		endif
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set g1 = null
	set g2 = null
	set t = null
	return false
endfunction
//穿刺效果，所有穿刺都会调用此函数。
//u == 技能施法者
//target == 技能施法目标，可能为空值
//d == 技能造成伤害(damage)
//dur == 眩晕持续时间(此函数调用的穿刺效果眩晕均计算魔免)
//gx == 未知参数，会在后面函数进行一个计算(.02 / .52 *gx) = 0.02 所有穿刺效果此值均填0.52，用意未知
//x1,y1 == 技能施法者(u)的坐标
//x2,y2 == 技能施法目标(target)的坐标 Or 技能施法点的坐标(因为target可能是空值)
//w == 穿刺效果的选取范围
//g1 == 事先申请的一个单位组，不过如果填null的话会在此函数内申请单位组，并且b的值需要填true(‘毁灭’此项不为null)
//b == 用于判断是否要清空单位组，如果此项填false，则需要g1不为null，否则将会占用单位组(‘毁灭’此项为false)
//speed == 弹道速率，即穿刺的前进速度
function UnitSpellEffectImpale takes unit u, unit target, real d, real dur, real gx, real x1, real y1, real x2, real y2, real w, group g1, boolean b, real speed returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local real distance = GetDistanceBetween(x1, y1, x2, y2)
	local real r = distance / B3X(distance, ZN)
	local group g2 = null
	call SaveUnitHandle(HY, h, 2,(u))
	call SaveReal(HY, h, 20,((d)* 1.))
	call SaveReal(HY, h, 57,((dur) * 1.))
	call SaveReal(HY, h, 63,((gx)* 1.))
	call SaveReal(HY, h, 64,((x1)* 1.))
	call SaveReal(HY, h, 65,((y1)* 1.))
	call SaveReal(HY, h, 66,((x2)* 1.))
	call SaveReal(HY, h, 67,((y2)* 1.))
	call SaveReal(HY, h, 68,((w)* 1.))
	call SaveReal(HY, h, 44,((speed)* 1.))
	if g1 == null then
		set g2 = AllocationGroup(5)
		if target != null and not IsUnitIllusion(target) then
			call GroupAddUnit(g2, target)
		endif
		call SaveGroupHandle(HY, h, 22,(g2))
		call SaveBoolean(HY, h, 69,(b))
		set g2 = null
	else
		call SaveGroupHandle(HY, h, 22,(g1))
		call SaveBoolean(HY, h, 69,(b))
	endif
	call SaveReal(HY, h, 70,((r)* 1.))
	call SaveReal(HY, h, 71,((x1)* 1.))
	call SaveReal(HY, h, 72,((y1)* 1.))
	call TriggerRegisterTimerEvent(t, .0625, true)
	call TriggerAddCondition(t, Condition(function OnImpaleUpdate))
	set t = null
	set g2 = null
endfunction
