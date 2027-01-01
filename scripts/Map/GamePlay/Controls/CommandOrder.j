library CommandOrder requires UnitInfoUpdate, SettingsPanelFrame, UnitStatus, optional TownPortalScrollHandler

    globals
        private trigger KeyDownTrig
    endglobals

    private function GetSelectedUnit takes nothing returns unit
        return MHPlayer_GetSelectUnit()
    endfunction
    private function IsKeyPressed takes integer key returns boolean
        return MHMsg_IsKeyDown(key)
    endfunction

    // 先让当前面板处理按键。商店仅点击本机当前可见的商品按钮，不改单位定义。
    private function PanelHandlesKey takes unit selected, integer pressedKey returns boolean
        local integer i = 1
        local integer commandButton
        local integer id
        local integer order
        local boolean shop = selected != null and IsUnitShop(selected)
        local boolean assigned = false
        local boolean buying = PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.ENABLE_HOTKEY_SYSTEM) and not PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.CHANGE_KEY_ONLY_HERO)
        if selected == null then
            return false
        endif
        if selected == PickSkillDummyUnit[User.LocalId] then
            return true
        endif
        if shop and not buying then
            return true
        endif
        loop
            exitwhen i > 12
            set commandButton = MHUI_GetSkillBarButton(i)
            if commandButton != 0 and not MHFrame_IsHidden(commandButton) then
                set id = MHUIData_GetCommandButtonAbility(commandButton)
                set order = MHUIData_GetCommandButtonOrderId(commandButton)
                if id == 'AHer' and order > 0xFFFFFF then
                    return true
                elseif IsShopCommandButton(id) and order > 0xFFFFFF then
                    if buying and PlayerSettings.GetHotkey(i) == pressedKey /*
                    */ and not IsKeyPressed(OSKEY_ALT) and not IsKeyPressed(OSKEY_CONTROL) /*
                    */ and not MHMsg_IsIndicatorOn(INDICATOR_TYPE_TARGET_MODE) and not MHGame_IsReplay() then
                        call MHEvent_SetKey(-1)
                        call MHFrame_Click(commandButton)
                        return true
                    endif
                    set shop = true
                elseif id != 0 and order != 0 and not IsLocalBaseCommandOrder(order) and MHUIData_GetCommandButtonHotkey(commandButton) == pressedKey then
                    set assigned = true
                endif
            endif
            set i = i + 1
        endloop
        return shop or assigned
    endfunction

    private function OnKeyDown takes nothing returns boolean
        local integer pressedKey

        if SettingsPanelBlocksGameplayInput() or MHUI_IsChatEditBarOn() then
            return false
        endif

        set pressedKey = MHEvent_GetKey()
        if pressedKey < 'A' or pressedKey > 'Z' then
            return false
        endif
        if pressedKey != PlayerSettings.GetTownPortalScrollHotkey() and pressedKey != PlayerSettings.GetGlyphHotkey() and pressedKey != OSKEY_M and pressedKey != OSKEY_P and pressedKey != OSKEY_S and pressedKey != OSKEY_H and not PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.ENABLE_HOTKEY_SYSTEM) then
            return false
        endif
        if PanelHandlesKey(GetSelectedUnit(), pressedKey) then
            return false
        endif
        static if LIBRARY_TownPortalScrollHandler then
            if TownPortalScrollHandler_OnKeyDownASync(pressedKey) then
                return false
            endif
        endif

        static if LIBRARY_GlyphHandler then
            if GlyphHandler_OnKeyDownASync(pressedKey) then
                return false
            endif
        endif
        
        // 未开启隐藏基础命令按钮时不处理，使用原生流程
        if GetSelectedUnit() == null or not PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.HIDE_COMMAND_BUTTON) then
            return false
        endif

        if pressedKey == OSKEY_M /*
            */ and not IsKeyPressed(OSKEY_ALT) and not IsKeyPressed(OSKEY_CONTROL) /*
            */ and GetUnitAbilityLevel(GetSelectedUnit(), 'Amov') > 0 then

            call MHUI_PlayNativeSound("InterfaceClick")
            call MHMsg_CallTargetMode(0, 851986, ABILITY_CAST_TYPE_POINT + ABILITY_CAST_TYPE_TARGET)
        elseif pressedKey == OSKEY_P /*
            */ and not IsKeyPressed(OSKEY_ALT) and not IsKeyPressed(OSKEY_CONTROL) /*
            */ and GetUnitAbilityLevel(GetSelectedUnit(), 'Amov') > 0 then

            call MHUI_PlayNativeSound("InterfaceClick")
            call MHMsg_CallTargetMode(0, 851990, ABILITY_CAST_TYPE_POINT + ABILITY_CAST_TYPE_TARGET)
        elseif pressedKey == OSKEY_S /*
            */ and not IsKeyPressed(OSKEY_ALT) and not IsKeyPressed(OSKEY_CONTROL) /*
            */ and GetUnitAbilityLevel(GetSelectedUnit(), 'Aatk') > 0 then

            call MHUI_PlayNativeSound("InterfaceClick")
            if IsKeyPressed(OSKEY_SHIFT) then
                call MHMsg_SendImmediateOrder(851972, LOCAL_ORDER_FLAG_QUEUE)
            else
                call MHMsg_SendImmediateOrder(851972, LOCAL_ORDER_FLAG_NORMAL)
            endif
        elseif pressedKey == OSKEY_H /*
            */ and not IsKeyPressed(OSKEY_ALT) and not IsKeyPressed(OSKEY_CONTROL) /*
            */ and GetUnitAbilityLevel(GetSelectedUnit(), 'Aatk') > 0 and GetUnitAbilityLevel(GetSelectedUnit(), 'Amov') > 0 then

            call MHUI_PlayNativeSound("InterfaceClick")
            if IsKeyPressed(OSKEY_SHIFT) then
                call MHMsg_SendImmediateOrder(851993, LOCAL_ORDER_FLAG_QUEUE)
            else
                call MHMsg_SendImmediateOrder(851993, LOCAL_ORDER_FLAG_NORMAL)
            endif
        endif

        return false
    endfunction
    
    function CallCommandButton_Init takes nothing returns nothing
        set KeyDownTrig = CreateTrigger()
        call MHMsgKeyDownEvent_Register(KeyDownTrig)
        call TriggerAddCondition(KeyDownTrig, Condition(function OnKeyDown))
    endfunction

endlibrary
