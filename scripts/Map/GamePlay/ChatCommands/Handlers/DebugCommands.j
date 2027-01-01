function SHO takes nothing returns nothing
	call UnitRemoveAbility(GetEnumUnit(),'A44F')
endfunction
function SJO takes nothing returns nothing
	local group g = AllocationGroup(66)
	call GroupEnumUnitsInRange(g, 0, 0, 18000, null)
	call ForGroup(g, function SHO)
	call DeallocateGroup(g)
	set g = null
endfunction
function SKO takes nothing returns nothing
	if bj_isSinglePlayer then
		call SetPlayerAlliance(Player(0), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(1), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(2), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(3), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(4), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(5), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(6), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(7), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(8), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(9), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(10), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(11), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(12), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player( 13), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player( 14), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SetPlayerAlliance(Player(15), Player(1), ALLIANCE_SHARED_CONTROL, true)
		call SJO()
		call ClearTextMessages()
	endif
endfunction

function SSO takes nothing returns nothing
	call UnitAddPermanentAbility(GetEnumUnit(), TempInt)
	if MC == 1. then
		call SetPlayerAbilityAvailable(GetOwningPlayer(GetEnumUnit()), TempInt, false)
		set MC = .0
	endif
	if GetUnitAbilityLevel(GetEnumUnit(), TempInt) == 0 then
		call AddUnitToStock(GetEnumUnit(), TempInt, 1, 1)
		// debug call SingleDebug(UGV(TempInt) + " (" + GetObjectName(TempInt) + ") added")
	endif
endfunction
function STO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 99999)
	local group g
	if bj_isSinglePlayer then
		set TempInt = UDV(SUO)
		set MC = .0
		call XSX(TempInt)
		if SubString(SUO, 0, 2) == "QU" then
			set MC = 1.
		endif
		set g = AllocationGroup(67)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function SSO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function SWO takes nothing returns nothing
	call UnitRemoveAbility(GetEnumUnit(), TempInt)
endfunction
function SYO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 99999)
	local group g
	if bj_isSinglePlayer then
		set TempInt = UDV(SUO)
		set g = AllocationGroup(68)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		if FirstOfGroup(g) == null then
			call GroupAddUnit(g, PlayerHeroes[GetPlayerId(GetTriggerPlayer())])
		endif
		call ForGroup(g, function SWO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function SZO takes nothing returns nothing
	call BJDebugMsg(GetObjectName(GetUnitTypeId(GetEnumUnit())) + "'s lvl of " + UGV(TempInt) + " is " + I2S(GetUnitAbilityLevel(GetEnumUnit(), TempInt)))
endfunction
function S_O takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 99999)
	local group g
	if bj_isSinglePlayer then
		set TempInt = UDV(SUO)
		set g = AllocationGroup(69)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function SZO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function S0O takes nothing returns nothing
	call SetPlayerAbilityAvailable(GetOwningPlayer(GetEnumUnit()), TempInt, false)
endfunction
function S1O takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 99999)
	local group g
	if bj_isSinglePlayer then
		set TempInt = UDV(SUO)
		set g = AllocationGroup(70)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function S0O)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function S2O takes nothing returns nothing
	local item it = UnitAddItemById(GetEnumUnit(), TempInt)
	call SetItemPlayer(it, GetOwningPlayer(GetEnumUnit()), false)
	set it = null
endfunction
function S3O takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 99999)
	local group g
	if bj_isSinglePlayer then
		set TempInt = UDV(SUO)
		set g = AllocationGroup(71)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function S2O)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function S4O takes nothing returns nothing
	call SetUnitOwner(GetEnumUnit(), Player(TempInt), true)
	if IsUnitType(GetEnumUnit(), UNIT_TYPE_HERO) then
		set PlayerHeroes[TempInt] = GetEnumUnit()
	endif
endfunction
function S5O takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 3, 5)
	local group g
	if bj_isSinglePlayer then
		set TempInt = S2I(SUO)
		if TempInt < 0 or TempInt > 15 then
			return
		endif
		set g = AllocationGroup(72)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function S4O)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction

function S8O takes nothing returns nothing
	call SetUnitMoveSpeed(GetEnumUnit(),(MC))
endfunction
function S9O takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 7, 999)
	local group g
	if bj_isSinglePlayer then
		set MC = S2R(SUO)
		set g = AllocationGroup(73)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function S8O)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function TVO takes nothing returns nothing
	if IsItemPawnable(UnitItemInSlot(GetEnumUnit(), TempInt)) then
		call BJDebugMsg("pawn")
	else
		call BJDebugMsg("unpawn")
	endif
