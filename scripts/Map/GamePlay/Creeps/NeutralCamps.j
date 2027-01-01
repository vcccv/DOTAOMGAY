function PreloadNeutralCreepsAction takes nothing returns nothing
	local location loc = GetRectCenter(gg_rct_DummyBirthPoint)
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nbdo', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nbds', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'ngst', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'n026', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nggr', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nbdk', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nbwm', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nogm', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nomg', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nfpc', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nfpu', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nsth', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nstl', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nsat', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nwlg', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nkol', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nkob', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nkot', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'ncnk', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'ncen', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'ngns', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nftb', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nfsh', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'ngh1', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'npfl', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nowe', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nowb', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nmrm', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nmrr', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'nmrl', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'ndtr', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'ndtw', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'n0LC', loc, bj_UNIT_FACING))
	call RemoveUnit(CreateUnitAtLoc(NeutralCreepPlayer,'n0LD', loc, bj_UNIT_FACING))
	call RemoveLocation(loc)
	set loc = null
endfunction
function CreateCreeps_Harpy takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n0HW', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n0HX', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n0HW', x, y, 0), x, y)
endfunction
function CreateAncientCreeps_JungleBeast takes real x, real y returns nothing
	local unit u
	set u = CreateUnit(NeutralCreepPlayer,'njg1', x, y, 0)
	call SetUnitPosition(u, x, y)
	set u = CreateUnit(NeutralCreepPlayer,'njg1', x, y, 0)
	call SetUnitPosition(u, x, y)
	set u = CreateUnit(NeutralCreepPlayer,'njga', x, y, 0)
	call SetUnitPosition(u, x, y)
	set u = null
endfunction
function CreateAncientCreeps_BlueDragon takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nbdo', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nbdo', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nbds', x, y, 0), x, y)
endfunction
function CreateAncientCreeps_BlackDragon takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nbdk', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nbdk', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nbwm', x, y, 0), x, y)
endfunction
function CreateAncientCreeps_RockGolem takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ngst', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ngst', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nggr', x, y, 0), x, y)
endfunction
function CreateAncientCreeps_ThunderLizard takes real x, real y returns nothing
	local unit u
	set u = CreateUnit(NeutralCreepPlayer,'n0LC', x, y, 0)
	call SetUnitPosition(u, x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n0LD', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n0LD', x, y, 0), x, y)
	set u = null
endfunction
function CreateCreeps_Ogre takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nogm', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nogm', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nomg', x, y, 0), x, y)
endfunction
function CreateCreeps_PolarFurbolg takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nfpc', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nfpu', x, y, 0), x, y)
endfunction
function CreateCreeps_Satyr_Tough takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nsth', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nstl', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nsat', x, y, 0), x, y)
endfunction
function CreateCreeps_Satyr_Easy takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nstl', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nstl', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nsat', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nsat', x, y, 0), x, y)
endfunction
function CreateCreeps_TimberWolf takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nwlg', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nwlg', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n00S', x, y, 0), x, y)
endfunction
function CreateCreeps_MudGolem takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n026', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'n026', x, y, 0), x, y)
endfunction
function CreateCreeps_Kobold takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nkol', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nkob', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nkob', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nkob', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nkot', x, y, 0), x, y)
endfunction
function CreateCreeps_ForestTroll takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nftb', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nftb', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nfsh', x, y, 0), x, y)
endfunction
function CreateCreeps_Centaur takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ncen', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ncnk', x, y, 0), x, y)
endfunction
function CreateCreeps_GnollAssassin takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ngns', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ngns', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ngns', x, y, 0), x, y)
endfunction
function CreateCreeps_KoboldAndTroll takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nftb', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nftb', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nkol', x, y, 0), x, y)
endfunction
function CreateCreeps_Ghost takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ngh1', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'npfl', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'npfl', x, y, 0), x, y)
endfunction
function CreateCreeps_OwlBear takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nowe', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nowb', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'nowb', x, y, 0), x, y)
endfunction
function CreateCreeps_DarkTroll takes real x, real y returns nothing
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ndtr', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ndtr', x, y, 0), x, y)
	call SetUnitPosition(CreateUnit(NeutralCreepPlayer,'ndtw', x, y, 0), x, y)
