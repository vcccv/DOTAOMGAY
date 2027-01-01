scope ShadowWave

    globals
        private constant integer SHADOW_WAVE_ABILITY_ID = 'A0OR'

        private unit enumCaster = null
        private real enumDamage = 0.
        private group enumHitGroup = null
        private unit enumExcludeCaster = null
        private unit pickedJumpUnit = null
    endglobals

    private function IsValidEnemySplashTarget takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(enumCaster)) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(GetFilterUnit())
    endfunction

    private function OnEnumDamageSplash takes nothing returns nothing
        call UnitDamageTargetEx(I_X(enumCaster), GetEnumUnit(), 2, enumDamage)
    endfunction

    private function DamageEnemiesAround takes unit caster, unit target, real damage returns nothing
        local group g = AllocationGroup(401)

        set enumCaster = caster
        set enumDamage = damage
        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 185, Condition(function IsValidEnemySplashTarget))
        call ForGroup(g, function OnEnumDamageSplash)
        call DeallocateGroup(g)

        set enumCaster = null
        set g = null
    endfunction

    private function IsValidAllyBounceTarget takes nothing returns boolean
        return IsUnitInGroup(GetFilterUnit(), enumHitGroup) == false and IsUnitAlly(GetFilterUnit(), GetOwningPlayer(enumCaster)) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false and GetFilterUnit() != enumExcludeCaster
    endfunction

    private function PickNextBounceTarget takes group hitGroup, unit fromUnit, unit caster returns unit
        local group g = AllocationGroup(402)
        local unit best = null
        local unit first

        set enumHitGroup = hitGroup
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, GetUnitX(fromUnit), GetUnitY(fromUnit), 500, Condition(function IsValidAllyBounceTarget))
        set first = FirstOfGroup(g)
        set best = first
        loop
        exitwhen first == null
            if GetWidgetLife(first) != GetUnitState(first, UNIT_STATE_MAX_LIFE) then
                if first != caster and IsUnitType(first, UNIT_TYPE_HERO) and IsUnitType(best, UNIT_TYPE_HERO) == false then
                    set best = first
                elseif first != caster and GetWidgetLife(first) < GetWidgetLife(best) and IsUnitType(first, UNIT_TYPE_HERO) and IsUnitType(best, UNIT_TYPE_HERO) then
                    set best = first
                elseif first != caster and IsUnitType(best, UNIT_TYPE_HERO) == false and GetWidgetLife(first) < GetWidgetLife(best) then
                    set best = first
                elseif first == caster then
                    set best = first
                endif
            endif
            call GroupRemoveUnit(g, first)
            set first = FirstOfGroup(g)
        endloop
        call DeallocateGroup(g)

        set enumHitGroup = null
        set enumCaster = null
        set g = null
        set first = null
        set pickedJumpUnit = best
        set best = null
        return pickedJumpUnit
    endfunction

    function ShadowWaveOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local string effectPath = "Abilities\\Spells\\Undead\\ReplenishMana\\ReplenishManaCaster.mdl"
        local string attachPoint = "origin"
        local unit array chainUnits
        local integer i = 1
        local integer level = GetUnitAbilityLevel(caster, SHADOW_WAVE_ABILITY_ID)
        local real healAmount = 60 + level * 20
        local group hitGroup = AllocationGroup(403)
        local integer maxJumps = level + 2
        local boolean finished = false

        set enumExcludeCaster = caster
        call SetWidgetLife(caster, GetWidgetLife(caster) + healAmount)
        call DamageEnemiesAround(caster, caster, healAmount)
        call GroupAddUnit(hitGroup, caster)
        call AttachEffectUntilDeathOrTimeout(effectPath, caster, attachPoint, 2)
        if target == caster then
            set chainUnits[i] = PickNextBounceTarget(hitGroup, caster, caster)
        else
            set chainUnits[i] = target
        endif
        if chainUnits[i] == null then
            call DeallocateGroup(hitGroup)
            set enumExcludeCaster = null
            set hitGroup = null
            set caster = null
            set target = null
            return
        endif
        call SetWidgetLife(chainUnits[i], GetWidgetLife(chainUnits[i]) + healAmount)
        call DamageEnemiesAround(caster, chainUnits[i], healAmount)
        call GroupAddUnit(hitGroup, chainUnits[i])
        call AttachEffectUntilDeathOrTimeout(effectPath, chainUnits[i], attachPoint, 2)
        call ALX("SPLK", GetUnitX(caster), GetUnitY(caster), GetUnitX(chainUnits[i]), GetUnitY(chainUnits[i]), .3, .5, .9, 1, .7)

        set i = 2
        loop
        exitwhen i > maxJumps or finished
            set chainUnits[i] = PickNextBounceTarget(hitGroup, chainUnits[i - 1], caster)
            if chainUnits[i] == null then
                set finished = true
            else
                call GroupAddUnit(hitGroup, chainUnits[i])
                call AttachEffectUntilDeathOrTimeout(effectPath, chainUnits[i], attachPoint, 2)
                call SetWidgetLife(chainUnits[i], GetWidgetLife(chainUnits[i]) + healAmount)
                call DamageEnemiesAround(caster, chainUnits[i], healAmount)
                call ALX("SPLK", GetUnitX(chainUnits[i - 1]), GetUnitY(chainUnits[i - 1]), GetUnitX(chainUnits[i]), GetUnitY(chainUnits[i]), .3, .5, .9, 1, .7)
                set i = i + 1
            endif
        endloop

        call DeallocateGroup(hitGroup)
        set enumExcludeCaster = null
        set hitGroup = null
        set caster = null
        set target = null
    endfunction

endscope
