scope QuillSpray

    globals
        private constant integer HY_KEY_CASTER = 0
    endglobals

    private function OnStackExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer ht = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, ht, HY_KEY_CASTER)
        local integer casterH = GetHandleId(caster)
        local integer idx = 0
        local unit victim
        local integer victimH
        loop
            set idx = idx + 1
        exitwhen not HaveSavedHandle(HY, ht, idx)
            set victim = LoadUnitHandle(HY, ht, idx)
            set victimH = GetHandleId(victim)
            if victimH < 1 then
                set victimH = LoadInteger(HY, ht, idx)
                call FlushChildHashtable(HY, victimH)
            else
                call SaveReal(HY, casterH, victimH, RMaxBJ(LoadReal(HY, casterH, victimH) - LoadReal(HY, ht, idx), 0))
            endif
        endloop
        call FlushChildHashtable(HY, ht)
        call DestroyTrigger(trig)
        set victim = null
        set caster = null
        set trig = null
        return false
    endfunction

    // 针刺扫射
    function QuillSprayApply takes unit caster, integer level returns nothing
        local integer casterH = GetHandleId(caster)
        local group g = AllocationGroup(137)
        local trigger trig = CreateTrigger()
        local integer ht = GetHandleId(trig)
        local unit target
        local integer targetH
        local real extraDamage
        local real damage
        local integer addDamage = 28 + 2 * level
        local integer idx = 0
        if not IsUnitType(caster, UNIT_TYPE_HERO) then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
            set casterH = GetHandleId(caster)
        endif
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 625, null)
        set Temp__Player = GetOwningPlayer(caster)
        loop
            set target = FirstOfGroup(g)
        exitwhen target == null
            call GroupRemoveUnit(g, target)
            // 敌对 存活不是建筑不是守卫
            if IsUnitEnemy(target, Temp__Player) and IsAliveNotStrucNotWard(target) then
                set idx = idx + 1
                set targetH = GetHandleId(target)
                set extraDamage = LoadReal(HY, casterH, targetH) // 获取挨打单位被扫射的次数
                set damage = RMinBJ(level * 20 + extraDamage, 400)
                call CommonTextTag("+" + I2S(R2I(damage)), 1, target, .023, 255, 0, 0, 216)
                call SaveReal(HY, ht, idx, addDamage)
                call SaveUnitHandle(HY, ht, idx, target)
                call SaveInteger(HY, ht, idx, targetH)
                call UnitDamageTargetEx(caster, target, 2, damage)
                call SaveReal(HY, casterH, targetH, extraDamage + addDamage)
            endif
        endloop
        set target = null
        call DeallocateGroup(g)
        set g = null

        call SaveUnitHandle(HY, ht, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(trig, 14, false)
        call TriggerAddCondition(trig, Condition(function OnStackExpired))
        set trig = null
    endfunction

    function QuillSprayOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        call QuillSprayApply(caster, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        set caster = null
    endfunction

endscope
