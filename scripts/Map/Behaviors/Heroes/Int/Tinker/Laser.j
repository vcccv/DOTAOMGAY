scope Laser

    globals
        private constant integer HY_KEY_SCEPTER_BOUNCED = 'A33G'
    endglobals

    private function ScepterBounceFilter takes nothing returns boolean
        return FilterNonMagicImmuneLivingEnemy() and IsHeroUnitId(GetUnitTypeId(GetFilterUnit())) and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit)) and not IsUnitWard(GetFilterUnit()) and LoadInteger(HY, GetHandleId(GetFilterUnit()), HY_KEY_SCEPTER_BOUNCED) != 1
    endfunction

    private function ScepterBounce takes unit caster, unit originTarget returns nothing
        local group g = AllocationGroup(280)
        local unit nextTarget
        local unit current = originTarget
        local unit dummy
        local integer level = GetUnitAbilityLevel(caster, 'A33G')
        loop
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, GetUnitX(current), GetUnitY(current), 550, Condition(function ScepterBounceFilter))
            set nextTarget = GetClosestUnitInGroup(g, GetUnitX(current), GetUnitY(current))
        exitwhen nextTarget == null
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(current), GetUnitY(current), 0)
            call UnitAddAbility(dummy, 'A049')
            call SetUnitAbilityLevel(dummy, 'A049', level)
            call TriggerRegisterUnitEvent(UnitEventMainTrig, dummy, EVENT_UNIT_SPELL_EFFECT)
            call IssueTargetOrderById(dummy, 852585, nextTarget)
            set dummy = null
            call StartTimedUnitFlag(nextTarget, HY_KEY_SCEPTER_BOUNCED, .5)
            set current = nextTarget
            call GroupRemoveUnit(g, nextTarget)
        endloop
        call DeallocateGroup(g)
        set g = null
        set nextTarget = null
        set current = null
    endfunction

    function LaserOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real dur = 2.5 + level * .5
        if not IsHeroUnitId(GetUnitTypeId(target)) then
            set dur = 6.
        endif
        call UnitLaunchesMissileToTarget(caster, target, "war3mapImported\\laser.MDX", 6000, 0., 150, null)
        if not UnitHasSpellShield(target) then
            call EnableAttackEffectByTime(14, dur + 1.)
            // 原样保留原图行为：尽管上方对非英雄将 dur 设为 6.0，此处致盲计时仍固定传入 2.5 + level * .5
            call UnitAddAbilityToTimed(target, 'A3Q0', 1, 2.5 + level * .5, 'B02P')
            call UnitDamageTargetEx(caster, target, 3, level * 80)
            if GetSpellAbilityId() == 'A33G' then
                call StartTimedUnitFlag(target, HY_KEY_SCEPTER_BOUNCED, .5)
                call ScepterBounce(caster, target)
            endif
        endif
        set caster = null
        set target = null
    endfunction

endscope
