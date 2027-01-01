scope SonicWaveSkill

    //***************************************************************************
    //*
    //*  超声冲击波
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SONIC_WAVE = GetHeroSKillIndexBySlot(HERO_INDEX_QUEEN_OF_PAIN, 4)

        private constant integer SONIC_WAVE_SCEPTER_ID = 'A28S'
    endglobals

    private struct SonicWaveProj extends array
        real damage

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非无敌非守卫非建筑（纯粹伤害无视技能免疫）
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitDamageTargetEx(sw.owner, target, 7, thistype(sw).damage)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function SonicWaveOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 900. + GetUnitCastRangeBonus(caster)
        local real damage = 200. + 90. * level
        local boolean isUpgraded = GetSpellAbilityId() == SONIC_WAVE_SCEPTER_ID

        if isUpgraded then
            set damage = 325
            if GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId()) == 3 then
                set damage = 555
            elseif GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId()) == 2 then
                set damage = 440
            endif
        endif

        if x == tx and y == ty then
            set angle = GetUnitFacing(caster) * bj_DEGTORAD
        else
            set angle = RadianBetweenXY(x, y, tx, ty)
        endif

        set sw = Shockwave.CreateFromUnit(caster, angle, distance)
        call sw.SetSpeed(1200.)
        set sw.minRadius = 100.
        set sw.maxRadius = 450.
        set sw.model = "effects\\SonicBreathStream.mdx"
        set SonicWaveProj(sw).damage = damage
        call SonicWaveProj.Launch(sw)

        set caster = null
    endfunction

endscope
