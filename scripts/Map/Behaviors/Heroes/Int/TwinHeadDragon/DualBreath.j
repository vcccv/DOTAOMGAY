scope DualBreath

    //***************************************************************************
    //*
    //*  冰火交加
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DUAL_BREATH = GetHeroSKillIndexBySlot(HERO_INDEX_TWIN_HEAD_DRAGON, 1)

        private constant integer BREATH_FIRE_BUFF_ID = 'B06R'
        private constant integer BREATH_FROST_SLOW_BASE_ID = 'A3JI'
        private constant integer BREATH_FROST_BUFF_ID = 'B3J1'
    endglobals

    private function OnBreathFireUpdate takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local TableArray table = tick.GetTable()
        local unit caster = table[tick].unit[1]
        local unit owner = table[tick].unit[2]
        local real damage = table[tick].real[1]

        call UnitDamageTargetEx(caster, owner, 1, damage)
        set tick.data = tick.data + 1

        set caster = null
        set owner = null
    endfunction

    function TwinHeadDragonBreathFireOnBuffRemove takes nothing returns nothing
        local unit owner = MHEvent_GetUnit()
        local integer h = GetHandleId(MHUnit_GetAbility(owner, MHEvent_GetAbility(), false))
        local SimpleTick tick = Table[h]['BUFF']

        call tick.Destroy()
        call Table[h].remove('BUFF')

        set owner = null
    endfunction

    private struct BreathFire extends array
        real level

        static method OnCollide takes Shockwave sw, unit target returns boolean
            local buff burnBuff
            local integer h
            local SimpleTick tick
            local TableArray table

            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call AlarmDamage(sw.owner, target)
                if GetUnitAbilityLevel(target, BREATH_FIRE_BUFF_ID) > 0 then
                    call MHBuff_SetRemain(target, BREATH_FIRE_BUFF_ID, 5.)
                else
                    set burnBuff = MHBuff_Create(target, BREATH_FIRE_BUFF_ID, BUFF_TEMPLATE_BNAB, 5.)
                    set h = GetHandleId(burnBuff)
                    set tick = SimpleTick.Create(0)
                    call tick.Start(0.5, true, function OnBreathFireUpdate)
                    set table = SimpleTick.GetTable()
                    set table[tick].real[1] = thistype(sw).level * 20. * 0.5
                    set table[tick].unit[1] = sw.owner
                    set table[tick].unit[2] = target
                    set Table[h]['BUFF'] = tick
                    set burnBuff = null
                endif
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    private struct BreathFrost extends array
        integer level

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call AlarmDamage(sw.owner, target)
                call UnitAddAbilityToTimed(target, BREATH_FROST_SLOW_BASE_ID - 1 + thistype(sw).level, 1, 5., BREATH_FROST_BUFF_ID)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    private function OnFireDelayExpired takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local TableArray table = SimpleTick.GetTable()
        local real x = table[tick].real['x']
        local real y = table[tick].real['y']
        local real angle = table[tick].real['a']
        local real distance = table[tick].real['d']
        local integer level = table[tick][1]
        local Shockwave sw = Shockwave.Create(table[tick].unit[2], x, y, angle, distance)

        call sw.SetSpeed(1050.)
        set sw.minRadius = 200.
        set sw.maxRadius = 250.
        set sw.model = "Abilities\\Spells\\Other\\BreathOfFire\\BreathOfFireMissile.mdl"
        call sw.FixTimeScale(0.500)
        set BreathFire(sw).level = level
        call BreathFire.Launch(sw)

        call tick.Destroy()
    endfunction

    function DualBreathOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 750. + GetUnitCastRangeBonus(caster)
        local SimpleTick tick = SimpleTick.Create(0)
        local TableArray table

        call RegisterAbilityRemoveMethod(BREATH_FIRE_BUFF_ID, "TwinHeadDragonBreathFireOnBuffRemove")

        if target == null then
            set tx = GetSpellTargetX()
            set ty = GetSpellTargetY()
            set angle = RadianBetweenXY(x, y, tx, ty)
        else
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
            if target == caster then
                set angle = GetUnitFacing(caster) * bj_DEGTORAD
            else
                set angle = RadianBetweenXY(x, y, tx, ty)
            endif
            set target = null
        endif

        set sw = Shockwave.CreateFromUnit(caster, angle, distance)
        call sw.SetSpeed(1050.)
        set sw.minRadius = 200.
        set sw.maxRadius = 250.
        set sw.model = "Abilities\\Spells\\Other\\BreathOfFrost\\BreathOfFrostMissile.mdl"
        call sw.FixTimeScale(0.500)
        set BreathFrost(sw).level = level
        call BreathFrost.Launch(sw)

        call tick.Start(0.3, false, function OnFireDelayExpired)
        set table = SimpleTick.GetTable()
        set table[tick][1] = level
        set table[tick].unit[2] = caster
        set table[tick].real['x'] = x + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_X) * Cos(angle)
        set table[tick].real['y'] = y + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_Y) * Sin(angle)
        set table[tick].real['a'] = angle
        set table[tick].real['d'] = distance

        set caster = null
    endfunction

endscope
