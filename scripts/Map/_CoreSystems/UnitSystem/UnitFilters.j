// 对中立单位不可见
function DXX takes unit u returns boolean
	return IsUnitVisible(u, NeutralCreepPlayer) == false
endfunction

function DRX takes unit whichUnit returns boolean
	local integer DIX = GetUnitTypeId(whichUnit)
	return DIX =='n004' or DIX =='n01G' or DIX =='n01C' or DIX =='n018'
endfunction

// 是建筑
function IsUnitStructure takes unit whichUnit returns boolean
	return IsUnitType(whichUnit, UNIT_TYPE_STRUCTURE)
endfunction
// 存活 非建筑 非 守卫
function IsAliveNotStrucNotWard takes unit u returns boolean
	return UnitAlive(u) and not IsUnitType(u, UNIT_TYPE_STRUCTURE) and not IsUnitWard(u)
endfunction

function DNX takes nothing returns boolean
	return IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
// 不是远古 但可以是熊灵
function IsNotAncientOrBear takes unit u returns boolean
	return not IsUnitType(u, UNIT_TYPE_ANCIENT) or DRX(u)
endfunction
function DCX takes nothing returns boolean
	return(IsUnitMagicImmune(GetFilterUnit()) == false and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false) and IsNotAncientOrBear(GetFilterUnit())) != null
endfunction
function DDX takes nothing returns boolean
	return(IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())) != null
endfunction
function DFX takes nothing returns boolean
	return(IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit()))) != null
endfunction
function DGX takes nothing returns boolean
	return(IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit))) != null
endfunction
// 这组敌军筛选以 TempUnit 判断敌我，只保留存活的非建筑、非守卫单位。
// 基础筛选保留魔免和远古单位。
function FilterLivingEnemyNonStructureNonWard takes nothing returns boolean
	return IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
// 先检查敌我和单位类型，最后排除魔免。
function FilterLivingEnemyNotMagicImmune takes nothing returns boolean
	return IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit()) and IsUnitMagicImmune(GetFilterUnit()) == false
endfunction
function DKX takes nothing returns boolean
	return FilterLivingEnemyNonStructureNonWard() and IsNotAncientOrBear(GetFilterUnit())
endfunction
function DLX takes nothing returns boolean
	return((((IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())) and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO))))
endfunction
function DMX takes nothing returns boolean
	return((IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit()))) != null
endfunction
// 与 FilterLivingEnemyNotMagicImmune 条件相同，先检查魔免，保留原短路顺序。
function FilterNonMagicImmuneLivingEnemy takes nothing returns boolean
	return IsUnitMagicImmune(GetFilterUnit()) == false and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit()))
endfunction
// 额外排除远古单位，熊灵例外。
function FilterNonMagicImmuneEnemyNotAncientOrBear takes nothing returns boolean
	return FilterNonMagicImmuneLivingEnemy() and IsNotAncientOrBear(GetFilterUnit())
endfunction
function DSX takes nothing returns boolean
	return(IsUnitMagicImmune(GetFilterUnit()) == false and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit)) and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())) != null
endfunction

function DUX takes nothing returns boolean
	return(IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit()))) != null
endfunction
function DWX takes nothing returns boolean
	return(IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false) and IsNotAncientOrBear(GetFilterUnit())) != null
endfunction
function DYX takes nothing returns boolean
	return(((IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false) and IsNotAncientOrBear(GetFilterUnit())) and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) == false))
endfunction
function DZX takes nothing returns boolean
	return(IsUnitMagicImmune(GetFilterUnit()) == false and(IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false) and IsNotAncientOrBear(GetFilterUnit()))) != null
endfunction
function D0X takes nothing returns boolean
	return(IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) == false and IsPlayerValid(GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit()))) != null
endfunction
function D1X takes nothing returns boolean
	return(IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) == false and(IsAliveNotStrucNotWard(GetFilterUnit()))) != null
endfunction
function D2X takes nothing returns boolean
	return(IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) == false and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())) != null
endfunction
function D3X takes nothing returns boolean
	return((IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) == false and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())))
endfunction
function D4X takes nothing returns boolean
	return((IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) == false and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())))
endfunction
function D5X takes nothing returns boolean
	return((IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())))
endfunction
function D6X takes nothing returns boolean
	return(((IsUnitCloaked(GetFilterUnit()) == false or IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit))) and(IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit()))))
endfunction
function D7X takes nothing returns boolean
	return((IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())))
endfunction
function D8X takes nothing returns boolean
	return((IsUnitMagicImmune(GetFilterUnit()) == false and(IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit()))))
endfunction
function D9X takes nothing returns boolean
	return(((IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit()))) != null
endfunction
function FVX takes nothing returns boolean
	return(IsAliveNotStrucNotWard(GetFilterUnit())) != null
endfunction
function FEX takes nothing returns boolean
	return((IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())))
endfunction
function FXX takes nothing returns boolean
	return FilterLivingEnemyNonStructureNonWard() and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit)) and GetUnitTypeId(GetFilterUnit())!='n0F5'
endfunction
function FOX takes nothing returns boolean
	return(IsUnitMagicImmune(GetFilterUnit()) == false and((IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())) and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit))) != null
endfunction
function FRX takes nothing returns boolean
	return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(TempUnit)) and GetTowerLevel(GetFilterUnit())> 0
endfunction