endfunction
function TEO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 999)
	local group g
	if bj_isSinglePlayer then
		set TempInt = S2I(SUO)
		set g = AllocationGroup(74)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TVO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function TXO takes nothing returns nothing
	call UnitAddType(GetEnumUnit(), ConvertUnitType(TempInt))
	if IsUnitType(GetEnumUnit(), ConvertUnitType(TempInt)) then
		call BJDebugMsg("added")
	endif
endfunction
function TOO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 999)
	local group g
	if bj_isSinglePlayer then
		set TempInt = S2I(SUO)
		set g = AllocationGroup(75)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TXO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function TRO takes nothing returns nothing
	local string s = SubString(GetEventPlayerChatString(), 6, 999)
	local group g
	local integer i = S2I(s)
	local boolean b = false
	local unit u
	if I2S(i) != s then
		set b = true
	endif
	set g = AllocationGroup(76)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		if b then
			call SetUnitAnimation(u, s)
		else
			call SetUnitAnimationByIndex(u, i)
		endif
		call GroupRemoveUnit(g, u)
	endloop
	call DeallocateGroup(g)
	set g = null
endfunction
function TIO takes nothing returns nothing
	call SetWidgetLife(GetEnumUnit(), TempInt)
endfunction
function TAO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 999)
	local group g
	local integer i = S2I(SUO)
	if bj_isSinglePlayer then
		set TempInt = S2I(SUO)
		set g = AllocationGroup(77)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TIO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function TNO takes nothing returns nothing
	// debug call SingleDebug(R2S(GetWidgetLife(GetEnumUnit())))
endfunction
function TBO takes nothing returns nothing
	local group g
	if bj_isSinglePlayer then
		set g = AllocationGroup(78)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TNO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function TCO takes nothing returns nothing
	call KillUnit(GetEnumUnit())
endfunction
function TDO takes nothing returns nothing
	local group g
	if bj_isSinglePlayer then
		set g = AllocationGroup(79)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TCO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function TFO takes nothing returns nothing
	call SetUnitState(GetEnumUnit(), UNIT_STATE_MANA, TempInt)
endfunction
function TGO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 999)
	local group g
	local integer i = S2I(SUO)
	if bj_isSinglePlayer then
		set TempInt = S2I(SUO)
		set g = AllocationGroup(80)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TFO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function THO takes nothing returns nothing
	call CreateItem(TempInt, GetUnitX(GetEnumUnit()), GetUnitY(GetEnumUnit()))
endfunction
function TJO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 4, 9)
	local group g
	local integer i = S2I(SUO)
	if bj_isSinglePlayer then
		set TempInt = UDV(SUO)
		set g = AllocationGroup(81)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function THO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction
function TKO takes nothing returns nothing
	call BJDebugMsg(R2S(GetUnitX(GetEnumUnit())) + " " + R2S(GetUnitY(GetEnumUnit())))
endfunction
function TLO takes nothing returns nothing
	local group g
	if bj_isSinglePlayer then
		set g = AllocationGroup(82)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TKO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction

function T1O takes nothing returns nothing
	local group g = AllocationGroup(84)
	local unit u
	local integer i = 0
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		// debug call SingleDebug(UGV(GetUnitTypeId(u)))
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
	set g = null
endfunction

function URO takes nothing returns nothing
	if false then
		if HK == false then
			set HK = true
			set QK = CreateTrigger()
			call TriggerRegisterTimerEvent(QK, 2, true)
			call TriggerAddCondition(QK, Condition(function SDO))
		else
			call DestroyTrigger(QK)
		endif
	endif
endfunction

function UDO takes nothing returns nothing
	call SetUnitAbilityLevel(GetEnumUnit(), TempInt, Q2)
endfunction
function UFO takes nothing returns nothing
	local string id = SubString(GetEventPlayerChatString(), 4, 8)
	local integer level = S2I(SubString(GetEventPlayerChatString(), 9, 11))
	local group g
	set TempInt = UDV(id)
	set Q2 = level
	set g = AllocationGroup(85)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	call ForGroup(g, function UDO)
	call DeallocateGroup(g)
	set g = null
endfunction
function UGO takes nothing returns nothing
	local integer id = UDV(SubString(GetEventPlayerChatString(), 4, 8))
	if id > 0 then
		set X3 = true
		call CreateUnit(NeutralCreepPlayer, id,-510,-512, 0)
		set X3 = false
	endif
