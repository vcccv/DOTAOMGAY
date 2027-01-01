
scope DeafeningBlast

    globals
        constant integer SKILL_INDEX_DEAFENING_BLAST = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_WEX, 4)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_SPEED = 193
    endglobals

    function InvokerOnAddDeafeningBlastBuff takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitIncDisableAttackCount(owner)
        set owner = null
    endfunction

    function InvokerOnRemoveDeafeningBlastBuff takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitDecDisableAttackCount(owner)
        set owner = null
    endfunction

    private function OnKnockbackTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real speed = LoadReal(HY, h, HY_KEY_SPEED)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer maxTicks = level * 40 / 3
        local real x
        local real y
        local integer count = GetTriggerEvalCount(trig)
        if count > maxTicks / 3 then
            call SaveReal(HY, h, HY_KEY_SPEED, (speed * .98) * 1.)
        endif
        if count > maxTicks or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set x = CoordinateX50(GetUnitX(target) + speed * Cos(angle))
            set y = CoordinateY50(GetUnitY(target) + speed * Sin(angle))
            call KillTreeByCircle(x, y, 150)
            call SetUnitX(target, MHUnit_ModifyPositionX(target, x, y))
            call SetUnitY(target, MHUnit_ModifyPositionY(target, x, y))
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    // 超震声波击退位移
    private function ApplyKnockback takes unit caster, unit target, real angle, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_SPEED, 6 * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnKnockbackTick))
        set trig = null
    endfunction

    private struct UpgradeDeafeningBlast

        static TableArray table = 0
        integer remaining

        static method Create takes nothing returns thistype
            if thistype.table == 0 then
                set thistype.table = TableArray[JASS_MAX_ARRAY_SIZE]
            endif
            return thistype.allocate()
        endmethod

        method Destroy takes nothing returns nothing
            call this.deallocate()
        endmethod

    endstruct

    private struct DeafeningBlastWave extends array

        UpgradeDeafeningBlast instance
        real damage
        integer level

        static method OnRemove takes Shockwave sw returns nothing
            local UpgradeDeafeningBlast shared = thistype(sw).instance
            if shared != 0 then
                set thistype(sw).instance = 0
                set shared.remaining = shared.remaining - 1
                // 各方向结束顺序不定，所有声波退出后再释放共用的命中记录。
                if shared.remaining == 0 then
                    call UpgradeDeafeningBlast.table[shared].flush()
                    call shared.Destroy()
                endif
            endif
        endmethod

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                if thistype(sw).instance != 0 then
                    if UpgradeDeafeningBlast.table[thistype(sw).instance].handle.has(GetHandleId(target)) then
                        return false
                    endif
                    set UpgradeDeafeningBlast.table[thistype(sw).instance].unit[GetHandleId(target)] = target
                endif
                call UnitAddBuffByPolarity(sw.owner, target, 'B033', thistype(sw).level, 1 + thistype(sw).level * 0.5, false, BUFF_LEVEL3)
                call ApplyKnockback(sw.owner, target, RadianBetweenXY(sw.x, sw.y, GetUnitX(target), GetUnitY(target)), thistype(sw).level)
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
            endif
            return false
        endmethod

        implement ShockwaveStruct

    endstruct

    // 超震声波
    function DeafeningBlastOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 1000. + GetUnitCastRangeBonus(caster)
        local real damage = 20. + 60. * level
        local boolean isUpgraded = GetSpellAbilityId() == 'A3K5'
        local integer i
        local integer max
        local UpgradeDeafeningBlast instance

        call RegisterAbilityAddMethod('B033', "InvokerOnAddDeafeningBlastBuff")
        call RegisterAbilityRemoveMethod('B033', "InvokerOnRemoveDeafeningBlastBuff")

        if x == tx and y == ty then
            set angle = GetUnitFacing(caster) * bj_DEGTORAD
        else
            set angle = RadianBetweenXY(x, y, tx, ty)
        endif

        if not isUpgraded then
            set sw = Shockwave.CreateFromUnit(caster, angle, distance)
            call sw.SetSpeed(1100.)
            call sw.SetModelScale(4.)
            set DeafeningBlastWave(sw).instance = 0
            set sw.minRadius = 175.
            set sw.maxRadius = 225.
            set sw.height = 200.
            set sw.model = "Abilities\\Spells\\Items\\WandOfNeutralization\\NeutralizationMissile.mdl"
            set DeafeningBlastWave(sw).damage = damage
            set DeafeningBlastWave(sw).level = level
            call DeafeningBlastWave.Launch(sw)
        else
            set instance = UpgradeDeafeningBlast.Create()
            set i = 0
            set max = 12
            set instance.remaining = max
            loop
                set sw = Shockwave.CreateFromUnit(caster, angle + 30. * bj_DEGTORAD * i, distance)
                call sw.SetSpeed(1100.)
                call sw.SetModelScale(4.)
                set DeafeningBlastWave(sw).instance = instance
                set sw.minRadius = 175.
                set sw.maxRadius = 225.
                set sw.height = 200.
                set sw.model = "Abilities\\Spells\\Items\\WandOfNeutralization\\NeutralizationMissile.mdl"
                set DeafeningBlastWave(sw).damage = damage
                set DeafeningBlastWave(sw).level = level
                call DeafeningBlastWave.Launch(sw)

                set i = i + 1
            exitwhen i == max
            endloop
        endif

        set caster = null
    endfunction

endscope
