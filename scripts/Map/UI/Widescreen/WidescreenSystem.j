#pragma once

library WidescreenSystem requires WidescreenBridge127a, WidescreenCompat127a, WidescreenCorePayload127a, WidescreenExtPayload127a

    globals
        // Lifecycle stages exposed via WidescreenSystem_GetStatusStage():
        //   0  = uninitialized
        //   1  = yielded cleanly to external War3WideNative.mix / foreign UWF1 core
        //   2  = active (cold-installed in this match)
        //   3  = active (warm re-adopted across map restart in same war3.exe)
        //   10 = skipped (bridge or 1.27.0.52240 PE header mismatch)
        //   11 = skipped (core Game.dll reference check failed)
        //   12 = skipped (extension Game.dll reference check failed)
        //   13 = skipped (unknown foreign hook on 0x0D31D0 / 0x374E60)
        //   14 = skipped (allocation / payload build / RX protection failed pre-publish)
        //   15 = rolled back cleanly after mid-publication error
        private boolean wsInitialized = false
        private boolean wsUserEnabled = true
        private boolean wsUserEnabledExplicit = false
        private integer wsHudSidePanelsMode = 1
        private boolean wsHudSidePanelsExplicit = false
        private integer wsActiveCore  = 0
        private integer wsActiveExt   = 0
        private integer wsStatusStage = 0
        private integer wsFailRva     = 0
    endglobals

    // =========================================================================
    // Live Effective Dimension Gate (core + 0x1080..0x1088) & HUD Side Panels (ext + 0xE0)
    // =========================================================================

    private function WS_SyncHudModeToExt takes nothing returns nothing
        local integer mode = 0
        if wsActiveExt == 0 then
            return
        endif
        if wsHudSidePanelsMode != 0 then
            set mode = 1
        endif
        call WriteRealMemory(wsActiveExt + 0xE0, mode)
    endfunction

    private function WS_SyncUserEnabledToCore takes nothing returns nothing
        local integer en = 0
        local integer realW
        local integer realH
        local integer effH
        if wsActiveCore == 0 or pGameDLL == 0 then
            return
        endif
        if wsUserEnabled then
            set en = 1
        endif
        call WriteRealMemory(wsActiveCore + 0x1080, en)
        if IsReadableRange127a(pGameDLL + 0xBBD354, 8) then
            set realW = ReadRealMemory(pGameDLL + 0xBBD354)
            set realH = ReadRealMemory(pGameDLL + 0xBBD358)
            if realW > 0 and realH > 0 and realW <= 65536 and realH <= 65536 then
                if wsUserEnabled then
                    set effH = realH
                else
                    set effH = (realW * 3 + 3) / 4
                endif
                call WriteRealMemory(wsActiveCore + 0x1084, realW)
                call WriteRealMemory(wsActiveCore + 0x1088, effH)
            endif
        endif
    endfunction

    // =========================================================================
    // Warm Re-Adoption Probe (Match 2+ in Same war3.exe Process, < 1 ms)
    // =========================================================================

    private function WS_ProbeLiveCore takes nothing returns integer
        local integer site
        local integer target
        if pGameDLL == 0 then
            return 0
        endif
        set site = pGameDLL + 0x09942F
        if IsReadableRange127a(site, 5) and ReadByte(site) == 0xE9 then
            set target = site + 5 + ReadRealMemory(site + 1)
            return target - 0x10910
        endif
        set site = pGameDLL + 0x0BA1A9
        if IsReadableRange127a(site, 5) and ReadByte(site) == 0xE9 then
            set target = site + 5 + ReadRealMemory(site + 1)
            return target - 0x2000
        endif
        return 0
    endfunction

    private function WS_ProbeLiveExt takes nothing returns integer
        local integer site
        local integer target
        if pGameDLL == 0 then
            return 0
        endif
        set site = pGameDLL + 0x09BE77
        if IsReadableRange127a(site, 5) and ReadByte(site) == 0xE8 then
            set target = site + 5 + ReadRealMemory(site + 1)
            return target - 0x1500
        endif
        set site = pGameDLL + 0x374F9E
        if IsReadableRange127a(site, 5) and ReadByte(site) == 0xE9 then
            set target = site + 5 + ReadRealMemory(site + 1)
            return target - 0x1000
        endif
        return 0
    endfunction

    private function WS_TryWarmAdopt takes integer pid returns boolean
        local integer c = WS_ProbeLiveCore()
        local integer e
        local integer extPhase
        if c == 0 or MHMath_BitwiseAnd(c, 0xFFFF) != 0 then
            return false
        endif
        if GetAllocationBase127a(c) != c or not IsReadableRange127a(c, 0x40) then
            return false
        endif
        if ReadRealMemory(c + 0x00) != WS_CORE_MAGIC or ReadRealMemory(c + 0x0C) != pGameDLL or ReadRealMemory(c + 0x10) != c or ReadRealMemory(c + 0x14) != pid then
            return false
        endif
        // If another UWF1 build owns Game.dll in this process, yield rather than double-install
        if ReadRealMemory(c + 0x08) != WS_CORE_ALLOC_SIZE or ReadRealMemory(c + 0x24) != 2 then
            set wsStatusStage = 1
            return true
        endif
        if not IsReadableRange127a(c, WS_CORE_ALLOC_SIZE) or not IsExecutableRange127a(c + 0x2000, 0x11000) then
            set wsStatusStage = 1
            return true
        endif

        set e = WS_ProbeLiveExt()
        if e == 0 or MHMath_BitwiseAnd(e, 0xFFFF) != 0 or GetAllocationBase127a(e) != e or not IsReadableRange127a(e, 0x40) then
            set wsStatusStage = 1
            return true
        endif
        if ReadRealMemory(e + 0x00) != WS_EXT_MAGIC or ReadRealMemory(e + 0x04) != 6 or ReadRealMemory(e + 0x08) != WS_EXT_ALLOC_SIZE then
            set wsStatusStage = 1
            return true
        endif
        if ReadRealMemory(e + 0x0C) != pGameDLL or ReadRealMemory(e + 0x10) != e or ReadRealMemory(e + 0x14) != pid or ReadRealMemory(e + 0x1C) != c then
            set wsStatusStage = 1
            return true
        endif
        if not IsReadableRange127a(e, WS_EXT_ALLOC_SIZE) or not IsWritableRange127a(e, 0x1000) or not IsExecutableRange127a(e + WS_EXT_RX_OFFSET, WS_EXT_RX_SIZE) then
            set wsStatusStage = 1
            return true
        endif
        set extPhase = ReadRealMemory(e + 0x20)
        if extPhase == 5 or ReadRealMemory(e + 0x28) != 1 then
            set wsStatusStage = 15
            return true
        endif

        set wsActiveCore = c
        set wsActiveExt = e
        if not wsUserEnabledExplicit then
            set wsUserEnabled = (ReadRealMemory(c + 0x1080) != 0)
        endif
        if not wsHudSidePanelsExplicit then
            if ReadRealMemory(e + 0xE0) != 0 then
                set wsHudSidePanelsMode = 1
            else
                set wsHudSidePanelsMode = 0
            endif
        endif
        call WS_SyncUserEnabledToCore()
        call WS_SyncHudModeToExt()
        set wsStatusStage = 3
        return true
    endfunction

    // =========================================================================
    // Transactional Patch Helpers
    // =========================================================================

    private function WS_WriteGamePatch takes integer siteVa, integer beforeAddr, integer afterAddr, integer size returns boolean
        local integer oldProt
        local boolean ok
        if size <= 0 or size > 12 then
            return false
        endif
        if EqualMemoryBytes(beforeAddr, afterAddr, size) then
            return EqualMemoryBytes(siteVa, afterAddr, size)
        endif
        if not IsReadableRange127a(siteVa, size) or not EqualMemoryBytes(siteVa, beforeAddr, size) then
            return false
        endif
        set oldProt = ChangeMemoryProtection(siteVa, size, 0x40)
        if oldProt == 0 then
            return false
        endif
        call CopyMemoryBytes(siteVa, afterAddr, size)
        set ok = EqualMemoryBytes(siteVa, afterAddr, size)
        if not FlushCodeRange(siteVa, size) then
            set ok = false
        endif
        if ChangeMemoryProtection(siteVa, size, oldProt) == 0 then
            set ok = false
        endif
        return ok
    endfunction

    private function WS_RestoreGamePatch takes integer siteVa, integer beforeAddr, integer afterAddr, integer size returns boolean
        local integer oldProt
        local boolean ok
        if size <= 0 or size > 12 then
            return false
        endif
        if EqualMemoryBytes(beforeAddr, afterAddr, size) or EqualMemoryBytes(siteVa, beforeAddr, size) then
            return true
        endif
        if not EqualMemoryBytes(siteVa, afterAddr, size) then
            return false
        endif
        set oldProt = ChangeMemoryProtection(siteVa, size, 0x40)
        if oldProt == 0 then
            return false
        endif
        call CopyMemoryBytes(siteVa, beforeAddr, size)
        set ok = EqualMemoryBytes(siteVa, beforeAddr, size)
        if not FlushCodeRange(siteVa, size) then
            set ok = false
        endif
        if ChangeMemoryProtection(siteVa, size, oldProt) == 0 then
            set ok = false
        endif
        return ok
    endfunction

    private function WS_StoreCorePatchAndGuard takes integer coreAddr, integer extAddr, integer rowIdx, integer rva, integer size, integer beforeAddr, integer afterAddr returns boolean
        local integer pRow = coreAddr + 0x0800 + rowIdx * 32
        local integer gRow = extAddr + 0xE000 + rowIdx * 20
        if size <= 0 or size > 8 or rva < 0 or rva > 0x00CD8000 - size then
            set wsFailRva = rva
            return false
        endif
        if MHMath_BitwiseAnd(pGameDLL + rva, 0xFFF) + size > 4096 then
            set wsFailRva = rva
            return false
        endif
        // coreAddr and extAddr are freshly VirtualAlloc(MEM_COMMIT|MEM_RESERVE) zero-filled
        call WriteRealMemory(pRow + 0x00, rva)
        call WriteRealMemory(pRow + 0x04, size)
        call CopyMemoryBytes(pRow + 0x08, beforeAddr, size)
        call CopyMemoryBytes(pRow + 0x10, afterAddr, size)

        call WriteRealMemory(gRow + 0x00, rva)
        call WriteRealMemory(gRow + 0x04, size)
        call CopyMemoryBytes(gRow + 0x08, afterAddr, size)
        return true
    endfunction

    private function WS_PrepareCoreLedger52 takes integer coreAddr, integer extAddr returns boolean
        local integer hpAfter = WS_Compat_GetPreselectAfterAddr(coreAddr)
        local integer projAfter = WS_Compat_GetProjectionAfterAddr(coreAddr)
        local integer replaced = 0
        local integer k = 0
        local integer reg
        local integer rva
        local integer size

        if not EqualMemoryBytes(pGameDLL + 0x374E60, hpAfter, 5) then
            set replaced = replaced + 1
        endif
        if not WS_StoreCorePatchAndGuard(coreAddr, extAddr, 0, 0x374E60, 5, pGameDLL + 0x374E60, hpAfter) then
            return false
        endif
        if not WS_StoreCorePatchAndGuard(coreAddr, extAddr, 1, 0x0D31D0, 6, pGameDLL + 0x0D31D0, projAfter) then
            return false
        endif

        loop
            exitwhen k >= 50
            set reg = coreAddr + 0x0100 + k * 32
            set rva = ReadRealMemory(reg + 0x00)
            set size = ReadRealMemory(reg + 0x04)
            if size <= 0 or size > 8 or not IsReadableRange127a(pGameDLL + rva, size) then
                set wsFailRva = rva
                return false
            endif
            // All 50 U3 regions must match pristine 1.27a bytes before publication
            if not EqualMemoryBytes(pGameDLL + rva, reg + 0x08, size) then
                set wsFailRva = rva
                return false
            endif
            if not WS_StoreCorePatchAndGuard(coreAddr, extAddr, 2 + k, rva, size, reg + 0x08, reg + 0x10) then
                return false
            endif
            set k = k + 1
        endloop

        call WriteRealMemory(coreAddr + 0x70, 0x34584B54)
        call WriteRealMemory(coreAddr + 0x74, 1)
        call WriteRealMemory(coreAddr + 0x78, 52)
        call WriteRealMemory(coreAddr + 0x7C, replaced)
        return true
    endfunction

    private function WS_PreVerifyExtAndCbrRows takes integer extAddr returns boolean
        local integer extraCount = ReadRealMemory(extAddr + 0x0F00)
        local integer i = 0
        local integer row
        local integer rva
        local integer size

        // 0x0F20..WS_EXT_RX_OFFSET (0x1000) holds up to 7 x 32B extra patch rows (4..12B each)
        if extraCount < 2 or 0x0F20 + extraCount * 32 > WS_EXT_RX_OFFSET then
            return false
        endif
        loop
            exitwhen i >= extraCount
            set row = extAddr + 0x0F20 + i * 32
            set rva = ReadRealMemory(row + 0x00)
            set size = ReadRealMemory(row + 0x04)
            if size < 4 or size > 12 or rva < 0 or rva > 0x00CD8000 - size or MHMath_BitwiseAnd(pGameDLL + rva, 0xFFF) + size > 4096 then
                set wsFailRva = rva
                return false
            endif
            if not IsReadableRange127a(pGameDLL + rva, size) or not EqualMemoryBytes(pGameDLL + rva, row + 0x08, size) then
                set wsFailRva = rva
                return false
            endif
            set i = i + 1
        endloop

        set i = 0
        loop
            exitwhen i >= 6
            set row = extAddr + 0x0400 + i * 40
            set rva = ReadRealMemory(row + 0x00)
            set size = ReadRealMemory(row + 0x04)
            if size < 5 or size > 12 or not IsReadableRange127a(pGameDLL + rva, size) or not EqualMemoryBytes(pGameDLL + rva, row + 0x08, size) then
                set wsFailRva = rva
                return false
            endif
            set i = i + 1
        endloop
        return true
    endfunction

    private function WS_RollbackPublished takes integer coreAddr, integer extAddr, integer coreWritten, integer extWritten returns nothing
        local integer i = extWritten
        local integer row
        local integer rva
        local integer size

        loop
            exitwhen i <= 0
            set i = i - 1
            set row = extAddr + 0x0F20 + i * 32
            set rva = ReadRealMemory(row + 0x00)
            set size = ReadRealMemory(row + 0x04)
            call WS_RestoreGamePatch(pGameDLL + rva, row + 0x08, row + 0x14, size)
        endloop

        set i = coreWritten
        loop
            exitwhen i <= 0
            set i = i - 1
            set row = coreAddr + 0x0800 + i * 32
            set rva = ReadRealMemory(row + 0x00)
            set size = ReadRealMemory(row + 0x04)
            call WS_RestoreGamePatch(pGameDLL + rva, row + 0x08, row + 0x10, size)
        endloop

        call WS_Compat_RollbackForeignEdits()
        // Never VirtualFree once outward writes started; mark headers retired/faulted
        call WriteRealMemory(coreAddr + 0x24, 3)
        call WriteRealMemory(extAddr + 0x20, 5)
    endfunction

    // Public worker name required for ExecuteFunc fresh op-budget boundary
    function WS_ColdInstallWorker takes nothing returns nothing
        local integer pid = WS_GetCurrentProcessId()
        local integer tid = WS_GetCurrentThreadId()
        local integer coreAddr = 0
        local integer extAddr = 0
        local integer enVal = 0
        local integer extraCount
        local integer coreWritten = 0
        local integer extWritten = 0
        local integer i
        local integer row
        local integer rva
        local integer size
        local integer cbrPublishFn

        if pid == 0 or tid == 0 then
            set wsStatusStage = 10
            return
        endif

        if WS_TryWarmAdopt(pid) then
            return
        endif

        if not WS_CorePayload_CheckReferences(pGameDLL) then
            set wsFailRva = WS_CorePayload_GetFailRVA()
            set wsStatusStage = 11
            return
        endif

        if not WS_ExtPayload_CheckReferences(pGameDLL) then
            set wsFailRva = WS_ExtPayload_GetFailRVA()
            set wsStatusStage = 12
            return
        endif

        set coreAddr = AllocatePersistentProcessMemory127a(WS_CORE_ALLOC_SIZE)
        set extAddr = AllocatePersistentProcessMemory127a(WS_EXT_ALLOC_SIZE)
        if coreAddr == 0 or extAddr == 0 or MHMath_BitwiseAnd(coreAddr, 0xFFFF) != 0 or MHMath_BitwiseAnd(extAddr, 0xFFFF) != 0 then
            if coreAddr != 0 then
                call FreePersistentProcessMemory127a(coreAddr)
            endif
            if extAddr != 0 then
                call FreePersistentProcessMemory127a(extAddr)
            endif
            set wsStatusStage = 14
            return
        endif

        if not WS_CorePayload_Build(coreAddr, pGameDLL, pid) then
            set wsFailRva = WS_CorePayload_GetFailRVA()
            call FreePersistentProcessMemory127a(coreAddr)
            call FreePersistentProcessMemory127a(extAddr)
            set wsStatusStage = 14
            return
        endif

        if not WS_ExtPayload_Build(extAddr, coreAddr, pGameDLL, pid) then
            set wsFailRva = WS_ExtPayload_GetFailRVA()
            call FreePersistentProcessMemory127a(coreAddr)
            call FreePersistentProcessMemory127a(extAddr)
            set wsStatusStage = 14
            return
        endif

        call WS_CorePayload_BindExtHooks(coreAddr, extAddr)
        call WS_ExtPayload_RebindCoreEntrySlots(coreAddr, extAddr)

        if not WS_Compat_PrepareHooks(coreAddr, extAddr) then
            set wsFailRva = 0x0D31D0
            call FreePersistentProcessMemory127a(coreAddr)
            call FreePersistentProcessMemory127a(extAddr)
            set wsStatusStage = 13
            return
        endif

        if not WS_PrepareCoreLedger52(coreAddr, extAddr) or not WS_PreVerifyExtAndCbrRows(extAddr) then
            call FreePersistentProcessMemory127a(coreAddr)
            call FreePersistentProcessMemory127a(extAddr)
            set wsStatusStage = 14
            return
        endif

        // Sync header owner thread & initial user_enabled state before locking RX spans
        call WriteRealMemory(coreAddr + 0x24, 1)
        call WriteRealMemory(coreAddr + 0x30, tid)
        call WriteRealMemory(coreAddr + 0x60, WS_GetFn_VirtualProtect())
        call WriteRealMemory(coreAddr + 0x64, WS_GetFn_FlushInstructionCache())
        call WriteRealMemory(extAddr + 0x18, tid)
        if wsUserEnabled then
            set enVal = 1
        endif
        call WriteRealMemory(coreAddr + 0x1080, enVal)
        if wsHudSidePanelsMode != 0 then
            call WriteRealMemory(extAddr + 0xE0, 1)
        else
            call WriteRealMemory(extAddr + 0xE0, 0)
        endif

        // Harden executable regions & flush I-cache before any outward hook write
        if ChangeMemoryProtection(coreAddr + 0x2000, 0x10000, 0x40) == 0 or ChangeMemoryProtection(coreAddr + 0x12000, 0x1000, 0x20) == 0 or ChangeMemoryProtection(extAddr + WS_EXT_RX_OFFSET, WS_EXT_RX_SIZE, 0x20) == 0 then
            call FreePersistentProcessMemory127a(coreAddr)
            call FreePersistentProcessMemory127a(extAddr)
            set wsStatusStage = 14
            return
        endif
        if not FlushCodeRange(coreAddr, WS_CORE_ALLOC_SIZE) or not FlushCodeRange(extAddr + WS_EXT_RX_OFFSET, WS_EXT_RX_SIZE) then
            call FreePersistentProcessMemory127a(coreAddr)
            call FreePersistentProcessMemory127a(extAddr)
            set wsStatusStage = 14
            return
        endif

        // === Transactional Publication Begins (never VirtualFree after this point) ===
        if not WS_Compat_CommitForeignEdits() then
            call WriteRealMemory(coreAddr + 0x24, 3)
            call WriteRealMemory(extAddr + 0x20, 5)
            set wsStatusStage = 15
            return
        endif

        // Publish 52 core rows (row 51 = 0x09942F RenderGate is published LAST among core sites)
        set i = 0
        loop
            exitwhen i >= 52
            set row = coreAddr + 0x0800 + i * 32
            set rva = ReadRealMemory(row + 0x00)
            set size = ReadRealMemory(row + 0x04)
            if not WS_WriteGamePatch(pGameDLL + rva, row + 0x08, row + 0x10, size) then
                set wsFailRva = rva
                call WS_RollbackPublished(coreAddr, extAddr, coreWritten, 0)
                set wsStatusStage = 15
                return
            endif
            set coreWritten = i + 1
            set i = i + 1
        endloop

        // Publish post-U3 extension sites (0x0BCD3C, 0x0A2730, 0x366950, 0x3669FE, 0x3ABB40, 0x0D667B, optional 0x3A4061)
        set extraCount = ReadRealMemory(extAddr + 0x0F00)
        set i = 0
        loop
            exitwhen i >= extraCount
            set row = extAddr + 0x0F20 + i * 32
            set rva = ReadRealMemory(row + 0x00)
            set size = ReadRealMemory(row + 0x04)
            if not WS_WriteGamePatch(pGameDLL + rva, row + 0x08, row + 0x14, size) then
                set wsFailRva = rva
                call WS_RollbackPublished(coreAddr, extAddr, coreWritten, extWritten)
                set wsStatusStage = 15
                return
            endif
            set extWritten = i + 1
            set i = i + 1
        endloop

        // Mark core READY (state = 2) before arming CBR6 (cbr5_render_gate / maintenance_guard checks core+0x24 == 2)
        call WriteRealMemory(coreAddr + 0x24, 2)

        set cbrPublishFn = WS_ExtPayload_GetCbrPublishAddr(extAddr)
        if cbrPublishFn == 0 or c_call_1(cbrPublishFn, extAddr) != 1 or ReadRealMemory(extAddr + 0x28) != 1 then
            set wsFailRva = ReadRealMemory(extAddr + 0x84)
            call WS_RollbackPublished(coreAddr, extAddr, coreWritten, extWritten)
            set wsStatusStage = 15
            return
        endif

        set wsActiveCore = coreAddr
        set wsActiveExt = extAddr
        call WS_SyncUserEnabledToCore()
        call WS_SyncHudModeToExt()
        set wsStatusStage = 2
    endfunction

    // =========================================================================
    // Public API
    // =========================================================================

    function WidescreenSystem_Init takes nothing returns nothing
        if wsInitialized then
            return
        endif
        set wsInitialized = true

        if not WS_IsBridgeReady() then
            set wsStatusStage = 10
            return
        endif

        if WS_Compat_IsExternalMixPresent() then
            set wsStatusStage = 1
            return
        endif

        if not WS_Compat_CheckGame127aIdentity() then
            set wsStatusStage = 10
            return
        endif

        call ExecuteFunc("WS_ColdInstallWorker")
    endfunction

    function WidescreenSystem_SetEnabled takes boolean flag returns nothing
        set wsUserEnabledExplicit = true
        set wsUserEnabled = flag
        call WS_SyncUserEnabledToCore()
    endfunction

    function WidescreenSystem_IsEnabled takes nothing returns boolean
        return wsUserEnabled
    endfunction

    function WidescreenSystem_SetHudSidePanelsMode takes integer mode returns nothing
        set wsHudSidePanelsExplicit = true
        if mode != 0 then
            set wsHudSidePanelsMode = 1
        else
            set wsHudSidePanelsMode = 0
        endif
        call WS_SyncHudModeToExt()
    endfunction

    function WidescreenSystem_GetHudSidePanelsMode takes nothing returns integer
        return wsHudSidePanelsMode
    endfunction

    // Reforged "平视显示侧栏" / "HUD Sidepanels" checkbox:
    //   true  (default) -> mode 1: show opaque 4-race decorative HUD sidepanels (*UITile05/06Overlay.blp)
    //   false           -> mode 0: hide decorative sidepanels / transparent bottom wings (*UITile05/06.blp, only narrow 4:3 end-cap rim)
    function WidescreenSystem_SetHudSidePanelsEnabled takes boolean showSidePanels returns nothing
        if showSidePanels then
            call WidescreenSystem_SetHudSidePanelsMode(1)
        else
            call WidescreenSystem_SetHudSidePanelsMode(0)
        endif
    endfunction

    function WidescreenSystem_IsHudSidePanelsEnabled takes nothing returns boolean
        return wsHudSidePanelsMode != 0
    endfunction

    // Raw War3WideNative.ini HUDSidePanels boolean alias (true = 1 *UITile05/06Overlay.blp opaque sidepanels, false = 0 *UITile05/06.blp empty bottom wings):
    function WidescreenSystem_SetHudOverlayMode takes boolean useOverlaySidePanels returns nothing
        if useOverlaySidePanels then
            call WidescreenSystem_SetHudSidePanelsMode(1)
        else
            call WidescreenSystem_SetHudSidePanelsMode(0)
        endif
    endfunction

    function WidescreenSystem_IsHudOverlayMode takes nothing returns boolean
        return wsHudSidePanelsMode != 0
    endfunction

    function WidescreenSystem_GetCoreAddress takes nothing returns integer
        return wsActiveCore
    endfunction

    function WidescreenSystem_GetExtAddress takes nothing returns integer
        return wsActiveExt
    endfunction

    function WidescreenSystem_GetStatusStage takes nothing returns integer
        return wsStatusStage
    endfunction

    function WidescreenSystem_GetFailRVA takes nothing returns integer
        return wsFailRva
    endfunction

endlibrary
