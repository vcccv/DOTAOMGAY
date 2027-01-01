
library UnitLimitation requires Base, UnitModel, MemoryUtils

    globals
        private constant key UNIT_CANT_SELECT_COUNT
    endglobals
    function UnitIncCantSelectCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_CANT_SELECT_COUNT] + 1
        set Table[h][UNIT_CANT_SELECT_COUNT] = count
        if count == 1 then
            call MHUnit_Flag1Operator(whichUnit, FLAG_OPERATOR_REMOVE, UNIT_FLAG1_CANSELECT)
        endif
    endfunction
    function UnitDecCantSelectCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_CANT_SELECT_COUNT] - 1
        set Table[h][UNIT_CANT_SELECT_COUNT] = count
        if count == 0 then
            call MHUnit_Flag1Operator(whichUnit, FLAG_OPERATOR_ADD, UNIT_FLAG1_CANSELECT)
        endif
    endfunction

    globals
        private constant key UNIT_HIDEEX_COUNT
    endglobals
    function UnitIncHideExCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_HIDEEX_COUNT] + 1
        set Table[h][UNIT_HIDEEX_COUNT] = count
        if count == 1 then
            //call UnitDodgeMissile(whichUnit)
            call UnitAdd0x60Flag(whichUnit, 0x20)
            call MHUnit_Flag1Operator(whichUnit, FLAG_OPERATOR_ADD, UNIT_FLAG1_HIDE)
        endif
    endfunction
    function UnitDecHideExCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_HIDEEX_COUNT] - 1
        set Table[h][UNIT_HIDEEX_COUNT] = count
        if count == 0 then
            call UnitRemove0x60Flag(whichUnit, 0x20)
            call MHUnit_Flag1Operator(whichUnit, FLAG_OPERATOR_REMOVE, UNIT_FLAG1_HIDE)
        endif
    endfunction

    globals
        private constant key UNIT_HIDE_BY_COLOR_COUNT
    endglobals
    function UnitIncHideByColorCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_HIDE_BY_COLOR_COUNT] + 1
        set Table[h][UNIT_HIDE_BY_COLOR_COUNT] = count
        if count == 1 then
            call SetUnitVertexColorEx(whichUnit, -1, -1, -1, 0)
        endif
    endfunction
    function UnitDecHideByColorCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_HIDE_BY_COLOR_COUNT] - 1
        set Table[h][UNIT_HIDE_BY_COLOR_COUNT] = count
        if count == 0 then
            call SetUnitVertexColorEx(whichUnit, -1, -1, -1, 255)
        endif
    endfunction

    globals
        private constant key UNIT_INVULNERABLE_COUNT
    endglobals
    function UnitIncInvulnerableCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_INVULNERABLE_COUNT] + 1
        set Table[h][UNIT_INVULNERABLE_COUNT] = count
        if count == 1 then
            call SetUnitInvulnerable(whichUnit, true)
            call UnitMakeAbilityPermanent(whichUnit, true, 'Avul')
        endif
    endfunction
    function UnitDecInvulnerableCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_INVULNERABLE_COUNT] - 1
        set Table[h][UNIT_INVULNERABLE_COUNT] = count
        if count == 0 then
            call SetUnitInvulnerable(whichUnit, false)
        endif
    endfunction

    globals
        private constant key UNIT_PHASED_MOVEMENT_COUNT
    endglobals
    function UnitEnablePhasedMovement takes unit whichUnit returns nothing
        local integer id    = GetUnitTypeId(whichUnit)
        if IsUnitType(whichUnit, UNIT_TYPE_FLYING) then
            call MHUnit_SetCollisionType(whichUnit, UNIT_COLLISION_TYPE_AIR, UNIT_COLLISION_TYPE_BUILDING)
        else
            call MHUnit_SetCollisionType(whichUnit, UNIT_COLLISION_TYPE_HARVESTER, UNIT_COLLISION_TYPE_BUILDING)
        endif
    endfunction
    function UnitDisablePhasedMovement takes unit whichUnit returns nothing
        local integer id    = GetUnitTypeId(whichUnit)
        call MHUnit_SetCollisionType(whichUnit, MHUnit_GetDefDataInt(id, UNIT_DEF_DATA_COLLISION_TYPE_TO_OTHER), MHUnit_GetDefDataInt(id, UNIT_DEF_DATA_COLLISION_TYPE_FROM_OTHER))
    endfunction
    function UnitIncPhasedMovementCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_PHASED_MOVEMENT_COUNT] + 1
        set Table[h][UNIT_PHASED_MOVEMENT_COUNT] = count
        if count == 1 then
            call UnitEnablePhasedMovement(whichUnit)
        endif
    endfunction
    function UnitDecPhasedMovementCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_PHASED_MOVEMENT_COUNT] - 1
        set Table[h][UNIT_PHASED_MOVEMENT_COUNT] = count
        if count == 0 then
            call UnitDisablePhasedMovement(whichUnit)
        endif
    endfunction
    function IsUnitPhasedMovenent takes unit whichUnit returns boolean
        return Table[GetHandleId(whichUnit)][UNIT_PHASED_MOVEMENT_COUNT] > 0
    endfunction

    globals
        private constant key UNIT_NOPATHING_COUNT
    endglobals
    function UnitEnableNoPathing takes unit whichUnit returns nothing
        call SetUnitPathing(whichUnit, false)
        call MHUnit_SetPathType(whichUnit, UNIT_PATH_TYPE_FLY)
    endfunction
    function UnitDisableNoPathing takes unit whichUnit returns nothing
        call SetUnitPathing(whichUnit, true)
        if IsUnitType(whichUnit, UNIT_TYPE_FLYING) then
            call MHUnit_SetPathType(whichUnit, UNIT_PATH_TYPE_FLY)
        else
            call MHUnit_SetPathType(whichUnit, UNIT_PATH_TYPE_FOOT)
        endif
    endfunction
    function UnitIncNoPathingCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_NOPATHING_COUNT] + 1
        set Table[h][UNIT_NOPATHING_COUNT] = count
        if count == 1 then
            call UnitIncPhasedMovementCount(whichUnit)
            call UnitEnableNoPathing(whichUnit)
        endif
    endfunction
    function UnitDecNoPathingCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_NOPATHING_COUNT] - 1
        set Table[h][UNIT_NOPATHING_COUNT] = count
        if count == 0 then
            call UnitDecPhasedMovementCount(whichUnit)
            call UnitDisableNoPathing(whichUnit)
        endif
    endfunction
    function IsUnitNoPathing takes unit whichUnit returns boolean
        return Table[GetHandleId(whichUnit)][UNIT_NOPATHING_COUNT] > 0
    endfunction

    globals
        private constant key UNIT_DISABLE_ATTACK_COUNT
    endglobals
    function UnitIncDisableAttackCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_DISABLE_ATTACK_COUNT] + 1
        set Table[h][UNIT_DISABLE_ATTACK_COUNT] = count
        if count == 1 then
            call MHAbility_Disable(whichUnit, 'Aatk', true, false)
        endif
    endfunction
    function UnitDecDisableAttackCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_DISABLE_ATTACK_COUNT] - 1
        set Table[h][UNIT_DISABLE_ATTACK_COUNT] = count
        if count == 0 then
            call MHAbility_Disable(whichUnit, 'Aatk', false, false)
        endif
    endfunction

    globals
        private constant key UNIT_PAUSE_COUNT
    endglobals
  
    function UnitIncStunCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_PAUSE_COUNT] + 1
        set Table[h][UNIT_PAUSE_COUNT] = count
        if count == 1 then
            call MHUnit_Stun(whichUnit, true)
        endif
    endfunction
    function UnitDecStunCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_PAUSE_COUNT] - 1
        set Table[h][UNIT_PAUSE_COUNT] = count
        if count == 0 then
            call MHUnit_Stun(whichUnit, false)
        endif
    endfunction  
    private function OnAddStunCountSafeEnd takes nothing returns nothing
        local SimpleTick tick      = SimpleTick.GetExpired()
        local unit       whichUnit = SimpleTick.GetTable()[tick].unit['U']
        call UnitIncStunCount(whichUnit)
        call tick.Destroy()
        set whichUnit = null
    endfunction
    function UnitIncStunCountSafe takes unit whichUnit returns nothing
        local SimpleTick tick
        if GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT or GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            set tick = SimpleTick.Create(0)
            set SimpleTick.GetTable()[tick].unit['U'] = whichUnit
            call tick.Start(0., false, function OnAddStunCountSafeEnd)
        else
            call UnitIncStunCount(whichUnit)
        endif
    endfunction

    // 沉默
    globals
        private constant key UNIT_SILENCE_COUNT
    endglobals
    function UnitIncSilenceCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_SILENCE_COUNT] + 1
        set Table[h][UNIT_SILENCE_COUNT] = count
        if count == 1 then
            call MHUnit_Silence(whichUnit, true)
        endif
    endfunction
    function UnitDecSilenceCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_SILENCE_COUNT] - 1
        set Table[h][UNIT_SILENCE_COUNT] = count
        if count == 0 then
            call MHUnit_Silence(whichUnit, false)
        endif
    endfunction

    // 缠绕
    globals
        private constant key UNIT_ROOT_COUNT
    endglobals
    function UnitIncRootCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h].integer[UNIT_ROOT_COUNT] + 1
        set Table[h].integer[UNIT_ROOT_COUNT] = count
        if count == 1 then
            call MHUnit_DisableMove(whichUnit, true)
        endif
    endfunction
    function UnitDecRootCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h].integer[UNIT_ROOT_COUNT] - 1
        set Table[h].integer[UNIT_ROOT_COUNT] = count
        if count == 0 then
            call MHUnit_DisableMove(whichUnit, false)
        endif
    endfunction
    function IsUnitRooted takes unit whichUnit returns boolean
        return Table[GetHandleId(whichUnit)].integer[UNIT_ROOT_COUNT] > 0 or IsUnitType(whichUnit, UNIT_TYPE_SNARED)
    endfunction
    
    globals
        
        constant integer WAND_OF_SHADOW_SIGHT_ABILITY_ID = 'Ashs'
        constant integer FAERIE_FIRE_ABILITY_ID          = 'Afae'

        constant integer DUST_OF_APPEARANCE_BUFF_ID   = 'Bdet'

        constant integer WAND_OF_SHADOW_SIGHT_BUFF_ID = 'Bshs'
        constant integer FAERIE_FIRE_BUFF_ID          = 'Bfae'

        constant integer ROOTS_BUFF_ID                = 'BEer'
        constant integer ENSNARE_BUFF_FLY_BUFF_ID     = 'Bena'
        constant integer ENSNARE_BUFF_GROUND_BUFF_ID  = 'Beng' 
        
        constant key ROOT_BUFF_KEY
    endglobals
    
    function IsTrueImmunityBuffBaseId takes integer buffBaseId returns boolean
        return buffBaseId == DUST_OF_APPEARANCE_BUFF_ID or buffBaseId == FAERIE_FIRE_BUFF_ID /*
        */ or buffBaseId == WAND_OF_SHADOW_SIGHT_BUFF_ID or buffBaseId == ROOTS_BUFF_ID /*
        */ or buffBaseId == ENSNARE_BUFF_FLY_BUFF_ID or buffBaseId == ENSNARE_BUFF_GROUND_BUFF_ID
    endfunction

    // 精灵火同理
    // + 0xCC = 来源玩家id
    // + 0xD0 = 侦察类型
    // 记账守恒键：记录本系统对每个 Buff 实例实际扣除的视野/反隐信息，避免重复扣除或换人刷新时计数错位
    globals
        private constant key TRUESIGHT_SAVED_FLAG
        private constant key TRUESIGHT_SAVED_PLAYER_ID
        private constant key TRUESIGHT_SAVED_SHARE_TYPE
        private constant key TRUESIGHT_SAVED_UNSHARED_VIS
    endglobals

    private function BuffHasSharedVisionEx takes integer baseId returns boolean
        return baseId == FAERIE_FIRE_BUFF_ID or baseId == WAND_OF_SHADOW_SIGHT_BUFF_ID or baseId == ENSNARE_BUFF_FLY_BUFF_ID or baseId == ENSNARE_BUFF_GROUND_BUFF_ID
    endfunction

    function TruesightImmunityOnAddBuff takes unit whichUnit, ability whichAbility returns nothing
        local integer bh
        local integer baseId
        local integer pBuff
        local integer playerId
        local integer shareVisionType
        local boolean hasVisEx

        if whichUnit == null or whichAbility == null then
            return
        endif

        set bh = GetHandleId(whichAbility)
        if Table[bh].boolean[TRUESIGHT_SAVED_FLAG] then
            return
        endif

        set baseId = MHTool_GetHandleType(whichAbility)
        set pBuff  = ConvertHandle(whichAbility)
        if pBuff != 0 then
            if baseId == ROOTS_BUFF_ID then
                set playerId        = ReadRealMemory(pBuff + 0x104)
                set shareVisionType = -1
            else
                set playerId        = ReadRealMemory(pBuff + 0xCC)
                set shareVisionType = ReadRealMemory(pBuff + 0xD0)
            endif

            if playerId < 0 or playerId > 15 then
                return
            endif

            set hasVisEx = BuffHasSharedVisionEx(baseId)
            if hasVisEx then
                call UnitUnShareVisionEx(whichUnit, Player(playerId))
            endif
            call UnitUnShareInvisVision(whichUnit, Player(playerId), shareVisionType)

            set Table[bh].boolean[TRUESIGHT_SAVED_FLAG]       = true
            set Table[bh].integer[TRUESIGHT_SAVED_PLAYER_ID]  = playerId
            set Table[bh].integer[TRUESIGHT_SAVED_SHARE_TYPE] = shareVisionType
            set Table[bh].boolean[TRUESIGHT_SAVED_UNSHARED_VIS] = hasVisEx
        endif
    endfunction

    function TruesightImmunityOnRemoveBuff takes unit whichUnit, ability whichAbility returns nothing
        local integer bh
        local integer baseId
        local integer pBuff
        local integer curPlayerId
        local integer savedPlayerId
        local integer savedShareType
        local boolean savedUnsharedVis

        if whichUnit == null or whichAbility == null then
            return
        endif

        set bh = GetHandleId(whichAbility)
        if not Table[bh].boolean[TRUESIGHT_SAVED_FLAG] then
            return
        endif

        set savedPlayerId    = Table[bh].integer[TRUESIGHT_SAVED_PLAYER_ID]
        set savedShareType   = Table[bh].integer[TRUESIGHT_SAVED_SHARE_TYPE]
        set savedUnsharedVis = Table[bh].boolean[TRUESIGHT_SAVED_UNSHARED_VIS]

        call Table[bh].boolean.remove(TRUESIGHT_SAVED_FLAG)
        call Table[bh].integer.remove(TRUESIGHT_SAVED_PLAYER_ID)
        call Table[bh].integer.remove(TRUESIGHT_SAVED_SHARE_TYPE)
        call Table[bh].boolean.remove(TRUESIGHT_SAVED_UNSHARED_VIS)

        if savedPlayerId < 0 or savedPlayerId > 15 then
            return
        endif

        set baseId = MHTool_GetHandleType(whichAbility)
        set pBuff  = ConvertHandle(whichAbility)
        set curPlayerId = savedPlayerId
        if pBuff != 0 then
            if baseId == ROOTS_BUFF_ID then
                set curPlayerId = ReadRealMemory(pBuff + 0x104)
            else
                set curPlayerId = ReadRealMemory(pBuff + 0xCC)
            endif
        endif

        if curPlayerId == savedPlayerId then
            if savedUnsharedVis then
                call UnitShareVisionEx(whichUnit, Player(savedPlayerId))
            endif
            call UnitShareInvisVision(whichUnit, Player(savedPlayerId), savedShareType)
        else
            // 免反隐期间该 Buff 被另一名玩家刷新：
            // 1) CDetectedData(0x65A9C0) 引擎已有 <1 保护，旧玩家计数仍为 0，不可补加（否则旧玩家永久泄露反隐）
            // 2) CSharedVisionData(0x65AAE0) 引擎无下溢保护，若旧玩家计数已被引擎减至 <0，则补回 +1 修复下溢
            if savedUnsharedVis and GetUnitSharedVisionCount(whichUnit, savedPlayerId) < 0 then
                call UnitShareVisionEx(whichUnit, Player(savedPlayerId))
            endif
        endif
    endfunction

    function EnableTruesightImmunityEnumUnitAbility takes nothing returns nothing
        local ability enumAbility = MHUnit_GetEnumAbility()
        local unit    enumUnit    = MHUnit_GetEnumUnit()
        local integer baseId      = MHTool_GetHandleType(enumAbility)
        local integer bh          = GetHandleId(enumAbility)
        local player  ownerPlayer
        local integer ownerPid
        
        if IsTrueImmunityBuffBaseId(baseId) then
            call TruesightImmunityOnAddBuff(enumUnit, enumAbility)
        elseif Table[bh].boolean[ROOT_BUFF_KEY] and not Table[bh].boolean[TRUESIGHT_SAVED_FLAG] then
            // 对于自定义缠绕Buff也同样操作并记账
            set ownerPlayer = GetOwningPlayer(Table[bh].unit[BUFF_SOURCE_KEY])
            if ownerPlayer != null then
                set ownerPid = GetPlayerId(ownerPlayer)
                if ownerPid >= 0 and ownerPid <= 15 then
                    call UnitUnShareInvisVision(enumUnit, ownerPlayer, -1)
                    set Table[bh].boolean[TRUESIGHT_SAVED_FLAG]      = true
                    set Table[bh].integer[TRUESIGHT_SAVED_PLAYER_ID] = ownerPid
                endif
            endif
        endif
        set ownerPlayer = null
        set enumUnit    = null
        set enumAbility = null
    endfunction

    function DisableTruesightImmunityEnumUnitAbility takes nothing returns nothing
        local ability enumAbility = MHUnit_GetEnumAbility()
        local unit    enumUnit    = MHUnit_GetEnumUnit()
        local integer baseId      = MHTool_GetHandleType(enumAbility)
        local integer bh          = GetHandleId(enumAbility)
        local player  ownerPlayer
        local integer savedPid
        
        if IsTrueImmunityBuffBaseId(baseId) then
            call TruesightImmunityOnRemoveBuff(enumUnit, enumAbility)
        elseif Table[bh].boolean[ROOT_BUFF_KEY] then
            // 对于自定义缠绕Buff：若此前记过账按原玩家归还；若是在免反隐期间新挂上的（如神谕 Q），此时才补回视野
            if Table[bh].boolean[TRUESIGHT_SAVED_FLAG] then
                set savedPid = Table[bh].integer[TRUESIGHT_SAVED_PLAYER_ID]
                call Table[bh].boolean.remove(TRUESIGHT_SAVED_FLAG)
                call Table[bh].integer.remove(TRUESIGHT_SAVED_PLAYER_ID)
                if savedPid >= 0 and savedPid <= 15 then
                    call UnitShareInvisVision(enumUnit, Player(savedPid), -1)
                endif
            else
                set ownerPlayer = GetOwningPlayer(Table[bh].unit[BUFF_SOURCE_KEY])
                if ownerPlayer != null then
                    call UnitShareInvisVision(enumUnit, ownerPlayer, -1)
                endif
            endif
        endif
        set ownerPlayer = null
        set enumUnit    = null
        set enumAbility = null
    endfunction
    globals
        private constant key UNIT_TRUESIGHT_IMMUNITY_COUNT
    endglobals
    function UnitIncTruesightImmunityCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_TRUESIGHT_IMMUNITY_COUNT] + 1
        set Table[h][UNIT_TRUESIGHT_IMMUNITY_COUNT] = count
        if count == 1 then
            call UnitEnableTruesightImmunity(whichUnit)
            call MHUnit_EnumAbility(whichUnit, function EnableTruesightImmunityEnumUnitAbility)
        endif
    endfunction
    function UnitDecTruesightImmunityCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_TRUESIGHT_IMMUNITY_COUNT]
        if count <= 0 then
            set Table[h][UNIT_TRUESIGHT_IMMUNITY_COUNT] = 0
            return
        endif
        set count = count - 1
        set Table[h][UNIT_TRUESIGHT_IMMUNITY_COUNT] = count
        if count == 0 then
            call UnitDisableTruesightImmunity(whichUnit)
            call MHUnit_EnumAbility(whichUnit, function DisableTruesightImmunityEnumUnitAbility)
        endif
    endfunction
    function IsUnitTruesightImmunity takes unit whichUnit returns boolean
        return Table[GetHandleId(whichUnit)][UNIT_TRUESIGHT_IMMUNITY_COUNT] > 0
    endfunction

    // 物品沉默
    globals
        private constant key UNIT_MUTE_COUNT
    endglobals
    function UnitEnableMute takes unit whichUnit returns nothing
        local integer i
        local integer j
        local integer abilCount
        local item    whichItem
        local ability whichAbility
        local integer abilId

        set i = 0
        loop
            exitwhen i > 5

            set whichItem = UnitItemInSlot(whichUnit, i)
            if whichItem != null then
                set j = 1

                set abilCount = MHItem_GetAbilityCount(whichItem)
                loop
                    exitwhen j > abilCount
                    
                    set whichAbility = MHItem_GetAbility(whichItem, j)
                    set abilId       = GetAbilityId(whichAbility)
                    // 禁用物品主动技能
                    if not IsAbilityPassiveById(abilId) then
                        call MHAbility_Disable(whichUnit, abilId, true, false)
                    endif

                    set j = j + 1
                endloop

            endif

            set i = i + 1
        endloop

        set whichAbility = null
        set whichItem = null
    endfunction
    function UnitDisableMute takes unit whichUnit returns nothing
        local integer i
        local integer j
        local integer abilCount
        local item    whichItem
        local ability whichAbility
        local integer abilId

        set i = 0
        loop
            exitwhen i > 5

            set whichItem = UnitItemInSlot(whichUnit, i)
            if whichItem != null then
                set j = 1

                set abilCount = MHItem_GetAbilityCount(whichItem)
                loop
                    exitwhen j > abilCount
                    
                    set whichAbility = MHItem_GetAbility(whichItem, j)
                    set abilId       = GetAbilityId(whichAbility)
                    // 启用物品主动技能
                    if not IsAbilityPassiveById(abilId) then
                        call MHAbility_DisableAbility(whichAbility, false, false)
                    endif

                    set j = j + 1
                endloop

            endif

            set i = i + 1
        endloop

        set whichAbility = null
        set whichItem = null
    endfunction

    function UnitIncMuteCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_MUTE_COUNT] + 1
        set Table[h][UNIT_MUTE_COUNT] = count
        if count == 1 then
            call UnitEnableMute(whichUnit)
        endif
    endfunction
    function UnitDecMuteCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_MUTE_COUNT] - 1
        set Table[h][UNIT_MUTE_COUNT] = count
        if count == 0 then
            call UnitDisableMute(whichUnit)
        endif
    endfunction
    function IsUnitMuting takes unit whichUnit returns boolean
        return Table[GetHandleId(whichUnit)][UNIT_MUTE_COUNT] > 0
    endfunction

    globals
        private constant key UNIT_BROKEN_COUNT
    endglobals
    function UnitEnableBreak takes unit whichUnit returns nothing
        
    endfunction
    function UnitDisableBreak takes unit whichUnit returns nothing
        
    endfunction
    function UnitIncBreakCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_BROKEN_COUNT] + 1
        set Table[h][UNIT_BROKEN_COUNT] = count
        if count == 1 then
            call UnitEnableBreak(whichUnit)
        endif
    endfunction
    function UnitDecBreakCount takes unit whichUnit returns nothing
        local integer h     = GetHandleId(whichUnit)
        local integer count = Table[h][UNIT_BROKEN_COUNT] - 1
        set Table[h][UNIT_BROKEN_COUNT] = count
        if count == 0 then
            call UnitDisableBreak(whichUnit)
        endif
    endfunction

    // 通常在变身后刷新
    function UpdateUnitLimitation takes unit whichUnit returns nothing
        // 相位移动
        if IsUnitPhasedMovenent(whichUnit) then
            call UnitEnablePhasedMovement(whichUnit)
        else
            call UnitDisablePhasedMovement(whichUnit)
        endif
        // 无路径
        if IsUnitNoPathing(whichUnit) then
            call UnitEnableNoPathing(whichUnit)
        else
            call UnitDisableNoPathing(whichUnit)
        endif
    endfunction

endlibrary
