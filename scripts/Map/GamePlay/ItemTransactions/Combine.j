function VFO takes player whichPlayer, unit whichUnit, integer VGO, integer i0, integer i1, integer i2, integer i3, integer i4, integer i5 returns nothing
	local item whichItem
	call DisableTrigger(C3V)
	if i0 > 0 then
		set whichItem = UnitItemInSlot(whichUnit, 0)
		call SilentRemoveItem(whichItem)
	endif
	if i1 > 0 then
		set whichItem = UnitItemInSlot(whichUnit, 1)
		call SilentRemoveItem(whichItem)
	endif
	if i2 > 0 then
		set whichItem = UnitItemInSlot(whichUnit, 2)
		call SilentRemoveItem(whichItem)
	endif
	if i3 > 0 then
		set whichItem = UnitItemInSlot(whichUnit, 3)
		call SilentRemoveItem(whichItem)
	endif
	if i4 > 0 then
		set whichItem = UnitItemInSlot(whichUnit, 4)
		call SilentRemoveItem(whichItem)
	endif
	if i5 > 0 then
		set whichItem = UnitItemInSlot(whichUnit, 5)
		call SilentRemoveItem(whichItem)
	endif
	set whichItem = UnitAddItemById(whichUnit, ItemRealId[VGO])
	call SetItemPlayer(whichItem, whichPlayer, true)
	call SetItemUserData(whichItem, 0)
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIem\\AIemTarget.mdl", whichUnit, "origin"))
	if GetItemIndexEx(whichItem) == Item_Bloodstone then
		call SetItemCharges(whichItem, 8)
	endif
	call EnableTrigger(C3V)
	if IsPlayerAlly(LocalPlayer, whichPlayer) then
		if VGO == Item_Mekansm then
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 4, PlayerColorHex[GetPlayerId(whichPlayer)] +(PlayersName[GetPlayerId((whichPlayer))]) + "|r |c00ffff00" + GetObjectName('n0LX') + "|r")
		elseif VGO == Item_DivineRapier_Original then
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 4, PlayerColorHex[GetPlayerId(whichPlayer)] +(PlayersName[GetPlayerId((whichPlayer))]) + "|r |c00ffff00" + GetObjectName('n0LY') + "|r")
		endif
	endif
	set whichItem = null
