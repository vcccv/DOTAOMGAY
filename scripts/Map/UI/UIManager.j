
// 硬件事件先在一起？
library UIManager /*
    */ requires /*
    */ UISystem, /*
    */ PlayerSettingsLib, /*
    */ WidescreenSystem, /*
    */ optional CommandButtonHelper,    /*
    */ optional CallCommandButton,      /*
    */ optional TownPortalScrollFrame,  /*
    */ optional TownPortalScrollHandler,/*
    */ optional DisableResourceTrading, /*
    */ optional OptionsPanelFrame,      /*
    */ optional OptionsPanelHandler,    /*
    */ optional SettingsPanelHandler    /*
    */

    private function OnUdpate takes nothing returns nothing
        static if LIBRARY_TownPortalScrollFrame then
            call TownPortalScroll_Update()
        endif
        static if LIBRARY_GlyphFrame then
            call Glyph_Update()
        endif
        static if LIBRARY_TowerAttackRange then
            call TowerAttackRangeUpdate()
        endif
        static if LIBRARY_NeutralSpawnboxes then
            call NeutralSpawnboxesUpdate()
        endif
        static if LIBRARY_UnitInfoUpdate then
            call UnitInfoUpdate_OnUpdate()
        endif
    endfunction

    private function OnGameStart takes nothing returns nothing
        static if DEBUG_MODE then
            call BJDebugMsg("插件版本：" + MHGame_GetPluginVersion())
        endif

        call WidescreenSystem_SetEnabled(PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.ENABLE_WIDESCREEN))
        call WidescreenSystem_SetHudSidePanelsEnabled(PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.HUD_SIDE_PANELS))
        call WidescreenSystem_Init()
        
        call DzFrameSetUpdateCallbackByCode(function OnUdpate)

        call Frame.LoadTOCFile("UI\\FrameDef\\CustomFrameDef.toc")

        static if LIBRARY_SimpleToolTipLib then
            call SimpleToolTip.Init()
        endif

        static if LIBRARY_UnitInfoUpdate then
            call UnitInfoUpdateFrame_Init()
        endif
    
        static if LIBRARY_TownPortalScrollFrame then
            call TownPortalScrollFrame_Init()
            call TownPortalScrollHandler_Init()
        endif
        static if LIBRARY_GlyphFrame then
            call GlyphFrame_Init()
            call GlyphButtonHandler_Init()
        endif
        static if LIBRARY_CommandOrder then
            call CallCommandButton_Init()
        endif
        static if LIBRARY_Communication then
            call Communication_Init()
        endif
        static if LIBRARY_DisableResourceTrading then
            call DisableResourceTradingFrame()
        endif

        static if LIBRARY_CommandButtonSimpleTooltip then
            //call CommandButtonSimpleTooltip_Init()
        endif

        static if LIBRARY_SettingsPanelFrame then
            call SettingsPanelFrame_Init()
            static if LIBRARY_HotkeysPanelFrame then
                call HotkeysPanelFrame_Init()
            endif
            static if LIBRARY_HotkeysPanelHandler then
                call HotkeysPanelHandler_Init()
            endif
            
            static if LIBRARY_OptionsPanelFrame then
                call OptionsPanelFrame_Init()
            endif
            static if LIBRARY_OptionsPanelHandler then
                call OptionsPanelHandler_Init()
            endif
            static if LIBRARY_SettingsPanelHandler then
                call SettingsPanelHandler_Init()
            endif
        endif
    endfunction

    function UIManager_Init takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call MHGameStartEvent_Register(trig)
        call TriggerAddCondition(trig, Condition(function OnGameStart))
    endfunction

endlibrary