endfunction
function UHO takes nothing returns nothing
	call CommonUnitAddStun(GetEnumUnit(), 1, false)
endfunction
function UJO takes nothing returns nothing
	local group g
	set g = AllocationGroup(86)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	call ForGroup(g, function UHO)
	call DeallocateGroup(g)
	set g = null
endfunction
function UKO takes nothing returns nothing
	call SetHeroAgi(GetEnumUnit(),'{', false)
endfunction
function ULO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 7, 10)
	local integer i = S2I(SUO)
	local string UMO = SubString(GetEventPlayerChatString(), 11, 15)
	local integer i2 = S2I(UMO)
	local group g
	set TempInt = i
	set Q2 = i2
	set g = AllocationGroup(87)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	call ForGroup(g, function UKO)
	call DeallocateGroup(g)
	set g = null
endfunction
function UPO takes nothing returns nothing
	call UnitResetCooldownEx(GetEnumUnit())
	call SetWidgetLife(GetEnumUnit(), 99999999)
	call SetUnitState(GetEnumUnit(), UNIT_STATE_MANA, 99999999)
	call TimerStart(PlayerUltimateAbility1Timer[GetPlayerId(GetOwningPlayer(GetEnumUnit()))], 0, false, null)
	call TimerStart(PlayerUltimateAbility2Timer[GetPlayerId(GetOwningPlayer(GetEnumUnit()))], 0, false, null)
endfunction
function UQO takes nothing returns nothing
	local group g
	set g = AllocationGroup(88)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	call ForGroup(g, function UPO)
	call DeallocateGroup(g)
	set g = null
endfunction
function USO takes nothing returns nothing
	if IssueTargetOrderById(GetEnumUnit(), TempInt, GetEnumUnit()) then
		// debug call SingleDebug(I2S(TempInt) + " is target skill")
	elseif IssueImmediateOrderById(GetEnumUnit(), TempInt) then
		// debug call SingleDebug(I2S(TempInt) + " is immediate skill")
	elseif IssuePointOrderById(GetEnumUnit(), TempInt, 0, 0) then
		// debug call SingleDebug(I2S(TempInt) + " is point skill")
	endif
endfunction
function UTO takes nothing returns nothing
	local group g
	set TempInt = S2I(SubString(GetEventPlayerChatString(), 4, 19))
	// debug call SingleDebug("Started " + I2S(TempInt))
	set g = AllocationGroup(89)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	call ForGroup(g, function USO)
	call DeallocateGroup(g)
	set g = null
endfunction
function UUO takes nothing returns nothing
	call SelectUnit(PlayerHeroes[1], false)
endfunction
function TestTimer takes nothing returns nothing
	local timer t = CreateTimer()
	call TimerStart(t, .005, true, function UUO)
endfunction
function UWO takes nothing returns nothing
	local group g = AllocationGroup(90)
	local unit u
	local integer i = 0
	local integer k
	local real x
	local real y
	local boolean array b
	call GroupEnumUnitsOfPlayer(g, GetTriggerPlayer(), null)
	// debug call SingleDebug(I2S(StringHash("df")))
	call CreateUnit(Player(10),'e00E', 1388.5,-5038.25, 0)
	set i = 0
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
	set g = null
endfunction
function UYO takes nothing returns nothing
	local group g = AllocationGroup(91)
	local unit u
	local integer i = 0
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		call UnitAddPermanentAbility(u,'A44P')
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
endfunction
function UZO takes string s returns nothing
	local string sr = ""
	local string sg = ""
	local string sb = ""
	local string sa = ""
	local integer i = 0
	local integer k = StringLength(s)
	local integer U_O = 1
	loop
		if SubString(s, i, i + 1) == " "then
			set U_O = U_O + 1
		else
			if U_O == 1 then
				set sr = sr + SubString(s, i, i + 1)
			elseif U_O == 2 then
				set sg = sg + SubString(s, i, i + 1)
			elseif U_O == 3 then
				set sb = sb + SubString(s, i, i + 1)
			else
				set sa = sa + SubString(s, i, i + 1)
			endif
		endif
		set i = i + 1
	exitwhen i > k
	endloop
	set XK[0] = S2I(sr)
	set XK[1] = S2I(sg)
	set XK[2] = S2I(sb)
	set Q2 = S2I(sa)
