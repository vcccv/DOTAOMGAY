scope ArrowShower

    globals
        private unit enumCaster = null
        private integer enumLevel = 0
        private integer enumHeroCount = 0

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_TARGET_X = 1
        private constant integer HY_KEY_TARGET_Y = 2
    endglobals

    private function TargetFilter takes nothing returns boolean
        if IsUnitDeath(GetFilterUnit()) == false and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(enumCaster)) and not IsUnitWard(GetFilterUnit()) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and IsUnitMagicImmune(GetFilterUnit()) == false then
            if IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) then
                set enumHeroCount = enumHeroCount + 1
            endif
            return true
        endif
        return false
    endfunction

    private function HitEnum takes nothing returns nothing
        local integer slowAbilId = 'A45Y'
        local integer slowLevel = 1
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, enumLevel * 40 + 40)
        if IsUnitDeath(GetEnumUnit()) == false then
            if enumHeroCount < 2 then
                set slowLevel = enumHeroCount + 1
            else
                set slowLevel = enumHeroCount - 1
                set slowAbilId = slowAbilId + 1
            endif
            call UnitAddAbilityToTimed(GetEnumUnit(), slowAbilId, slowLevel, 1 + enumLevel, 'B45Y')
        endif
    endfunction

    private function OnImpactExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g = AllocationGroup(120)
        set enumLevel = level
        set enumCaster = caster
        set enumHeroCount = 0
        call GroupEnumUnitsInArea(g, LoadReal(HY, h, HY_KEY_TARGET_X), LoadReal(HY, h, HY_KEY_TARGET_Y), 300 + 50 * level, Condition(function TargetFilter))
        call ForGroup(g, function HitEnum)
        call DeallocateGroup(g)
        call PauseTimer(t)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)
        set caster = null
        set t = null
        set g = null
    endfunction

    function ArrowShowerOnSpellEffect takes nothing returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(GetTriggerUnit(), 'A45X'))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
        call SaveReal(HY, h, HY_KEY_TARGET_X, x)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, y)
        call TimerStart(t, .4, false, function OnImpactExpire)
        call SaveEffectHandle(HY, h, 10, AddSpecialEffect("war3mapImported\\ArrowShower.mdx", x, y))
        call SaveEffectHandle(HY, h, 11, AddSpecialEffect("war3mapImported\\ArrowShower.mdx", x + 250, y))
        call SaveEffectHandle(HY, h, 12, AddSpecialEffect("war3mapImported\\ArrowShower.mdx", x, y + 250))
        call SaveEffectHandle(HY, h, 13, AddSpecialEffect("war3mapImported\\ArrowShower.mdx", x + 250, y + 250))
        call SaveEffectHandle(HY, h, 14, AddSpecialEffect("war3mapImported\\ArrowShower.mdx", x - 250, y))
        call SaveEffectHandle(HY, h, 15, AddSpecialEffect("war3mapImported\\ArrowShower.mdx", x, y - 250))
        call SaveEffectHandle(HY, h, 16, AddSpecialEffect("war3mapImported\\ArrowShower.mdx", x - 250, y - 250))
        set t = null
    endfunction

endscope
