scope StaticLink

    globals
        constant integer SKILL_INDEX_STATIC_LINK = GetHeroSKillIndexBySlot(HERO_INDEX_RAZOR, 2)

        private constant integer HT_KEY_CASTER = 0
        private constant integer HT_KEY_TARGET = 1
        private constant integer HT_KEY_TICKS = 0
        private constant integer HT_KEY_STOLEN_DAMAGE = 1
        private constant integer HT_KEY_DRAIN_PER_SEC = 2
        private constant integer HT_KEY_LIGHTNING = 2
        private constant integer HT_KEY_VISION_DUMMY = 33
    endglobals

    private function OnBonusExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer stolen = LoadInteger(ObjectHashTable, h, HT_KEY_STOLEN_DAMAGE)
        call UnitAddStateBonus(LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET), stolen, UNIT_BONUS_ATTACK_DAMAGE)
        call UnitSubStateBonus(LoadUnitHandle(ObjectHashTable, h, HT_KEY_CASTER), stolen, UNIT_BONUS_ATTACK_DAMAGE)
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
    endfunction

    private function OnUpdate takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer ticks = LoadInteger(ObjectHashTable, h, HT_KEY_TICKS) + 1
        local unit caster = LoadUnitHandle(ObjectHashTable, h, HT_KEY_CASTER)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)
        local unit dummy = LoadUnitHandle(ObjectHashTable, h, HT_KEY_VISION_DUMMY)
        local real x2 = GetWidgetX(target)
        local real y2 = GetWidgetY(target)
        local real x1 = GetWidgetX(caster)
        local real y1 = GetWidgetY(caster)
        local real maxRange = 700 + GetUnitCastRangeBonus(caster)
        local integer targetStolen
        local integer curStolen
        if ticks == 320 or IsUnitDeath(caster) or IsUnitDeath(target) or GetDistanceBetween(x1, y1, x2, y2) > maxRange then
            call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, HT_KEY_LIGHTNING))
            call UnitAddAbilityLevel1ToTimed(caster, 'C023', 'D023', 18)
            call UnitAddAbilityLevel1ToTimed(target, 'C024', 'D024', 18)
            call TimerStart(tm, 18, false, function OnBonusExpired)
            call RemoveUnit(dummy)
            set target = null
            set caster = null
            set tm = null
            set dummy = null
            return
        endif
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, ticks)
        call MoveLightning(LoadLightningHandle(ObjectHashTable, h, HT_KEY_LIGHTNING), false, x1, y1, x2, y2)
        call SetUnitPosition(dummy, GetUnitX(target), GetUnitY(target))
        set targetStolen = R2I(LoadInteger(ObjectHashTable, h, HT_KEY_DRAIN_PER_SEC) * ticks * 1. / 40.)
        set curStolen = LoadInteger(ObjectHashTable, h, HT_KEY_STOLEN_DAMAGE)
        if curStolen <= targetStolen then
            call UnitSubStateBonus(target, targetStolen - curStolen, UNIT_BONUS_ATTACK_DAMAGE)
            call UnitAddStateBonus(caster, targetStolen - curStolen, UNIT_BONUS_ATTACK_DAMAGE)
            call SaveInteger(ObjectHashTable, h, HT_KEY_STOLEN_DAMAGE, targetStolen)
        endif
        set dummy = null
        set target = null
        set caster = null
        set tm = null
    endfunction

    function StaticLinkOnSpellEffect takes nothing returns nothing
        local lightning link = null
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer h = GetHandleId(tm)
        local integer drainPerSec = 7 * GetUnitAbilityLevel(caster, 'A1DP')
        local unit dummy
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set dummy = CreateUnit(GetOwningPlayer(caster), 'h088', GetUnitX(target), GetUnitY(target), 0)
        set link = AddLightning("CLSB", true, GetWidgetX(caster), GetWidgetY(caster), GetWidgetX(target), GetWidgetY(target))
        call SetLightningColor(link, .3, .5, 1, 1)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_CASTER, caster)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_VISION_DUMMY, dummy)
        call SaveLightningHandle(ObjectHashTable, h, HT_KEY_LIGHTNING, link)
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, 0)
        call SaveInteger(ObjectHashTable, h, HT_KEY_DRAIN_PER_SEC, drainPerSec)
        call TimerStart(tm, .025, true, function OnUpdate)
        set target = null
        set caster = null
        set link = null
        set tm = null
        set dummy = null
    endfunction

endscope
