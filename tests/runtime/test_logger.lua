-- Runtime Lua logger injected ONLY into test builds (MPQ: omgay_test\logger.lua)
-- 参考 Arena 项目方案：通过 EXExecuteScript("require('omgay_test.logger').xxx(...)") 调用，
-- 每次写入立即 close 落盘，确保即便魔兽崩溃也保留崩溃前最后一条日志。
local M = {}

local log_path = nil

function M.init(abs_path, fallback_rel_path, suite_name)
    local candidates = { abs_path, fallback_rel_path }
    for _, p in ipairs(candidates) do
        if p and #p > 0 then
            local f = io.open(p, "wb")
            if f then
                log_path = p
                f:write("=== SUITE: " .. tostring(suite_name or "unknown") .. " ===\n")
                f:write("=== LOG_PATH: " .. tostring(p) .. " ===\n")
                f:close()
                return "OK:" .. p
            end
        end
    end
    return "ERR:OPEN_ALL_FAILED"
end

function M.line(msg)
    if not log_path then
        return "ERR:NO_PATH"
    end
    local f, err = io.open(log_path, "ab")
    if not f then
        return "ERR:OPEN:" .. tostring(err)
    end
    f:write(tostring(msg) .. "\n")
    f:close()
    return "OK"
end

function M.finish(passed, failed)
    if not log_path then
        return "ERR:NO_PATH"
    end
    local f, err = io.open(log_path, "ab")
    if not f then
        return "ERR:OPEN:" .. tostring(err)
    end
    f:write(string.format("=== SUMMARY: PASS=%d FAIL=%d ===\n", tonumber(passed) or 0, tonumber(failed) or 0))
    f:write("=== TEST_SUITE_DONE ===\n")
    f:close()
    return "OK"
end

return M
