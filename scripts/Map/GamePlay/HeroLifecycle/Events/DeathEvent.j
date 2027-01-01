// 英雄死亡的触发器
function RegisterHeroDeathEvent takes unit u returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DEATH)
	// 击杀
	call TriggerAddCondition(t, Condition(function U7X))

	// 一血
	call TriggerAddCondition(t, Condition(function W8X))
	// 如果是蓝猫 则会有个特效
	if GetUnitTypeId(u)=='H00S' then
		call TriggerAddCondition(t, Condition(function KGA))
	endif
	// 火猫有倒地动作
	if GetUnitTypeId(u)=='N0M0' then
		call TriggerAddCondition(t, Condition(function L_R))
	endif
	// 土猫也有倒地动作
	if GetUnitTypeId(u)=='N0MU' then
		call TriggerAddCondition(t, Condition(function QZR))
	endif
	// 血精石
	call TriggerAddCondition(t, Condition(function R_O))
	// 魂之挽歌
	call TriggerAddCondition(t, Condition(function ZKI))
	// 追踪术 赏金
	call TriggerAddCondition(t, Condition(function GCR))
	set t = null
endfunction
