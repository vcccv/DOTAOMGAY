scope MysticFlare

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET_X = 6
        private constant integer HY_KEY_TARGET_Y = 7
        private constant integer HY_KEY_FX = 32

        private sound flareSound = null
    endglobals

    private function IsValidFallbackTarget takes nothing returns boolean
        return IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit()) and (IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) or IsUnitIllusion(GetFilterUnit()))
    endfunction

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real y = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local group g = null
        local unit target
        local integer level
        local integer count
        if GetTriggerEvalCount(trig) > 20 then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set g = AllocationGroup(471)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, x, y, 170, Condition(function D7X))
            set level = GetUnitAbilityLevel(caster, 'A2BG') + GetUnitAbilityLevel(caster, 'A30H')
            set count = CountUnitsInGroup(g)
            if count == 0 then
                call GroupEnumUnitsInArea(g, x, y, 170, Condition(function IsValidFallbackTarget))
                set count = CountUnitsInGroup(g)
            endif
            loop
                set target = FirstOfGroup(g)
            exitwhen target == null
                call UnitDamageTargetEx(caster, target, 1, ((200 + 400 * level) / count) / 20)
                call GroupRemoveUnit(g, target)
            endloop
            call DeallocateGroup(g)
            set g = null
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    function MysticFlareOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local string fxPath = "war3mapImported\\DivineWrathTarget.mdx"
        local location targetLoc = GetSpellTargetLoc()
        call PlaySoundAtPointBJ(flareSound, 100, targetLoc, 0)
        call RemoveLocation(targetLoc)
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerAddCondition(trig, Condition(function OnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_TARGET_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, y * 1.)
        call DestroyEffect(AddSpecialEffect(fxPath, x, y))
        set trig = null
        set caster = null
        set targetLoc = null
    endfunction

    function MysticFlareOnHeroInit takes nothing returns nothing
        set flareSound = CreateSound("Abilities\\Spells\\Demon\\RainOfFire\\RainOfFireTarget2.wav", false, true, true, 10, 10, "SpellsEAX")
        call SetSoundParamsFromLabel(flareSound, "StarfallTarget")
        call SetSoundDuration(flareSound, 3000)
    endfunction

endscope
