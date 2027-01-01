#pragma once

library WidescreenBridge127a initializer Init requires MemoryBase, AMHGame, AMHGameUI, AMHFrame, AMHMath, AMHDev

    globals
        // Dedicated 8 KiB map-session RWX arena (VirtualProtect'd once at Init)
        integer WSBridgeBlock_block
        integer array l__WSBridgeBlock_block
        private constant integer WS_ARENA_CAPACITY = 0x2000

        private integer wsArenaHead = 0
        private integer wsArenaUsed = 0
        private boolean wsBridgeReady = false
        private integer wsRuntimeGeneration = 0

        private integer array wsPow2
        private integer array pStdCall
        private integer array pCCall

        private integer wsScratch16 = 0
        private integer wsMbiScratch = 0
        private integer wsStringRing = 0
        private integer wsStringSlot = 0

        private string array wsAsciiChar
        private integer array wsAsciiCode

        // Resolved Win32 & OpenGL32 entry points
        private integer pFnGetModuleHandleA = 0
        private integer pFnGetProcAddress = 0
        private integer pFnVirtualAlloc = 0
        private integer pFnVirtualFree = 0
        private integer pFnVirtualProtect = 0
        private integer pFnVirtualQuery = 0
        private integer pFnFlushInstructionCache = 0
        private integer pFnGetCurrentProcessId = 0
        private integer pFnGetCurrentThreadId = 0
        private integer pFnGetTickCount = 0

        private integer pFnGlGetIntegerv = 0
        private integer pFnGlClearColor = 0
        private integer pFnGlGetDoublev = 0
        private integer pFnGlGetFloatv = 0
        private integer pFnGlClearDepth = 0
    endglobals

    function s__WSBridgeBlock_initSize takes nothing returns nothing
        local integer lastIndex = (WS_ARENA_CAPACITY - 1) / 4
        set l__WSBridgeBlock_block[lastIndex] = 0
    endfunction

    function s__WSBridgeBlock_typecast takes nothing returns nothing
        local integer WSBridgeBlock_block
    endfunction

    //# +nosemanticerror
    private function WS_ResolveArenaHead takes nothing returns integer
        call s__WSBridgeBlock_initSize()
        return MHTool_ReadInt(((l__WSBridgeBlock_block)) + (3 * 4))
    endfunction

    // =========================================================================
    // Bitwise & Exact Unsigned 32-bit Helpers (LAA-safe across >= 0x80000000)
    // =========================================================================

    function BitwiseOr takes integer a, integer b returns integer
        return MHMath_BitwiseOr(a, b)
    endfunction

    function BitwiseXor takes integer a, integer b returns integer
        return MHMath_BitwiseXor(a, b)
    endfunction

    function BitwiseNot takes integer a returns integer
        return MHMath_BitwiseNot(a)
    endfunction

    function WS_U32Lt takes integer a, integer b returns boolean
        if (a < 0) == (b < 0) then
            return a < b
        endif
        return a >= 0
    endfunction

    function WS_U32Le takes integer a, integer b returns boolean
        return a == b or WS_U32Lt(a, b)
    endfunction

    function WS_U32Gt takes integer a, integer b returns boolean
        return WS_U32Lt(b, a)
    endfunction

    function WS_U32Ge takes integer a, integer b returns boolean
        return not WS_U32Lt(a, b)
    endfunction

    function WS_U32AddOverflows takes integer a, integer b returns boolean
        return WS_U32Lt(a + b, a)
    endfunction

    function WS_U32Shr takes integer val, integer shift returns integer
        local integer hi
        if shift <= 0 then
            return val
        endif
        if shift >= 32 then
            return 0
        endif
        if shift == 31 then
            if val < 0 then
                return 1
            endif
            return 0
        endif
        if val >= 0 then
            return val / wsPow2[shift]
        endif
        set hi = MHMath_BitwiseAnd(val, 0x7FFFFFFF) / wsPow2[shift]
        return MHMath_BitwiseOr(hi, wsPow2[31 - shift])
    endfunction

    function GetUnsignedByte127a takes integer val, integer idx returns integer
        if idx <= 0 then
            return MHMath_BitwiseAnd(val, 0xFF)
        elseif idx == 1 then
            return MHMath_BitwiseAnd(WS_U32Shr(val, 8), 0xFF)
        elseif idx == 2 then
            return MHMath_BitwiseAnd(WS_U32Shr(val, 16), 0xFF)
        elseif idx == 3 then
            return MHMath_BitwiseAnd(WS_U32Shr(val, 24), 0xFF)
        endif
        return 0
    endfunction

    function PackBytes127a takes integer b0, integer b1, integer b2, integer b3 returns integer
        local integer lo = MHMath_BitwiseAnd(b0, 0xFF) + MHMath_BitwiseAnd(b1, 0xFF) * 0x100 + MHMath_BitwiseAnd(b2, 0xFF) * 0x10000
        local integer hi = MHMath_BitwiseAnd(b3, 0xFF)
        if hi >= 0x80 then
            return MHMath_BitwiseOr(lo + (hi - 0x80) * 0x1000000, -0x7FFFFFFF - 1)
        endif
        return lo + hi * 0x1000000
    endfunction

    // Page-safe byte access: aligns to 4-byte word so page-tail bytes never cross into an unmapped page
    function ReadByte takes integer addr returns integer
        local integer aligned
        local integer idx
        if addr == 0 then
            return 0
        endif
        set aligned = MHMath_BitwiseAnd(addr, -4)
        set idx = MHMath_BitwiseAnd(addr, 3)
        return GetUnsignedByte127a(MHTool_ReadInt(aligned), idx)
    endfunction

    function WriteByte takes integer addr, integer byteVal returns nothing
        local integer aligned
        local integer idx
        local integer w
        local integer b0
        local integer b1
        local integer b2
        local integer b3
        local integer v
        if addr == 0 then
            return
        endif
        set aligned = MHMath_BitwiseAnd(addr, -4)
        set idx = MHMath_BitwiseAnd(addr, 3)
        set w = MHTool_ReadInt(aligned)
        set b0 = GetUnsignedByte127a(w, 0)
        set b1 = GetUnsignedByte127a(w, 1)
        set b2 = GetUnsignedByte127a(w, 2)
        set b3 = GetUnsignedByte127a(w, 3)
        set v = MHMath_BitwiseAnd(byteVal, 0xFF)
        if idx == 0 then
            set b0 = v
        elseif idx == 1 then
            set b1 = v
        elseif idx == 2 then
            set b2 = v
        else
            set b3 = v
        endif
        call MHTool_WriteInt(aligned, PackBytes127a(b0, b1, b2, b3))
    endfunction

    function CopyMemoryBytes takes integer dst, integer src, integer size returns nothing
        local integer i = 0
        if dst == 0 or src == 0 or size <= 0 then
            return
        endif
        loop
            exitwhen i >= size
            call WriteByte(dst + i, ReadByte(src + i))
            set i = i + 1
        endloop
    endfunction

    function ZeroMemoryBytes takes integer dst, integer size returns nothing
        local integer i = 0
        if dst == 0 or size <= 0 then
            return
        endif
        loop
            exitwhen i >= size or MHMath_BitwiseAnd(dst + i, 3) == 0
            call WriteByte(dst + i, 0)
            set i = i + 1
        endloop
        loop
            exitwhen i + 4 > size
            call MHTool_WriteInt(dst + i, 0)
            set i = i + 4
        endloop
        loop
            exitwhen i >= size
            call WriteByte(dst + i, 0)
            set i = i + 1
        endloop
    endfunction

    function EqualMemoryBytes takes integer a, integer b, integer size returns boolean
        local integer i = 0
        if size <= 0 then
            return true
        endif
        if a == 0 or b == 0 then
            return false
        endif
        loop
            exitwhen i >= size
            if ReadByte(a + i) != ReadByte(b + i) then
                return false
            endif
            set i = i + 1
        endloop
        return true
    endfunction

    function SetRealIntoMemory takes real r returns integer
        if wsScratch16 == 0 then
            return 0
        endif
        call MHTool_WriteReal(wsScratch16, r)
        return MHTool_ReadInt(wsScratch16)
    endfunction

    function GetRealFromMemory takes integer i returns real
        if wsScratch16 == 0 then
            return 0.0
        endif
        call MHTool_WriteInt(wsScratch16, i)
        return MHTool_ReadReal(wsScratch16)
    endfunction

    // =========================================================================
    // Map-Session Executable Arena & x86 stdcall / cdecl Callers
    // =========================================================================

    function AllocateExecutableMemory takes integer size returns integer
        local integer aligned
        local integer ptr
        if wsArenaHead == 0 or size <= 0 then
            return 0
        endif
        set aligned = MHMath_BitwiseAnd(size + 7, -8)
        if aligned <= 0 or wsArenaUsed + aligned > WS_ARENA_CAPACITY then
            return 0
        endif
        set ptr = wsArenaHead + wsArenaUsed
        set wsArenaUsed = wsArenaUsed + aligned
        call ZeroMemoryBytes(ptr, aligned)
        return ptr
    endfunction

    private function EnsureStd takes integer n returns integer
        local integer p = pStdCall[n]
        local integer pos = 0
        local integer k
        if p != 0 then
            return p
        endif
        if n == 0 then
            set p = AllocateExecutableMemory(0x0C)
            if p != 0 then
                call WriteRealMemory(p + 0x00, 0xB9519090)
                call WriteRealMemory(p + 0x08, 0xC359D1FF)
            endif
        else
            set p = AllocateExecutableMemory(0x0C + n * 0x08)
            if p != 0 then
                call WriteRealMemory(p + 0x00, 0x68C98B51)
                set pos = 0x08
                set k = n - 1
                loop
                    exitwhen k < 1
                    call WriteRealMemory(p + pos, 0x6890C98B)
                    set pos = pos + 0x08
                    set k = k - 1
                endloop
                call WriteRealMemory(p + pos, 0xB990C98B)
                set pos = pos + 0x08
                call WriteRealMemory(p + pos, 0xC359D1FF)
            endif
        endif
        set pStdCall[n] = p
        return p
    endfunction

    private function EnsureC takes integer n returns integer
        local integer p = pCCall[n]
        local integer pos = 0
        local integer k
        if p != 0 then
            return p
        endif
        if n == 0 then
            set p = AllocateExecutableMemory(0x10)
            if p != 0 then
                call WriteRealMemory(p + 0x00, 0xB9C98B51)
                call WriteRealMemory(p + 0x08, 0xC483D1FF)
                call WriteRealMemory(p + 0x0C, 0xCCC35900)
            endif
        else
            set p = AllocateExecutableMemory(0x10 + n * 0x08)
            if p != 0 then
                call WriteRealMemory(p + 0x00, 0x68C98B51)
                set pos = 0x08
                set k = n - 1
                loop
                    exitwhen k < 1
                    call WriteRealMemory(p + pos, 0x6890C98B)
                    set pos = pos + 0x08
                    set k = k - 1
                endloop
                call WriteRealMemory(p + pos, 0xB990C98B)
                set pos = pos + 0x08
                call WriteRealMemory(p + pos, 0xC483D1FF)
                call WriteRealMemory(p + pos + 0x04, 0xCCC35900 + n * 4)
            endif
        endif
        set pCCall[n] = p
        return p
    endfunction

    function std_call_0 takes integer funcaddr returns integer
        local integer p = EnsureStd(0)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function std_call_1 takes integer funcaddr, integer arg1 returns integer
        local integer p = EnsureStd(1)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg1)
        call WriteRealMemory(p + 0x0C, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function std_call_2 takes integer funcaddr, integer arg1, integer arg2 returns integer
        local integer p = EnsureStd(2)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg2)
        call WriteRealMemory(p + 0x0C, arg1)
        call WriteRealMemory(p + 0x14, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function std_call_3 takes integer funcaddr, integer arg1, integer arg2, integer arg3 returns integer
        local integer p = EnsureStd(3)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg3)
        call WriteRealMemory(p + 0x0C, arg2)
        call WriteRealMemory(p + 0x14, arg1)
        call WriteRealMemory(p + 0x1C, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function std_call_4 takes integer funcaddr, integer arg1, integer arg2, integer arg3, integer arg4 returns integer
        local integer p = EnsureStd(4)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg4)
        call WriteRealMemory(p + 0x0C, arg3)
        call WriteRealMemory(p + 0x14, arg2)
        call WriteRealMemory(p + 0x1C, arg1)
        call WriteRealMemory(p + 0x24, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function c_call_0 takes integer funcaddr returns integer
        local integer p = EnsureC(0)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function c_call_1 takes integer funcaddr, integer arg1 returns integer
        local integer p = EnsureC(1)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg1)
        call WriteRealMemory(p + 0x0C, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function c_call_2 takes integer funcaddr, integer arg1, integer arg2 returns integer
        local integer p = EnsureC(2)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg2)
        call WriteRealMemory(p + 0x0C, arg1)
        call WriteRealMemory(p + 0x14, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function c_call_3 takes integer funcaddr, integer arg1, integer arg2, integer arg3 returns integer
        local integer p = EnsureC(3)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg3)
        call WriteRealMemory(p + 0x0C, arg2)
        call WriteRealMemory(p + 0x14, arg1)
        call WriteRealMemory(p + 0x1C, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    function c_call_4 takes integer funcaddr, integer arg1, integer arg2, integer arg3, integer arg4 returns integer
        local integer p = EnsureC(4)
        if p == 0 or funcaddr == 0 then
            return 0
        endif
        call WriteRealMemory(p + 0x04, arg4)
        call WriteRealMemory(p + 0x0C, arg3)
        call WriteRealMemory(p + 0x14, arg2)
        call WriteRealMemory(p + 0x1C, arg1)
        call WriteRealMemory(p + 0x24, funcaddr)
        return ExecuteBytecode(p)
    endfunction

    // =========================================================================
    // Zero-Typecast Case-Sensitive ASCII String Ring Buffer
    // =========================================================================

    private function WS_RegisterAsciiChar takes string ch, integer codeVal returns nothing
        local integer slot = MHMath_BitwiseAnd(StringHash(ch), 0xFF)
        loop
            exitwhen wsAsciiCode[slot] == 0
            if wsAsciiChar[slot] == ch then
                set wsAsciiCode[slot] = codeVal
                return
            endif
            set slot = MHMath_BitwiseAnd(slot + 1, 0xFF)
        endloop
        set wsAsciiChar[slot] = ch
        set wsAsciiCode[slot] = codeVal
    endfunction

    private function WS_LookupAsciiChar takes string ch returns integer
        local integer slot = MHMath_BitwiseAnd(StringHash(ch), 0xFF)
        loop
            exitwhen wsAsciiCode[slot] == 0
            if wsAsciiChar[slot] == ch then
                return wsAsciiCode[slot]
            endif
            set slot = MHMath_BitwiseAnd(slot + 1, 0xFF)
        endloop
        return 0x3F // '?'
    endfunction

    private function WS_InitAsciiTable takes nothing returns nothing
        local string s1 = "#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ["
        local string s2 = "]^_`abcdefghijklmnopqrstuvwxyz{|}~"
        local integer i = 0
        call WS_RegisterAsciiChar(" ", 32)
        call WS_RegisterAsciiChar("!", 33)
        call WS_RegisterAsciiChar("\"", 34)
        loop
            exitwhen i >= 57
            call WS_RegisterAsciiChar(SubString(s1, i, i + 1), 35 + i)
            set i = i + 1
        endloop
        call WS_RegisterAsciiChar("\\", 92)
        set i = 0
        loop
            exitwhen i >= 34
            call WS_RegisterAsciiChar(SubString(s2, i, i + 1), 93 + i)
            set i = i + 1
        endloop
        call WS_RegisterAsciiChar("\t", 9)
        call WS_RegisterAsciiChar("\n", 10)
        call WS_RegisterAsciiChar("\r", 13)
    endfunction

    function GetStringAddress takes string s returns integer
        local integer baseAddr
        local integer len
        local integer i = 0
        if wsStringRing == 0 or s == null then
            return 0
        endif
        set baseAddr = wsStringRing + wsStringSlot * 256
        set wsStringSlot = MHMath_BitwiseAnd(wsStringSlot + 1, 7)
        set len = StringLength(s)
        if len > 255 then
            set len = 255
        endif
        loop
            exitwhen i >= len
            call WriteByte(baseAddr + i, WS_LookupAsciiChar(SubString(s, i, i + 1)))
            set i = i + 1
        endloop
        call WriteByte(baseAddr + len, 0)
        return baseAddr
    endfunction

    // =========================================================================
    // Win32 Module, Memory & Range Operations
    // =========================================================================

    function GetModuleHandleA takes string moduleName returns integer
        local integer pName
        if pFnGetModuleHandleA == 0 then
            return 0
        endif
        if moduleName == null then
            return std_call_1(pFnGetModuleHandleA, 0)
        endif
        set pName = GetStringAddress(moduleName)
        if pName == 0 then
            return 0
        endif
        return std_call_1(pFnGetModuleHandleA, pName)
    endfunction

    function GetProcAddress takes integer hModule, string procName returns integer
        local integer pName
        if pFnGetProcAddress == 0 or hModule == 0 or procName == null then
            return 0
        endif
        set pName = GetStringAddress(procName)
        if pName == 0 then
            return 0
        endif
        return std_call_2(pFnGetProcAddress, hModule, pName)
    endfunction

    function AllocatePersistentProcessMemory127a takes integer size returns integer
        if pFnVirtualAlloc == 0 or size <= 0 then
            return 0
        endif
        return std_call_4(pFnVirtualAlloc, 0, size, 0x3000, 0x40)
    endfunction

    function FreePersistentProcessMemory127a takes integer addr returns boolean
        if pFnVirtualFree == 0 or addr == 0 then
            return false
        endif
        return std_call_3(pFnVirtualFree, addr, 0, 0x8000) != 0
    endfunction

    function WS_VirtualProtectEx takes integer addr, integer size, integer newProt, integer outOldProtAddr returns boolean
        local integer pOut = outOldProtAddr
        if pFnVirtualProtect == 0 or addr == 0 or size <= 0 then
            return false
        endif
        if pOut == 0 then
            set pOut = wsScratch16 + 4
        endif
        call WriteRealMemory(pOut, 0)
        return std_call_4(pFnVirtualProtect, addr, size, newProt, pOut) != 0
    endfunction

    function ChangeMemoryProtection takes integer addr, integer size, integer newProt returns integer
        if wsScratch16 == 0 then
            return 0
        endif
        if not WS_VirtualProtectEx(addr, size, newProt, wsScratch16 + 4) then
            return 0
        endif
        return ReadRealMemory(wsScratch16 + 4)
    endfunction

    function FlushCodeRange takes integer addr, integer size returns boolean
        if pFnFlushInstructionCache == 0 or addr == 0 or size <= 0 then
            return false
        endif
        return std_call_3(pFnFlushInstructionCache, -1, addr, size) != 0
    endfunction

    function QueryVirtualMemory takes integer addr, integer mbiBuf returns boolean
        local integer buf = mbiBuf
        if pFnVirtualQuery == 0 or addr == 0 then
            return false
        endif
        if buf == 0 then
            set buf = wsMbiScratch
        endif
        if buf == 0 then
            return false
        endif
        return std_call_3(pFnVirtualQuery, addr, buf, 28) == 28
    endfunction

    function GetAllocationBase127a takes integer addr returns integer
        if wsMbiScratch == 0 or WS_U32Lt(addr, 0x10000) then
            return 0
        endif
        if not QueryVirtualMemory(addr, wsMbiScratch) then
            return 0
        endif
        if ReadRealMemory(wsMbiScratch + 0x10) != 0x1000 then
            return 0
        endif
        return ReadRealMemory(wsMbiScratch + 0x04)
    endfunction

    // mode: 0 = readable, 1 = writable, 2 = executable
    function WS_CheckMemoryRange takes integer addr, integer size, integer mode returns boolean
        local integer cur = addr
        local integer endAddr
        local integer iter = 0
        local integer baseAddr
        local integer regionSize
        local integer stateVal
        local integer protVal
        local integer pr
        local integer nextAddr
        if wsMbiScratch == 0 or addr == 0 or size <= 0 then
            return false
        endif
        if WS_U32Lt(addr, 0x10000) or WS_U32AddOverflows(addr, size) then
            return false
        endif
        set endAddr = addr + size
        loop
            exitwhen not WS_U32Lt(cur, endAddr)
            set iter = iter + 1
            if iter > 4096 or not QueryVirtualMemory(cur, wsMbiScratch) then
                return false
            endif
            set baseAddr = ReadRealMemory(wsMbiScratch + 0x00)
            set regionSize = ReadRealMemory(wsMbiScratch + 0x0C)
            set stateVal = ReadRealMemory(wsMbiScratch + 0x10)
            set protVal = ReadRealMemory(wsMbiScratch + 0x14)
            if stateVal != 0x1000 or regionSize == 0 or MHMath_BitwiseAnd(protVal, 0x100) != 0 then
                return false
            endif
            set pr = MHMath_BitwiseAnd(protVal, 0xFF)
            if mode == 2 then
                if pr != 0x20 and pr != 0x40 and pr != 0x80 then
                    return false
                endif
            elseif mode == 1 then
                if pr != 0x04 and pr != 0x08 and pr != 0x40 and pr != 0x80 then
                    return false
                endif
            else
                if pr != 0x02 and pr != 0x04 and pr != 0x08 and pr != 0x20 and pr != 0x40 and pr != 0x80 then
                    return false
                endif
            endif
            if WS_U32Gt(baseAddr, cur) or WS_U32AddOverflows(baseAddr, regionSize) then
                return false
            endif
            set nextAddr = baseAddr + regionSize
            if WS_U32Le(nextAddr, cur) then
                return false
            endif
            if WS_U32Lt(nextAddr, endAddr) then
                set cur = nextAddr
            else
                set cur = endAddr
            endif
        endloop
        return true
    endfunction

    function IsReadableRange127a takes integer addr, integer size returns boolean
        return WS_CheckMemoryRange(addr, size, 0)
    endfunction

    function IsWritableRange127a takes integer addr, integer size returns boolean
        return WS_CheckMemoryRange(addr, size, 1)
    endfunction

    function IsExecutableRange127a takes integer addr, integer size returns boolean
        return WS_CheckMemoryRange(addr, size, 2)
    endfunction

    function IsSameAllocationRange127a takes integer allocBase, integer rva, integer size returns boolean
        local integer cur
        local integer endAddr
        local integer iter = 0
        local integer baseAddr
        local integer regionSize
        local integer nextAddr
        if wsMbiScratch == 0 or allocBase == 0 or rva < 0 or size <= 0 then
            return false
        endif
        if WS_U32AddOverflows(allocBase, rva) then
            return false
        endif
        set cur = allocBase + rva
        if WS_U32AddOverflows(cur, size) then
            return false
        endif
        set endAddr = cur + size
        loop
            exitwhen not WS_U32Lt(cur, endAddr)
            set iter = iter + 1
            if iter > 4096 or not QueryVirtualMemory(cur, wsMbiScratch) then
                return false
            endif
            if ReadRealMemory(wsMbiScratch + 0x10) != 0x1000 or ReadRealMemory(wsMbiScratch + 0x04) != allocBase then
                return false
            endif
            set baseAddr = ReadRealMemory(wsMbiScratch + 0x00)
            set regionSize = ReadRealMemory(wsMbiScratch + 0x0C)
            if regionSize == 0 or WS_U32AddOverflows(baseAddr, regionSize) then
                return false
            endif
            set nextAddr = baseAddr + regionSize
            if WS_U32Le(nextAddr, cur) then
                return false
            endif
            if WS_U32Lt(nextAddr, endAddr) then
                set cur = nextAddr
            else
                set cur = endAddr
            endif
        endloop
        return cur == endAddr
    endfunction

    function GetModuleImageSize127a takes integer modBase returns integer
        local integer pe
        if modBase == 0 or not IsReadableRange127a(modBase, 0x1000) then
            return 0
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(modBase), 0xFFFF) != 0x5A4D then
            return 0
        endif
        set pe = ReadRealMemory(modBase + 0x3C)
        if pe < 0x40 or pe > 0x800 then
            return 0
        endif
        if ReadRealMemory(modBase + pe) != 0x00004550 then
            return 0
        endif
        return ReadRealMemory(modBase + pe + 0x50)
    endfunction

    function IsModuleAddressRange127a takes integer modBase, integer addr, integer size returns boolean
        local integer imgSize
        if modBase == 0 or addr == 0 or size <= 0 then
            return false
        endif
        set imgSize = GetModuleImageSize127a(modBase)
        if imgSize <= 0 or WS_U32Lt(addr, modBase) or WS_U32AddOverflows(modBase, imgSize) or WS_U32AddOverflows(addr, size) then
            return false
        endif
        return WS_U32Le(addr + size, modBase + imgSize)
    endfunction

    function IsWritableMemoryCandidate127a takes nothing returns boolean
        return wsBridgeReady and pGameDLL != 0
    endfunction

    function GetRuntimeGeneration takes nothing returns integer
        return wsRuntimeGeneration
    endfunction

    function GetRawGameUI127a takes nothing returns integer
        local integer ui = MHUI_GetGameUI()
        if ui != 0 then
            return ui
        endif
        if pGameDLL != 0 and IsReadableRange127a(pGameDLL + 0xBE6350, 4) then
            set ui = ReadRealMemory(pGameDLL + 0xBE6350)
            if ui != 0 and IsReadableRange127a(ui, 4) and ReadRealMemory(ui) == pGameDLL + 0x98C3EC then
                return ui
            endif
        endif
        return 0
    endfunction

    function MHFrame_GetByName127a takes string name, integer id returns integer
        return MHFrame_GetByName(name, id)
    endfunction

    function MHFrame_IsCurrentFramePointer127a takes integer pFrame returns boolean
        if pFrame == 0 or pGameDLL == 0 or not IsReadableRange127a(pFrame, 4) then
            return false
        endif
        return IsModuleAddressRange127a(pGameDLL, ReadRealMemory(pFrame), 4)
    endfunction

    // =========================================================================
    // Exported Function Pointer & Process Info Getters
    // =========================================================================

    function WS_IsBridgeReady takes nothing returns boolean
        return wsBridgeReady
    endfunction

    function WS_GetFn_GetModuleHandleA takes nothing returns integer
        return pFnGetModuleHandleA
    endfunction

    function WS_GetFn_GetProcAddress takes nothing returns integer
        return pFnGetProcAddress
    endfunction

    function WS_GetFn_VirtualAlloc takes nothing returns integer
        return pFnVirtualAlloc
    endfunction

    function WS_GetFn_VirtualFree takes nothing returns integer
        return pFnVirtualFree
    endfunction

    function WS_GetFn_GetCurrentProcessId takes nothing returns integer
        return pFnGetCurrentProcessId
    endfunction

    function WS_GetFn_GetCurrentThreadId takes nothing returns integer
        return pFnGetCurrentThreadId
    endfunction

    function WS_GetFn_VirtualQuery takes nothing returns integer
        return pFnVirtualQuery
    endfunction

    function WS_GetFn_VirtualProtect takes nothing returns integer
        return pFnVirtualProtect
    endfunction

    function WS_GetFn_FlushInstructionCache takes nothing returns integer
        return pFnFlushInstructionCache
    endfunction

    function WS_GetFn_GetTickCount takes nothing returns integer
        return pFnGetTickCount
    endfunction

    function WS_GetFn_glGetIntegerv takes nothing returns integer
        return pFnGlGetIntegerv
    endfunction

    function WS_GetFn_glClearColor takes nothing returns integer
        return pFnGlClearColor
    endfunction

    function WS_GetFn_glGetDoublev takes nothing returns integer
        return pFnGlGetDoublev
    endfunction

    function WS_GetFn_glGetFloatv takes nothing returns integer
        return pFnGlGetFloatv
    endfunction

    function WS_GetFn_glClearDepth takes nothing returns integer
        return pFnGlClearDepth
    endfunction

    function WS_GetCurrentProcessId takes nothing returns integer
        if pFnGetCurrentProcessId == 0 then
            return 0
        endif
        return std_call_0(pFnGetCurrentProcessId)
    endfunction

    function WS_GetCurrentThreadId takes nothing returns integer
        if pFnGetCurrentThreadId == 0 then
            return 0
        endif
        return std_call_0(pFnGetCurrentThreadId)
    endfunction

    function WS_GetTickCount takes nothing returns integer
        if pFnGetTickCount == 0 then
            return 0
        endif
        return std_call_0(pFnGetTickCount)
    endfunction

    // =========================================================================
    // Initialization
    // =========================================================================

    private function Init takes nothing returns nothing
        local integer i = 1
        local integer hKernel32 = 0
        local integer hOpenGL32 = 0

        set wsPow2[0] = 1
        loop
            exitwhen i > 30
            set wsPow2[i] = wsPow2[i - 1] * 2
            set i = i + 1
        endloop

        if pGameDLL == 0 then
            set pGameDLL = MHGame_GetGameDLL()
        endif
        if pGameDLL == 0 then
            return
        endif

        set wsArenaHead = WS_ResolveArenaHead()
        if wsArenaHead == 0 then
            return
        endif
        call MHTool_VirtualProtect(wsArenaHead, WS_ARENA_CAPACITY, 0x40)

        set wsScratch16 = AllocateExecutableMemory(0x20)
        set wsMbiScratch = AllocateExecutableMemory(0x20)
        set wsStringRing = AllocateExecutableMemory(0x800)
        if wsScratch16 == 0 or wsMbiScratch == 0 or wsStringRing == 0 then
            return
        endif

        call WS_InitAsciiTable()

        set i = 0
        loop
            exitwhen i > 4
            call EnsureStd(i)
            call EnsureC(i)
            set i = i + 1
        endloop

        // 1.27a Game.dll IAT slots
        set pFnGetModuleHandleA = ReadRealMemory(pGameDLL + 0x94E184)
        set pFnGetProcAddress   = ReadRealMemory(pGameDLL + 0x94E168)
        set pFnVirtualAlloc     = ReadRealMemory(pGameDLL + 0x94E270)
        if pFnGetModuleHandleA == 0 or pFnGetProcAddress == 0 then
            return
        endif

        set hKernel32 = GetModuleHandleA("Kernel32.dll")
        if hKernel32 == 0 then
            set hKernel32 = GetModuleHandleA("KERNEL32.DLL")
        endif
        if hKernel32 == 0 then
            return
        endif

        if pFnVirtualAlloc == 0 then
            set pFnVirtualAlloc = GetProcAddress(hKernel32, "VirtualAlloc")
        endif
        set pFnVirtualFree           = GetProcAddress(hKernel32, "VirtualFree")
        set pFnVirtualProtect        = GetProcAddress(hKernel32, "VirtualProtect")
        set pFnVirtualQuery          = GetProcAddress(hKernel32, "VirtualQuery")
        set pFnFlushInstructionCache = GetProcAddress(hKernel32, "FlushInstructionCache")
        set pFnGetCurrentProcessId   = GetProcAddress(hKernel32, "GetCurrentProcessId")
        set pFnGetCurrentThreadId    = GetProcAddress(hKernel32, "GetCurrentThreadId")
        set pFnGetTickCount          = GetProcAddress(hKernel32, "GetTickCount")

        if pFnVirtualAlloc == 0 or pFnVirtualFree == 0 or pFnVirtualProtect == 0 or pFnVirtualQuery == 0 or pFnFlushInstructionCache == 0 or pFnGetCurrentProcessId == 0 or pFnGetCurrentThreadId == 0 or pFnGetTickCount == 0 then
            return
        endif

        // OpenGL32 symbols for PD2 (optional — never LoadLibrary, only inspect Game.dll IAT & already-loaded opengl32.dll)
        set pFnGlGetIntegerv = ReadRealMemory(pGameDLL + 0x94E4E8)
        set pFnGlClearColor  = ReadRealMemory(pGameDLL + 0x94E4D4)
        set hOpenGL32 = GetModuleHandleA("opengl32.dll")
        if hOpenGL32 == 0 then
            set hOpenGL32 = GetModuleHandleA("OPENGL32.DLL")
        endif
        if hOpenGL32 != 0 then
            if pFnGlGetIntegerv == 0 then
                set pFnGlGetIntegerv = GetProcAddress(hOpenGL32, "glGetIntegerv")
            endif
            if pFnGlClearColor == 0 then
                set pFnGlClearColor = GetProcAddress(hOpenGL32, "glClearColor")
            endif
            set pFnGlGetDoublev = GetProcAddress(hOpenGL32, "glGetDoublev")
            set pFnGlGetFloatv  = GetProcAddress(hOpenGL32, "glGetFloatv")
            set pFnGlClearDepth = GetProcAddress(hOpenGL32, "glClearDepth")
        endif

        set wsRuntimeGeneration = 1
        set wsBridgeReady = true
    endfunction

endlibrary
