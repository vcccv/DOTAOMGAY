
scope MoonlightShadow

    globals
        constant integer SKILL_INDEX_MOONLIGHT_SHADOW = GetHeroSKillIndexBySlot(HERO_INDEX_MIRANA, 4)

        private constant integer HY_KEY_ALLY_GROUP = 220
    endglobals

    private function IsAllyHeroFilter takes nothing returns boolean
        return IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitAlly(GetFilterUnit(), GetOwningPlayer(GetTriggerUnit()))
    endfunction

    private function OnRemoveInvisAbility takes nothing returns nothing
        local unit target = GetEnumUnit()
        call UnitRemoveAbility(target, 'A37P')
        call UnitRemoveAbility(target, 'A37Q')
        call UnitRemoveAbility(target, 'A37R')
        call UnitRemoveAbility(target, 'A3AF')
        call UnitRemoveAbility(target, 'B3AF')
        set target = null
    endfunction

    private function OnShadowExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local group g = LoadGroupHandle(HY, h, HY_KEY_ALLY_GROUP)
        call ForGroup(g, function OnRemoveInvisAbility)
        call DeallocateGroup(g)
        call DestroyTimerAndFlushHT_HY(tm)
        set tm = null
        set g = null
    endfunction

    // 月之暗面
    function MoonlightShadowOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(221)
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local integer level = GetUnitAbilityLevel(caster, 'A0KU')
        local real duration = 15
        local string fxPath
        local unit iter
        call GroupEnumUnitsInRange(g, 0, 0, 9999, Condition(function IsAllyHeroFilter))
        loop
            set iter = FirstOfGroup(g)
            exitwhen iter == null
            set fxPath = ""
            call L6X(iter)
            call UnitAddAbilityToTimed(iter, 'A37P' - 1 + level, 1, 15., 0)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Invisibility\\InvisibilityTarget.mdl", iter, "chest"))
            if IsPlayerAlly(GetOwningPlayer(iter), LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
                set fxPath = "Moonlight_Shadow.mdx"
            endif
            call AddTimedEffectToUnit(fxPath, iter, "overhead", 15.)
            call GroupRemoveUnit(g, iter)
        endloop
        call SaveGroupHandle(HY, h, HY_KEY_ALLY_GROUP, g)
        call TimerStart(tm, duration, false, function OnShadowExpired)
        set tm = null
        set g = null
        set iter = null
        set caster = null
    endfunction

endscope
