scope ScreamOfPain

    //***************************************************************************
    //*
    //*  痛苦尖叫
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SCREAM_OF_PAIN = GetHeroSKillIndexBySlot(HERO_INDEX_QUEEN_OF_PAIN, 3)

        private constant integer SCREAM_OF_PAIN_ABILITY_ID = 'A04A'
        private constant integer SCREAM_OF_PAIN_MISSILE_ID = 'h0BP'

        private constant integer HY_KEY_DAMAGE = 20
    endglobals

    function ScreamOfPainOnMissileHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local real damage = LoadReal(HY, h, HY_KEY_DAMAGE)

        call UnitDamageTargetEx(caster, target, 1, damage)

        set caster = null
        set target = null
    endfunction

    private function LaunchMissile takes unit caster, unit target returns nothing
        local trigger trig = LaunchMissileDummyById(caster, target, SCREAM_OF_PAIN_MISSILE_ID, "ScreamOfPainOnMissileHit", 900, false, true)
        local integer h = GetHandleId(trig)
        local integer level = GetUnitAbilityLevel(caster, SCREAM_OF_PAIN_ABILITY_ID)
        local real damage

        if level == 1 then
            set damage = 135
        elseif level == 2 then
            set damage = 215
        elseif level == 3 then
            set damage = 275
        elseif level == 4 then
            set damage = 350
        endif
        call SaveReal(HY, h, HY_KEY_DAMAGE, damage * 1.)

        set trig = null
    endfunction

    function ScreamOfPainOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real area = 600.

        init_group_variable()

        start_group_enum(x, y, area)

        // 敌对存活非建筑非守卫
        if IsUnitInRangeXY(first, x, y, area) and IsUnitEnemy(caster, GetOwningPlayer(first)) and IsAliveNotStrucNotWard(first) then
            call LaunchMissile(caster, first)
        endif

        end_group_enum()

        call PlaySoundOnUnitBJ(snd_ScreamOfPain, 100, caster)

        set caster = null
    endfunction

endscope
