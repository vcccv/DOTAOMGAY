scope RequiemOfSouls

    //***************************************************************************
    //*
    //*  魂之挽歌
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_REQUIEM_OF_SOULS = GetHeroSKillIndexBySlot(HERO_INDEX_SHADOW_FIEND, 4)

        private constant integer REQUIEM_ABILITY_ID = 'A29J'
        private constant integer REQUIEM_SCEPTER_ABILITY_ID = 'A3OJ'
        private constant integer REQUIEM_SLOW_BUFF_ID = 'B04Q'
    endglobals

    private struct ReturnSoulWave extends array
        real damage
        real regenLife

        static method OnFinish takes Shockwave sw returns boolean
            if thistype(sw).regenLife == 0. or not UnitAlive(sw.owner) then
                return true
            endif
            call UnitRegenLife(sw.owner, sw.owner, thistype(sw).regenLife)
            return true
        endmethod

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                // 按命中时的英雄身份累计，包含英雄幻象。普通单位仍承受回程伤害。
                if IsUnitType(target, UNIT_TYPE_HERO) and not IsHeroDummy(target) and not IsUnitDummy(target) then
                    set thistype(sw).regenLife = thistype(sw).regenLife + thistype(sw).damage
                endif
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    private struct OutwardSoulWave extends array
        real damage
        boolean isUpgraded

        static method OnFinish takes Shockwave sw returns boolean
            local real x
            local real y
            local real angle
            local Shockwave backWave

            if not thistype(sw).isUpgraded then
                return true
            endif

            set x = GetUnitX(sw.owner) + sw.distance * Cos(sw.angle)
            set y = GetUnitY(sw.owner) + sw.distance * Sin(sw.angle)
            set angle = sw.angle + 180. * bj_DEGTORAD
            set backWave = Shockwave.Create(sw.owner, x, y, angle, sw.distance)
            call backWave.SetSpeed(sw.speed)
            set backWave.minRadius = sw.maxRadius
            set backWave.maxRadius = sw.minRadius
            set backWave.model = sw.model
            set ReturnSoulWave(backWave).damage = thistype(sw).damage * 0.4
            set ReturnSoulWave(backWave).regenLife = 0.
            call ReturnSoulWave.Launch(backWave)
            return true
        endmethod

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
                call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Undead\\UndeadDissipate\\UndeadDissipate.mdl", sw.x, sw.y))
                call CreateBuffByTemplate(sw.owner, target, REQUIEM_SLOW_BUFF_ID, 5., BUFF_TEMPLATE_BCRI)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function ShadowFiendRequiemOfSoulsSlowBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitSubMoveSpeedBonusPercent(owner, 25)
        set owner = null
    endfunction

    function ShadowFiendRequiemOfSoulsSlowBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitAddMoveSpeedBonusPercent(owner, 25)
        set owner = null
    endfunction

    private function LaunchSoulWaves takes unit caster, integer waveCount returns nothing
        local integer count = 0
        local integer angleStep = 360 / waveCount
        local boolean isUpgraded = GetUnitAbilityLevel(caster, REQUIEM_SCEPTER_ABILITY_ID) > 0
        local integer level
        local Shockwave sw
        local real distance = 1000.
        local real angle
        local real damage

        if isUpgraded then
            set level = GetUnitAbilityLevel(caster, REQUIEM_SCEPTER_ABILITY_ID)
        else
            set level = GetUnitAbilityLevel(caster, REQUIEM_ABILITY_ID)
        endif
        set damage = 40. + 40. * level

        call RegisterAbilityAddMethod(REQUIEM_SLOW_BUFF_ID, "ShadowFiendRequiemOfSoulsSlowBuffOnAdd")
        call RegisterAbilityRemoveMethod(REQUIEM_SLOW_BUFF_ID, "ShadowFiendRequiemOfSoulsSlowBuffOnRemove")

        loop
            exitwhen count >= waveCount
            set angle = bj_DEGTORAD * count * angleStep
            set sw = Shockwave.CreateFromUnit(caster, angle, distance)
            call sw.SetSpeed(700.)
            set sw.minRadius = 125.
            set sw.maxRadius = 425.
            set sw.model = "Objects\\Spawnmodels\\Undead\\UndeadDissipate\\UndeadDissipate.mdl"
            set OutwardSoulWave(sw).isUpgraded = isUpgraded
            set OutwardSoulWave(sw).damage = damage
            call OutwardSoulWave.Launch(sw)
            set count = count + 1
        endloop
    endfunction

    function RequiemOfSoulsOnSpellEffect takes nothing returns nothing
        call LaunchSoulWaves(GetRealSpellUnit(GetTriggerUnit()), 18)
    endfunction

    function RequiemOfSoulsOnDeath takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        if GetUnitAbilityLevel(owner, REQUIEM_ABILITY_ID) > 0 or GetUnitAbilityLevel(owner, REQUIEM_SCEPTER_ABILITY_ID) > 0 then
            call LaunchSoulWaves(owner, 9)
        endif
        set owner = null
    endfunction

endscope
