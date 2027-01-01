function I8X takes unit u returns nothing
	call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MAX_MANA))
endfunction

function J5X takes unit u, integer d returns nothing
	local integer array b
	local integer a = d
	local integer c = 1
	local integer i = 0
	local integer k
	if d < 1 then
		call UnitRemoveAbility(u, EC[0])
		call UnitRemoveAbility(u, EC[1])
		call UnitRemoveAbility(u, EC[2])
		call UnitRemoveAbility(u, EC[3])
		call UnitRemoveAbility(u, EC[4])
		call UnitRemoveAbility(u, EC[5])
		call UnitRemoveAbility(u, EC[6])
		call UnitRemoveAbility(u, EC[7])
		call UnitRemoveAbility(u, EC[8])
		call UnitRemoveAbility(u, EC[9])
		return
	endif
	loop
	exitwhen c == 0
		set c = a / 2
		set b[i] = a -c * 2
		set a = c
		set i = i + 1
	endloop
	set k = 9
	set i = 0
	loop
	exitwhen i > k
		if b[i]== 1 then
			call UnitAddPermanentAbility(u, EC[i])
		else
			call UnitRemoveAbility(u, EC[i])
		endif
		set i = i + 1
	endloop
endfunction
function J6X takes unit u, integer d returns nothing
	local integer h = GetHandleId(u)
	local integer J7X = LoadInteger(ObjectHashTable, h,'MSPC')
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call J5X(u, d + J7X)
		call SaveInteger(ObjectHashTable, h,'MSPC', d + J7X)
	endif
endfunction
function J8X takes unit u, integer d returns nothing
	local integer h = GetHandleId(u)
	local integer J7X = LoadInteger(ObjectHashTable, h,'MSPC')
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call J5X(u, J7X -d)
		call SaveInteger(ObjectHashTable, h,'MSPC', J7X -d)
	endif
endfunction

globals
	key UNIT_COMMON_ATTACK_DAMAGE_BONUS
endglobals
function UnitUpdateCommonAttackDamageBonus takes unit whichUnit returns nothing
	local integer h 	= GetHandleId(whichUnit)
	local integer i     = 0
	local integer bonus = 0
	if whichUnit == null then
		return
	endif
	set bonus = Table[GetHandleId(whichUnit)].integer[UNIT_COMMON_ATTACK_DAMAGE_BONUS]
	call UnitSubStateBonus(whichUnit, bonus, UNIT_BONUS_ATTACK_DAMAGE)

	set i = i + LoadInteger(HY, h,'a068')
	set i = i + LoadInteger(HY, h,'a272')
	set i = i + LoadInteger(HY, h,'a430')
	set i = i + LoadInteger(HY, h,'axxx')
	set i = i + LoadInteger(OtherHashTable, GetHandleId(GetOwningPlayer(whichUnit)),'DDUE')

	set bonus = i
	call UnitAddStateBonus(whichUnit, bonus, UNIT_BONUS_ATTACK_DAMAGE)
	set Table[GetHandleId(whichUnit)].integer[UNIT_COMMON_ATTACK_DAMAGE_BONUS] = bonus
endfunction

// 二进制属性系统增加生命值
// 优化为 设置单位最大生命值 会按当前比例改变
function UnitAddMaxLife takes unit whichUnit, real value returns nothing
    local real currenMaxlife = GetUnitState( whichUnit, UNIT_STATE_MAX_LIFE )
	local real currentLife   = GetWidgetLife( whichUnit )
	local real addMaxLife
	set addMaxLife = currenMaxlife + value
	call SetUnitState(whichUnit, UNIT_STATE_MAX_LIFE, addMaxLife)
	// debug call SingleDebug( GetUnitName(whichUnit) + " 增加生命值 " + R2S(value) + " 当前生命值" + R2S( GetWidgetLife(whichUnit) ) )
	// 存活 才会改变生命值 并且如果 减少生命值时 如果满血不会再减
	if UnitAlive(whichUnit) and ( currentLife != addMaxLife ) then
		// debug call SingleDebug( GetUnitName(whichUnit) + " 设置生命值 " + R2S(currentLife * (addMaxLife / currenMaxlife) ) )
		call SetWidgetLife(whichUnit, currentLife * (addMaxLife / currenMaxlife) )
	endif
	call UnitAddAbility(whichUnit, 'AIml')
	call UnitRemoveAbility(whichUnit, 'AIml')
endfunction

function KRX takes unit u, integer d returns nothing
	local integer array b
	local integer a = d
	local integer c = 1
	local integer i = 0
	local integer H0X
	if d < 1 then
		call UnitRemoveAbility(u, T4[0])
		call UnitRemoveAbility(u, T4[1])
		call UnitRemoveAbility(u, T4[2])
		call UnitRemoveAbility(u, T4[3])
		call UnitRemoveAbility(u, T4[4])
		call UnitRemoveAbility(u, T4[5])
		return
	endif
	loop
	exitwhen c == 0
		set c = a / 2
		set b[i] = a -c * 2
		set a = c
		set i = i + 1
	endloop
	set H0X = i
	set i = 0
	loop
	exitwhen i > H0X
		if b[i]== 1 then
			call UnitAddPermanentAbility(u, T4[i])
		else
			call UnitRemoveAbility(u, T4[i])
		endif
		set i = i + 1
	endloop
endfunction
