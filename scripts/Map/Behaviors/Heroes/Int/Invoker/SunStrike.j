
scope SunStrike

    globals
        constant integer SKILL_INDEX_SUN_STRIKE = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_EXORT, 1)

        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DAMAGE = 20
        private constant integer HY_KEY_FX = 32
    endglobals

    private function OnEnumApply takes nothing returns nothing
        call UnitDamageTargetEx(TempUnit, GetEnumUnit(), 3, TempReal1)
    endfunction

    private function OnImpact takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real damage = LoadReal(HY, h, HY_KEY_DAMAGE)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local group g = AllocationGroup(342)
        local integer count
        set TempUnit = caster
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 4, x, y, 400)
        call GroupEnumUnitsInArea(g, x, y, 200, Condition(function FilterLivingEnemyNonStructureNonWard))
        set count = CountUnitsInGroup(g)
        if count > 0 then
            set TempReal1 = damage / count
            call ForGroup(g, function OnEnumApply)
        endif
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Other\\Doom\\DoomDeath.mdl", x, y))
        call DeallocateGroup(g)
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        set g = null
        return false
    endfunction

    // 阳炎冲击
    function SunStrikeOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real damage = 100 + 75 * GetUnitAbilityLevel(caster, 'Z601')
        local string fxPath = ""
        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) or IsPlayerObserverEx(LocalPlayer) then
            set fxPath = "war3mapImported\\SunStrike.mdx"
        endif
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 5.7, x, y, 400)
        call TriggerRegisterTimerEvent(trig, 1.7, false)
        call TriggerAddCondition(trig, Condition(function OnImpact))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        call SaveReal(HY, h, HY_KEY_DAMAGE, damage * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffect(fxPath, x, y))
        set trig = null
        set caster = null
    endfunction

endscope
