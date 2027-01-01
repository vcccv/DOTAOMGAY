function S7O takes nothing returns nothing
	local string SUO = SubString(GetEventPlayerChatString(), 18, 19)
	local integer i = S2I(SUO)
	if i > 0 and i < 7 then
		if UnitItemInSlot(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], i -1) != null and GetItemIndexEx(UnitItemInSlot(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], i -1))< 0 or GetItemTypeId(UnitItemInSlot(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], i -1)) == 0 then
			call UnitRemoveItemFromSlot(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], i -1)
		else
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "该物品不属于Bug")
		endif
	endif
endfunction

function YGO takes unit u, integer s1, integer s2 returns nothing
	local item YHO = null
	local item YJO = null
	call DisableTrigger(UnitManipulatItemTrig)
	if UnitItemInSlot(u, s2 -1) != null and IsItemRuneMagicalBottleByIndex(GetItemIndexEx(UnitItemInSlot(u, s2 -1))) == false and GetItemIndex(UnitItemInSlot(u, s2 -1)) == Item_AghanimScepter then
		set YJO = UnitRemoveItemFromSlot(u, s2 -1)
	endif
	if UnitItemInSlot(u, s1 -1) != null and IsItemRuneMagicalBottleByIndex(GetItemIndexEx(UnitItemInSlot(u, s1 -1))) == false and GetItemIndex(UnitItemInSlot(u, s1 -1)) == Item_AghanimScepter then
		set YHO = UnitRemoveItemFromSlot(u, s1 -1)
	endif
	call EnableTrigger(UnitManipulatItemTrig)
	if YHO != null then
		call AddItemToUnitSlot(u, YHO, s2 -1)
	endif
	if YJO != null then
		call AddItemToUnitSlot(u, YJO, s1 -1)
	endif
	set YHO = null
	set YJO = null
endfunction
function YKO takes nothing returns nothing
	local string s = SubString(GetEventPlayerChatString(), 9, 14)
	local integer s1
	local integer s2
	local integer IMX = 0
	if SubString(s, 0, 1) == " " then
		set IMX = 1
	endif
	set s1 = S2I(SubString(s, IMX, IMX + 1))
	set s = SubString(s, IMX + 1, 5)
	set IMX = 0
	if SubString(s, 0, 1) == " " then
		set IMX = 1
	endif
	set s2 = S2I(SubString(s, IMX, IMX + 1))
	if s1 > 0 and s1 < 7 and s2 > 0 and s2 < 7 then
		call YGO(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], s1, s2)
	else
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 5, "不正确的数值.请在1-6之间输入.")
	endif
endfunction
