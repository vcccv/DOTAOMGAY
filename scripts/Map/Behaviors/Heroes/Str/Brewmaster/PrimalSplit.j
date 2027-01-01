scope PrimalSplit

    globals
        private player enumCasterPlayer = null

        private constant integer HY_KEY_SUMMONER = 2
        private constant integer HY_KEY_ELEMENT = 17
        private constant integer HY_KEY_AURA_DUMMY = 19
        // 保存在召唤者句柄上，标记元素分离已激活（由系统其他位置共用）
        private constant integer HY_KEY_PRIMAL_SPLIT_FLAG = 4500
    endglobals

    private function OnEarthElementEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit summoner = LoadUnitHandle(HY, h, HY_KEY_SUMMONER)
        local unit element = LoadUnitHandle(HY, h, HY_KEY_ELEMENT)
        local unit auraDummy = LoadUnitHandle(HY, h, HY_KEY_AURA_DUMMY)
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED and FK then
            // QEV 保存在 war3map.j 中供死亡归属结算读取
            set QEV = GetEventDamageSource()
        else
            call SetUnitX(summoner, GetUnitX(element))
            call SetUnitY(summoner, GetUnitY(element))
            call SetUnitX(auraDummy, GetUnitX(element))
            call SetUnitY(auraDummy, GetUnitY(element))
        endif
        set t = null
        set summoner = null
        set element = null
        set auraDummy = null
        return false
    endfunction

    private function OnOtherElementEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit summoner = LoadUnitHandle(HY, h, HY_KEY_SUMMONER)
        local unit element = LoadUnitHandle(HY, h, HY_KEY_ELEMENT)
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            set QEV = GetEventDamageSource()
        endif
        set t = null
        set summoner = null
        set element = null
        return false
    endfunction

    private function OnEarthSummoned takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit summoner = GetSummoningUnit()
        local unit element = GetSummonedUnit()
        local unit auraDummy = CreateUnit(GetOwningPlayer(summoner), 'e00E', GetUnitX(summoner), GetUnitY(summoner), 0)
        local integer level
        call TriggerRegisterTimerEvent(t, .05, true)
        call TriggerRegisterUnitEvent(t, element, EVENT_UNIT_DEATH)
        call TriggerRegisterUnitEvent(t, element, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(t, Condition(function OnEarthElementEvent))
        call SaveUnitHandle(HY, h, HY_KEY_SUMMONER, summoner)
        call SaveUnitHandle(HY, h, HY_KEY_ELEMENT, element)
        call SaveUnitHandle(HY, h, HY_KEY_AURA_DUMMY, auraDummy)
        if GYX(summoner, 'I0A8') then
            call UnitAddAbility(auraDummy, 'A04I')
        endif
        if GetUnitAbilityLevel(summoner, 'A14K') > 0 then
            call UnitAddAbility(auraDummy, 'A14K')
        endif
        set level = GetUnitAbilityLevel(summoner, 'A06M')
        if level == 0 then
            set level = 4
        endif
        if GetUnitAbilityLevel(summoner, 'A1B6') > 0 then
            call UnitAddPermanentAbility(element, 'A06M')
            call SetUnitAbilityLevel(element, 'A06M', level)
        endif
        call SaveInteger(HY, GetHandleId(summoner), HY_KEY_PRIMAL_SPLIT_FLAG, 1)
        set t = null
        set summoner = null
        set element = null
        set auraDummy = null
    endfunction

    private function OnOtherElementSummoned takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit summoner = GetSummoningUnit()
        local unit element = GetSummonedUnit()
        local integer level
        local integer abilId
        call TriggerRegisterUnitEvent(t, element, EVENT_UNIT_DEATH)
        call TriggerRegisterUnitEvent(t, element, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(t, Condition(function OnOtherElementEvent))
        call SaveUnitHandle(HY, h, HY_KEY_SUMMONER, summoner)
        call SaveUnitHandle(HY, h, HY_KEY_ELEMENT, element)
        if GetUnitAbilityLevel(summoner, 'A1B6') > 0 then
            if GetUnitTypeId(element) == 'npn2' or GetUnitTypeId(element) == 'npn5' or GetUnitTypeId(element) == 'n012' then
                set abilId = 'Acdh'
                set level = GetUnitAbilityLevel(summoner, 'Acdh')
                if level == 0 then
                    set level = 4
                endif
            else
                set abilId = 'Q119'
                set level = GetUnitAbilityLevel(summoner, 'P119')
                if level == 0 then
                    set level = 4
                endif
            endif
            if abilId == 'Q119' then
                call UnitAddPermanentAbility(element, abilId)
                call SetUnitAbilityLevel(element, 'P119', level)
                call UnitAddPermanentAbility(element, 'A0MX')
                call SetUnitAbilityLevel(element, 'A0MX', level)
            else
                call UnitAddPermanentAbility(element, abilId)
                call SetUnitAbilityLevel(element, abilId, level)
            endif
        endif
        set t = null
        set summoner = null
        set element = null
    endfunction

    private function OnUnitSummoned takes nothing returns boolean
        local integer unitTypeId = GetUnitTypeId(GetSummonedUnit())
        if unitTypeId == 'npn3' or unitTypeId == 'npn6' or unitTypeId == 'n010' or unitTypeId == 'n0GZ' then
            call OnEarthSummoned()
        elseif IsUnitBrewmasterElementById(unitTypeId) then
            call OnOtherElementSummoned()
        endif
        return false
    endfunction

    function PrimalSplitOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(t, Condition(function OnUnitSummoned))
        set t = null
    endfunction

    private function DispelMagicFilter takes nothing returns boolean
        if IsUnitDeath(GetFilterUnit()) == false and IsAliveNotStrucNotWard(GetFilterUnit()) then
            call UnitDispelBuffs(GetFilterUnit(), IsUnitEnemy(GetFilterUnit(), enumCasterPlayer))
        endif
        return false
    endfunction

    // 风熊猫 驱散魔法 ('Adsm')
    function StormDispelMagicOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(457)
        set enumCasterPlayer = GetOwningPlayer(caster)
        call GroupEnumUnitsInArea(g, GetSpellTargetX(), GetSpellTargetY(), 600, Condition(function DispelMagicFilter))
        call DeallocateGroup(g)
        set g = null
        set caster = null
    endfunction

endscope
