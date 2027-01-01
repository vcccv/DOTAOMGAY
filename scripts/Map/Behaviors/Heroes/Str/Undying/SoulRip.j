scope SoulRip

    globals
        private constant integer SOUL_RIP_ABILITY_ID = 'A0R5'
        private constant integer ZOMBIE_UNIT_ID = 'n0F5'

        private group enumPickedGroup = null
        private unit enumTarget = null
        private integer enumCount = 0
        private integer enumLevel = 0
    endglobals

    private function OnEnumCollectUnit takes nothing returns nothing
        if enumCount < 8 + enumLevel * 2 then
            set enumCount = enumCount + 1
            call GroupAddUnit(enumPickedGroup, GetEnumUnit())
        endif
    endfunction

    private function DrawSoulLightning takes unit fromUnit, unit toUnit returns nothing
        call ALX("SPLK", GetUnitX(fromUnit), GetUnitY(fromUnit), GetUnitX(toUnit), GetUnitY(toUnit), .1, .6, .44, .9, .6)
    endfunction

    private function OnEnumHealAlly takes nothing returns nothing
        local unit candidate = GetEnumUnit()

        if IsUnitTombstone(enumTarget) then
            if enumLevel > 0 then
                set enumLevel = enumLevel - 1
                call SetUnitState(enumTarget, UNIT_STATE_LIFE, GetUnitState(enumTarget, UNIT_STATE_LIFE) + 1.)
                call DrawSoulLightning(candidate, enumTarget)
                if GetUnitTypeId(candidate) != ZOMBIE_UNIT_ID then
                    call B5X(candidate, TempReal1)
                endif
            endif
        else
            if GetUnitTypeId(candidate) != ZOMBIE_UNIT_ID then
                call B5X(candidate, 10 + 4 * enumLevel)
            endif
            call SetWidgetLife(enumTarget, GetWidgetLife(enumTarget) + 10 + 4 * enumLevel)
            call DrawSoulLightning(candidate, enumTarget)
        endif

        set candidate = null
    endfunction

    private function OnEnumDrainForDamage takes nothing returns nothing
        local unit candidate = GetEnumUnit()

        if GetUnitTypeId(candidate) != ZOMBIE_UNIT_ID then
            call B5X(candidate, 10 + 4 * enumLevel)
        endif
        call DrawSoulLightning(candidate, enumTarget)

        set candidate = null
    endfunction

    private function ExecuteSoulRip takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(321)
        local integer level = GetUnitAbilityLevel(caster, SOUL_RIP_ABILITY_ID)
        local integer unitCount
        local unit target = GetSpellTargetUnit()

        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set enumPickedGroup = AllocationGroup(322)
        set enumCount = 0
        set enumLevel = level
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 1300, Condition(function FOX))
        call GroupRemoveUnit(g, caster)
        call GroupRemoveUnit(g, target)
        call ForGroup(g, function OnEnumCollectUnit)
        call DeallocateGroup(g)

        set g = enumPickedGroup
        set enumTarget = target
        set enumLevel = level
        if IsUnitAlly(target, GetOwningPlayer(caster)) then
            call ForGroup(g, function OnEnumHealAlly)
        else
            set unitCount = CountUnitsInGroup(g)
            call ForGroup(g, function OnEnumDrainForDamage)
            call UnitDamageTargetEx(caster, target, 1, (10 + 4 * level) * unitCount)
        endif
        call DeallocateGroup(g)

        set enumPickedGroup = null
        set enumTarget = null
        set caster = null
        set g = null
        set target = null
    endfunction

    function SoulRipOnSpellEffect takes nothing returns nothing
        if IsUnitType(GetSpellTargetUnit(), UNIT_TYPE_STRUCTURE) == false or GetOwningPlayer(GetSpellTargetUnit()) == GetOwningPlayer(GetTriggerUnit()) then
            call ExecuteSoulRip()
        endif
    endfunction

endscope
