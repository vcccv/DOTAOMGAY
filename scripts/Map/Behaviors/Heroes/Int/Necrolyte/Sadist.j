scope Sadist

    //***************************************************************************
    //*
    //*  施虐
    //*
    //***************************************************************************
    globals
        private constant integer HT_KEY_OWNER = 0
        private constant integer HT_KEY_HP_PER_SEC = 0
        private constant integer HT_KEY_MP_PER_SEC = 1
        private constant integer HT_KEY_TICK_COUNT = 2
    endglobals

    private function SadistRegenOnTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(ObjectHashTable, h, HT_KEY_OWNER)
        local integer tickCount = LoadInteger(ObjectHashTable, h, HT_KEY_TICK_COUNT) + 1

        if IsUnitDeath(owner) or tickCount > 6 * 10 then
            call DestroyTimerAndFlushHT_P(t)
        else
            call SetWidgetLife(owner, GetWidgetLife(owner) + LoadInteger(ObjectHashTable, h, HT_KEY_HP_PER_SEC) * 0.1)
            call SetUnitState(owner, UNIT_STATE_MANA, GetUnitState(owner, UNIT_STATE_MANA) + LoadInteger(ObjectHashTable, h, HT_KEY_MP_PER_SEC) * 0.1)
            call SaveInteger(ObjectHashTable, h, HT_KEY_TICK_COUNT, tickCount)
        endif

        set t = null
        set owner = null
    endfunction

    private function ApplySadistStack takes unit owner, integer level, boolean isHeroKill returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        local integer mpPerSec = 2 * level
        local integer hpPerSec = level

        if level == 4 then
            set mpPerSec = 12
            set hpPerSec = 6
        endif
        if isHeroKill then
            set mpPerSec = mpPerSec * 10
            set hpPerSec = hpPerSec * 10
        endif

        call UnitAddAbilityLevel1ToTimed(owner, 'C012', 'D012', 6)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", owner, "origin"))
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_OWNER, owner)
        call SaveInteger(ObjectHashTable, h, HT_KEY_HP_PER_SEC, hpPerSec)
        call SaveInteger(ObjectHashTable, h, HT_KEY_MP_PER_SEC, mpPerSec)
        call TimerStart(t, 0.1, true, function SadistRegenOnTick)

        set t = null
    endfunction

    private function ProcessSadistKill takes unit killer, unit victim returns nothing
        local unit owner
        local integer level

        if IsUnitIllusion(victim) or GetUnitTypeId(victim) == 'u00S' then
            return
        endif

        // 共享 HY 键 4333（死神镰刀击杀归属）
        if LoadInteger(HY, GetHandleId(victim), 4333) == 1 then
            set owner = PlayerHeroes[GetPlayerId(LoadPlayerHandle(HY, GetHandleId(victim), 4333))]
        elseif IsUnitDummy(killer) then
            set owner = PlayerHeroes[GetPlayerId(GetOwningPlayer(killer))]
        else
            set owner = killer
        endif

        set level = GetUnitAbilityLevel(owner, 'P303')
        if level > 0 and UnitAlive(owner) and not IsUnitBroken(owner) then
            call ApplySadistStack(owner, level, IsUnitType(victim, UNIT_TYPE_HERO))
        endif

        set owner = null
    endfunction

    function SadistOnUnitDeath takes nothing returns nothing
        call ProcessSadistKill(UEKillingUnit, UEDyingUnit)
    endfunction

    function SadistOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("SadistOnUnitDeath")
    endfunction

endscope