endfunction
function CreateSentinelCreeps3 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[0]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[0] = i
	if i == 1 then
		call CreateCreeps_PolarFurbolg(x, y)
	elseif i == 2 then
		call CreateCreeps_Satyr_Tough(x, y)
	elseif i == 3 then
		call CreateCreeps_OwlBear(x, y)
	elseif i == 4 then
		call CreateCreeps_DarkTroll(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateSentinelCreeps1 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[1]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[1] = i
	if i == 1 then
		call CreateCreeps_PolarFurbolg(x, y)
	elseif i == 2 then
		call CreateCreeps_Satyr_Tough(x, y)
	elseif i == 3 then
		call CreateCreeps_OwlBear(x, y)
	elseif i == 4 then
		call CreateCreeps_DarkTroll(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateScourgeCreeps5 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[2]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[2] = i
	if i == 1 then
		call CreateCreeps_PolarFurbolg(x, y)
	elseif i == 2 then
		call CreateCreeps_Satyr_Tough(x, y)
	elseif i == 3 then
		call CreateCreeps_OwlBear(x, y)
	elseif i == 4 then
		call CreateCreeps_DarkTroll(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateScourgeCreeps1 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[3]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[3] = i
	if i == 1 then
		call CreateCreeps_PolarFurbolg(x, y)
	elseif i == 2 then
		call CreateCreeps_Satyr_Tough(x, y)
	elseif i == 3 then
		call CreateCreeps_OwlBear(x, y)
	elseif i == 4 then
		call CreateCreeps_DarkTroll(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateSentinelCreeps2 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[4]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[4] = i
	if i == 1 then
		call CreateCreeps_MudGolem(x, y)
	elseif i == 2 then
		call CreateCreeps_Ogre(x, y)
	elseif i == 3 then
		call CreateCreeps_Satyr_Easy(x, y)
	elseif i == 4 then
		call CreateCreeps_TimberWolf(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateScourgeCreeps2 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[5]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[5] = i
	if i == 1 then
		call CreateCreeps_MudGolem(x, y)
	elseif i == 2 then
		call CreateCreeps_Ogre(x, y)
	elseif i == 3 then
		call CreateCreeps_Satyr_Easy(x, y)
	elseif i == 4 then
		call CreateCreeps_TimberWolf(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateScourgeCreeps3 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[6]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[6] = i
	if i == 1 then
		call CreateCreeps_MudGolem(x, y)
	elseif i == 2 then
		call CreateCreeps_Ogre(x, y)
	elseif i == 3 then
		call CreateCreeps_Satyr_Easy(x, y)
	elseif i == 4 then
		call CreateCreeps_TimberWolf(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateSentinelCreeps5 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[7]
		set i = GetRandomInt(1, 5)
	endloop
	set CreepsLastCreatedIndex[7] = i
	if i == 1 then
		call CreateCreeps_MudGolem(x, y)
	elseif i == 2 then
		call CreateCreeps_Ogre(x, y)
	elseif i == 3 then
		call CreateCreeps_Satyr_Easy(x, y)
	elseif i == 4 then
		call CreateCreeps_TimberWolf(x, y)
	elseif i == 5 then
		call CreateCreeps_Centaur(x, y)
	endif
endfunction
function CreateSentinelCreeps4 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 6)
	loop
	exitwhen i != CreepsLastCreatedIndex[8]
		set i = GetRandomInt(1, 6)
	endloop
	set CreepsLastCreatedIndex[8] = i
	if i == 1 then
		call CreateCreeps_Ghost(x, y)
	elseif i == 2 then
		call CreateCreeps_KoboldAndTroll(x, y)
	elseif i == 3 then
		call CreateCreeps_GnollAssassin(x, y)
	elseif i == 4 then
		call CreateCreeps_Kobold(x, y)
	elseif i == 5 then
		call CreateCreeps_ForestTroll(x, y)
	elseif i == 6 then
		call CreateCreeps_Harpy(x, y)
	endif
endfunction
function CreateScourgeCreeps4 takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 6)
	loop
	exitwhen i != CreepsLastCreatedIndex[9]
		set i = GetRandomInt(1, 6)
	endloop
	set CreepsLastCreatedIndex[9] = i
	if i == 1 then
		call CreateCreeps_Ghost(x, y)
	elseif i == 2 then
		call CreateCreeps_KoboldAndTroll(x, y)
	elseif i == 3 then
		call CreateCreeps_GnollAssassin(x, y)
	elseif i == 4 then
		call CreateCreeps_Kobold(x, y)
	elseif i == 5 then
		call CreateCreeps_ForestTroll(x, y)
	elseif i == 6 then
		call CreateCreeps_Harpy(x, y)
	endif
endfunction
function CreateScourgeAncientCreeps takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[10]
		set i = GetRandomInt(3, 5)
	endloop
	set CreepsLastCreatedIndex[10] = i
	if i == 1 then
		call CreateAncientCreeps_JungleBeast(x, y)
	elseif i == 2 then
		call CreateAncientCreeps_BlueDragon(x, y)
	elseif i == 3 then
		call CreateAncientCreeps_BlackDragon(x, y)
	elseif i == 4 then
		call CreateAncientCreeps_RockGolem(x, y)
	elseif i == 5 then
		call CreateAncientCreeps_ThunderLizard(x, y)
	endif
endfunction
function CreateSentinelAncientCreeps takes real x, real y returns nothing
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CreepsLastCreatedIndex[11]
		set i = GetRandomInt(3, 5)
	endloop
	set CreepsLastCreatedIndex[11] = i
	if i == 1 then
		call CreateAncientCreeps_JungleBeast(x, y)
	elseif i == 2 then
		call CreateAncientCreeps_BlueDragon(x, y)
	elseif i == 3 then
		call CreateAncientCreeps_BlackDragon(x, y)
	elseif i == 4 then
		call CreateAncientCreeps_RockGolem(x, y)
	elseif i == 5 then
		call CreateAncientCreeps_ThunderLizard(x, y)
	endif
endfunction
function H9O takes nothing returns nothing
	if GetUnitAbilityLevel(GetEnumUnit(),'A0P4') != 0 or GetUnitTypeId(GetEnumUnit())=='o003' or GetUnitTypeId(GetEnumUnit())=='o01X' or IsUnitDeath(GetEnumUnit()) or IsUnitCourier(GetEnumUnit()) then
		call GroupRemoveUnit(LW, GetEnumUnit())
	endif
endfunction
function JVO takes nothing returns boolean
	return(not(GetUnitAbilityLevel(GetFilterUnit(),'A0P4') != 0 or GetUnitTypeId(GetFilterUnit())=='o003' or GetUnitTypeId(GetFilterUnit())=='o01X' or IsUnitDeath(GetFilterUnit()) or IsUnitCourier(GetFilterUnit())))
endfunction
function GetTempGroup takes nothing returns group
	return TempGroup
endfunction
function CheckRectCanRefreshCreeps takes rect r returns boolean
	local unit firstUnit = null

	call GroupEnumUnitsInRect(GetTempGroup(), r, null)
	loop
		set firstUnit = FirstOfGroup(GetTempGroup())
		exitwhen firstUnit == null
		call GroupRemoveUnit(GetTempGroup(), firstUnit)
		if not (GetUnitAbilityLevel(firstUnit,'A0P4') != 0 or GetUnitTypeId(firstUnit) == 'o003' or GetUnitTypeId(firstUnit) == 'o01X' or IsUnitDeath(firstUnit) or IsUnitCourier(firstUnit)) then
			set firstUnit = null
			return false
		endif
	endloop

	set firstUnit = null
	return true
endfunction
function SpawnAllNeutralCreepsAction takes nothing returns boolean
	if Mode__NoNeutrals then
		return false
	endif

	//if Z3 then 
	if CheckRectCanRefreshCreeps(gg_rct_ScourgeAncientRange) then
		call CreateScourgeAncientCreeps(GetRectCenterX(gg_rct_ScourgeAncientCenter), GetRectCenterY(gg_rct_ScourgeAncientCenter))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_SentinelAncientRange) then
		call CreateSentinelAncientCreeps(GetRectCenterX(gg_rct_SentinelAncientCenter), GetRectCenterY(gg_rct_SentinelAncientCenter))
	endif
	//endif
	if CheckRectCanRefreshCreeps(gg_rct_SentinelNeutralCreepRange1) then
		call CreateSentinelCreeps1(GetRectCenterX(gg_rct_SentinelNeutralCreepCenter1), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter1))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_SentinelNeutralCreepRange2) then
		call CreateSentinelCreeps2(GetRectCenterX(gg_rct_SentinelNeutralCreepCenter2), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter2))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_SentinelNeutralCreepRange3) then
		call CreateSentinelCreeps3(GetRectCenterX(gg_rct_SentinelNeutralCreepCenter3), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter3))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_SentinelNeutralCreepRange4) then
		call CreateSentinelCreeps4(GetRectCenterX(gg_rct_SentinelNeutralCreepCenter4), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter4))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_SentinelNeutralCreepRange5) then
		call CreateSentinelCreeps5(GetRectCenterX(gg_rct_SentinelNeutralCreepCenter5), GetRectCenterY(gg_rct_SentinelNeutralCreepCenter5))
	endif
	
	if CheckRectCanRefreshCreeps(gg_rct_ScourgeNeutralCreepRange1) then
		call CreateScourgeCreeps1(GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter1), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter1))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_ScourgeNeutralCreepRange2) then
		call CreateScourgeCreeps2(GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter2), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter2))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_ScourgeNeutralCreepRange3) then
		call CreateScourgeCreeps3(GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter3), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter3))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_ScourgeNeutralCreepRange4) then
		call CreateScourgeCreeps4(GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter4), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter4))
	endif
	if CheckRectCanRefreshCreeps(gg_rct_ScourgeNeutralCreepRange5) then
		call CreateScourgeCreeps5(GetRectCenterX(gg_rct_ScourgeNeutralCreepCenter5), GetRectCenterY(gg_rct_ScourgeNeutralCreepCenter5))
	endif

	return false
endfunction
