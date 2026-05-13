local network = game:GetService("ReplicatedStorage"):WaitForChild("Network")

-- Danh sách nhiều summoner ID
local SUMMONER_IDS = {
    "92024667d35c45c3aef99e3ae444ca69",  -- ID gốc của bạn
    "20e8099f4262467f975079138843cb0a",           -- Thêm ID mới
    -- "id3", "id4", ...                   -- Cứ thêm vào đây
}

print("=== BẮT ĐẦU COIN JAR (NHIỀU ID) ===")

for index, summonerID in ipairs(SUMMONER_IDS) do
    print(string.format("\n🔹 Đang xử lý ID #%d: %s", index, summonerID))
    
    -- 1. Gọi spawn Coin Jar cho summoner hiện tại
    local spawnSuccess, spawnResult = pcall(function()
        return network.CoinJar_Spawn:InvokeServer(summonerID)
    end)

    if not spawnSuccess then
        print("❌ Lỗi CoinJar_Spawn:", spawnResult)
        goto continue  -- hoặc dùng break nếu muốn dừng hẳn
    end

    print("✅ Đã gửi lệnh spawn, kết quả trả về:", spawnResult)

    -- 2. Lấy ID Coin Jar từ kết quả (linh hoạt hơn)
    local coinJarID = nil
    local resultType = typeof(spawnResult)
    
    if resultType == "string" then
        coinJarID = spawnResult
    elseif resultType == "table" then
        -- Thử nhiều key thường gặp
        coinJarID = spawnResult.ID or spawnResult.InstanceID or spawnResult.JarID or spawnResult[1]
        if not coinJarID then
            print("⚠️ Bảng trả về không chứa ID rõ ràng. Nội dung:")
            for k, v in pairs(spawnResult) do
                print("  ", k, "=", v)
            end
            goto continue
        end
        print("📌 Đã trích xuất ID từ bảng:", coinJarID)
    elseif resultType == "Instance" then
        -- Nếu trả về một đối tượng (Model, Part...)
        coinJarID = spawnResult:GetAttribute("JarID") or spawnResult.Name
        if not coinJarID then
            print("⚠️ Không tìm thấy ID từ Instance. Tên:", spawnResult.Name)
            goto continue
        end
        print("📌 Lấy ID từ Instance:", coinJarID)
    else
        print("⚠️ Kiểu dữ liệu không mong đợi:", resultType)
        goto continue
    end

    print("🎯 ID Coin Jar:", coinJarID)

    -- 3. Lấy dữ liệu phần thưởng (có thử lại nếu lỗi)
    local dataSuccess, dataResult = pcall(function()
        return network["Random Events: Request Coin Jar Data"]:InvokeServer(coinJarID)
    end)

    if dataSuccess then
        print("📦 Dữ liệu Coin Jar:", dataResult)
    else
        print("❌ Lỗi lấy dữ liệu:", dataResult)
        -- Có thể thử chờ rồi gọi lại nếu lỗi network
    end

    -- (Tùy chọn) Delay nhẹ để tránh spam server
    -- wait(0.5)  -- nếu dùng trong LocalScript, nên dùng task.wait(0.5)

    ::continue::
end

print("\n=== HOÀN TẤT TẤT CẢ ===")