endfunction
// 合成流程之一
function VHO takes player p, unit whichUnit, integer itemIndex returns boolean
	local integer i
	local integer x
	local integer y
	local integer array VJO
	local boolean array VKO
	local integer array VLO
	local boolean array VMO
	local boolean array b
	local integer array JVX
	local player whichPlayer
	local integer VPO = 1
	local integer k
	local player array VQO
	local integer m
	local item VSO
	local item VTO
	local item VUO
	local item VWO
	local item VYO
	local item VZO
	local player V_O
	local player V0O
	local player V1O
	local player V2O
	local player V3O
	local player V4O
	local integer V5O
	local integer V6O
	local integer V7O
	local integer V8O
	local integer V9O
	local integer EVO
	local integer EEO
	local integer EXO
	local integer EOO
	local integer ERO
	local integer EIO
	local integer EAO
	local boolean ENO = false
	local boolean EBO = true
	set VSO = UnitItemInSlot(whichUnit, 0)
	set VTO = UnitItemInSlot(whichUnit, 1)
	set VUO = UnitItemInSlot(whichUnit, 2)
	set VWO = UnitItemInSlot(whichUnit, 3)
	set VYO = UnitItemInSlot(whichUnit, 4)
	set VZO = UnitItemInSlot(whichUnit, 5)
	set V_O = GetItemPlayer(VSO)
	set V0O = GetItemPlayer(VTO)
	set V1O = GetItemPlayer(VUO)
	set V2O = GetItemPlayer(VWO)
	set V3O = GetItemPlayer(VYO)
	set V4O = GetItemPlayer(VZO)
	set V5O = GetItemUserData(VSO)
	set V6O = GetItemUserData(VTO)
	set V7O = GetItemUserData(VUO)
	set V8O = GetItemUserData(VWO)
	set V9O = GetItemUserData(VYO)
	set EVO = GetItemUserData(VZO)
	set EEO = GetItemIndexEx(VSO)
	set EXO = GetItemIndexEx(VTO)
	set EOO = GetItemIndexEx(VUO)
	set ERO = GetItemIndexEx(VWO)
	set EIO = GetItemIndexEx(VYO)
	set EAO = GetItemIndexEx(VZO)
	if (GetPlayerSlotState((p)) == PLAYER_SLOT_STATE_LEFT) then
		set VPO = 5
		set ENO = true
	endif
	set VQO[1] = p
	if ENO then
		set k = 2
		set m = 1
		loop
		exitwhen k > VPO
			if IsPlayerSentinel(p) then
				if p != SentinelPlayers[m] then
					set VQO[k] = SentinelPlayers[m]
					set k = k + 1
				endif
			else
				if p != ScourgePlayers[m] then
					set VQO[k] = ScourgePlayers[m]
					set k = k + 1
				endif
			endif
			set m = m + 1
		endloop
	endif
	set k = 1
	loop
	exitwhen k > VPO
		set whichPlayer = VQO[k]
		set i = 0
		if VSO != null and V5O == 1 and(V_O == whichPlayer or Mode__PoolMode or(GetPlayerSlotState((V_O)) == PLAYER_SLOT_STATE_LEFT)) then
			set VJO[i + 1] = EEO
		else
			set VJO[i + 1] = 0
		endif
		set i = 1
		if VTO != null and V6O == 1 and(V0O == whichPlayer or Mode__PoolMode or(GetPlayerSlotState((V0O)) == PLAYER_SLOT_STATE_LEFT)) then
			set VJO[i + 1] = EXO
		else
			set VJO[i + 1] = 0
		endif
		set i = 2
		if VUO != null and V7O == 1 and(V1O == whichPlayer or Mode__PoolMode or(GetPlayerSlotState((V1O)) == PLAYER_SLOT_STATE_LEFT)) then
			set VJO[i + 1] = EOO
		else
			set VJO[i + 1] = 0
		endif
		set i = 3
		if VWO != null and V8O == 1 and(V2O == whichPlayer or Mode__PoolMode or(GetPlayerSlotState((V2O)) == PLAYER_SLOT_STATE_LEFT)) then
			set VJO[i + 1] = ERO
		else
			set VJO[i + 1] = 0
		endif
		set i = 4
		if VYO != null and V9O == 1 and(V3O == whichPlayer or Mode__PoolMode or(GetPlayerSlotState((V3O)) == PLAYER_SLOT_STATE_LEFT)) then
			set VJO[i + 1] = EIO
		else
			set VJO[i + 1] = 0
		endif
		set i = 5
		if VZO != null and EVO == 1 and(V4O == whichPlayer or Mode__PoolMode or(GetPlayerSlotState((V4O)) == PLAYER_SLOT_STATE_LEFT)) then
			set VJO[i + 1] = EAO
		else
			set VJO[i + 1] = 0
		endif
		set VJO[0] = itemIndex
		set i = 1
		loop
		exitwhen i >(CombineMaxIndex)
			set VLO[0] = CombineIndex1[i]
			set VLO[1] = CombineIndex2[i]
			set VLO[2] = CombineIndex3[i]
			set VLO[3] = CombineIndex4[i]
			set VLO[4] = CombineIndex5[i]
			if EBO then
				set VMO[0] = true
				set VMO[1] = true
				set VMO[2] = true
				set VMO[3] = true
				set VMO[4] = true
				set VMO[5] = true
				set VMO[6] = true
				set VKO[0] = true
				set VKO[1] = true
				set VKO[2] = true
				set VKO[3] = true
				set VKO[4] = true
				set VKO[5] = true
				set VKO[6] = true
				set JVX[0] = 0
				set JVX[1] = 0
				set JVX[2] = 0
				set JVX[3] = 0
				set JVX[4] = 0
				set JVX[5] = 0
				set JVX[6] = 0
				set EBO = false
			endif
			set b[0] = false
			set b[1] = false
			set b[2] = false
			set b[3] = false
			set b[4] = false
			set x = 0
			loop
			exitwhen x == 5
				if VLO[x]== 0 then
					set b[x] = true
				else
					set y = 0
					loop
						if VJO[y]== VLO[x]and VKO[y]and VMO[x] then
							set VKO[y] = false
							set VMO[x] = false
							set b[x] = true
							set JVX[y] = 1
							set y = 7
							set EBO = true
						else
							set y = y + 1
						endif
					exitwhen y == 7
					endloop
				endif
				if b[x] then
					set x = x + 1
				else
					set x = 5
				endif
			endloop
			if b[0]and b[1]and b[2]and b[3]and b[4] then
				call VFO(whichPlayer, whichUnit, CombinedIndex[i], JVX[1], JVX[2], JVX[3], JVX[4], JVX[5], JVX[6])
				set i = CombineMaxIndex + 2
			else
				set i = i + 1
			endif
		endloop
		set X3 = JVX[0]== 1
		if i ==(CombineMaxIndex + 2) then
			set VSO = null
			set VTO = null
			set VUO = null
			set VWO = null
			set VYO = null
			set VZO = null
			return true
		endif
		set k = k + 1
	endloop
	set VSO = null
	set VTO = null
	set VUO = null
	set VWO = null
	set VYO = null
	set VZO = null
	set V_O = null
	set V0O = null
	set V1O = null
	set V2O = null
	set V3O = null
	set V4O = null
	set whichPlayer = null
	return false
endfunction
function ECO takes player whichPlayer, unit whichUnit, integer itemIndex returns boolean
	local integer i = 1
	local boolean result
	set X3 = false
	set result = VHO(whichPlayer, whichUnit, itemIndex)
	return result
endfunction
