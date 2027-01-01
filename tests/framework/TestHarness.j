#pragma once
// 独立自动化测试框架（仅在 tests/run_test.lua 构建测试图时注入，不污染正式地图）
// 严格对齐 Arena 项目做法：使用 YDWE EXExecuteScript("require('omgay_test.logger')...") 表达式调用 Lua io.open 实时落盘

library OMGTestHarness

    globals
        private integer TestPassCount = 0
        private integer TestFailCount = 0
        private boolean TestLoggerReady = false
    endglobals

    private function LuaQuote takes string s returns string
        local integer i = 0
        local integer n = StringLength(s)
        local string res = "\""
        local string ch
        loop
            exitwhen i >= n
            set ch = SubString(s, i, i + 1)
            if ch == "\\" or ch == "\"" then
                set res = res + "\\" + ch
            elseif ch == "\n" then
                set res = res + "\\n"
            elseif ch == "\r" then
                set res = res + "\\r"
            elseif ch == "\t" then
                set res = res + "\\t"
            else
                set res = res + ch
            endif
            set i = i + 1
        endloop
        return res + "\""
    endfunction

    function TestInit takes string absLogPath, string suiteName returns nothing
        local string fallbackPath = "log/omgay-test-" + suiteName + ".log"
        local string res
        set TestPassCount = 0
        set TestFailCount = 0

        set res = EXExecuteScript("require('omgay_test.logger').init(" + LuaQuote(absLogPath) + "," + LuaQuote(fallbackPath) + "," + LuaQuote(suiteName) + ")")
        set TestLoggerReady = (res != null and SubString(res, 0, 3) == "OK:")
        call DisplayTextToPlayer(GetLocalPlayer(), 0, 0, "|cff00ff00[OMGTest]|r Init " + suiteName + " -> " + res)
    endfunction

    function TestLog takes string msg returns nothing
        if TestLoggerReady then
            call EXExecuteScript("require('omgay_test.logger').line(" + LuaQuote(msg) + ")")
        endif
        call DisplayTextToPlayer(GetLocalPlayer(), 0, 0, "|cff88ccff[OMGTest]|r " + msg)
    endfunction

    function TestAssertTrue takes string name, boolean cond, string detail returns nothing
        if cond then
            set TestPassCount = TestPassCount + 1
            call TestLog("[PASS] " + name + " | " + detail)
        else
            set TestFailCount = TestFailCount + 1
            call TestLog("[FAIL] " + name + " | " + detail)
        endif
    endfunction

    function TestAssertEqInt takes string name, integer actual, integer expected, string detail returns nothing
        local string info = "actual=" + I2S(actual) + " expected=" + I2S(expected)
        if detail != "" then
            set info = info + " (" + detail + ")"
        endif
        call TestAssertTrue(name, actual == expected, info)
    endfunction

    function TestFinish takes nothing returns nothing
        local string summary = "=== SUMMARY: PASS=" + I2S(TestPassCount) + " FAIL=" + I2S(TestFailCount) + " ==="
        if TestLoggerReady then
            call EXExecuteScript("require('omgay_test.logger').finish(" + I2S(TestPassCount) + "," + I2S(TestFailCount) + ")")
        endif
        call DisplayTextToPlayer(GetLocalPlayer(), 0, 0, "|cffffff00[OMGTest]|r " + summary)
    endfunction

    // 内存只读诊断辅助：读取 CDetectedData 两个计数数组与 Locust 0x08000000 标记位
    function TestGetDetectedCount1 takes unit u, integer pid returns integer
        local integer pDet = GetUnitDetectedData(u)
        if pDet == 0 or pid < 0 or pid > 15 then
            return 0
        endif
        return ReadRealMemory(pDet + 0x2C + pid * 4)
    endfunction

    function TestGetDetectedCount2 takes unit u, integer pid returns integer
        local integer pDet = GetUnitDetectedData(u)
        if pDet == 0 or pid < 0 or pid > 15 then
            return 0
        endif
        return ReadRealMemory(pDet + 0x74 + pid * 4)
    endfunction

    function TestGetLocust0x08Bit takes unit u returns integer
        local integer pData = ConvertHandle(u)
        if pData == 0 then
            return -1
        endif
        set pData = GetAddressLocustFlags(ReadRealMemory(pData + 0x16C), ReadRealMemory(pData + 0x170))
        if pData == 0 then
            return -1
        endif
        if MHMath_IsBitSet(ReadRealMemory(pData + 0x34), 0x08000000) then
            return 1
        endif
        return 0
    endfunction

endlibrary
