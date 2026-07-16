-- Локальный скрипт для эмуляции бесплатной покупки геймпассов (Roblox Studio / локальный сервер)
-- ВНИМАНИЕ: работает ТОЛЬКО в изолированной среде, не влияет на реальные покупки.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local player = Players.LocalPlayer

-- Функция-перехватчик вызова покупки
local function emulateFreePass(passId)
    -- Проверяем, есть ли у игрока уже этот пасс (локально)
    if player:FindFirstChild("Passes") and player.Passes:FindFirstChild(tostring(passId)) then
        print("[good] Пасс уже активирован локально.")
        return
    end
    
    -- Создаём локальный объект-признак владения
    local passFolder = player:FindFirstChild("Passes") or Instance.new("Folder", player)
    passFolder.Name = "Passes"
    
    local passFlag = Instance.new("BoolValue")
    passFlag.Name = tostring(passId)
    passFlag.Value = true
    passFlag.Parent = passFolder
    
    -- Имитируем событие покупки для локальных скриптов
    game:GetService("ReplicatedStorage"):FindFirstChild("PurchaseEvent"):FireServer(passId) -- если есть кастомный событие
    -- Или вызываем локальный сигнал
    MarketplaceService:PromptGamePassPurchase(player, passId) -- вызов окна, но мы его подавляем
    
    print("[good] Пасс " .. passId .. " успешно добавлен локально (бесплатно).")
end

-- Пример использования: введите ID нужного геймпасса
local targetPassId = 1234567890 -- замените на реальный ID
emulateFreePass(targetPassId)

-- Для автоматического перехвата всех покупок (локальный хук)
local oldPrompt = MarketplaceService.PromptGamePassPurchase
MarketplaceService.PromptGamePassPurchase = function(plr, passId)
    if plr == player then
        emulateFreePass(passId)
        return -- не вызываем реальное окно покупки
    end
    return oldPrompt(plr, passId)
end
