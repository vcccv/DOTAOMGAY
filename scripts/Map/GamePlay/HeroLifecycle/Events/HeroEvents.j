function RegisterHeroUnitCommonEvent takes unit whichUnit returns nothing
	if LoadBoolean(ObjectHashTable, GetHandleId(whichUnit), 2) then
		return
	endif
	
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_ACQUIRED_TARGET)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_HERO_SKILL)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_SPELL_CAST)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_SPELL_EFFECT)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_SPELL_FINISH)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_SPELL_CHANNEL)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_SPELL_ENDCAST)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_ISSUED_ORDER)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_ISSUED_POINT_ORDER)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, whichUnit, EVENT_UNIT_ISSUED_TARGET_ORDER)
	call SaveBoolean(ObjectHashTable, GetHandleId(whichUnit), 2, true)
endfunction

// 注册英雄单位的事件 等0秒后再检查一次是否有效英雄
function RegisterHeroEventWait0sFilter takes nothing returns boolean
	local trigger trig = GetTriggeringTrigger()
	local integer iHandleId = GetHandleId(trig)
	local unit whichUnit = LoadUnitHandle(HY, iHandleId, 0)
	if whichUnit != null and not IsUnitDummy(whichUnit) then
		// 视野和状态记录
		call RegisterHeroVisionAndState(whichUnit)
		// 土猫的召唤巨石
		// call AddEarthSpiritManaStone(whichUnit)

		// 从别的触发器合并来的
		// 修正重生事件的触发器
		call TriggerRegisterDeathEvent(HeroReincarnationTrigger, whichUnit)
		// 大概是减伤事件
		// call ExecuteFunc("T1A") 弃用 移动至任意单位受伤事件
		// 给英雄单位注册常用事件
		call RegisterHeroUnitCommonEvent(whichUnit)

		// debug call SingleDebug("给" + GetUnitName( whichUnit ) + YDWEId2S(GetUnitTypeId( whichUnit )) + " RegisterHeroUnitCommonEvent")
		// debug call SingleDebug("给 " + GetUnitName(whichUnit) + " 英雄注册任意单位受伤事件 以及状态记录和视野" )
		call GroupAddUnit(OV, whichUnit)
		// 英雄阵亡
		call RegisterHeroDeathEvent(whichUnit)

		// 从其他触发器合来的事件
		call RegisterOtherEvent(whichUnit)
		
		// 存单位的原始Id
		call SaveInteger( ExtraHT, GetHandleId(whichUnit), HTKEY_UNIT_ORIGIN_TYPEID, GetUnitTypeId(whichUnit) )
		// 初始化单位的缩放
		// call SaveReal( ExtraHT, GetHandleId(whichUnit), HTKEY_UNIT_CURRENT_PERCENT_SCALE, 1. )
		if IsTriggerEnabled( hChooseHeroTrigger ) then
			call PlayerChooseHeroUnit( whichUnit )
		endif

		if IsUnitAlly(whichUnit, LocalPlayer) then
			call MHUnit_EnableViewSkill(whichUnit, LocalPlayer)
		endif
	endif
	call FlushChildHashtable(HY, iHandleId)
	call DestroyTrigger(trig)
	set whichUnit = null
	set trig = null
	return false
endfunction
