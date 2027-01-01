scope WallOfReplica

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_IS_UPGRADED = 0
        private constant integer HY_KEY_RANGE_TRIG = 255
        private constant integer HY_KEY_SUMMON_TRIG = 256
        private constant integer HY_KEY_CLONED_GROUP = 257
        private constant integer HY_KEY_WALL_NODES = 258
        private constant integer HY_KEY_WALL_DUMMY = 259
        private constant integer HY_KEY_REPLICA_COUNT = 260
        private constant integer HY_KEY_SOURCE_HERO = 261
        private constant integer HY_KEY_REPLICA_UNIT_BASE = 2800
        private constant integer HY_KEY_REPLICA_TRIG_BASE = 2900

        private real pendingReplicaX
        private real pendingReplicaY
        private unit pendingReplicaSource
    endglobals

    private function SpawnReplica takes boolean isUpgraded returns boolean
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit wallDummy = LoadUnitHandle(HY, h, HY_KEY_WALL_DUMMY)
        local unit target = GetTriggerUnit()
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer illusionAbilId = 'A3H3'
        if isUpgraded then
            set illusionAbilId = 'A3H4'
        endif
        call UnitAddAbility(wallDummy, illusionAbilId)
        call SetUnitAbilityLevel(wallDummy, illusionAbilId, level)
        set pendingReplicaX = GetUnitX(target)
        set pendingReplicaY = GetUnitY(target)
        set pendingReplicaSource = target
        call SaveUnitHandle(HY, GetHandleId(wallDummy), '0ILU', target)
        call U1V(wallDummy, 852274, target)
        call UnitDamageTargetEx(wallDummy, target, 1, 150)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\MirrorImage\\MirrorImageCaster.mdl", GetUnitX(target), GetUnitY(target)))
        set wallDummy = null
        set target = null
        return false
    endfunction

    private function OnEnterNormal takes nothing returns boolean
        local group g
        if IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_WALL_DUMMY))) and GetUnitTypeId(GetFilterUnit()) != 'H00J' then
            set g = LoadGroupHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_CLONED_GROUP)
            if IsUnitInGroup(GetFilterUnit(), g) == false then
                call GroupAddUnit(g, GetFilterUnit())
                call SpawnReplica(false)
            endif
        endif
        set g = null
        return false
    endfunction

    private function OnEnterUpgraded takes nothing returns boolean
        local group g
        if IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_WALL_DUMMY))) and GetUnitTypeId(GetFilterUnit()) != 'H00J' then
            set g = LoadGroupHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_CLONED_GROUP)
            if IsUnitInGroup(GetFilterUnit(), g) == false then
                call GroupAddUnit(g, GetFilterUnit())
                call SpawnReplica(true)
            endif
        endif
        set g = null
        return false
    endfunction

    private function OnReplicaDeath takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        call GroupRemoveUnit(LoadGroupHandle(HY, h, HY_KEY_CLONED_GROUP), LoadUnitHandle(HY, h, HY_KEY_SOURCE_HERO))
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\MirrorImage\\MirrorImageCaster.mdl", GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit())))
        call FlushChildHashtable(HY, h)
        call DisableTrigger(trig)
        set trig = null
        return false
    endfunction

    private function OnWallSummon takes nothing returns boolean
        local unit wallDummy = GetSummoningUnit()
        local unit illusion = GetSummonedUnit()
        local integer h = GetHandleId(wallDummy)
        local integer count = LoadInteger(HY, h, HY_KEY_REPLICA_COUNT)
        local trigger trig = CreateTrigger()
        call SetUnitVertexColor(illusion, 255, 255, 255, 100)
        call TriggerRegisterUnitEvent(trig, illusion, EVENT_UNIT_DEATH)
        call TriggerAddCondition(trig, Condition(function OnReplicaDeath))
        call SaveGroupHandle(HY, GetHandleId(trig), HY_KEY_CLONED_GROUP, LoadGroupHandle(HY, h, HY_KEY_CLONED_GROUP))
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_SOURCE_HERO, pendingReplicaSource)
        set count = count + 1
        call SaveInteger(HY, h, HY_KEY_REPLICA_COUNT, count)
        call SaveUnitHandle(HY, h, HY_KEY_REPLICA_UNIT_BASE + count, illusion)
        call SaveTriggerHandle(HY, h, HY_KEY_REPLICA_TRIG_BASE + count, trig)
        call SetUnitX(illusion, pendingReplicaX)
        call SetUnitY(illusion, pendingReplicaY)
        set wallDummy = null
        set illusion = null
        set trig = null
        return false
    endfunction

    private function OnEnumRemoveDummy takes nothing returns nothing
        call RemoveUnit(GetEnumUnit())
    endfunction

    private function OnWallExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local trigger rangeTrig = LoadTriggerHandle(HY, h, HY_KEY_RANGE_TRIG)
        local integer rangeH = GetHandleId(rangeTrig)
        local trigger summonTrig = LoadTriggerHandle(HY, rangeH, HY_KEY_SUMMON_TRIG)
        local group clonedGroup = LoadGroupHandle(HY, rangeH, HY_KEY_CLONED_GROUP)
        local group nodeGroup = LoadGroupHandle(HY, rangeH, HY_KEY_WALL_NODES)
        local unit wallDummy = LoadUnitHandle(HY, rangeH, HY_KEY_WALL_DUMMY)
        local integer wallH = GetHandleId(wallDummy)
        local integer count = LoadInteger(HY, wallH, HY_KEY_REPLICA_COUNT)
        local integer idx
        local unit replica
        call ForGroup(nodeGroup, function OnEnumRemoveDummy)
        set idx = 1
        loop
        exitwhen idx > count
            set replica = LoadUnitHandle(HY, wallH, HY_KEY_REPLICA_UNIT_BASE + idx)
            call FlushChildHashtable(HY, GetHandleId(LoadTriggerHandle(HY, wallH, HY_KEY_REPLICA_TRIG_BASE + idx)))
            call DestroyTrigger(LoadTriggerHandle(HY, wallH, HY_KEY_REPLICA_TRIG_BASE + idx))
            if IsUnitIllusion(replica) then
                call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\MirrorImage\\MirrorImageCaster.mdl", GetUnitX(replica), GetUnitY(replica)))
                call RemoveUnit(replica)
            endif
            set idx = idx + 1
        endloop
        call FlushChildHashtable(HY, h)
        call FlushChildHashtable(HY, rangeH)
        call FlushChildHashtable(HY, wallH)
        call RemoveUnit(wallDummy)
        call DeallocateGroup(clonedGroup)
        call DeallocateGroup(nodeGroup)
        call DestroyTrigger(rangeTrig)
        call DestroyTrigger(summonTrig)
        call DestroyTrigger(trig)
        set trig = null
        set rangeTrig = null
        set summonTrig = null
        set clonedGroup = null
        set nodeGroup = null
        set wallDummy = null
        set replica = null
        return false
    endfunction

    function WallOfReplicaOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real wallFacing = GetUnitFacing(caster) - 45
        local unit wallDummy = CreateUnit(GetOwningPlayer(caster), 'h00O', x, y, wallFacing)
        local unit nodeDummy
        local real nodeX
        local real nodeY
        local integer idx
        local trigger trig = CreateTrigger()
        local group clonedGroup = AllocationGroup(317)
        local integer h = GetHandleId(trig)
        local group nodeGroup = AllocationGroup(318)
        local trigger rangeTrig = trig
        local integer level = GetUnitAbilityLevel(caster, 'A0QK')
        local boolean isUpgraded = false
        if level == 0 then
            set isUpgraded = true
            set level = GetUnitAbilityLevel(caster, 'A21Q')
        endif
        call SetUnitAbilityLevel(wallDummy, 'A0QL', level)
        call PlaySoundAtPosition(snd_WallOfReplica, x, y)
        call SaveGroupHandle(HY, h, HY_KEY_CLONED_GROUP, clonedGroup)
        call SaveGroupHandle(HY, GetHandleId(wallDummy), HY_KEY_CLONED_GROUP, clonedGroup)
        call SaveGroupHandle(HY, h, HY_KEY_WALL_NODES, nodeGroup)
        call SaveUnitHandle(HY, h, HY_KEY_WALL_DUMMY, wallDummy)
        call SaveInteger(HY, GetHandleId(wallDummy), HY_KEY_REPLICA_COUNT, 0)
        set idx = 0
        loop
        exitwhen idx > 39
            set nodeX = x + (500 - 25 * idx) * Cos((wallFacing - 45) * bj_DEGTORAD)
            set nodeY = y + (500 - 25 * idx) * Sin((wallFacing - 45) * bj_DEGTORAD)
            set nodeDummy = CreateUnit(GetOwningPlayer(caster), 'h00P', nodeX, nodeY, wallFacing)
            call GroupAddUnit(nodeGroup, nodeDummy)
            call TriggerRegisterUnitInRange(trig, nodeDummy, 17, null)
            set idx = idx + 1
        endloop
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, isUpgraded)
        if isUpgraded then
            call TriggerAddCondition(trig, Condition(function OnEnterUpgraded))
        else
            call TriggerAddCondition(trig, Condition(function OnEnterNormal))
        endif
        set trig = CreateTrigger()
        call TriggerRegisterUnitEvent(trig, wallDummy, EVENT_UNIT_SUMMON)
        call TriggerAddCondition(trig, Condition(function OnWallSummon))
        call SaveTriggerHandle(HY, h, HY_KEY_SUMMON_TRIG, trig)
        set trig = CreateTrigger()
        call TriggerRegisterTimerEvent(trig, 45, false)
        call TriggerAddCondition(trig, Condition(function OnWallExpired))
        call SaveTriggerHandle(HY, GetHandleId(trig), HY_KEY_RANGE_TRIG, rangeTrig)
        set caster = null
        set nodeDummy = null
        set trig = null
        set rangeTrig = null
        set clonedGroup = null
        set nodeGroup = null
        set wallDummy = null
    endfunction

endscope
