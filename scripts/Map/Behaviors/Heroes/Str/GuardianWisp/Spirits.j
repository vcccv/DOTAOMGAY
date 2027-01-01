scope Spirits

    //***************************************************************************
    //*
    //*  幽魂
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SPIRITS = GetHeroSKillIndexBySlot(HERO_INDEX_GUARDIAN_WISP, 2)
        constant integer SPIRITS_IN_ABILITY_ID = 'A24A'
        constant integer SPIRITS_OUT_ABILITY_ID = 'A24B'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ANGLE = 137
        private constant integer HY_KEY_RADIUS = 138
        private constant integer HY_KEY_SPIRIT_1 = 393
        private constant integer HY_KEY_SPIRIT_2 = 394
        private constant integer HY_KEY_SPIRIT_3 = 395
        private constant integer HY_KEY_SPIRIT_4 = 396
        private constant integer HY_KEY_SPIRIT_5 = 397
        private constant integer HY_KEY_ACTIVE_1 = 511
        private constant integer HY_KEY_ACTIVE_2 = 512
        private constant integer HY_KEY_ACTIVE_3 = 513
        private constant integer HY_KEY_ACTIVE_4 = 514
        private constant integer HY_KEY_ACTIVE_5 = 515
        private constant integer HY_KEY_PULL_IN = 655
        private constant integer HY_KEY_PUSH_OUT = 656
        private constant integer HY_KEY_CONTACT_CD_BASE = 661

        private unit enumCaster
        private real enumExplodeDamage
        private integer enumLevel
        private integer enumSpiritIndex
    endglobals

    private function OnCreepContactEnum takes nothing returns nothing
        local unit target = GetEnumUnit()
        local integer cdKey = HY_KEY_CONTACT_CD_BASE + enumSpiritIndex
        local real nextHitTime = LoadReal(HY, GetHandleId(target), cdKey)
        local real now = GetGameTime()

        if nextHitTime < now then
            call SaveReal(HY, GetHandleId(target), cdKey, (now + 2) * 1.)
            if IsUnitType(target, UNIT_TYPE_STRUCTURE) == false then
                call UnitDamageTargetEx(enumCaster, target, 1, 2 + 6 * enumLevel)
            endif
        endif
        set target = null
    endfunction

    private function OnExplodeEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitType(target, UNIT_TYPE_STRUCTURE) == false then
            call UnitDamageTargetEx(enumCaster, target, 1, enumExplodeDamage)
            if IsUnitMagicImmune(target) == false then
                call CNX(target, 'A437', 3, 1, 'B0DI')
                call GQX(target, 'A437', 'B0DI')
            endif
        endif
        set target = null
    endfunction

    private function ExplodeSpirit takes unit caster, unit spirit returns nothing
        local group g = AllocationGroup(446)
        local real x = GetUnitX(spirit)
        local real y = GetUnitY(spirit)

        set TempUnit = caster
        set enumExplodeDamage = 25 * enumLevel
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, x, y, 300, Condition(function DZX))
        call ForGroup(g, function OnExplodeEnum)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\FreezingBreath\\FreezingBreathMissile.mdl", x, y))
        call KillUnit(spirit)
        call DeallocateGroup(g)
        call UnitApplyTimedLife(CreateUnit(GetOwningPlayer(caster), 'o00Q', x, y, 0), 'BTLF', 2)
        set g = null
    endfunction

    private function UpdateSpirit takes unit caster, unit spirit, integer spiritIndex, real baseAngle, real spinAngle, real sx, real sy, real radius, group g returns nothing
        local real angle = baseAngle + spinAngle
        local real x = CoordinateX50(sx + radius * Cos(angle * bj_DEGTORAD))
        local real y = CoordinateY50(sy + radius * Sin(angle * bj_DEGTORAD))

        call SetUnitX(spirit, x)
        call SetUnitY(spirit, y)
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 95, Condition(function D8X))
        if FirstOfGroup(g) != null then
            call ExplodeSpirit(caster, spirit)
        endif
        call GroupClear(g)

        set enumSpiritIndex = spiritIndex
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, x, y, 175, Condition(function DYX))
        call ForGroup(g, function OnCreepContactEnum)
        call GroupClear(g)
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit spirit1 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_1)
        local unit spirit2 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_2)
        local unit spirit3 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_3)
        local unit spirit4 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_4)
        local unit spirit5 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_5)
        local real radius = LoadReal(HY, h, HY_KEY_RADIUS)
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real deltaAngle
        local integer tick = GetTriggerEvalCount(trig)
        local group g
        local integer aliveCount = 0
        local real orbitPeriod = 2.25
        local real spinAngle
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        if IsUnitDeath(spirit1) == false then
            set aliveCount = aliveCount + 1
        endif
        if IsUnitDeath(spirit2) == false then
            set aliveCount = aliveCount + 1
        endif
        if IsUnitDeath(spirit3) == false then
            set aliveCount = aliveCount + 1
        endif
        if IsUnitDeath(spirit4) == false then
            set aliveCount = aliveCount + 1
        endif
        if IsUnitDeath(spirit5) == false then
            set aliveCount = aliveCount + 1
        endif

        if aliveCount == 5 then
            set orbitPeriod = 2.25
        elseif aliveCount == 4 then
            set orbitPeriod = 2.1
        elseif aliveCount == 3 then
            set orbitPeriod = 1.95
        elseif aliveCount == 2 then
            set orbitPeriod = 1.8
        elseif aliveCount == 1 then
            set orbitPeriod = 1.65
        endif

        set deltaAngle = -1 * 360 * .02 / orbitPeriod
        set spinAngle = LoadReal(HY, h, HY_KEY_ANGLE) + deltaAngle
        call SaveReal(HY, h, HY_KEY_ANGLE, spinAngle * 1.)
        set enumLevel = level
        set enumCaster = caster

        if tick == 50 then
            call ShowUnit(spirit2, true)
            call SaveBoolean(HY, h, HY_KEY_ACTIVE_2, true)
            call UnitAddPermanentAbility(spirit2, 'Aloc')
        endif
        if tick == 100 then
            call ShowUnit(spirit3, true)
            call SaveBoolean(HY, h, HY_KEY_ACTIVE_3, true)
            call UnitAddPermanentAbility(spirit3, 'Aloc')
        endif
        if tick == 150 then
            call ShowUnit(spirit4, true)
            call SaveBoolean(HY, h, HY_KEY_ACTIVE_4, true)
            call UnitAddPermanentAbility(spirit4, 'Aloc')
        endif
        if tick == 200 then
            call ShowUnit(spirit5, true)
            call SaveBoolean(HY, h, HY_KEY_ACTIVE_5, true)
            call UnitAddPermanentAbility(spirit5, 'Aloc')
        endif

        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == SPIRITS_IN_ABILITY_ID then
                if LoadBoolean(HY, h, HY_KEY_PULL_IN) then
                    call SaveBoolean(HY, h, HY_KEY_PULL_IN, false)
                    call SaveBoolean(HY, h, HY_KEY_PUSH_OUT, false)
                else
                    call SaveBoolean(HY, h, HY_KEY_PULL_IN, true)
                    call SaveBoolean(HY, h, HY_KEY_PUSH_OUT, false)
                endif
            elseif GetSpellAbilityId() == SPIRITS_OUT_ABILITY_ID then
                if LoadBoolean(HY, h, HY_KEY_PUSH_OUT) then
                    call SaveBoolean(HY, h, HY_KEY_PULL_IN, false)
                    call SaveBoolean(HY, h, HY_KEY_PUSH_OUT, false)
                else
                    call SaveBoolean(HY, h, HY_KEY_PULL_IN, false)
                    call SaveBoolean(HY, h, HY_KEY_PUSH_OUT, true)
                endif
            endif
        endif

        if LoadBoolean(HY, h, HY_KEY_PULL_IN) then
            set radius = RMaxBJ(radius - 5, 100)
            call SaveReal(HY, h, HY_KEY_RADIUS, radius * 1.)
        elseif LoadBoolean(HY, h, HY_KEY_PUSH_OUT) then
            set radius = RMinBJ(radius + 5, 875)
            call SaveReal(HY, h, HY_KEY_RADIUS, radius * 1.)
        endif

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or tick == 950 or (IsUnitDeath(spirit1) and IsUnitDeath(spirit2) and IsUnitDeath(spirit3) and IsUnitDeath(spirit4) and IsUnitDeath(spirit5)) or (tick > 1 and GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A1T8') then
            if GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT then
                call UnitRemoveAbility(caster, SPIRITS_IN_ABILITY_ID)
                call UnitRemoveAbility(caster, SPIRITS_OUT_ABILITY_ID)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            if IsUnitDeath(spirit1) == false then
                call ExplodeSpirit(caster, spirit1)
            endif
            if IsUnitDeath(spirit2) == false then
                call ExplodeSpirit(caster, spirit2)
            endif
            if IsUnitDeath(spirit3) == false then
                call ExplodeSpirit(caster, spirit3)
            endif
            if IsUnitDeath(spirit4) == false then
                call ExplodeSpirit(caster, spirit4)
            endif
            if IsUnitDeath(spirit5) == false then
                call ExplodeSpirit(caster, spirit5)
            endif
        else
            set g = AllocationGroup(447)
            if IsUnitDeath(spirit1) == false and LoadBoolean(HY, h, HY_KEY_ACTIVE_1) then
                call UpdateSpirit(caster, spirit1, 1, 360 * 5 / 5., spinAngle, sx, sy, radius, g)
            endif
            if IsUnitDeath(spirit2) == false and LoadBoolean(HY, h, HY_KEY_ACTIVE_2) then
                call UpdateSpirit(caster, spirit2, 2, 360 * 4 / 5., spinAngle, sx, sy, radius, g)
            endif
            if IsUnitDeath(spirit3) == false and LoadBoolean(HY, h, HY_KEY_ACTIVE_3) then
                call UpdateSpirit(caster, spirit3, 3, 360 * 3 / 5., spinAngle, sx, sy, radius, g)
            endif
            if IsUnitDeath(spirit4) == false and LoadBoolean(HY, h, HY_KEY_ACTIVE_4) then
                call UpdateSpirit(caster, spirit4, 4, 360 * 2 / 5., spinAngle, sx, sy, radius, g)
            endif
            if IsUnitDeath(spirit5) == false and LoadBoolean(HY, h, HY_KEY_ACTIVE_5) then
                call UpdateSpirit(caster, spirit5, 5, 360 * 1 / 5., spinAngle, sx, sy, radius, g)
            endif
            call DeallocateGroup(g)
        endif

        set trig = null
        set caster = null
        set spirit1 = null
        set spirit2 = null
        set spirit3 = null
        set spirit4 = null
        set spirit5 = null
        set g = null
        return false
    endfunction

    function SpiritsOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit spirit1
        local unit spirit2
        local unit spirit3
        local unit spirit4
        local unit spirit5
        local real x
        local real y

        set x = GetUnitX(caster) + 250 * Cos(bj_DEGTORAD * 360 * 5 / 5. * -1.)
        set y = GetUnitY(caster) + 250 * Sin(bj_DEGTORAD * 360 * 5 / 5. * -1.)
        set spirit1 = CreateUnit(GetOwningPlayer(caster), 'h0CJ', x, y, 360 * 5 / 5. * -1.)
        call UnitAddPermanentAbility(spirit1, 'Aloc')

        set x = GetUnitX(caster) + 250 * Cos(bj_DEGTORAD * 360 * 4 / 5. * -1.)
        set y = GetUnitY(caster) + 250 * Sin(bj_DEGTORAD * 360 * 4 / 5. * -1.)
        set spirit2 = CreateUnit(GetOwningPlayer(caster), 'h0CJ', x, y, 360 * 4 / 5. * -1.)
        call ShowUnit(spirit2, false)
        call SetUnitInvulnerable(spirit2, true)

        set x = GetUnitX(caster) + 250 * Cos(bj_DEGTORAD * 360 * 3 / 5. * -1.)
        set y = GetUnitY(caster) + 250 * Sin(bj_DEGTORAD * 360 * 3 / 5. * -1.)
        set spirit3 = CreateUnit(GetOwningPlayer(caster), 'h0CJ', x, y, 360 * 3 / 5. * -1.)
        call ShowUnit(spirit3, false)
        call SetUnitInvulnerable(spirit3, true)

        set x = GetUnitX(caster) + 250 * Cos(bj_DEGTORAD * 360 * 2 / 5. * -1.)
        set y = GetUnitY(caster) + 250 * Sin(bj_DEGTORAD * 360 * 2 / 5. * -1.)
        set spirit4 = CreateUnit(GetOwningPlayer(caster), 'h0CJ', x, y, 360 * 2 / 5. * -1.)
        call ShowUnit(spirit4, false)
        call SetUnitInvulnerable(spirit4, true)

        set x = GetUnitX(caster) + 250 * Cos(bj_DEGTORAD * 360 * 1 / 5. * -1.)
        set y = GetUnitY(caster) + 250 * Sin(bj_DEGTORAD * 360 * 1 / 5. * -1.)
        set spirit5 = CreateUnit(GetOwningPlayer(caster), 'h0CJ', x, y, 360 * 1 / 5. * -1.)
        call ShowUnit(spirit5, false)
        call SetUnitInvulnerable(spirit5, true)

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_1, spirit1)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_2, spirit2)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_3, spirit3)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_4, spirit4)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_5, spirit5)
        call SaveBoolean(HY, h, HY_KEY_ACTIVE_1, true)
        call SaveBoolean(HY, h, HY_KEY_ACTIVE_2, false)
        call SaveBoolean(HY, h, HY_KEY_ACTIVE_3, false)
        call SaveBoolean(HY, h, HY_KEY_ACTIVE_4, false)
        call SaveBoolean(HY, h, HY_KEY_ACTIVE_5, false)
        call SaveBoolean(HY, h, HY_KEY_PULL_IN, false)
        call SaveBoolean(HY, h, HY_KEY_PUSH_OUT, false)
        call SaveReal(HY, h, HY_KEY_RADIUS, 150 * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A1T8'))

        call UnitAddPermanentAbility(caster, SPIRITS_OUT_ABILITY_ID)
        call UnitAddPermanentAbility(caster, SPIRITS_IN_ABILITY_ID)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnUpdate))

        set caster = null
        set trig = null
        set spirit1 = null
        set spirit2 = null
        set spirit3 = null
        set spirit4 = null
        set spirit5 = null
    endfunction

endscope
