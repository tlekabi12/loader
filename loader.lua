if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(2)

local Scripts = {
    [91350038154849]  = "https://raw.githubusercontent.com/tlekabi12/durian-script/refs/heads/main/Tscriptdurian.lua",
    [142823291]       = "https://raw.githubusercontent.com/tlekabi12/mm2/refs/heads/main/Mm2",
    [104549080643413] = "https://raw.githubusercontent.com/tlekabi12/Mhnk-script/main/mhnk.luau",
    [92700843475315]  = "https://raw.githubusercontent.com/tlekabi12/RiverHunter/refs/heads/main/RiverHunter.lua",
    [116750055341696] = "https://raw.githubusercontent.com/tlekabi12/Buddha/refs/heads/main/AmuletRoad.lua",
    [129481103505596] = "https://raw.githubusercontent.com/tlekabi12/SouthNative/refs/heads/main/Native",
}

local url = Scripts[game.PlaceId]
if not url then
    warn("ยังไม่รองรับแมพนี้ PlaceId = " .. tostring(game.PlaceId))
    return
end

local separator = url:find("%?") and "&" or "?"
local finalUrl = url .. separator .. "t=" .. os.time()

local src, lastErr
for attempt = 1, 3 do
    local ok, res = pcall(function() return game:HttpGet(finalUrl) end)
    if ok and type(res) == "string" and #res > 100 then
        src = res
        break
    end
    lastErr = ok and ("ได้ข้อมูลสั้นผิดปกติ (" .. tostring(res and #res) .. " ตัวอักษร)") or res
    warn(("ดึงสคริปต์ไม่สำเร็จ (ครั้งที่ %d/3): %s"):format(attempt, tostring(lastErr)))
    task.wait(2)
end
if not src then return end

local fn, cerr = loadstring(src)
if not fn then
    local _, cutEnd = src:find("\nend%)%(%.%.%.%)")
    if cutEnd then
        local fn2 = loadstring(src:sub(1, cutEnd))
        if fn2 then
            warn("ไฟล์มีโค้ดตกค้างต่อท้าย: ตัดส่วนท้ายออกแล้วรันต่อ")
            fn, cerr = fn2, nil
        end
    end
end
if not fn then
    warn("คอมไพล์สคริปต์ไม่ผ่าน: " .. tostring(cerr))
    return
end

if game.PlaceId == 91350038154849 then
    pcall(function()
        game.Players.LocalPlayer:RequestStreamAroundAsync(Vector3.new(0, 3, 0), 10)
    end)
    local map = workspace:WaitForChild("Map", 20)
    local dw = map and map:WaitForChild("DurianWarehouse", 20)
    if dw then
        dw:WaitForChild("Flex_Guy", 20)
        dw:WaitForChild("ShanaKung", 20)
    end
end

local ok, err = pcall(fn)
if not ok then
    warn("รันสคริปต์ไม่สำเร็จ: " .. tostring(err))
end
