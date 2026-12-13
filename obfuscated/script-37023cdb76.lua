local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local AUTO_FARM_URL =
    "https://raw.githubusercontent.com/TestingKnowledge/bot-obfuscator/main/obfuscated/Bloxburg_AutoFarm_Custom_GUI-2a3dfbdb85.lua"
local UNDERSTAND_TIMEOUT = 15

-- Find and click a button
local function waitForButton(getButton, label)
    print("Waiting for " .. label .. "...")

    while true do
        local ok, button = pcall(getButton)

        if ok and button
            and button:IsA("GuiButton")
            and button.Visible
            and button.Active then
            print(label .. " found:", button:GetFullName())
            return button
        end

        task.wait(0.5)
    end
end

local function clickButton(button, label)
    if typeof(firesignal) ~= "function" then
        warn("firesignal unavailable; cannot click " .. label)
        return false
    end

    firesignal(button.Activated)
    print(label .. " clicked!")
    return true
end

-- Find the I Understand button
local function findUnderstandButton()
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            local text = ""

            if obj:IsA("TextButton") then
                text = obj.Text:lower()
            else
                local label = obj:FindFirstChildWhichIsA(
                    "TextLabel", true
                )

                if label then
                    text = label.Text:lower()
                end
            end

            if text:find("i understand", 1, true)
                and obj.Visible
                and obj.Active
                and obj.Interactable ~= false then
                return obj
            end
        end
    end

    return nil
end

-- Click Play if its menu is available
local function clickPlayIfNeeded()
    local houseGui = playerGui:FindFirstChild("HouseSelectionGUI")
    local playMenu = playerGui:FindFirstChild("MainMenuGui")

    if playMenu and not houseGui then
        local playButton = waitForButton(function()
            return playerGui
                :WaitForChild("MainMenuGui")
                :WaitForChild("MainMenu")
                :WaitForChild("ButtonContainer")
                :WaitForChild("Play")
        end, "Play")

        return clickButton(playButton, "Play")
    end

    print("Play already handled; skipping.")
    return true
end

-- 1. Wait for Roblox to load
if not game:IsLoaded() then
    game.Loaded:Wait()
end

print("Roblox loaded.")

-- 2. Check for I Understand for up to UNDERSTAND_TIMEOUT seconds
print("Checking for I Understand (" .. UNDERSTAND_TIMEOUT .. " seconds)...")

local understandButton = nil
local deadline = os.clock() + UNDERSTAND_TIMEOUT

repeat
    understandButton = findUnderstandButton()

    if understandButton then
        break
    end

    task.wait(0.2)
until os.clock() >= deadline

-- 3. Follow the appropriate sequence
if understandButton then
    print("I Understand detected.")

    if not clickButton(understandButton, "I Understand") then
        return
    end

    -- Wait 4 seconds after I Understand
    task.wait(4)

    -- Click Play
    if not clickPlayIfNeeded() then
        return
    end

    -- Wait 4 seconds after Play
    task.wait(4)
else
    print("I Understand not found after " .. UNDERSTAND_TIMEOUT .. " seconds; skipping.")

    -- Click Play immediately
    if not clickPlayIfNeeded() then
        return
    end

    -- Wait 4 seconds after Play
    task.wait(4)
end

-- 4. Click House 1 if selection screen is open
local houseGui = playerGui:FindFirstChild("HouseSelectionGUI")

if not houseGui then
    houseGui = playerGui:WaitForChild("HouseSelectionGUI", 15)
end

if houseGui and houseGui.Enabled then
    local houseButton = waitForButton(function()
        return playerGui
            :WaitForChild("HouseSelectionGUI")
            :WaitForChild("Frame")
            :WaitForChild("Main")
            :WaitForChild("Scroll")
            :WaitForChild("House 1")
            :WaitForChild("Button")
    end, "House 1")

    if not clickButton(houseButton, "House 1") then
        return
    end

    task.wait(4)
else
    print("House selection not open; skipping House 1.")
end

-- 5. Wait for the character to load
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid", 60)
local root = character:WaitForChild("HumanoidRootPart", 60)

if not humanoid or not root then
    warn("Character failed to load; Auto Farm cancelled.")
    return
end

task.wait(5)

-- 6. Execute Auto Farm
print("Loading Auto Farm...")

local success, err = pcall(function()
    local source = game:HttpGet(AUTO_FARM_URL)

    assert(
        type(source) == "string" and #source > 0,
        "Downloaded script is empty"
    )

    local execute = loadstring(source)

    assert(
        type(execute) == "function",
        "Could not compile Auto Farm script"
    )

    execute()
end)

if not success then
    warn("Auto Farm failed:", err)
else
    print("Auto Farm executed successfully!")
end
