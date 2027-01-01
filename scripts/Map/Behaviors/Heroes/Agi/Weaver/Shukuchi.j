scope Shukuchi

    private function TargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A0CA', 0)
        local group hitGroup = LoadGroupHandle(ObjectHashTable, GetHandleId(caster), StringHash("ShukuGroup"))
        if caster != null and IsUnitEnemy(candidate, GetOwningPlayer(caster)) and candidate != caster and IsUnitInGroup(candidate, hitGroup) == false and not IsUnitWard(candidate) and IsUnitMagicImmune(candidate) == false and UnitAlive(candidate) and IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and (IsUnitType(candidate, UNIT_TYPE_ANCIENT) == false or DRX(candidate)) then
            call GroupAddUnit(hitGroup, candidate)
            call UnitDamageTargetEx(caster, candidate, 1, LoadInteger(ObjectHashTable, GetHandleId(caster), StringHash("ShukuDamage")))
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", candidate, "chest"))
        endif
        set hitGroup = null
        set caster = null
        set candidate = null
        return false
    endfunction

    private function OnUpdate takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(ObjectHashTable, h, 0)
        local group enumGroup
        if GetUnitAbilityLevel(caster, 'BHfs') == 0 then
            call DeallocateGroup(LoadGroupHandle(ObjectHashTable, GetHandleId(caster), StringHash("ShukuGroup")))
            call DestroyTimerAndFlushHT_P(tm)
            set tm = null
            set caster = null
            return
        endif
        call SaveUnitHandle(OtherHashTable2, 'A0CA', 0, caster)
        set enumGroup = AllocationGroup(416)
        call GroupEnumUnitsInArea(enumGroup, GetWidgetX(caster), GetWidgetY(caster), 200, Condition(function TargetFilter))
        call DeallocateGroup(enumGroup)
        call RemoveSavedHandle(OtherHashTable2, 'A0CA', 0)
        set enumGroup = null
        set tm = null
        set caster = null
    endfunction

    function ShukuchiOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local integer h = GetHandleId(tm)
        local integer level = GetUnitAbilityLevel(caster, 'A0CA') + GetUnitAbilityLevel(caster, 'QB01')
        call SaveUnitHandle(ObjectHashTable, h, 0, caster)
        call SaveGroupHandle(ObjectHashTable, GetHandleId(caster), StringHash("ShukuGroup"), AllocationGroup(417))
        call SaveInteger(ObjectHashTable, GetHandleId(caster), StringHash("ShukuDamage"), level * 25 + 50)
        call TimerStart(tm, .05, true, function OnUpdate)
        set tm = null
        set caster = null
    endfunction

endscope
