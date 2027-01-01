scope ChaoticOffering

    globals
        private constant integer CHAOTIC_OFFERING_UPGRADED_ABILITY_ID = 'S00U'

        private constant integer HY_KEY_UNIT = 2
        private constant integer HY_KEY_TARGET_X = 6
        private constant integer HY_KEY_TARGET_Y = 7
        private constant integer HY_KEY_CASTER_X = 191
        private constant integer HY_KEY_CASTER_Y = 192
    endglobals

    private function OnInfernalTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit infernal = LoadUnitHandle(HY, h, HY_KEY_UNIT)
        local integer level
        local integer unitTypeId = GetUnitTypeId(infernal)
        local group g
        local unit first
        local integer multiplier = 1

        if unitTypeId == 'n00U' or unitTypeId == 'n0KU' then
            set level = 1
        elseif unitTypeId == 'n00Y' or unitTypeId == 'n0KV' then
            set level = 2
        elseif unitTypeId == 'n00Z' or unitTypeId == 'n0KW' then
            set level = 3
        endif
        if GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(infernal))], 'A0A8') > 0 then
            set multiplier = 2
        endif
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            set infernal = GetTriggerUnit()
            set multiplier = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(infernal))], 'A0A8')
            if multiplier > 0 and GetUnitAbilityLevel(infernal, 'A3J0') == 0 and (GetUnitTypeId(infernal) == 'n0KU' or GetUnitTypeId(infernal) == 'n0KV' or GetUnitTypeId(infernal) == 'n0KW') then
                set g = AllocationGroup(413)
                set TempUnit = infernal
                call GroupEnumUnitsInArea(g, GetUnitX(infernal), GetUnitY(infernal), 250, Condition(function FilterLivingEnemyNonStructureNonWard))
                call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", GetUnitX(infernal), GetUnitY(infernal)))
                loop
                    set first = FirstOfGroup(g)
                exitwhen first == null
                    call UnitDamageTargetEx(infernal, first, 1, 50 + 50 * multiplier)
                    call GroupRemoveUnit(g, first)
                endloop
                call DeallocateGroup(g)
                set g = null
            endif
            set infernal = null
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set TempUnit = infernal
            set g = AllocationGroup(414)
            call GroupEnumUnitsInArea(g, GetUnitX(infernal), GetUnitY(infernal), 300, Condition(function FilterLivingEnemyNonStructureNonWard))
            loop
                set first = FirstOfGroup(g)
            exitwhen first == null
                call UnitDamageTargetEx(infernal, first, 1, (20 + 10 * level) * multiplier)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\Immolation\\ImmolationDamage.mdl", first, "head"))
                call GroupRemoveUnit(g, first)
            endloop
            call DeallocateGroup(g)
            set g = null
        endif

        set t = null
        set infernal = null
        return false
    endfunction

    private function RegisterInfernal takes unit infernal returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerRegisterUnitEvent(t, infernal, EVENT_UNIT_DEATH)
        call TriggerAddCondition(t, Condition(function OnInfernalTick))
        call SaveUnitHandle(HY, h, HY_KEY_UNIT, infernal)
        if GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(infernal))], 'A0A8') > 0 then
            if GetUnitTypeId(infernal) == 'n00U' then
                call UnitAddPermanentAbility(infernal, 'A3IX')
            elseif GetUnitTypeId(infernal) == 'n00Y' then
                call UnitAddPermanentAbility(infernal, 'A3IY')
            elseif GetUnitTypeId(infernal) == 'n00Z' then
                call UnitAddPermanentAbility(infernal, 'A3IZ')
            elseif GetUnitAbilityLevel(infernal, 'BNin') == 0 then
                call UnitApplyTimedLife(infernal, 'BTLF', 60)
                call UnitAddPermanentAbility(infernal, 'A3J0')
            endif
        endif

        set t = null
    endfunction

    private function OnUnitEnterMap takes nothing returns boolean
        local integer unitTypeId = GetUnitTypeId(GetTriggerUnit())
        if unitTypeId == 'n00U' or unitTypeId == 'n0KU' or unitTypeId == 'n00Y' or unitTypeId == 'n0KV' or unitTypeId == 'n00Z' or unitTypeId == 'n0KW' then
            call RegisterInfernal(GetTriggerUnit())
        endif
        return false
    endfunction

    private function OnSecondGolemSpawn takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_UNIT)
        local real x = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real y = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real casterX = LoadReal(HY, h, HY_KEY_CASTER_X)
        local real casterY = LoadReal(HY, h, HY_KEY_CASTER_Y)
        local integer level = GetUnitAbilityLevel(caster, CHAOTIC_OFFERING_UPGRADED_ABILITY_ID)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', casterX, casterY, 0)

        call UnitAddPermanentAbility(dummy, CHAOTIC_OFFERING_UPGRADED_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, CHAOTIC_OFFERING_UPGRADED_ABILITY_ID, level)
        call IssuePointOrderById(dummy, 852224, x, y)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set caster = null
        set dummy = null
        set t = null
        return false
    endfunction

    private function ScheduleSecondGolem takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, .3, false)
        call TriggerAddCondition(t, Condition(function OnSecondGolemSpawn))
        call SaveUnitHandle(HY, h, HY_KEY_UNIT, caster)
        call SaveReal(HY, h, HY_KEY_TARGET_X, GetSpellTargetX() * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, GetSpellTargetY() * 1.)
        call SaveReal(HY, h, HY_KEY_CASTER_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_CASTER_Y, GetUnitY(caster) * 1.)

        set caster = null
        set t = null
    endfunction

    function ChaoticOfferingUpgradedOnSpellEffect takes nothing returns nothing
        if IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) then
            call ScheduleSecondGolem()
        endif
    endfunction

    function ChaoticOfferingOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()
        call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
        call TriggerAddCondition(t, Condition(function OnUnitEnterMap))
        set t = null
    endfunction

    private function ProcFlamingFists takes unit attacker, unit target returns nothing
        local group g
        local unit first
        local real angle
        local real damageValue

        if GetRandomReal(0, 100) < 40 then
            set g = AllocationGroup(415)
            set angle = AngleBetweenUnit(attacker, target) * bj_DEGTORAD
            if GetUnitAbilityLevel(attacker, 'A0IM') == 1 then
                set damageValue = 80
            elseif GetUnitAbilityLevel(attacker, 'A0IQ') == 1 then
                set damageValue = 115
            else
                set damageValue = 150
            endif
            set TempUnit = attacker
            call GroupEnumUnitsInArea(g, GetUnitX(target) + 150 * Cos(angle), GetUnitY(target) + 150 * Sin(angle), 300, Condition(function FilterLivingEnemyNonStructureNonWard))
            loop
                set first = FirstOfGroup(g)
            exitwhen first == null
                call UnitDamageTargetEx(attacker, first, 7, damageValue)
                call GroupRemoveUnit(g, first)
            endloop
            call DeallocateGroup(g)
            set g = null
        endif
    endfunction

    function InfernalFlamingFistsOnAttack takes nothing returns nothing
        if CSX(DESource) and IsUnitType(DETarget, UNIT_TYPE_STRUCTURE) == false then
            call ProcFlamingFists(DESource, DETarget)
        endif
    endfunction

    function ChaoticOfferingOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("InfernalFlamingFistsOnAttack", 0)
    endfunction

endscope
