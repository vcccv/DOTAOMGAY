
scope SanitysEclipse

    globals
        constant integer SKILL_INDEX_SANITYS_ECLIPSE = GetHeroSKillIndexBySlot(HERO_INDEX_OBSIDIAN_DESTROYER, 4)
    endglobals

    private function OnEnumApply takes nothing returns nothing
        local unit target = GetEnumUnit()
        local unit caster = GetTriggerUnit()
        local integer statDiff
        local integer level = GetUnitAbilityLevel(caster, 'A0OK')
        local integer ratio = 7 + 1 * level
        local integer mainAttr
        local boolean hasScepter = GetUnitAbilityLevel(caster, 'A1VW') > 0
        local unit statTarget = target
        if IsUnitIllusion(target) then
            set statTarget = PlayerHeroes[GetPlayerId(GetOwningPlayer(target))]
        endif
        if GetHeroInt(caster, true) == 0 then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set mainAttr = GetHeroMainAttributesType(caster)
        if mainAttr == HERO_ATTRIBUTE_INT then
            set statDiff = GetHeroInt(caster, true) - GetHeroInt(statTarget, true)
        elseif mainAttr == HERO_ATTRIBUTE_AGI then
            set statDiff = GetHeroAgi(caster, true) - GetHeroAgi(statTarget, true)
        else
            set statDiff = GetHeroStr(caster, true) - GetHeroStr(statTarget, true)
        endif
        if hasScepter then
            set level = GetUnitAbilityLevel(caster, 'A1VW')
            set ratio = 7 + 1 * level + 1
        endif
        if statDiff > 0 then
            call UnitDamageTargetEx(caster, target, 1, statDiff * ratio)
            call CommonTextTag(I2S(R2I(statDiff * ratio)), 3, target, .023, 216, 30, 30, 216)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Feedback\\SpellBreakerAttack.mdl", target, "overhead"))
            call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) * .6)
            if hasScepter and IsUnitDeath(target) == false then
                call AstralImprisonmentApply(caster, target, 4, true)
            endif
        endif
        set target = null
        set statTarget = null
        set caster = null
    endfunction

    private function IsEnemyHeroFilter takes nothing returns boolean
        return IsUnitIdType(GetUnitTypeId(GetFilterUnit()), UNIT_TYPE_HERO) and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(GetTriggerUnit()))
    endfunction

    // 神智之蚀
    function SanitysEclipseOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0OK')
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local group g = AllocationGroup(314)
        local real radius
        local integer deg = 0
        // 748: 读取由星体禁锢保存的禁锢中目标
        local unit imprisoned = LoadUnitHandle(HY, GetHandleId(caster), 748)
        if level == 0 then
            set level = GetUnitAbilityLevel(caster, 'A1VW')
        endif
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\MarkOfChaos\\MarkOfChaosTarget.mdl", x, y))
        loop
        exitwhen deg >= 360
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\MarkOfChaos\\MarkOfChaosTarget.mdl", x + (200 + level * 50) * Cos(deg * bj_DEGTORAD), y + (200 + level * 50) * Sin(deg * bj_DEGTORAD)))
            set deg = deg + 45
        endloop
        set radius = 275 + level * 100
        call GroupEnumUnitsInArea(g, x, y, radius, Condition(function IsEnemyHeroFilter))
        if imprisoned != null and IsUnitInRangeXY(imprisoned, x, y, radius) then
            call SetUnitInvulnerable(imprisoned, false)
            call GroupAddUnit(g, imprisoned)
        endif
        call ForGroup(g, function OnEnumApply)
        if imprisoned != null and IsUnitDeath(imprisoned) == false then
            call SetUnitInvulnerable(imprisoned, true)
        endif
        call DeallocateGroup(g)
        set g = null
        set imprisoned = null
        set caster = null
    endfunction

endscope
