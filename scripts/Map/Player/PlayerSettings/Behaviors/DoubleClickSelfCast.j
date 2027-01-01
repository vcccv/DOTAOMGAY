
library DoubleTapAbilityToSelfCast requires Table, TownPortalScrollHandler, PlayerSettingsLib, UnitStatus, SettingsPanelFrame

    globals
        // 500ms
        private constant integer DOUBLE_TAP_TIME_THRESHOLD = 500

        private constant key     KEY

        private integer LastKey = 0
        private integer LastUnit = 0
        private integer LastPress = 0
        private integer TargetUnit = 0
        private integer TargetModeAbilityId = 0

        private trigger KeyDownTrig         = null
        private trigger CallTargetModeTrig  = null
        private trigger CancelIndicatorTrig = null
    endglobals
    
    function RegisterDoubleTapToSelfCastAbilityById takes integer abilId returns nothing
        // 注册表在所有客户端保持一致，按键只在本机输入时判断。
        set Table[KEY].boolean[abilId] = true
    endfunction

    function IsAbilityCanDoubleTapSelfCastById takes integer abilId returns boolean
        return Table[KEY].boolean[abilId]
    endfunction

    // 键盘事件与目标指示器都只在本机读取。第一击必须与当前单位、按键和技能匹配。
    private function OnKeyDown takes nothing returns boolean
        local integer pressedKey = MHEvent_GetKey()
        local integer abilId
        local integer now
        local unit selected
        if not PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.DOUBLE_TAP_ABILITY_TO_SELF_CAST) or SettingsPanelBlocksGameplayInput() or MHUI_IsChatEditBarOn() then
            set LastKey = 0
            return false
        endif
        if pressedKey < 'A' or pressedKey > 'Z' then
            return false
        endif
        set selected = MHPlayer_GetSelectUnit()
        if selected == null or IsUnitShop(selected) then
            set LastKey = 0
            set selected = null
            return false
        endif
        set now = MHGame_GetGameStamp()
        set abilId = MHUIData_GetTargetModeAbility()
        if LastKey == pressedKey and LastUnit == GetHandleId(selected) /*
         */ and now >= LastPress and now - LastPress < DOUBLE_TAP_TIME_THRESHOLD /*
         */ and abilId != 0 and abilId == TargetModeAbilityId and TargetUnit == LastUnit /*
         */ and MHMsg_IsIndicatorOn(INDICATOR_TYPE_TARGET_MODE) /*
         */ and MHAbility_GetDefDataInt(abilId, ABILITY_DEF_DATA_HOTKEY) == pressedKey then
            set LastKey = 0
            set TargetModeAbilityId = 0
            call MHEvent_SetKey(-1)
            call MHFrame_Click(MHUI_GetPortraitButton())
            if MHMsg_IsKeyDown(OSKEY_SHIFT) then
                call MHMsg_CancelIndicator()
            endif
        else
            set LastKey = pressedKey
            set LastUnit = GetHandleId(selected)
            set LastPress = now
        endif
        set selected = null
        return false
    endfunction

    private function IsLocalAbilityCooldown takes integer abilId returns boolean
        return MHAbility_GetAbilityCooldown(MHUnit_GetAbility(MHPlayer_GetSelectUnit(), abilId, false)) > 0.
    endfunction

    private function OnCallTargetMode takes nothing returns boolean
        local integer abilId
        static if LIBRARY_PlayerSettingsLib then
            if not PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.DOUBLE_TAP_ABILITY_TO_SELF_CAST) then
                return false
            endif
        endif

        set abilId = MHMsgCallTargetModeEvent_GetAbility()
        if LastKey != 0 and LastUnit == GetHandleId(MHPlayer_GetSelectUnit()) /*
         */ and IsAbilityCanDoubleTapSelfCastById(abilId) /*
         */ and MHAbility_GetDefDataInt(abilId, ABILITY_DEF_DATA_HOTKEY) == LastKey /*
            */ and MHMath_IsBitSet(MHMsgCallTargetModeEvent_GetCastType(), ABILITY_CAST_TYPE_TARGET) /*
            */ and not IsLocalAbilityCooldown(abilId) then
            set TargetModeAbilityId = abilId
            set TargetUnit = GetHandleId(MHPlayer_GetSelectUnit())
        else
            set TargetModeAbilityId = 0
        endif 
        return false
    endfunction

    private function OnCancelIndicator takes nothing returns boolean
        set LastKey = 0
        set TargetModeAbilityId = 0
        return false
    endfunction

    function RegisterDoubleTapAbilitys takes nothing returns nothing
        // 回城二次确认由 TownPortalScrollHandler 单独处理。

        // X标记
        call RegisterDoubleTapToSelfCastAbilityById('A11N') 
        // 全能魔免
        call RegisterDoubleTapToSelfCastAbilityById('A08V') 
        // 全能加血
        call RegisterDoubleTapToSelfCastAbilityById('A08N') 
        // 大树护甲
        call RegisterDoubleTapToSelfCastAbilityById('A2ML') 
        // 神灵活血术
        call RegisterDoubleTapToSelfCastAbilityById('A0QP') 
        // 军团加血
        call RegisterDoubleTapToSelfCastAbilityById('A2J2') 
        // 死骑套子
        call RegisterDoubleTapToSelfCastAbilityById('A0MF') 
        // 猛犸授予力量
        call RegisterDoubleTapToSelfCastAbilityById('A037') 
        // 剑圣棒子
        call RegisterDoubleTapToSelfCastAbilityById('A047') 
        // 血魔d
        call RegisterDoubleTapToSelfCastAbilityById('A44X') 
        // A杖蚂蚁大
        call RegisterDoubleTapToSelfCastAbilityById('A3DM') 
        // 地卜师忽悠
        call RegisterDoubleTapToSelfCastAbilityById('A0N8') 
        // 光法加魔
        call RegisterDoubleTapToSelfCastAbilityById('A112') 
        // 先知发芽
        call RegisterDoubleTapToSelfCastAbilityById('A21E') 
        // 兔子套子
        call RegisterDoubleTapToSelfCastAbilityById('A0QG') 
        // 兔子加速
        call RegisterDoubleTapToSelfCastAbilityById('A0R7') 
        // 巫妖冰甲
        call RegisterDoubleTapToSelfCastAbilityById('A08R') 
        // 骨法虚无
        call RegisterDoubleTapToSelfCastAbilityById('A2TD') 
        // 黑鸟t
        call RegisterDoubleTapToSelfCastAbilityById('A0OJ') 
        // 术士暗言术
        call RegisterDoubleTapToSelfCastAbilityById('A0AS') 
        // 毒狗关人
        call RegisterDoubleTapToSelfCastAbilityById('A1S8') 
        // 薄葬
        call RegisterDoubleTapToSelfCastAbilityById('A10L') 
        // 暗牧加血
        call RegisterDoubleTapToSelfCastAbilityById('A0OR') 
        // 灵动迅捷
        call RegisterDoubleTapToSelfCastAbilityById('Z607') 
        // 冰龙加血
        call RegisterDoubleTapToSelfCastAbilityById('A2LB') 
        // 大自然的掩护
        call RegisterDoubleTapToSelfCastAbilityById('A01Z') 
        // 命运敕令
        call RegisterDoubleTapToSelfCastAbilityById('A2T5') 
        // 涤罪之焰
        call RegisterDoubleTapToSelfCastAbilityById('A2SG') 
        // 虚妄诺言
        call RegisterDoubleTapToSelfCastAbilityById('A2TF') 
        // 复制
        call RegisterDoubleTapToSelfCastAbilityById('A0G8') 
        // 噩梦
        call RegisterDoubleTapToSelfCastAbilityById('A04Y') 
        // 月蚀
        call RegisterDoubleTapToSelfCastAbilityById('A00U') 
        // 超新星
        call RegisterDoubleTapToSelfCastAbilityById('A43H') 
        // 嗜血术
        call RegisterDoubleTapToSelfCastAbilityById('A083') 
        // 自爆
        call RegisterDoubleTapToSelfCastAbilityById('A06B') 
        // A杖自爆
        call RegisterDoubleTapToSelfCastAbilityById('A471') 
        // 气运之末
        call RegisterDoubleTapToSelfCastAbilityById('A2QT') 
    endfunction
    
    function DoubleTapAbilityToSelfCast_Init takes nothing returns nothing
        call RegisterDoubleTapAbilitys()

        set KeyDownTrig = CreateTrigger()
        call MHMsgKeyDownEvent_Register(KeyDownTrig)
        call TriggerAddCondition(KeyDownTrig, Condition(function OnKeyDown))

        set CallTargetModeTrig = CreateTrigger()
        call MHMsgCallTargetModeEvent_Register(CallTargetModeTrig)
        call TriggerAddCondition(CallTargetModeTrig, Condition(function OnCallTargetMode))

        set CancelIndicatorTrig = CreateTrigger()
        call MHMsgCancelIndicatorEvent_Register(CancelIndicatorTrig)
        call TriggerAddCondition(CancelIndicatorTrig, Condition(function OnCancelIndicator))
    endfunction
    
endlibrary
