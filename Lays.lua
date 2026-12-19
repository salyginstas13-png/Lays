if not game:IsLoaded() then game.Loaded:Wait() end
local P=game:GetService("Players")
local RS=game:GetService("RunService")
local L=game:GetService("Lighting")
local TS=game:GetService("TeleportService")
local W=game:GetService("Workspace")
local CG=game:GetService("CoreGui")
local HS=game:GetService("HttpService")
local St=game:GetService("Stats")
local MS=game:GetService("MarketplaceService")
local UIS=game:GetService("UserInputService")
local SG=game:GetService("StarterGui")
local RepS=game:GetService("ReplicatedStorage")
local TwS=game:GetService("TweenService")
local LP=P.LocalPlayer
while not LP do task.wait() LP=P.LocalPlayer end

local function NotifySys(txt)
    pcall(function() SG:SetCore("SendNotification",{Title="Unverse",Text=tostring(txt),Duration=6}) end)
end

local function GuiRoot()
    local ok,h=pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    if pcall(function() return CG.Name end) then return CG end
    return LP:WaitForChild("PlayerGui")
end

local function CreateLoader()
    for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
        if r then
            pcall(function()
                local old=r:FindFirstChild("Unverse_Loader")
                if old then old:Destroy() end
            end)
        end
    end
    local oldBlur=L:FindFirstChild("Unverse_LoadBlur")
    if oldBlur then pcall(function() oldBlur:Destroy() end) end

    local blur=Instance.new("BlurEffect")
    blur.Name="Unverse_LoadBlur"
    blur.Size=0
    blur.Parent=L

    local gui=Instance.new("ScreenGui")
    gui.Name="Unverse_Loader"
    gui.IgnoreGuiInset=true
    gui.ResetOnSpawn=false
    gui.DisplayOrder=99999
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=GuiRoot()

    local bg=Instance.new("Frame",gui)
    bg.Name="Backdrop"
    bg.Size=UDim2.fromScale(1,1)
    bg.BackgroundColor3=Color3.fromRGB(8,7,9)
    bg.BackgroundTransparency=1
    bg.BorderSizePixel=0
    bg.ZIndex=1

    local box=Instance.new("Frame",gui)
    box.Name="Center"
    box.AnchorPoint=Vector2.new(0.5,0.5)
    box.Position=UDim2.fromScale(0.5,0.515)
    box.Size=UDim2.fromOffset(250,74)
    box.BackgroundTransparency=1
    box.ZIndex=2

    local title=Instance.new("TextLabel",box)
    title.Name="Title"
    title.Size=UDim2.new(1,0,0,36)
    title.Position=UDim2.fromOffset(0,0)
    title.BackgroundTransparency=1
    title.Font=Enum.Font.GothamBlack
    title.Text="UNVERSE"
    title.TextSize=32
    title.TextColor3=Color3.fromRGB(245,245,245)
    title.TextTransparency=1
    title.TextStrokeColor3=Color3.new(0,0,0)
    title.TextStrokeTransparency=1
    title.TextXAlignment=Enum.TextXAlignment.Center
    title.ZIndex=3

    local track=Instance.new("Frame",box)
    track.Name="Track"
    track.Size=UDim2.new(1,0,0,2)
    track.Position=UDim2.fromOffset(0,45)
    track.BackgroundColor3=Color3.fromRGB(255,255,255)
    track.BackgroundTransparency=1
    track.BorderSizePixel=0
    track.ClipsDescendants=true
    track.ZIndex=3
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)

    local fill=Instance.new("Frame",track)
    fill.Name="Fill"
    fill.Size=UDim2.fromScale(0,1)
    fill.BackgroundColor3=Color3.fromRGB(255,255,255)
    fill.BackgroundTransparency=1
    fill.BorderSizePixel=0
    fill.ZIndex=4
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)

    local statusLbl=Instance.new("TextLabel",box)
    statusLbl.Name="Status"
    statusLbl.Size=UDim2.new(0.76,0,0,16)
    statusLbl.Position=UDim2.fromOffset(0,53)
    statusLbl.BackgroundTransparency=1
    statusLbl.Font=Enum.Font.Gotham
    statusLbl.Text="initializing"
    statusLbl.TextSize=11
    statusLbl.TextColor3=Color3.fromRGB(195,195,200)
    statusLbl.TextTransparency=1
    statusLbl.TextXAlignment=Enum.TextXAlignment.Left
    statusLbl.ZIndex=3

    local pctLbl=Instance.new("TextLabel",box)
    pctLbl.Name="Percent"
    pctLbl.Size=UDim2.new(0.24,0,0,16)
    pctLbl.Position=UDim2.new(0.76,0,0,53)
    pctLbl.BackgroundTransparency=1
    pctLbl.Font=Enum.Font.Gotham
    pctLbl.Text="0%"
    pctLbl.TextSize=11
    pctLbl.TextColor3=Color3.fromRGB(195,195,200)
    pctLbl.TextTransparency=1
    pctLbl.TextXAlignment=Enum.TextXAlignment.Right
    pctLbl.ZIndex=3

    local fadeIn=TweenInfo.new(0.32,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
    pcall(function()
        TwS:Create(blur,fadeIn,{Size=24}):Play()
        TwS:Create(bg,fadeIn,{BackgroundTransparency=0.28}):Play()
        TwS:Create(box,fadeIn,{Position=UDim2.fromScale(0.5,0.5)}):Play()
        TwS:Create(title,fadeIn,{TextTransparency=0,TextStrokeTransparency=0.82}):Play()
        TwS:Create(track,fadeIn,{BackgroundTransparency=0.85}):Play()
        TwS:Create(fill,fadeIn,{BackgroundTransparency=0}):Play()
        TwS:Create(statusLbl,fadeIn,{TextTransparency=0.18}):Play()
        TwS:Create(pctLbl,fadeIn,{TextTransparency=0.18}):Play()
    end)

    local alive=true
    local finished=false
    local displayPct=0
    local targetPct=12
    local creepMax=26
    local baseStatus="initializing"
    local conn

    local function StatusByPct(p)
        if p<55 then return "loading interface"
        elseif p<75 then return "loading modules"
        elseif p<90 then return "loading visuals"
        elseif p<99 then return "applying settings"
        else return "Ready" end
    end

    conn=RS.RenderStepped:Connect(function(dt)
        if not alive or finished then return end
        if not gui or not gui.Parent then alive=false return end
        dt=math.clamp(dt,0,0.05)
        if displayPct<targetPct then
            local step=math.max((targetPct-displayPct)*dt*5.5,dt*18)
            displayPct=math.min(targetPct,displayPct+step)
        elseif displayPct<creepMax then
            local remain=creepMax-displayPct
            displayPct=math.min(creepMax,displayPct+math.max(remain*dt*0.85,dt*2.8))
        end
        fill.Size=UDim2.fromScale(displayPct/100,1)
        pctLbl.Text=tostring(math.floor(displayPct+0.5)).."%"
        local dots=math.floor(tick()*2.6)%4
        statusLbl.Text=baseStatus..string.rep(".",dots)
    end)

    local function Cleanup()
        if conn then pcall(function() conn:Disconnect() end) conn=nil end
        if gui then pcall(function() gui:Destroy() end) end
        if blur then pcall(function() blur:Destroy() end) end
    end

    return {
        Set=function(pct,txt,maxCreep)
            if not alive or finished then return end
            if type(pct)=="number" then
                targetPct=math.max(targetPct,math.clamp(pct,0,100))
            end
            if type(maxCreep)=="number" then
                creepMax=math.max(creepMax,math.clamp(maxCreep,targetPct,99))
            elseif type(pct)=="number" then
                creepMax=math.max(creepMax,math.min(99,targetPct))
            end
            if type(txt)=="string" then
                baseStatus=txt
            end
        end,
        Destroy=function()
            alive=false
            finished=true
            Cleanup()
        end,
        Finish=function()
            if not alive or finished then return end
            finished=true
            targetPct=100
            creepMax=100
            if conn then pcall(function() conn:Disconnect() end) conn=nil end
            local startPct=displayPct
            local dur=math.clamp((100-startPct)/95,0.35,0.85)
            local t0=tick()
            while alive and gui and gui.Parent and (tick()-t0)<dur do
                local alpha=math.clamp((tick()-t0)/dur,0,1)
                local eased=1-(1-alpha)^3
                local cur=startPct+(100-startPct)*eased
                fill.Size=UDim2.fromScale(cur/100,1)
                pctLbl.Text=tostring(math.floor(cur+0.5)).."%"
                if cur>=99 then
                    statusLbl.Text="Ready"
                else
                    local dots=math.floor(tick()*2.6)%4
                    statusLbl.Text=StatusByPct(cur)..string.rep(".",dots)
                end
                RS.RenderStepped:Wait()
            end
            if not alive or not gui or not gui.Parent then Cleanup() return end
            fill.Size=UDim2.fromScale(1,1)
            pctLbl.Text="100%"
            statusLbl.Text="Ready"
            task.wait(0.2)
            alive=false
            local fadeOut=TweenInfo.new(0.38,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
            pcall(function()
                TwS:Create(blur,fadeOut,{Size=0}):Play()
                TwS:Create(bg,fadeOut,{BackgroundTransparency=1}):Play()
                TwS:Create(box,fadeOut,{Position=UDim2.fromScale(0.5,0.485)}):Play()
                TwS:Create(title,fadeOut,{TextTransparency=1,TextStrokeTransparency=1}):Play()
                TwS:Create(track,fadeOut,{BackgroundTransparency=1}):Play()
                TwS:Create(fill,fadeOut,{BackgroundTransparency=1}):Play()
                TwS:Create(statusLbl,fadeOut,{TextTransparency=1}):Play()
                TwS:Create(pctLbl,fadeOut,{TextTransparency=1}):Play()
            end)
            task.wait(0.42)
            Cleanup()
        end
    }
end

local Loader=CreateLoader()
task.wait(0.18)
Loader.Set(24,"loading interface",56)

local WindUI=nil
for _,u in ipairs({
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
    "https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/refs/heads/main/main.lua",
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
}) do
    local okGet,body=pcall(function() return game:HttpGet(u) end)
    if okGet and type(body)=="string" and #body>5000 and not body:find("404: Not Found") then
        local fn=loadstring(body)
        if fn then
            local okRun,lib=pcall(fn)
            if okRun and type(lib)=="table" then WindUI=lib break end
        end
    end
end
if not WindUI then
    Loader.Destroy()
    NotifySys("Failed to load WindUI. Check connection / VPN.")
    return
end

Loader.Set(62,"loading modules",74)

xpcall(function()
local FILL_TRANSPARENCY=0.82
local FILL_COLOR=Color3.fromRGB(255,255,255)
local ESP_COLOR=Color3.fromRGB(255,255,255)
local ESP_THICKNESS=1

local ESP_CHAR_HEIGHT=5.85
local ESP_BOX_RATIO=0.58
local ESP_CENTER_OFFSET=Vector3.new(0,-0.175,0)
local ESP_MIN_H_RATIO=0.077
local ESP_MIN_H_ABS=30
local ESP_MAX_H_ABS=42
local ESP_MIN_W_RATIO=0.60
local ESP_MAX_H_SCREEN=1.45
local ESP_MIN_CORNER_PX=5

local AUTO_FARM_SPEED=23.7

local S={
    WalkSpeed=16,
    JumpPower=50,
    FlySpeed=50,
    Fly=false,
    Noclip=false,
    AirJump=false,
    AutoJump=false,
    AutoFarm=false,
    AutoFarmMode="On Back",
    Skybox=false,
    SkyStyle="Cloudy Horizon",
    EspPlayers=false,
    EspBox=false,
    EspFillBox=false,
    ColoredEsp=false,
    EspName=false,
    EspDistance=false,
    EspHealthBar=false,
    EspTracers=false,
    EspMaxDistance=1000,
    ShowMessages=false,
    ShowComments=false,
    Language="English",
    MenuColor=Color3.fromHex("#050505")
}

local LangText={
    ["English"]={
        Main="Main",Combat="Combat",Player="Player",Visuals="Visuals",Misc="Misc",AutoFarm="Auto Farm",Settings="Settings",
        InfoScript="Script Information",InfoPlayer="Player Information",InfoPlace="Place Information",InfoPerf="My FPS & Ping",
        KillAll="Kill All",
        MiscEmpty="No functions in this tab yet",
        AutoFarmToggle="Auto Farm",AutoFarmMode="Auto Farm Mode",
        WalkSpeed="WalkSpeed",JumpPower="Jump Power",FlySpeed="Fly Speed",
        Fly="Fly",Noclip="Noclip",AirJump="Air Jump",AutoJump="Auto Jump",
        Skybox="Custom Skybox",SkyStyle="Skybox Style",
        EspPlayers="Enable ESP",EspBox="Box ESP",
        EspFillBox="Fill Box",ColoredEsp="Colored Esp",
        EspName="Player Name",EspDistance="Distance",EspHealthBar="Health Bar",
        EspTracers="Tracers",EspMaxDistance="Max Distance",
        ShowMessages="Show Messages",ShowComments="Show Comments On Functions",
        Language="Language",MenuColor="Menu Color",
        CfgName="Config Name",CfgPlaceholder="Enter name...",CfgSelect="Select Config",
        CfgSave="Save Config",CfgLoad="Load Config",CfgDelete="Delete Config",
        Unload="Unload Script",Leave="Leave",Rejoin="Rejoin",Respawn="Respawn",
        N_Saved="Config saved: ",N_NotFound="Config not found",N_Loaded="Config loaded: ",
        N_Deleted="Config deleted: ",N_LoadedHub="Unverse loaded!",N_NoKnife="Knife not found"
    },
    ["Русский"]={
        Main="Главная",Combat="Бой",Player="Игрок",Visuals="Визуалы",Misc="Разное",AutoFarm="Авто-фарм",Settings="Настройки",
        InfoScript="Информация о скрипте",InfoPlayer="Информация обо мне",InfoPlace="Информация о плейсе",InfoPerf="Мой FPS и Пинг",
        KillAll="Kill All",
        MiscEmpty="В этом разделе пока нет функций",
        AutoFarmToggle="Auto Farm",AutoFarmMode="Auto Farm Mode",
        WalkSpeed="Скорость (WalkSpeed)",JumpPower="Сила прыжка (Jump Power)",FlySpeed="Скорость полёта (Fly Speed)",
        Fly="Полёт (Fly)",Noclip="Сквозь стены (Noclip)",AirJump="Прыжок в воздухе (Air Jump)",AutoJump="Автопрыжок (Auto Jump)",
        Skybox="Кастомное небо",SkyStyle="Стиль неба",
        EspPlayers="Включить ESP",EspBox="Бокс (Box ESP)",
        EspFillBox="Заливка бокса (Fill Box)",ColoredEsp="Colored Esp (цвет роли)",
        EspName="Ник игрока",EspDistance="Дистанция",EspHealthBar="Полоска здоровья",
        EspTracers="Линии (Tracers)",EspMaxDistance="Макс. дистанция",
        ShowMessages="Показывать уведомления",ShowComments="Показывать описания функций",
        Language="Язык",MenuColor="Цвет меню",
        CfgName="Имя конфига",CfgPlaceholder="Введите имя...",CfgSelect="Выбор конфига",
        CfgSave="Сохранить конфиг",CfgLoad="Загрузить конфиг",CfgDelete="Удалить конфиг",
        Unload="Выгрузить скрипт",Leave="Выйти с сервера",Rejoin="Перезайти",Respawn="Возродиться",
        N_Saved="Конфиг сохранен: ",N_NotFound="Конфиг не найден",N_Loaded="Конфиг загружен: ",
        N_Deleted="Конфиг удален: ",N_LoadedHub="Unverse успешно загружен!",N_NoKnife="Нож не найден"
    },
    ["العربية"]={
        Main="الرئيسية",Combat="القتال",Player="اللاعب",Visuals="المرئيات",Misc="متنوعات",AutoFarm="التجميع التلقائي",Settings="الإعدادات",
        InfoScript="معلومات السكربت",InfoPlayer="معلوماتي",InfoPlace="معلومات الماب",InfoPerf="الفريمات والبنق",
        KillAll="Kill All",
        MiscEmpty="لا توجد ميزات في هذا القسم حالياً",
        AutoFarmToggle="Auto Farm",AutoFarmMode="Auto Farm Mode",
        WalkSpeed="سرعة المشي",JumpPower="قوة القفز",FlySpeed="سرعة الطيران",
        Fly="طيران",Noclip="اختراق الجدران (Noclip)",AirJump="قفز في الهواء",AutoJump="قفز تلقائي",
        Skybox="سماء مخصصة",SkyStyle="نمط السماء",
        EspPlayers="تفعيل الكشف (ESP)",EspBox="مربع الكشف",
        EspFillBox="تعبئة المربع",ColoredEsp="لون التعبئة حسب الدور",
        EspName="اسم اللاعب",EspDistance="المسافة",EspHealthBar="شريط الصحة",
        EspTracers="خطوط التتبع",EspMaxDistance="أقصى مسافة",
        ShowMessages="إظهار الإشعارات",ShowComments="إظهار وصف الميزات",
        Language="اللغة",MenuColor="لون القائمة",
        CfgName="اسم الإعداد",CfgPlaceholder="أدخل الاسم...",CfgSelect="اختر الإعداد",
        CfgSave="حفظ الإعداد",CfgLoad="تحميل الإعداد",CfgDelete="حذف الإعداد",
        Unload="إيقاف السكربت",Leave="مغادرة السيرفر",Rejoin="إعادة الانضمام",Respawn="إعادة الظهور",
        N_Saved="تم حفظ الإعداد: ",N_NotFound="الإعداد غير موجود",N_Loaded="تم تحميل الإعداد: ",
        N_Deleted="تم حذف الإعداد: ",N_LoadedHub="تم تحميل Unverse بنجاح!",N_NoKnife="السكين غير موجود"
    }
}

local DescText={
    ["English"]={
        KillAll="Attack alive players using knife remotes",
        AutoFarmToggle="Noclip flight to nearest coin at 23.7 speed facing it",
        AutoFarmMode="Choose On Back or Standing posture while farming",
        WalkSpeed="Adjust character movement speed (10-100)",
        JumpPower="Adjust character jump power (40-200)",
        FlySpeed="Adjust flight speed (15-150)",
        Fly="Infinite Yield style flight",
        Noclip="Walk through walls and solid objects",
        AirJump="Jump infinitely in mid-air",
        AutoJump="Automatically jump continuously on ground",
        Skybox="Enable custom skybox",
        EspPlayers="Master toggle for 2D player ESP",
        EspBox="Show 2D corner box around players",
        EspFillBox="Fill the inside of the ESP box (white by default)",
        ColoredEsp="Color Fill Box by player MM2 role (Red/Blue/Yellow/Green)",
        EspName="Display player name above the box and hide default Roblox names",
        EspDistance="Display distance in meters below the box",
        EspHealthBar="Display health bar on the left side",
        EspTracers="Draw lines from bottom of screen to players",
        EspMaxDistance="Maximum render distance for ESP",
        ShowMessages="Show hub notifications",
        ShowComments="Show descriptions under functions",
        CfgName="New config name",
        CfgSave="Save current settings",
        CfgLoad="Load selected config",
        CfgDelete="Delete selected config",
        Unload="Unload script and restore defaults",
        Leave="Disconnect from server",
        Rejoin="Reconnect to current server",
        Respawn="Respawn your character"
    },
    ["Русский"]={
        KillAll="Атака живых игроков через ремоуты ножа",
        AutoFarmToggle="Полёт с ноуклипом к ближайшей монете на скорости 23.7 лицом к ней",
        AutoFarmMode="Положение персонажа при фарме: On Back или Standing",
        WalkSpeed="Регулировка скорости передвижения (10-100)",
        JumpPower="Регулировка силы прыжка (40-200)",
        FlySpeed="Регулировка скорости полёта (15-150)",
        Fly="Полёт как в Infinite Yield (камера + джойстик/WASD)",
        Noclip="Позволяет проходить сквозь стены и объекты",
        AirJump="Позволяет прыгать в воздухе неограниченное число раз",
        AutoJump="Автоматически прыгает при касании земли",
        Skybox="Включить кастомное небо",
        EspPlayers="Главный переключатель 2D ESP игроков",
        EspBox="Отображать угловую 2D рамку вокруг игроков",
        EspFillBox="Заливать внутреннюю область бокса (белая по умолчанию)",
        ColoredEsp="Окрашивает Fill Box в цвет роли игрока в MM2",
        EspName="Показывать ник игрока над боксом и скрывать стандартные ники Roblox",
        EspDistance="Показывать дистанцию под боксом",
        EspHealthBar="Показывать полоску здоровья слева от бокса",
        EspTracers="Линии от низа экрана к игрокам",
        EspMaxDistance="Максимальная дистанция отображения ESP",
        ShowMessages="Показывать уведомления хаба",
        ShowComments="Показывать описания под функциями",
        CfgName="Имя нового конфига",
        CfgSave="Сохранить текущие настройки",
        CfgLoad="Загрузить выбранный конфиг",
        CfgDelete="Удалить выбранный конфиг",
        Unload="Полностью выгрузить скрипт",
        Leave="Выйти с сервера",
        Rejoin="Перезайти на сервер",
        Respawn="Возродиться"
    },
    ["العربية"]={
        KillAll="مهاجمة اللاعبين الأحياء عبر ريموتات السكين",
        AutoFarmToggle="طيران باختراق الجدران نحو أقرب عملة بسرعة 23.7 مع التوجه إليها",
        AutoFarmMode="وضعية الشخصية أثناء التجميع: On Back أو Standing",
        WalkSpeed="تعديل سرعة حركة اللاعب (10-100)",
        JumpPower="تعديل قوة قفز اللاعب (40-200)",
        FlySpeed="تعديل سرعة الطيران (15-150)",
        Fly="طيران حر مثل Infinite Yield",
        Noclip="يتيح المرور عبر الجدران والعوائق",
        AirJump="القفز في الهواء بلا حدود",
        AutoJump="القفز التلقائي المستمر",
        Skybox="تفعيل السماء المخصصة",
        EspPlayers="المفتاح الرئيسي لكشف اللاعبين 2D",
        EspBox="إظهار مربع زوايا 2D حول اللاعبين",
        EspFillBox="تعبئة داخل مربع الكشف (أبيض افتراضياً)",
        ColoredEsp="تلوين تعبئة المربع حسب دور اللاعب في MM2",
        EspName="إظهار اسم اللاعب فوق المربع وإخفاء أسماء روبلوكس الافتراضية",
        EspDistance="إظهار المسافة أسفل المربع",
        EspHealthBar="إظهار شريط الصحة على اليسار",
        EspTracers="رسم خطوط من أسفل الشاشة إلى اللاعبين",
        EspMaxDistance="أقصى مسافة لعرض الكشف",
        ShowMessages="إظهار إشعارات القائمة",
        ShowComments="إظهار الشرح أسفل كل ميزة",
        CfgName="اسم ملف الإعدادات الجديد",
        CfgSave="حفظ الإعدادات الحالية",
        CfgLoad="تحميل الإعدادات المختارة",
        CfgDelete="حذف الإعدادات المختارة",
        Unload="إيقاف السكربت واستعادة الافتراضي",
        Leave="الخروج من السيرفر",
        Rejoin="إعادة الدخول إلى السيرفر",
        Respawn="إعادة إحياء الشخصية"
    }
}

local ReverseKey={}
for _,tbl in pairs(LangText) do
    for k,v in pairs(tbl) do ReverseKey[v]=k end
end

local function Tr(k)
    local t=LangText[S.Language] or LangText["English"]
    return t[k] or LangText["English"][k] or k
end

local RT={Unloaded=false,Conns={}}
local function Track(c) if c then table.insert(RT.Conns,c) end return c end
local function Notify(m,d) if not RT.Unloaded and S.ShowMessages then pcall(function() WindUI:Notify({Title="Unverse",Content=m,Duration=d or 2.5}) end) end end
local function ToHex(c) return "#"..c:ToHex() end

local function ApplyMenuColor(col)
    if typeof(col)~="Color3" then return end
    S.MenuColor=col
    local h,s,v=col:ToHSV()
    local bg,panel,outline,accent
    if v<=0.08 then
        bg=col
        panel=Color3.fromHSV(h,s,math.min(1,v+0.05))
        outline=Color3.fromHex("#1C1C1C")
        accent=Color3.new(1,1,1)
    else
        bg=Color3.fromHSV(h,math.min(1,s*0.85),math.clamp(v*0.22,0.04,0.25))
        panel=Color3.fromHSV(h,math.min(1,s*0.85),math.clamp(v*0.30,0.07,0.34))
        outline=Color3.fromHSV(h,s,math.clamp(v*0.75,0.25,0.85))
        accent=col
    end
    pcall(function()
        WindUI:AddTheme({
            Name="Unverse_Custom",
            Accent=ToHex(accent),
            Dialog=ToHex(bg),
            Outline=ToHex(outline),
            Text="#FFFFFF",
            Placeholder="#8A8A8A",
            Background=ToHex(bg),
            Button=ToHex(panel),
            Icon=ToHex(accent),
            Toggle=ToHex(col),
            Slider=ToHex(col),
            Checkbox=ToHex(col),
            PanelBackground=ToHex(panel),
            ElementBackground=ToHex(panel),
            WindowBackground=ToHex(bg),
            WindowShadow="#000000"
        })
        WindUI:SetTheme("Unverse_Custom")
    end)
end

ApplyMenuColor(S.MenuColor)

local Window=WindUI:CreateWindow({
    Title="Unverse",Icon="zap",Author="Murder Mystery 2",Size=UDim2.fromOffset(550,410),Transparent=true,Theme="Unverse_Custom",Resizable=true,SideBarWidth=165,
    OpenButton={Title="Unverse",Icon="zap",CornerRadius=UDim.new(1,0),StrokeThickness=2,Color=ColorSequence.new(Color3.fromHex("#050505"),Color3.fromHex("#050505")),OnlyMobile=false,Enabled=true,Draggable=true}
})

local Tabs={
    Main=Window:Tab({Title=Tr("Main"),Icon="house"}),
    Combat=Window:Tab({Title=Tr("Combat"),Icon="swords"}),
    Player=Window:Tab({Title=Tr("Player"),Icon="user"}),
    Visuals=Window:Tab({Title=Tr("Visuals"),Icon="eye"}),
    Misc=Window:Tab({Title=Tr("Misc"),Icon="wrench"}),
    AutoFarm=Window:Tab({Title=Tr("AutoFarm"),Icon="coins"}),
    Settings=Window:Tab({Title=Tr("Settings"),Icon="settings"})
}
local UI={}

local function FormatNum(n)
    local s=tostring(math.floor(tonumber(n) or 0))
    return s:reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")
end

local InfoState={
    PlaceName="...",
    PlaceOnline="...",
    Exec=(type(identifyexecutor)=="function" and (select(1,pcall(identifyexecutor)) and identifyexecutor())) or (type(getexecutorname)=="function" and (select(1,pcall(getexecutorname)) and getexecutorname())) or "Mobile",
    Fps=60,
    Ping=0
}

task.spawn(function()
    local ok,info=pcall(function() return MS:GetProductInfo(game.PlaceId) end)
    if ok and type(info)=="table" and info.Name then
        InfoState.PlaceName=info.Name
    end
end)

task.spawn(function()
    local univId=game.GameId
    if not univId or univId==0 then
        local okU,rawU=pcall(function() return game:HttpGet("https://apis.roblox.com/universes/v1/places/"..tostring(game.PlaceId).."/universe") end)
        if okU and type(rawU)=="string" then
            local okD,decU=pcall(function() return HS:JSONDecode(rawU) end)
            if okD and type(decU)=="table" and decU.universeId then univId=decU.universeId end
        end
    end
    while not RT.Unloaded do
        if univId and univId>0 then
            local okG,rawG=pcall(function() return game:HttpGet("https://games.roblox.com/v1/games?universeIds="..tostring(univId)) end)
            if okG and type(rawG)=="string" then
                local okJ,decG=pcall(function() return HS:JSONDecode(rawG) end)
                if okJ and type(decG)=="table" and type(decG.data)=="table" and decG.data[1] and decG.data[1].playing~=nil then
                    InfoState.PlaceOnline=FormatNum(decG.data[1].playing)
                end
            end
        end
        task.wait(15)
    end
end)

local function BuildMainDescriptions()
    local lang=S.Language
    local pCount=#P:GetPlayers()
    local maxP=P.MaxPlayers
    if lang=="Русский" then
        return
            string.format("Ник: %s\nВозраст аккаунта: %d дн.\nИнжектор: %s",LP.DisplayName,LP.AccountAge,tostring(InfoState.Exec)),
            string.format("Плейс: %s\nОнлайн в плейсе: %s\nИгроков на сервере: %d / %d",InfoState.PlaceName,tostring(InfoState.PlaceOnline),pCount,maxP),
            string.format("Мой FPS: %d FPS\nМой пинг: %d ms",InfoState.Fps,InfoState.Ping),
            "Релиз: 1 декабря\nБезопасность: Нет стиллера\nСтатус: Ворк"
    elseif lang=="العربية" then
        return
            string.format("الاسم: %s\nعمر الحساب: %d يوم\nالمشغل: %s",LP.DisplayName,LP.AccountAge,tostring(InfoState.Exec)),
            string.format("الماب: %s\nالمتصلون في الماب: %s\nلاعبو السيرفر: %d / %d",InfoState.PlaceName,tostring(InfoState.PlaceOnline),pCount,maxP),
            string.format("الفريمات (FPS): %d FPS\nالبنق (Ping): %d ms",InfoState.Fps,InfoState.Ping),
            "الإصدار: 1 ديسمبر\nالأمان: بدون ستيلر\nالحالة: يعمل"
    else
        return
            string.format("Name: %s\nAccount Age: %d days\nExecutor: %s",LP.DisplayName,LP.AccountAge,tostring(InfoState.Exec)),
            string.format("Game: %s\nPlace Online: %s\nServer Players: %d / %d",InfoState.PlaceName,tostring(InfoState.PlaceOnline),pCount,maxP),
            string.format("My FPS: %d FPS\nMy Ping: %d ms",InfoState.Fps,InfoState.Ping),
            "Release: December 1\nSecurity: No Stealer\nStatus: Work"
    end
end

local d1,d2,d3,d4=BuildMainDescriptions()
UI.InfoPlayer=Tabs.Main:Paragraph({Title=Tr("InfoPlayer"),Desc=d1,Image="user",ImageSize=22})
UI.InfoPlace=Tabs.Main:Paragraph({Title=Tr("InfoPlace"),Desc=d2,Image="globe",ImageSize=22})
UI.InfoPerf=Tabs.Main:Paragraph({Title=Tr("InfoPerf"),Desc=d3,Image="activity",ImageSize=22})
UI.InfoScript=Tabs.Main:Paragraph({Title=Tr("InfoScript"),Desc=d4,Image="shield",ImageSize=22})

local function UpdateMainInfo()
    local pDesc,plDesc,pfDesc,sDesc=BuildMainDescriptions()
    pcall(function() if UI.InfoPlayer and UI.InfoPlayer.SetDesc then UI.InfoPlayer:SetDesc(pDesc) end end)
    pcall(function() if UI.InfoPlace and UI.InfoPlace.SetDesc then UI.InfoPlace:SetDesc(plDesc) end end)
    pcall(function() if UI.InfoPerf and UI.InfoPerf.SetDesc then UI.InfoPerf:SetDesc(pfDesc) end end)
    pcall(function() if UI.InfoScript and UI.InfoScript.SetDesc then UI.InfoScript:SetDesc(sDesc) end end)
end

local function GetChar(p)
    p=p or LP
    local c=p.Character
    if not c then return nil end
    return c,c:FindFirstChildOfClass("Humanoid"),c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart
end

-- Combat Tab: Kill All (remotes, no slider)
local KillingAll=false
local function FindKnife()
    local c=LP.Character
    local bp=LP:FindFirstChildOfClass("Backpack")
    local function match(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local n=tool.Name:lower()
        return n=="knife" or n:find("knife",1,true) or tool:FindFirstChild("Stab",true)~=nil
    end
    if c then
        for _,t in ipairs(c:GetChildren()) do if match(t) then return t end end
    end
    if bp then
        for _,t in ipairs(bp:GetChildren()) do if match(t) then return t end end
    end
    return nil
end

local function FireKnifeRemotes(knife,targetHrp,handle)
    pcall(function() knife:Activate() end)
    for _,d in ipairs(knife:GetDescendants()) do
        if d:IsA("RemoteEvent") then
            local n=d.Name:lower()
            if n=="stab" or n=="slash" or n:find("stab",1,true) or n:find("slash",1,true) then
                pcall(function()
                    d:FireServer("Down")
                    d:FireServer("Slash")
                    if targetHrp then d:FireServer(targetHrp) end
                end)
            end
        elseif d:IsA("RemoteFunction") and targetHrp then
            local n=d.Name:lower()
            if n:find("stab",1,true) or n:find("hit",1,true) then
                pcall(function() d:InvokeServer(targetHrp) end)
            end
        end
    end
    if targetHrp and handle and type(firetouchinterest)=="function" then
        pcall(function()
            firetouchinterest(targetHrp,handle,0)
            firetouchinterest(targetHrp,handle,1)
        end)
    end
end

local function RunKillAll()
    if KillingAll then return end
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then return end
    local knife=FindKnife()
    if not knife then
        Notify(Tr("N_NoKnife"),2.5)
        return
    end
    KillingAll=true
    task.spawn(function()
        local origCF=hrp.CFrame
        pcall(function()
            if knife.Parent~=c then
                h:EquipTool(knife)
                task.wait(0.08)
            end
            local handle=knife:FindFirstChild("Handle") or knife:FindFirstChildWhichIsA("BasePart") or hrp
            for _,pl in ipairs(P:GetPlayers()) do
                if RT.Unloaded or not KillingAll then break end
                if pl~=LP then
                    local tc,th,thrp=GetChar(pl)
                    if tc and th and thrp and th.Health>0 then
                        local t0=tick()
                        while th.Health>0 and thrp.Parent and (tick()-t0)<0.45 and not RT.Unloaded do
                            hrp.AssemblyLinearVelocity=Vector3.zero
                            hrp.CFrame=CFrame.lookAt(thrp.Position-thrp.CFrame.LookVector*1.8,thrp.Position)
                            FireKnifeRemotes(knife,thrp,handle)
                            RS.Heartbeat:Wait()
                        end
                    end
                end
            end
        end)
        if hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity=Vector3.zero
            hrp.CFrame=origCF
        end
        KillingAll=false
    end)
end

UI.KillAll=Tabs.Combat:Button({Title=Tr("KillAll"),Callback=RunKillAll})

-- Player Tab
local function TriggerJump(h,hrp)
    h.UseJumpPower=true
    h.JumpPower=S.JumpPower
    h.Jump=true
    h:ChangeState(Enum.HumanoidStateType.Jumping)
    local vel=hrp.AssemblyLinearVelocity
    if vel.Y<S.JumpPower*0.85 then
        hrp.AssemblyLinearVelocity=Vector3.new(vel.X,S.JumpPower,vel.Z)
    end
end

local FlyState={BV=nil,BG=nil,Active=false}
local function StopFly()
    FlyState.Active=false
    if FlyState.BV then pcall(function() FlyState.BV:Destroy() end) FlyState.BV=nil end
    if FlyState.BG then pcall(function() FlyState.BG:Destroy() end) FlyState.BG=nil end
    local _,h=GetChar()
    if h then
        h.PlatformStand=false
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function StartFly()
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then return end
    StopFly()
    FlyState.Active=true
    local bg=Instance.new("BodyGyro")
    bg.P=9e4
    bg.MaxTorque=Vector3.new(9e9,9e9,9e9)
    bg.CFrame=hrp.CFrame
    bg.Parent=hrp
    local bv=Instance.new("BodyVelocity")
    bv.Velocity=Vector3.zero
    bv.MaxForce=Vector3.new(9e9,9e9,9e9)
    bv.Parent=hrp
    FlyState.BG=bg
    FlyState.BV=bv
    h.PlatformStand=true
end

local SavedCollide=setmetatable({},{__mode="k"})
local function RestoreCollisions()
    for part,orig in pairs(SavedCollide) do
        if part and part.Parent then
            pcall(function() part.CanCollide=orig end)
        end
    end
    table.clear(SavedCollide)
end

UI.WalkSpeed=Tabs.Player:Slider({Title=Tr("WalkSpeed"),Step=1,Value={Min=10,Max=100,Default=16},Callback=function(v)
    S.WalkSpeed=math.clamp(tonumber(v) or 16,10,100)
    local _,h=GetChar()
    if h then h.WalkSpeed=S.WalkSpeed end
end})

UI.JumpPower=Tabs.Player:Slider({Title=Tr("JumpPower"),Step=1,Value={Min=40,Max=200,Default=50},Callback=function(v)
    S.JumpPower=math.clamp(tonumber(v) or 50,40,200)
    local _,h=GetChar()
    if h then
        h.UseJumpPower=true
        h.JumpPower=S.JumpPower
    end
end})

UI.FlySpeed=Tabs.Player:Slider({Title=Tr("FlySpeed"),Step=1,Value={Min=15,Max=150,Default=50},Callback=function(v)
    S.FlySpeed=math.clamp(tonumber(v) or 50,15,150)
end})

UI.Fly=Tabs.Player:Toggle({Title=Tr("Fly"),Value=false,Callback=function(v)
    S.Fly=v
    if v then StartFly() else StopFly() end
end})

UI.Noclip=Tabs.Player:Toggle({Title=Tr("Noclip"),Value=false,Callback=function(v)
    S.Noclip=v
    if not v then RestoreCollisions() end
end})

UI.AirJump=Tabs.Player:Toggle({Title=Tr("AirJump"),Value=false,Callback=function(v)
    S.AirJump=v
end})

UI.AutoJump=Tabs.Player:Toggle({Title=Tr("AutoJump"),Value=false,Callback=function(v)
    S.AutoJump=v
end})

Track(UIS.JumpRequest:Connect(function()
    if RT.Unloaded or not S.AirJump or S.Fly or S.AutoFarm then return end
    local _,h,hrp=GetChar()
    if h and hrp and h.Health>0 then
        TriggerJump(h,hrp)
    end
end))

Track(RS.Stepped:Connect(function()
    if RT.Unloaded then return end
    if S.Noclip or S.AutoFarm or KillingAll then
        local c=GetChar()
        if c then
            for _,part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    SavedCollide[part]=true
                    part.CanCollide=false
                end
            end
        end
    elseif next(SavedCollide) then
        RestoreCollisions()
    end
end))

Loader.Set(78,"loading visuals",88)

-- Visuals: Custom Skyboxes & 2D ESP
local SavedSky,SavedLight={},nil
local Skies={
    ["Cloudy Horizon"]={"144933338","144931530","144933262","144933244","144933299","144931564",13.5,Color3.fromRGB(155,180,210),Color3.fromRGB(170,195,225)},
    ["Azure Sky"]={"570557514","570557775","570557559","570557620","570557672","570557727",12.5,Color3.fromRGB(145,185,240),Color3.fromRGB(160,200,245)},
    ["Starry Night"]={"12064107","12064152","12064121","12063984","12064115","12064131",0.5,Color3.fromRGB(95,115,155),Color3.fromRGB(115,135,175)},
    ["Anime Clouds"]={"600830446","600831635","600832720","600886090","600833862","600835177",14.0,Color3.fromRGB(165,190,235),Color3.fromRGB(180,205,245)},
    ["Realistic Sunset"]={"323494035","323494368","323494130","323494252","323494067","323493360",17.2,Color3.fromRGB(195,155,135),Color3.fromRGB(215,170,145)},
    ["Sun Glare"]={"271042516","271077243","271042556","271042310","271042467","271077958",14.5,Color3.fromRGB(180,190,205),Color3.fromRGB(200,210,225)},
    ["Cosmic Nebula"]={"159454299","159454296","159454293","159454286","159454300","159454288",14.0,Color3.fromRGB(145,125,190),Color3.fromRGB(160,140,205)},
    ["Deep Space"]={"149397692","149397686","149397697","149397684","149397688","149397690",0.0,Color3.fromRGB(85,95,125),Color3.fromRGB(105,115,145)},
    ["Midnight Aurora"]={"1370717244","1370717336","1370717438","1370717567","1370717697","1370717835",1.2,Color3.fromRGB(90,145,140),Color3.fromRGB(110,165,160)},
    ["Sakura Sky"]={"271042516","271077243","271042556","271042310","271042467","271077958",17.5,Color3.fromRGB(215,165,195),Color3.fromRGB(235,185,215)},
    ["Blood Sky"]={"401664839","401664862","401664901","401664936","401664968","401665003",0.2,Color3.fromRGB(175,85,85),Color3.fromRGB(195,100,100)},
    ["Golden Twilight"]={"187713366","187713376","187713381","187713384","187713391","187713396",17.8,Color3.fromRGB(205,165,120),Color3.fromRGB(225,185,135)}
}

local function UpdateSky()
    if not S.Skybox then
        local cur=L:FindFirstChild("Unverse_Sky") if cur then cur:Destroy() end
        for _,o in ipairs(SavedSky) do if o then o.Parent=L end end
        table.clear(SavedSky)
        if SavedLight then
            L.Ambient,L.OutdoorAmbient,L.ClockTime,L.FogEnd=SavedLight[1],SavedLight[2],SavedLight[3],SavedLight[4]
        end
        SavedLight=nil
        return
    end
    if not SavedLight then
        SavedLight={L.Ambient,L.OutdoorAmbient,L.ClockTime,L.FogEnd}
    end
    for _,ch in ipairs(L:GetChildren()) do
        if ch.Name~="Unverse_Sky" and (ch:IsA("Sky") or ch:IsA("Atmosphere") or ch:IsA("Clouds")) then
            table.insert(SavedSky,ch)
            ch.Parent=nil
        end
    end
    local d=Skies[S.SkyStyle] or Skies["Cloudy Horizon"]
    local sky=L:FindFirstChild("Unverse_Sky") or Instance.new("Sky",L)
    sky.Name="Unverse_Sky"
    local pfx="http://www.roblox.com/asset/?id="
    sky.SkyboxBk,sky.SkyboxDn,sky.SkyboxFt,sky.SkyboxLf,sky.SkyboxRt,sky.SkyboxUp=pfx..d[1],pfx..d[2],pfx..d[3],pfx..d[4],pfx..d[5],pfx..d[6]
    sky.StarCount,sky.SunAngularSize,sky.MoonAngularSize=((S.SkyStyle=="Starry Night" or S.SkyStyle=="Deep Space") and 3000 or 0),16,11
    L.ClockTime,L.FogEnd=d[7],100000
    L.Ambient,L.OutdoorAmbient=d[8],d[9]
end

Track(L.ChildAdded:Connect(function(ch)
    if S.Skybox and not RT.Unloaded and ch.Name~="Unverse_Sky" and (ch:IsA("Sky") or ch:IsA("Atmosphere") or ch:IsA("Clouds")) then
        task.defer(function()
            if S.Skybox and ch and ch.Parent==L then
                table.insert(SavedSky,ch)
                ch.Parent=nil
            end
        end)
    end
end))

local SavedNameProps=setmetatable({},{__mode="k"})
local function SyncDefaultNames()
    local hide=S.EspPlayers and S.EspName and not RT.Unloaded
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP then
            local _,h=GetChar(pl)
            if h then
                if hide then
                    if not SavedNameProps[h] then
                        SavedNameProps[h]={dt=h.DisplayDistanceType,nd=h.NameDisplayDistance}
                    end
                    if h.DisplayDistanceType~=Enum.HumanoidDisplayDistanceType.None then
                        h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
                    end
                    if h.NameDisplayDistance~=0 then
                        h.NameDisplayDistance=0
                    end
                elseif SavedNameProps[h] then
                    local orig=SavedNameProps[h]
                    SavedNameProps[h]=nil
                    pcall(function()
                        h.DisplayDistanceType=orig.dt
                        h.NameDisplayDistance=orig.nd
                    end)
                end
            end
        end
    end
end

local RoleCache={}
local RoleRemote=nil
local RoleColors={
    Murderer=Color3.fromRGB(255,55,55),
    Sheriff=Color3.fromRGB(55,135,255),
    Hero=Color3.fromRGB(255,220,50),
    Innocent=Color3.fromRGB(60,240,100)
}

local function FindRoleRemote()
    if RoleRemote and RoleRemote.Parent then return RoleRemote end
    RoleRemote=RepS:FindFirstChild("GetPlayerData")
    if not RoleRemote then
        local remotes=RepS:FindFirstChild("Remotes")
        local gameplay=remotes and remotes:FindFirstChild("Gameplay")
        if gameplay then
            RoleRemote=gameplay:FindFirstChild("GetPlayerData")
        end
    end
    if not RoleRemote then
        RoleRemote=RepS:FindFirstChild("GetPlayerData",true)
    end
    return RoleRemote
end

local function HasToolKeyword(container,kw)
    if not container then return false end
    for _,ch in ipairs(container:GetChildren()) do
        if ch:IsA("Tool") and ch.Name:lower():find(kw,1,true) then
            return true
        end
    end
    return false
end

local function GetPlayerRole(pl)
    if not pl then return "Innocent" end
    local info=RoleCache[pl.Name]
    if type(info)=="table" and not info.Dead and RoleColors[info.Role] then
        return info.Role
    end
    local c=pl.Character
    local bp=pl:FindFirstChildOfClass("Backpack")
    if HasToolKeyword(c,"knife") or HasToolKeyword(bp,"knife") then
        return "Murderer"
    end
    if HasToolKeyword(c,"gun") or HasToolKeyword(bp,"gun") then
        return "Sheriff"
    end
    return "Innocent"
end

task.spawn(function()
    while not RT.Unloaded do
        if S.EspPlayers and S.ColoredEsp then
            local rem=FindRoleRemote()
            if rem and rem:IsA("RemoteFunction") then
                local ok,data=pcall(function() return rem:InvokeServer() end)
                if ok and type(data)=="table" then
                    RoleCache=data
                end
            end
        end
        task.wait(1.25)
    end
end)

local EspGui=Instance.new("ScreenGui",GuiRoot())
EspGui.Name,EspGui.IgnoreGuiInset,EspGui.ResetOnSpawn,EspGui.DisplayOrder="Unverse_EspOverlay",true,false,990
local EspPool={}

local function CreateEspEntry()
    local root=Instance.new("Frame")
    root.Name="UV_EspBox"
    root.BackgroundTransparency=1
    root.BorderSizePixel=0
    root.Visible=false
    root.Parent=EspGui

    local fill=Instance.new("Frame",root)
    fill.Name="Fill"
    fill.Size=UDim2.fromScale(1,1)
    fill.BorderSizePixel=0
    fill.BackgroundColor3=FILL_COLOR
    fill.BackgroundTransparency=FILL_TRANSPARENCY
    fill.ZIndex=1
    fill.Visible=false

    local corners={}
    for i=1,8 do
        local cf=Instance.new("Frame",root)
        cf.BorderSizePixel=0
        cf.ZIndex=3
        cf.Visible=false
        corners[i]=cf
    end

    local hpBg=Instance.new("Frame",root)
    hpBg.Name="HpBg"
    hpBg.BackgroundColor3=Color3.new(0,0,0)
    hpBg.BackgroundTransparency=0.65
    hpBg.BorderSizePixel=0
    hpBg.ZIndex=2
    hpBg.Visible=false
    local hpFill=Instance.new("Frame",hpBg)
    hpFill.Name="HpFill"
    hpFill.AnchorPoint=Vector2.new(0,1)
    hpFill.Position=UDim2.fromScale(0,1)
    hpFill.Size=UDim2.fromScale(1,1)
    hpFill.BorderSizePixel=0
    hpFill.ZIndex=3

    local nameLbl=Instance.new("TextLabel",root)
    nameLbl.Name="NameLbl"
    nameLbl.AnchorPoint=Vector2.new(0.5,1)
    nameLbl.Size=UDim2.fromOffset(220,16)
    nameLbl.BackgroundTransparency=1
    nameLbl.Font=Enum.Font.GothamMedium
    nameLbl.TextSize=12
    nameLbl.TextStrokeColor3=Color3.new(0,0,0)
    nameLbl.TextStrokeTransparency=0.65
    nameLbl.ZIndex=4
    nameLbl.Visible=false

    local distLbl=Instance.new("TextLabel",root)
    distLbl.Name="DistLbl"
    distLbl.AnchorPoint=Vector2.new(0.5,0)
    distLbl.Size=UDim2.fromOffset(220,14)
    distLbl.BackgroundTransparency=1
    distLbl.Font=Enum.Font.GothamBold
    distLbl.TextSize=10
    distLbl.TextColor3=Color3.fromRGB(245,245,250)
    distLbl.TextStrokeColor3=Color3.new(0,0,0)
    distLbl.TextStrokeTransparency=0.65
    distLbl.ZIndex=4
    distLbl.Visible=false

    local tracer=Instance.new("Frame",EspGui)
    tracer.Name="UV_Tracer"
    tracer.AnchorPoint=Vector2.new(0.5,0.5)
    tracer.BorderSizePixel=0
    tracer.ZIndex=1
    tracer.Visible=false

    return {
        Root=root,
        Fill=fill,
        Corners=corners,
        HpBg=hpBg,
        HpFill=hpFill,
        NameLbl=nameLbl,
        DistLbl=distLbl,
        Tracer=tracer
    }
end

local function HideAllEsp()
    for _,e in ipairs(EspPool) do
        e.Root.Visible=false
        e.Tracer.Visible=false
    end
end

UI.Skybox=Tabs.Visuals:Toggle({Title=Tr("Skybox"),Value=false,Callback=function(v) S.Skybox=v UpdateSky() end})
UI.SkyStyle=Tabs.Visuals:Dropdown({Title=Tr("SkyStyle"),Values={"Cloudy Horizon","Azure Sky","Starry Night","Anime Clouds","Realistic Sunset","Sun Glare","Cosmic Nebula","Deep Space","Midnight Aurora","Sakura Sky","Blood Sky","Golden Twilight"},Value="Cloudy Horizon",Multi=false,AllowNone=false,Callback=function(v) S.SkyStyle=v if S.Skybox then UpdateSky() end end})
UI.EspPlayers=Tabs.Visuals:Toggle({Title=Tr("EspPlayers"),Value=false,Callback=function(v)
    S.EspPlayers=v
    if not v then HideAllEsp() end
    SyncDefaultNames()
end})
UI.EspBox=Tabs.Visuals:Toggle({Title=Tr("EspBox"),Value=false,Callback=function(v) S.EspBox=v end})
UI.EspFillBox=Tabs.Visuals:Toggle({Title=Tr("EspFillBox"),Value=false,Callback=function(v) S.EspFillBox=v end})
UI.ColoredEsp=Tabs.Visuals:Toggle({Title=Tr("ColoredEsp"),Value=false,Callback=function(v) S.ColoredEsp=v end})
UI.EspName=Tabs.Visuals:Toggle({Title=Tr("EspName"),Value=false,Callback=function(v)
    S.EspName=v
    SyncDefaultNames()
end})
UI.EspDistance=Tabs.Visuals:Toggle({Title=Tr("EspDistance"),Value=false,Callback=function(v) S.EspDistance=v end})
UI.EspHealthBar=Tabs.Visuals:Toggle({Title=Tr("EspHealthBar"),Value=false,Callback=function(v) S.EspHealthBar=v end})
UI.EspTracers=Tabs.Visuals:Toggle({Title=Tr("EspTracers"),Value=false,Callback=function(v) S.EspTracers=v end})
UI.EspMaxDistance=Tabs.Visuals:Slider({Title=Tr("EspMaxDistance"),Step=25,Value={Min=50,Max=2000,Default=1000},Callback=function(v)
    S.EspMaxDistance=math.clamp(tonumber(v) or 1000,50,2000)
end})

-- Misc Tab
UI.MiscEmpty=Tabs.Misc:Paragraph({Title=Tr("Misc"),Desc=Tr("MiscEmpty"),Image="info",ImageSize=20})

-- Auto Farm Tab (Auto Farm + Auto Farm Mode: On Back / Standing)
local function StopAutoFarm()
    local _,h,hrp=GetChar()
    if hrp then
        hrp.AssemblyLinearVelocity=Vector3.zero
        hrp.AssemblyAngularVelocity=Vector3.zero
    end
    if h and not S.Fly then
        h.PlatformStand=false
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function FindNearestCoin(origin)
    local root=W:FindFirstChild("CoinContainer",true) or W
    local best,bestDist=nil,math.huge
    for _,d in ipairs(root:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency<0.9 then
            local n=d.Name:lower()
            if n=="coin_server" or n=="coin" or n=="candy" or n:find("coin",1,true) or n:find("candy",1,true) then
                local dist=(d.Position-origin).Magnitude
                if dist<bestDist then
                    bestDist=dist
                    best=d
                end
            end
        end
    end
    return best
end

UI.AutoFarm=Tabs.AutoFarm:Toggle({Title=Tr("AutoFarmToggle"),Value=false,Callback=function(v)
    S.AutoFarm=v
    if not v then StopAutoFarm() end
end})

UI.AutoFarmMode=Tabs.AutoFarm:Dropdown({Title=Tr("AutoFarmMode"),Values={"On Back","Standing"},Value="On Back",Multi=false,AllowNone=false,Callback=function(v)
    local p=type(v)=="table" and (v.Value or v[1]) or v
    if p=="On Back" or p=="Standing" then S.AutoFarmMode=p end
end})

-- Main Render & Heartbeat Loops
local fpsFrames,fpsAccum=0,0
Track(RS.RenderStepped:Connect(function(dt)
    if RT.Unloaded then return end

    if S.EspPlayers then
        local cam=W.CurrentCamera
        local used=0
        if cam then
            local col=ESP_COLOR
            local thick=ESP_THICKNESS
            local vp=cam.ViewportSize
            local camPos=cam.CFrame.Position
            local maxDist=S.EspMaxDistance
            local origin=Vector2.new(vp.X*0.5,vp.Y)
            local fovHalfRad=math.rad(math.clamp(cam.FieldOfView,10,140))*0.5
            local twoTanHalfFov=2*math.tan(fovHalfRad)
            local minH=math.clamp(math.floor(vp.Y*ESP_MIN_H_RATIO+0.5),ESP_MIN_H_ABS,ESP_MAX_H_ABS)
            local minW=math.floor(minH*ESP_MIN_W_RATIO+0.5)
            local maxH=math.max(minH,math.floor(vp.Y*ESP_MAX_H_SCREEN))

            for _,pl in ipairs(P:GetPlayers()) do
                if pl~=LP then
                    local _,h,hrp=GetChar(pl)
                    if h and hrp and h.Health>0 then
                        local dist=(camPos-hrp.Position).Magnitude
                        if dist<=maxDist then
                            local centerSp=cam:WorldToViewportPoint(hrp.Position+ESP_CENTER_OFFSET)
                            local depth=centerSp.Z
                            if depth>0.5 then
                                local pxPerStud=vp.Y/math.max(0.5,depth*twoTanHalfFov)
                                local rawH=ESP_CHAR_HEIGHT*pxPerStud
                                local hPx=math.floor(math.clamp(rawH,minH,maxH)+0.5)
                                local wPx=math.max(minW,math.floor(hPx*ESP_BOX_RATIO+0.5))
                                local left=math.floor(centerSp.X-wPx*0.5+0.5)
                                local top=math.floor(centerSp.Y-hPx*0.5+0.5)
                                if left+wPx>-60 and left<vp.X+60 and top+hPx>-60 and top<vp.Y+60 then
                                    used=used+1
                                    local e=EspPool[used]
                                    if not e then
                                        e=CreateEspEntry()
                                        EspPool[used]=e
                                    end

                                    e.Root.Visible=true
                                    e.Root.Position=UDim2.fromOffset(left,top)
                                    e.Root.Size=UDim2.fromOffset(wPx,hPx)

                                    if S.EspFillBox then
                                        e.Fill.Visible=true
                                        e.Fill.BackgroundTransparency=FILL_TRANSPARENCY
                                        if S.ColoredEsp then
                                            local role=GetPlayerRole(pl)
                                            e.Fill.BackgroundColor3=RoleColors[role] or RoleColors.Innocent
                                        else
                                            e.Fill.BackgroundColor3=FILL_COLOR
                                        end
                                    else
                                        e.Fill.Visible=false
                                    end

                                    if S.EspBox then
                                        local minGapX=math.max(6,math.floor(wPx*0.40))
                                        local minGapY=math.max(8,math.floor(hPx*0.45))
                                        local maxCornerX=math.floor((wPx-minGapX)*0.5)
                                        local maxCornerY=math.floor((hPx-minGapY)*0.5)
                                        local cLen=math.floor(math.min(wPx*0.26,hPx*0.22)+0.5)
                                        cLen=math.clamp(cLen,ESP_MIN_CORNER_PX,math.max(ESP_MIN_CORNER_PX,math.min(maxCornerX,maxCornerY)))
                                        local cr=e.Corners
                                        cr[1].Position=UDim2.fromOffset(0,0) cr[1].Size=UDim2.fromOffset(cLen,thick)
                                        cr[2].Position=UDim2.fromOffset(0,0) cr[2].Size=UDim2.fromOffset(thick,cLen)
                                        cr[3].Position=UDim2.fromOffset(wPx-cLen,0) cr[3].Size=UDim2.fromOffset(cLen,thick)
                                        cr[4].Position=UDim2.fromOffset(wPx-thick,0) cr[4].Size=UDim2.fromOffset(thick,cLen)
                                        cr[5].Position=UDim2.fromOffset(0,hPx-thick) cr[5].Size=UDim2.fromOffset(cLen,thick)
                                        cr[6].Position=UDim2.fromOffset(0,hPx-cLen) cr[6].Size=UDim2.fromOffset(thick,cLen)
                                        cr[7].Position=UDim2.fromOffset(wPx-cLen,hPx-thick) cr[7].Size=UDim2.fromOffset(cLen,thick)
                                        cr[8].Position=UDim2.fromOffset(wPx-thick,hPx-cLen) cr[8].Size=UDim2.fromOffset(thick,cLen)
                                        for i=1,8 do
                                            cr[i].Visible=true
                                            cr[i].BackgroundColor3=col
                                        end
                                    else
                                        for i=1,8 do e.Corners[i].Visible=false end
                                    end

                                    if S.EspHealthBar then
                                        local hpPct=math.clamp(h.Health/math.max(1,h.MaxHealth),0,1)
                                        e.HpBg.Visible=true
                                        e.HpBg.Position=UDim2.fromOffset(-6,0)
                                        e.HpBg.Size=UDim2.fromOffset(3,hPx)
                                        e.HpFill.Size=UDim2.new(1,0,hpPct,0)
                                        e.HpFill.BackgroundColor3=Color3.fromHSV(hpPct*0.33,0.9,1)
                                    else
                                        e.HpBg.Visible=false
                                    end

                                    if S.EspName then
                                        e.NameLbl.Visible=true
                                        e.NameLbl.Position=UDim2.new(0.5,0,0,-3)
                                        e.NameLbl.TextColor3=col
                                        e.NameLbl.Text=pl.DisplayName
                                    else
                                        e.NameLbl.Visible=false
                                    end

                                    if S.EspDistance then
                                        e.DistLbl.Visible=true
                                        e.DistLbl.Position=UDim2.new(0.5,0,1,2)
                                        e.DistLbl.Text=string.format("%dM",math.floor(dist+0.5))
                                    else
                                        e.DistLbl.Visible=false
                                    end

                                    if S.EspTracers then
                                        local p2=Vector2.new(left+wPx*0.5,top+hPx)
                                        local delta=p2-origin
                                        local mid=(origin+p2)*0.5
                                        e.Tracer.Visible=true
                                        e.Tracer.Position=UDim2.fromOffset(mid.X,mid.Y)
                                        e.Tracer.Size=UDim2.fromOffset(delta.Magnitude,thick)
                                        e.Tracer.Rotation=math.deg(math.atan2(delta.Y,delta.X))
                                        e.Tracer.BackgroundColor3=col
                                    else
                                        e.Tracer.Visible=false
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        for i=used+1,#EspPool do
            EspPool[i].Root.Visible=false
            EspPool[i].Tracer.Visible=false
        end
    else
        HideAllEsp()
    end

    if S.AutoFarm and not KillingAll then
        local c,h,hrp=GetChar()
        if c and h and hrp and h.Health>0 then
            local coin=FindNearestCoin(hrp.Position)
            if coin then
                h.PlatformStand=true
                hrp.AssemblyLinearVelocity=Vector3.zero
                hrp.AssemblyAngularVelocity=Vector3.zero
                local delta=coin.Position-hrp.Position
                local dist=delta.Magnitude
                local step=math.min(dist,AUTO_FARM_SPEED*math.clamp(dt or 0.016,0,0.05))
                local nextPos=dist>0.01 and (hrp.Position+delta.Unit*step) or coin.Position
                local lookCF=CFrame.lookAt(nextPos,coin.Position)
                if S.AutoFarmMode=="On Back" then
                    lookCF=lookCF*CFrame.Angles(math.rad(90),0,0)
                end
                hrp.CFrame=lookCF
                if dist<=2.6 and type(firetouchinterest)=="function" then
                    pcall(function()
                        firetouchinterest(hrp,coin,0)
                        firetouchinterest(hrp,coin,1)
                    end)
                end
            end
        end
    elseif S.Fly then
        local c,h,hrp=GetChar()
        local cam=W.CurrentCamera
        if c and h and hrp and h.Health>0 and cam then
            if not FlyState.Active or not FlyState.BV or not FlyState.BV.Parent or not FlyState.BG or not FlyState.BG.Parent then
                StartFly()
            end
            h.PlatformStand=true
            local flySpd=S.FlySpeed
            local md=h.MoveDirection
            local moveVec=Vector3.zero
            if md.Magnitude>0.05 then
                local flatLook=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)
                local flatRight=Vector3.new(cam.CFrame.RightVector.X,0,cam.CFrame.RightVector.Z)
                if flatLook.Magnitude>0.01 and flatRight.Magnitude>0.01 then
                    local fwd=md:Dot(flatLook.Unit)
                    local rgt=md:Dot(flatRight.Unit)
                    moveVec=(cam.CFrame.LookVector*fwd)+(cam.CFrame.RightVector*rgt)
                else
                    moveVec=md
                end
            end
            if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then
                moveVec=moveVec+Vector3.new(0,1,0)
            end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.Q) then
                moveVec=moveVec-Vector3.new(0,1,0)
            end
            if FlyState.BG then FlyState.BG.CFrame=cam.CFrame end
            if FlyState.BV then
                FlyState.BV.Velocity=(moveVec.Magnitude>0.01 and moveVec.Unit or Vector3.zero)*flySpd
            end
        elseif FlyState.Active then
            StopFly()
        end
    elseif FlyState.Active then
        StopFly()
    end

    fpsFrames=fpsFrames+1
    fpsAccum=fpsAccum+dt
    if fpsAccum>=0.45 then
        InfoState.Fps=math.max(1,math.floor((fpsFrames/fpsAccum)+0.5))
        fpsFrames,fpsAccum=0,0
        local ping=0
        pcall(function() ping=math.floor(St.Network.ServerStatsItem["Data Ping"]:GetValue()+0.5) end)
        if ping<=0 then pcall(function() ping=math.floor(LP:GetNetworkPing()*1000+0.5) end) end
        InfoState.Ping=math.max(ping,0)
        UpdateMainInfo()
    end
end))

local LastHbTick,LastAutoJump=0,0
Track(RS.Heartbeat:Connect(function()
    if RT.Unloaded then return end
    local now=tick()
    local _,h,hrp=GetChar()
    if h and hrp and h.Health>0 then
        if S.WalkSpeed~=16 and h.WalkSpeed~=S.WalkSpeed then
            h.WalkSpeed=S.WalkSpeed
        end
        if S.JumpPower~=50 then
            h.UseJumpPower=true
            if h.JumpPower~=S.JumpPower then h.JumpPower=S.JumpPower end
        end
        if S.AutoJump and not S.Fly and not S.AutoFarm and (now-LastAutoJump)>=0.12 then
            local st=h:GetState()
            local grounded=(h.FloorMaterial~=Enum.Material.Air) or (st==Enum.HumanoidStateType.Running) or (st==Enum.HumanoidStateType.RunningNoPhysics) or (st==Enum.HumanoidStateType.Landed)
            if grounded then
                LastAutoJump=now
                TriggerJump(h,hrp)
            end
        end
    end
    if (now-LastHbTick)<0.25 then return end
    LastHbTick=now
    if S.Skybox then
        local d=Skies[S.SkyStyle] or Skies["Cloudy Horizon"]
        L.ClockTime,L.FogEnd=d[7],100000
    end
    if (S.EspPlayers and S.EspName) or next(SavedNameProps) then
        SyncDefaultNames()
    end
end))

local function ApplyComments(show)
    S.ShowComments=show
    local dTbl=DescText[S.Language] or DescText["English"]
    for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
        if r then
            local okDesc,descs=pcall(function() return r:GetDescendants() end)
            if okDesc and descs then
                for _,lbl in ipairs(descs) do
                    if lbl:IsA("TextLabel") then
                        local key=lbl:GetAttribute("UV_Key") or ReverseKey[lbl.Text]
                        if key and dTbl[key] then
                            lbl:SetAttribute("UV_Key",key)
                            local holder=lbl.Parent
                            if holder and holder:IsA("GuiObject") then
                                local custom=holder:FindFirstChild("UV_CustomComment")
                                if show then
                                    if not custom then
                                        custom=Instance.new("TextLabel",holder)
                                        custom.Name,custom.BackgroundTransparency,custom.AutomaticSize="UV_CustomComment",1,Enum.AutomaticSize.Y
                                        custom.Size,custom.Position=UDim2.new(1,0,0,0),UDim2.fromOffset(0,lbl.AbsoluteSize.Y>0 and (lbl.AbsoluteSize.Y+2) or 19)
                                        custom.Font,custom.TextSize,custom.TextColor3=Enum.Font.Gotham,11,Color3.fromRGB(165,165,175)
                                        custom.TextXAlignment,custom.TextWrapped,custom.LayoutOrder=Enum.TextXAlignment.Left,true,lbl.LayoutOrder+1
                                    end
                                    custom.Text,custom.Visible=dTbl[key],true
                                elseif custom then custom:Destroy() end
                            end
                        end
                    end
                end
            end
        end
    end
end

local function ApplyLanguage(lang)
    if not LangText[lang] then lang="English" end
    S.Language=lang
    for k,tab in pairs(Tabs) do
        pcall(function() if tab.SetTitle then tab:SetTitle(Tr(k)) end end)
    end
    for k,el in pairs(UI) do
        if LangText[lang][k] then
            pcall(function() if el.SetTitle then el:SetTitle(Tr(k)) end end)
        end
    end
    pcall(function()
        if UI.MiscEmpty then
            if UI.MiscEmpty.SetTitle then UI.MiscEmpty:SetTitle(Tr("Misc")) end
            if UI.MiscEmpty.SetDesc then UI.MiscEmpty:SetDesc(Tr("MiscEmpty")) end
        end
    end)
    for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
        if r then
            local okDesc,descs=pcall(function() return r:GetDescendants() end)
            if okDesc and descs then
                for _,lbl in ipairs(descs) do
                    if lbl:IsA("TextLabel") then
                        local key=lbl:GetAttribute("UV_Key") or ReverseKey[lbl.Text]
                        if key and LangText[lang][key] then
                            lbl:SetAttribute("UV_Key",key)
                            lbl.Text=Tr(key)
                        end
                    end
                end
            end
        end
    end
    UpdateMainInfo()
    ApplyComments(S.ShowComments)
end

local function WaitForMenuGui(timeout)
    local t0=tick()
    while not RT.Unloaded and (tick()-t0)<(timeout or 1.5) do
        for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
            if r then
                local okKids,kids=pcall(function() return r:GetChildren() end)
                if okKids and kids then
                    for _,scr in ipairs(kids) do
                        if scr:IsA("ScreenGui") and scr.Name~="Unverse_Loader" and scr.Name~="Unverse_EspOverlay" then
                            local okDesc,descs=pcall(function() return scr:GetDescendants() end)
                            if okDesc and descs then
                                for _,d in ipairs(descs) do
                                    if d:IsA("TextLabel") and d.Text=="Unverse" then
                                        return true
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.05)
    end
    return false
end

local function UnloadScript()
    if RT.Unloaded then return end
    RT.Unloaded=true
    KillingAll=false
    S.Skybox,S.Fly,S.Noclip,S.AirJump,S.AutoJump,S.AutoFarm,S.EspPlayers=false,false,false,false,false,false,false
    RestoreCollisions()
    SyncDefaultNames()
    StopFly()
    StopAutoFarm()
    HideAllEsp()
    if Loader and Loader.Destroy then Loader.Destroy() end
    if EspGui then pcall(function() EspGui:Destroy() end) end
    local _,h=GetChar()
    if h then h.WalkSpeed,h.JumpPower=16,50 end
    for _,c in ipairs(RT.Conns) do pcall(function() c:Disconnect() end) end
    table.clear(RT.Conns)
    UpdateSky()
    pcall(function() if Window and Window.Destroy then Window:Destroy() end end)
end

Loader.Set(90,"applying settings",95)

UI.ShowMessages=Tabs.Settings:Toggle({Title=Tr("ShowMessages"),Value=false,Callback=function(v) S.ShowMessages=v end})
UI.ShowComments=Tabs.Settings:Toggle({Title=Tr("ShowComments"),Value=false,Callback=function(v) ApplyComments(v) end})
UI.Language=Tabs.Settings:Dropdown({Title=Tr("Language"),Values={"English","Русский","العربية"},Value="English",Multi=false,AllowNone=false,Callback=function(v) ApplyLanguage(v) end})
UI.MenuColor=Tabs.Settings:Colorpicker({Title=Tr("MenuColor"),Default=S.MenuColor,Callback=function(v) ApplyMenuColor(v) end})

local Cfg={Dir="Unverse_Configs",Mem={},Name="default",Sel="default"}
local function EnsureCfgDir() pcall(function() if isfolder and makefolder and not isfolder(Cfg.Dir) then makefolder(Cfg.Dir) end end) end
EnsureCfgDir()

local function GetCfgList()
    local list,seen={},{}
    EnsureCfgDir()
    pcall(function() if listfiles then for _,f in ipairs(listfiles(Cfg.Dir)) do local n=f:match("([^/\\]+)%.json$") if n and not seen[n] then seen[n]=true table.insert(list,n) end end end end)
    for n,_ in pairs(Cfg.Mem) do if not seen[n] then seen[n]=true table.insert(list,n) end end
    if #list==0 then table.insert(list,"default") end
    return list
end

local function SetElem(el,val)
    if not el then return end
    pcall(function() if el.Set then el:Set(val) end end)
    pcall(function() if el.Select then el:Select(val) end end)
end

local function SaveCfg(name)
    name=(name and name:gsub("[^%w_%-%s]","")) or "default"
    if name=="" then name="default" end
    local dump={}
    for k,v in pairs(S) do
        if typeof(v)=="Color3" then
            dump[k]={__c3=true,r=math.floor(v.R*255+0.5),g=math.floor(v.G*255+0.5),b=math.floor(v.B*255+0.5)}
        else
            dump[k]=v
        end
    end
    local ok,enc=pcall(function() return HS:JSONEncode(dump) end)
    if not ok then return end
    Cfg.Mem[name]=enc
    EnsureCfgDir()
    pcall(function() if writefile then writefile(Cfg.Dir.."/"..name..".json",enc) end end)
    Cfg.Sel=name
    local lst=GetCfgList()
    pcall(function() if UI.CfgSelect and UI.CfgSelect.Refresh then UI.CfgSelect:Refresh(lst) end end)
    SetElem(UI.CfgSelect,name)
    Notify(Tr("N_Saved")..name,2.5)
end

local function LoadCfg(name)
    local raw=Cfg.Mem[name]
    pcall(function() local p=Cfg.Dir.."/"..name..".json" if isfile and readfile and isfile(p) then raw=readfile(p) end end)
    if not raw then Notify(Tr("N_NotFound"),2.5) return end
    local ok,data=pcall(function() return HS:JSONDecode(raw) end)
    if not ok or type(data)~="table" then return end
    for k,v in pairs(data) do
        if S[k]~=nil then
            if type(v)=="table" and v.__c3 then
                S[k]=Color3.fromRGB(v.r or 5,v.g or 5,v.b or 5)
            elseif typeof(S[k])~="Color3" then
                S[k]=v
            end
        end
    end
    if not Skies[S.SkyStyle] then S.SkyStyle="Cloudy Horizon" end
    if not LangText[S.Language] then S.Language="English" end
    if S.AutoFarmMode~="On Back" and S.AutoFarmMode~="Standing" then S.AutoFarmMode="On Back" end
    S.WalkSpeed=math.clamp(tonumber(S.WalkSpeed) or 16,10,100)
    S.JumpPower=math.clamp(tonumber(S.JumpPower) or 50,40,200)
    S.FlySpeed=math.clamp(tonumber(S.FlySpeed) or 50,15,150)
    S.EspMaxDistance=math.clamp(tonumber(S.EspMaxDistance) or 1000,50,2000)
    for k,el in pairs(UI) do if S[k]~=nil then SetElem(el,S[k]) end end
    ApplyMenuColor(S.MenuColor)
    UpdateSky()
    if not S.EspPlayers then HideAllEsp() end
    if not S.Noclip and not S.AutoFarm then RestoreCollisions() end
    SyncDefaultNames()
    if S.Fly then StartFly() else StopFly() end
    if not S.AutoFarm then StopAutoFarm() end
    ApplyLanguage(S.Language)
    Notify(Tr("N_Loaded")..name,2.5)
end

local function DeleteCfg(name)
    Cfg.Mem[name]=nil
    pcall(function() local p=Cfg.Dir.."/"..name..".json" if isfile and delfile and isfile(p) then delfile(p) end end)
    local lst=GetCfgList()
    Cfg.Sel=lst[1] or "default"
    pcall(function() if UI.CfgSelect and UI.CfgSelect.Refresh then UI.CfgSelect:Refresh(lst) end end)
    SetElem(UI.CfgSelect,Cfg.Sel)
    Notify(Tr("N_Deleted")..name,2.5)
end

UI.CfgName=Tabs.Settings:Input({Title=Tr("CfgName"),Value="default",Placeholder=Tr("CfgPlaceholder"),Callback=function(v) if v and v~="" then Cfg.Name=v end end})
UI.CfgSelect=Tabs.Settings:Dropdown({Title=Tr("CfgSelect"),Values=GetCfgList(),Value="default",Multi=false,AllowNone=false,Callback=function(v) Cfg.Sel=v end})
UI.CfgSave=Tabs.Settings:Button({Title=Tr("CfgSave"),Callback=function() SaveCfg(Cfg.Name) end})
UI.CfgLoad=Tabs.Settings:Button({Title=Tr("CfgLoad"),Callback=function() LoadCfg(Cfg.Sel) end})
UI.CfgDelete=Tabs.Settings:Button({Title=Tr("CfgDelete"),Callback=function() DeleteCfg(Cfg.Sel) end})
UI.Unload=Tabs.Settings:Button({Title=Tr("Unload"),Callback=UnloadScript})
UI.Leave=Tabs.Settings:Button({Title=Tr("Leave"),Callback=function() pcall(function() LP:Kick("Unverse Leave") end) task.wait(0.1) pcall(function() game:Shutdown() end) end})
UI.Rejoin=Tabs.Settings:Button({Title=Tr("Rejoin"),Callback=function() if #P:GetPlayers()<=1 then TS:Teleport(game.PlaceId,LP) else TS:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end end})
UI.Respawn=Tabs.Settings:Button({Title=Tr("Respawn"),Callback=function() local _,h=GetChar() if h then h.Health=0 end end})

task.spawn(function()
    WaitForMenuGui(1.5)
    pcall(ApplyLanguage,S.Language)
    pcall(function() Loader.Finish() end)
    Notify(Tr("N_LoadedHub"),2.5)
end)
end,function(err)
    if Loader and Loader.Destroy then Loader.Destroy() end
    NotifySys("Unverse Error: "..tostring(err))
    warn("[Unverse Error]",err)
end)