endfunction
function U0O takes nothing returns nothing
	local integer r
	local integer g
	local integer b
	local integer a
	local string s = SubString(GetEventPlayerChatString(), 7, StringLength(GetEventPlayerChatString()))
	local unit u
	local group gg = AllocationGroup(92)
	call UZO(s)
	set r = XK[0]
	set g = XK[1]
	set b = XK[2]
	set a = Q2
	call GroupEnumUnitsSelected(gg, GetTriggerPlayer(), null)
	loop
		set u = FirstOfGroup(gg)
	exitwhen u == null
		call SetUnitVertexColor(u, r, g, b, a)
		call GroupRemoveUnit(gg, u)
	endloop
	call DeallocateGroup(gg)
endfunction
function U1O takes string s returns string
	local integer i = 0
	local integer k = StringLength(s)
	local string ss = ""
	local string s3
	loop
		set s3 = SubString(s, i, i + 1)
		if s3 != " " then
			set ss = ss + s3
		else
			return ss
		endif
		set i = i + 1
	exitwhen i + 1 > k
	endloop
	return ss
endfunction
function U2O takes nothing returns nothing
	local string EZX = SubString(GetEventPlayerChatString(), 4, 99)
	local group g = AllocationGroup(93)
	local unit u
	// debug call SingleDebug("PATH: [" + EZX + "]")
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		call AddSpecialEffect(EZX, GetUnitX(u), GetUnitY(u))
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
endfunction
function U3O takes nothing returns nothing
	local string s = SubString(GetEventPlayerChatString(), 4, 99)
	local string U4O = U1O(s)
	local string EZX = SubString(s, StringLength(U4O) + 1, 99)
	local group g = AllocationGroup(94)
	local unit u
	// debug call SingleDebug("ATTACH: [" + U4O + "]; PATH: [" + EZX + "]")
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		call AddSpecialEffectTarget(EZX, u, U4O)
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
endfunction
function U5O takes string s returns nothing
	local string U6O = ""
	local string U7O = ""
	local integer i = 0
	local integer U8O = StringLength(s)
	local integer k = 1
	loop
	exitwhen i > U8O
		if SubString(s, i, i + 1) == " "then
			set k = k + 1
		else
			if k == 1 then
				set U6O = U6O + SubString(s, i, i + 1)
			else
				set U7O = U7O + SubString(s, i, i + 1)
			endif
		endif
		set i = i + 1
	endloop
	set MC = S2R(U6O)
	set ER = S2R(U7O)
endfunction
function U9O takes nothing returns nothing
	local group g = AllocationGroup(95)
	local unit u
	local string s = GetEventPlayerChatString()
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	call U5O(SubString(s, 5, 999))
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		if IsUnitType(u, UNIT_TYPE_STRUCTURE) == false then
			call SetUnitX(u, MC)
			call SetUnitY(u, ER)
		else
			call SetUnitPosition(u, MC, ER)
		endif
		call GroupRemoveUnit(g, u)
	endloop
	call DeallocateGroup(g)
endfunction
function WVO takes nothing returns nothing
	local group g = AllocationGroup(96)
	local unit u
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		call SetUnitPathing(u, false)
		call GroupRemoveUnit(g, u)
	endloop
	call DeallocateGroup(g)
endfunction
function WEO takes nothing returns nothing
	local group g = AllocationGroup(97)
	local unit u
	local integer i = 0
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		call CIO(u, 9)
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
endfunction
function WXO takes nothing returns nothing
	local group g = AllocationGroup(98)
	local unit u
	local integer i = 0
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		call SetUnitPathing(u, true)
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
endfunction
function WOO takes nothing returns nothing
	local group g = AllocationGroup(99)
	local unit u
	local integer i = 0
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		call SetUnitPathing(u, false)
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
endfunction
function WRO takes nothing returns nothing
	local group g = AllocationGroup(100)
	local unit u
	local integer i = 0
	local integer k = 0
	local string s = SubString(GetEventPlayerChatString(), 7, StringLength(GetEventPlayerChatString()))
	local integer missing
	set i = S2I(s)
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	if i > 0 then
		loop
		exitwhen u == null
			set k = 0
			set missing = IMinBJ(i, NecromasteryGetMissingSouls.evaluate(GetRealSpellUnit(u)))
			loop
			exitwhen k >= missing
				set k = k + 1
				call LaunchMissileDummyById(CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u) + GetRandomReal(50, 300)* Cos(GetRandomReal(0, 6.14)), GetUnitY(u) + GetRandomReal(50, 300)* Sin(GetRandomReal(0, 6.14)), 0), u,'h0CR', "NecromasteryMissileOnHit", 3000, false, true)
			endloop
			call GroupRemoveUnit(g, u)
			set u = FirstOfGroup(g)
		endloop
	endif
	call DeallocateGroup(g)
