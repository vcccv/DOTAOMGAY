scope BristlebackPassive

    globals
        private constant integer HY_KEY_ACCUM_DAMAGE = 278
    endglobals

    private function TriggerAutoQuillSpray takes unit owner returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(owner), 'e00E', GetUnitX(owner), GetUnitY(owner), 0)
        local integer level = GetUnitAbilityLevel(owner, 'A0GP')
        call UnitAddPermanentAbility(dummy, 'A0GP')
        call IssueImmediateOrderById(dummy, 852526)
        // 马甲只是为了释放特效 真正的伤害和操作还得看英雄
        if level <= 0 then
            set level = 4
        endif
        call QuillSprayApply(owner, level)
        set dummy = null
    endfunction

    private function AccumulateDamage takes unit owner, real netDamage returns nothing
        local integer h = GetHandleId(owner)
        local real accum = LoadReal(HY, h, HY_KEY_ACCUM_DAMAGE) + netDamage
        if accum > 230 then
            call SaveReal(HY, h, HY_KEY_ACCUM_DAMAGE, 0)
            call TriggerAutoQuillSpray(owner)
        else
            call SaveReal(HY, h, HY_KEY_ACCUM_DAMAGE, accum)
        endif
    endfunction

    private function OnDamaged takes nothing returns boolean
        local unit owner = GetTriggerUnit()
        local unit attacker = GetEventDamageSource()
        local real incomingAngle = AngleBetweenUnit(attacker, owner)
        local real facing = GetUnitFacing(owner)
        local real angleDiff
        local real damage = GetEventDamage()
        local real reduced
        local real absDiff
        // life > .405  更改至  UnitAlive(owner) 更合理的安全性检查
        if (damage > 5) and UnitAlive(owner) and FK and not IsUnitBroken(owner) then
            if ((facing - incomingAngle) < (-180.)) then
                set angleDiff = facing - incomingAngle + 360
            else
                if ((facing - incomingAngle) > 180.) then
                    set angleDiff = facing - incomingAngle - 360
                else
                    set angleDiff = facing - incomingAngle
                endif
            endif
            set absDiff = RAbsBJ(angleDiff)
            if absDiff <= 70 then
                set reduced = (GetUnitAbilityLevel(owner, 'A0M3') * .06 + .06) * damage
                call AccumulateDamage(owner, damage - reduced)
                call SetUnitToReduceDamage(owner, reduced)
            elseif absDiff <= 110 then
                set reduced = (GetUnitAbilityLevel(owner, 'A0M3') * .02 + .06) * damage
                call SetUnitToReduceDamage(owner, reduced)
            endif
        endif
        set owner = null
        set attacker = null
        return false
    endfunction

    function BristlebackOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterUnitEvent(trig, GetTriggerUnit(), EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnDamaged))
        set trig = null
    endfunction

endscope
