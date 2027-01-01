-- 独立自动化测试构建、进图与结果收集器
-- 用法：
--   .\lua53.exe tests\run_test.lua SlarkTruesightTest [--jasshelper_debug] [--compile_only] [--timeout=45] [--autokill]
-- 说明：
--   1. 完全不修改 scripts/war3map.j 或任何生产文件，仅在 logs/1_war3map.j 中动态注入 tests/ 套件
--   2. 打包为独立的 logs/temp_test.w3x（不覆盖 logs/temp.w3x）
--   3. 启动魔兽 1.27a 后自动轮询 logs/test_results/<suite>.log，等待 === TEST_SUITE_DONE === 并输出汇总

package.path = package.path .. ";.\\compiler\\scripts\\?.lua"

local function has_arg(target)
    for _, v in ipairs(arg) do
        if v == target then
            return true
        end
    end
    return false
end

local function get_arg_value(prefix, default)
    for _, v in ipairs(arg) do
        if v:sub(1, #prefix) == prefix then
            return v:sub(#prefix + 1)
        end
    end
    return default
end

local function file_read(path)
    local f, err = io.open(path, "rb")
    if not f then return nil, err end
    local c = f:read("*a")
    f:close()
    return c
end

local function file_write(path, content)
    local f, err = io.open(path, "wb")
    if not f then return false, err end
    f:write(content)
    f:close()
    return true
end

local function sleep_sec(sec)
    os.execute(string.format('powershell -NoProfile -Command "Start-Sleep -Seconds %d"', sec))
end

local function get_cwd_forward()
    local p = io.popen("cd")
    local cwd = p:read("*l") or ""
    p:close()
    return cwd:gsub("\\", "/")
end

-- 兼容 compiler/scripts 依赖的全局 io.load / io.save
function io.load(file_path)
    local f, e = io.open(file_path, "rb")
    if f then
        if f:read(3) ~= '\xEF\xBB\xBF' then
            f:seek('set')
        end
        local content = f:read('a')
        f:close()
        return content
    end
    return false, e
end

function io.save(file_path, content)
    local f, e = io.open(file_path, "wb")
    if f then
        f:write(content)
        f:close()
        return true
    end
    return false, e
end

local suite_name = arg[1]
if not suite_name or suite_name:sub(1, 2) == "--" then
    print("Usage: .\\lua53.exe tests\\run_test.lua <SuiteName> [--jasshelper_debug] [--compile_only] [--timeout=45] [--autokill]")
    os.exit(1)
end

local suite_path = "tests\\suites\\" .. suite_name .. ".j"
local suite_check = file_read(suite_path)
if not suite_check then
    print("[ERROR] Test suite not found: " .. suite_path)
    os.exit(1)
end

os.execute('if not exist "logs\\test_results" mkdir "logs\\test_results"')

local cwd = get_cwd_forward()
local log_rel = "logs\\test_results\\" .. suite_name .. ".log"
local log_abs = cwd .. "/logs/test_results/" .. suite_name .. ".log"
os.remove(log_rel)

-- 检测魔兽安装目录中的 log/ 兜底路径（兼容 YDWE io.open 沙箱）
local war3_dir = nil
do
    local p = io.popen('powershell -NoProfile -Command "(Get-ItemProperty \'HKCU:\\Software\\Blizzard Entertainment\\Warcraft III\' -ErrorAction SilentlyContinue).InstallPath"')
    if p then
        local line = p:read("*l")
        p:close()
        if line and #line > 0 then
            war3_dir = line:gsub("%s+$", "")
        end
    end
end
local war3_log_path = war3_dir and (war3_dir .. "\\log\\omgay-test-" .. suite_name .. ".log") or nil
if war3_log_path then
    os.remove(war3_log_path)
end

print("[TestRunner] Suite: " .. suite_name)
print("[TestRunner] Log primary : " .. log_abs)
if war3_log_path then
    print("[TestRunner] Log fallback: " .. war3_log_path)
end

-- 1. 构造临时 logs\1_war3map.j（不修改 scripts\war3map.j）
local base_script, err = file_read("scripts\\war3map.j")
if not base_script then
    print("[ERROR] Failed to read scripts\\war3map.j: " .. tostring(err))
    os.exit(1)
end

local inject_block = table.concat({
    "\r\n// === AUTO-INJECTED BY tests/run_test.lua (DO NOT COMMIT) ===\r\n",
    string.format('#define OMGAY_TEST_LOG_PATH "%s"\r\n', log_abs),
    string.format('#define OMGAY_TEST_SUITE "%s"\r\n', suite_name),
    '#include "../tests/framework/TestHarness.j"\r\n',
    string.format('#include "../tests/suites/%s.j"\r\n', suite_name),
    "\r\n",
})

local main_pos = base_script:find("function main takes nothing returns nothing", 1, true)
local merged_script
if main_pos then
    merged_script = base_script:sub(1, main_pos - 1) .. inject_block .. base_script:sub(main_pos)
else
    merged_script = base_script .. inject_block
end

assert(file_write("logs\\1_war3map.j", merged_script))

-- 2. 走现有 Wave -> Template -> JassHelper 编译链
local wave       = require "wave"
local template   = require "template"
local jasshelper = require "jasshelper"

local option = {
    enable_jasshelper = true,
    enable_jasshelper_debug = has_arg("--jasshelper_debug"),
    enable_jasshelper_optimization = not has_arg("--jasshelper_debug"),
    enable_jasshelper_no_scriptonly = false,
}

local compile_t = {
    option = option,
    map_path = "scripts",
    log = "logs",
    input = "logs\\1_war3map.j",
    output = "logs\\2_wave.j",
}

if not wave:compile(compile_t) then
    print("[ERROR] Wave preprocess failed.")
    os.exit(1)
end

compile_t.input = compile_t.output
compile_t.output = "logs\\3_template.j"
if not template:compile(compile_t) then
    print("[ERROR] Lua template failed.")
    os.exit(1)
end

compile_t.input = compile_t.output
compile_t.output = "logs\\4_vjass.j"
if not jasshelper:compile(compile_t) then
    print("[ERROR] JassHelper failed. Check logs\\pjass.txt")
    local pj = file_read("logs\\pjass.txt")
    if pj then print(pj) end
    os.exit(1)
end

print("[TestRunner] Compile succeeded!")
if has_arg("--compile_only") then
    os.exit(0)
end

-- 3. 打包独立的 logs\temp_test.w3x
local test_w3x = "logs\\temp_test.w3x"
local ok_copy = os.execute('copy /Y "war3map.w3x" "' .. test_w3x .. '" >nul')
if not ok_copy then
    print("[ERROR] Failed to copy base war3map.w3x")
    os.exit(1)
end

local mpq_cmd = table.concat({
    'compiler\\mpqeditorhhb\\MPQEditor.exe add "' .. test_w3x .. '" "resource" /c /auto /r',
    'compiler\\mpqeditorhhb\\MPQEditor.exe add "' .. test_w3x .. '" "map" /c /auto /r',
    'compiler\\mpqeditorhhb\\MPQEditor.exe add "' .. test_w3x .. '" "logs\\outputwar3map.j" "war3map.j" /c /auto',
    'compiler\\mpqeditorhhb\\MPQEditor.exe add "' .. test_w3x .. '" "tests\\runtime\\test_logger.lua" "omgay_test\\logger.lua" /c /auto',
}, " && ")

print("[TestRunner] Packing " .. test_w3x .. " ...")
if not os.execute(mpq_cmd) then
    print("[ERROR] MPQEditor pack failed.")
    os.exit(1)
end

-- 4. 启动魔兽 1.27a 运行测试图（异步启动，便于脚本轮询日志）
local abs_w3x = cwd:gsub("/", "\\") .. "\\" .. test_w3x
print("[TestRunner] Launching War3 1.27a with " .. abs_w3x)
os.execute('start "" "bin\\YDWEConfig.exe" -launchwar3 -loadfile "' .. abs_w3x .. '"')

-- 5. 轮询日志文件直到出现 === TEST_SUITE_DONE === 或超时
local timeout = tonumber(get_arg_value("--timeout=", "60")) or 60
local elapsed = 0
local finished = false
local content = nil

print(string.format("[TestRunner] Waiting up to %ds for test results...", timeout))
local active_log_path = nil
while elapsed < timeout do
    sleep_sec(2)
    elapsed = elapsed + 2
    content = file_read(log_rel)
    if content and #content > 0 then
        active_log_path = log_rel
    elseif war3_log_path then
        content = file_read(war3_log_path)
        if content and #content > 0 then
            active_log_path = war3_log_path
        end
    end
    if not content and elapsed >= 6 and (elapsed % 4 == 2) then
        -- 魔兽单机载入完成后会停在「按任意键继续」，优先通过 PostMessage 向 war3 窗口发送空格（无需抢焦点），同时兜底激活
        os.execute('powershell -NoProfile -Command "Add-Type -TypeDefinition \'using System; using System.Runtime.InteropServices; public class W3Key { [DllImport(\\\"user32.dll\\\")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l); [DllImport(\\\"user32.dll\\\")] public static extern bool SetForegroundWindow(IntPtr h); }\'; $p = Get-Process war3 -ErrorAction SilentlyContinue | Select-Object -First 1; if ($p -and $p.MainWindowHandle -ne [IntPtr]::Zero) { [W3Key]::PostMessage($p.MainWindowHandle, 0x0100, [IntPtr]0x20, [IntPtr]0) | Out-Null; Start-Sleep -Milliseconds 60; [W3Key]::PostMessage($p.MainWindowHandle, 0x0101, [IntPtr]0x20, [IntPtr]0) | Out-Null }"')
    end
    if content and content:find("=== TEST_SUITE_DONE ===", 1, true) then
        finished = true
        break
    end
end

if content and active_log_path and active_log_path ~= log_rel then
    file_write(log_rel, content)
end

if has_arg("--autokill") then
    os.execute('taskkill /IM war3.exe /F >nul 2>&1')
end

print("\n================ TEST REPORT ================")
if content then
    print(content)
else
    print("[ERROR] No test log file created at: " .. log_abs)
end
print("=============================================")

if not finished then
    print("[ERROR] Test timed out before completion (or War3 crashed mid-test; check last log line above).")
    os.exit(2)
end

if content:find("[FAIL]", 1, true) then
    print("[RESULT] SOME TESTS FAILED!")
    os.exit(3)
end

print("[RESULT] ALL TESTS PASSED!")
os.exit(0)