endfunction
function WAO takes nothing returns nothing
	local group g = AllocationGroup(101)
	local unit u
	local integer i = 0
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		// debug call SingleDebug(B2S(IsTerrainPathable(GetUnitX(u), GetUnitY(u), PATHING_TYPE_WALKABILITY) == false))
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
	call DeallocateGroup(g)
	set g = null
endfunction
function WNO takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 7, 99999)
	local real WBO = S2R(SUO)
	local group g = AllocationGroup(102)
	local unit u
	if WBO <= 0 then
		set WBO = 1
	endif
	call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
	set u = FirstOfGroup(g)
	loop
	exitwhen u == null
		call SetUnitScale(u, WBO, 0, 0)
		call GroupRemoveUnit(g, u)
		set u = FirstOfGroup(g)
	endloop
endfunction

function TestTestEnumAbility takes nothing returns nothing
	local ability whichAbility = MHUnit_GetEnumAbility()
	local unit    whichUnit    = MHUnit_GetEnumUnit()
	local integer abilityId    = MHUnit_GetEnumAbilityId()
    local integer index
	local string  s	= ""

    set TempInt = TempInt + 1

    set index = TempInt
	// if MHAbility_IsFlag(whichUnit, abilityId, 0x20) then
	// 	set s = s + " 有0x20"
	// endif
	// if MHAbility_IsFlag(whichUnit, abilityId, ABILITY_FLAG_FROM_ITEM) then
	// 	set s = s + " 有0x200"
	// endif

	set s = s + MHMath_ToHex(MHTool_ToObject(whichAbility))
    
    call BJDebugMsg("|cffffff00 技能[" + I2S(index) + "] " + Id2String(abilityId) + " " + GetObjectName(abilityId) + " flag:" + MHMath_ToHex(MHAbility_GetFlag(whichUnit, abilityId))  + " " + s)
    
	set whichAbility = null
	set whichUnit    = null
endfunction

// 获取当前选择的单位的所有技能
function EXGetUnitAllAbilityId takes nothing returns nothing
	local unit 	  whichUnit = MHPlayer_GetSelectUnit()
	
	call BJDebugMsg(MHGame_GetPluginVersion())

	call BJDebugMsg("|cffff6600" + GetUnitName(whichUnit) + " - Abilitys Start|r")
    set TempInt = 0
	call MHUnit_EnumAbility(whichUnit, function TestTestEnumAbility)

	call BJDebugMsg("|cffff6600" + GetUnitName(whichUnit) + " - Abilitys End|r")

	set whichUnit = null
endfunction



// 10000 loop
function TestEfficiencyActions takes nothing returns nothing
	local integer i = 0
	loop
	exitwhen i == 100
		set i = i + 1
	endloop

endfunction

function TestEfficiency takes nothing returns nothing
    local integer i = 0

	set Temp__ArrayReal[10] = S2R(EXExecuteScript( "os.clock()" ))
    loop
        exitwhen i == 100
        call ExecuteFunc("TestEfficiencyActions")
        set i = i + 1
    endloop
    call DisplayTextToPlayer(GetLocalPlayer(),0,0, "用时"+ R2S( S2R(EXExecuteScript( "os.clock()" )) - Temp__ArrayReal[10]  ) )

endfunction

function DebugUnitCollisionType takes nothing returns nothing
	local unit u = GetPlayerSelectedUnit()
	local integer from_other = MHUnit_GetDefDataInt(GetUnitTypeId(u), UNIT_DEF_DATA_COLLISION_TYPE_FROM_OTHER)
	local integer to_other   = MHUnit_GetDefDataInt(GetUnitTypeId(u), UNIT_DEF_DATA_COLLISION_TYPE_TO_OTHER)

	call ClearTextMessages()
	call BJDebugMsg("from_other:" + I2S(from_other))
	call BJDebugMsg("to_other  :" + I2S(to_other))

	set u = null
endfunction

function DebugIllusionUnitData takes nothing returns nothing
	local unit u = GetPlayerSelectedUnit()

	call ClearTextMessages()
	call BJDebugMsg("DamageDealt:" + R2S(GetIllusionDamageDealt(u)))
	call BJDebugMsg("DamageTaken:"  + R2S(GetIllusionDamageTaken(u)))

	set u = null
endfunction
