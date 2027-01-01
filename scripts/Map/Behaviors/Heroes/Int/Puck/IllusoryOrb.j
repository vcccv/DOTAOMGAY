scope IllusoryOrb

    //***************************************************************************
    //*
    //*  幻象法球
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ILLUSORY_ORB = GetHeroSKillIndexBySlot(HERO_INDEX_PUCK, 1)
        constant integer ETHEREAL_JAUNT_ABILITY_ID = 'A0SA'

        private TableArray IllusoryOrbTable
    endglobals

    private struct IllusoryOrbProjectile extends array
        unit missileUnit

        static method OnRemove takes Shockwave sw returns boolean
            local integer count
            local integer h = GetHandleId(sw.owner)
            local integer i = 1

            set count = IllusoryOrbTable[0].integer[h] - 1
            set IllusoryOrbTable[0].integer[h] = count
            loop
                // 前移
                set IllusoryOrbTable[i].integer[h] = IllusoryOrbTable[i + 1].integer[h]
                exitwhen i > count
                set i = i + 1
            endloop
            call IllusoryOrbTable[i].integer.remove(h)
            call UnitDisableAbility(sw.owner, ETHEREAL_JAUNT_ABILITY_ID, false)

            call SetUnitScale(thistype(sw).missileUnit, 2.5, 2.5, 2.5)
            call KillUnit(thistype(sw).missileUnit)
            set thistype(sw).missileUnit = null
            return true
        endmethod

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitDamageTargetEx(sw.owner, target, 1, sw.damage)
            endif
            return false
        endmethod

        static method OnPeriod takes Shockwave sw returns boolean
            call SetUnitX(thistype(sw).missileUnit, sw.x)
            call SetUnitY(thistype(sw).missileUnit, sw.y)
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function IllusoryOrbOnInitializer takes nothing returns nothing
        set IllusoryOrbTable = TableArray[JASS_MAX_ARRAY_SIZE]
    endfunction

    function IllusoryOrbOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        if UnitAddPermanentAbility(owner, ETHEREAL_JAUNT_ABILITY_ID) then
            call UnitDisableAbility(owner, ETHEREAL_JAUNT_ABILITY_ID, false)
        endif
        set owner = null
    endfunction

    function IllusoryOrbOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitRemoveAbility(owner, ETHEREAL_JAUNT_ABILITY_ID)
        set owner = null
    endfunction

    function EtherealJauntOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer h = GetHandleId(caster)
        local Shockwave sw

        if IllusoryOrbTable[1].integer[h] == 0 then
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n037'))
        else
            set sw = IllusoryOrbTable[1].integer[h]
            call SetUnitPositionEx(caster, sw.x, sw.y)
            call ShowUnit(caster, false)
            call ShowUnit(caster, true)
            call SelectUnitAddForPlayer(caster, GetOwningPlayer(caster))
            call IllusoryOrbProjectile.Terminate(sw)
        endif

        set caster = null
    endfunction

    function IllusoryOrbOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer h
        local integer count
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle = RadianBetweenXY(sx, sy, tx, ty)
        local integer level = GetUnitAbilityLevel(caster, 'A0S9')
        local unit missileDummy = CreateUnit(GetOwningPlayer(caster), 'h06O', sx, sy, angle * bj_RADTODEG)
        local real distance = 1800. + GetUnitCastRangeBonus(caster)
        local Shockwave sw

        call PlaySoundAtPosition(snd_IllusoryOrb, sx, sy)
        call UnitEnableAbility(caster, ETHEREAL_JAUNT_ABILITY_ID, false)

        set sw = Shockwave.Create(caster, sx, sy, angle, distance)
        call sw.SetSpeed(650.)
        set sw.minRadius = 225.
        set sw.maxRadius = 225.
        set sw.damage = level * 70
        set IllusoryOrbProjectile(sw).missileUnit = missileDummy
        call IllusoryOrbProjectile.Launch(sw)

        set h = GetHandleId(caster)
        set count = IllusoryOrbTable[0].integer[h] + 1
        set IllusoryOrbTable[0].integer[h] = count
        set IllusoryOrbTable[count].integer[h] = sw

        set caster = null
        set missileDummy = null
    endfunction

endscope
