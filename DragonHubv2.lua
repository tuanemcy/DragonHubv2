--// DragonV2 Hub 🐉 MAX FULL - single file (no external deps)
--   Author: tuanemcy (for user capybaraxbrainrot / tuanemcy)
--   Game target: 99 Night in the Forest (universal approach)
--   Key: freebypass1332483  |  Bypass: bypass

--=============[ Services & Shortcuts ]=============
local PS=game:GetService("Players"); local LP=PS.LocalPlayer
local RS=game:GetService("RunService"); local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService"); local SG=game:GetService("StarterGui")
local TP=game:GetService("TeleportService"); local CG=game:GetService("CoreGui")
local HttpS=game:GetService("HttpService")

local function Note(t) pcall(function() SG:SetCore("SendNotification",{Title="DragonV2",Text=t,Duration=3}) end) end
local function HRP() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function HUM() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end

-- Anti AFK
pcall(function() for _,c in ipairs(getconnections(LP.Idled)) do c:Disable() end end)

--=============[ Global Flags ]=============
local AUTH=false
local FLAGS={
  KillAura=false, ChopAura=false, AutoChest=false, AutoDia=false,
  ESP_Player=false, ESP_Mob=false, ESP_Chest=false, ESP_Dia=false, ESP_Tree=false,
  Fly=false, Noclip=false, InfJump=false, FPSBoost=false
}
local SETTINGS={
  Range=160, AuraDelay=0.12, CollectDelay=0.1, Speed=28, Jump=50, FlySpeed=60
}
local TARGETS={Mobs={},Chests={},Diamonds={},Trees={}}
local ESPFolder=Instance.new("Folder",workspace); ESPFolder.Name="DragonV2_ESP"

--=============[ Helpers ]=============
local function EquipTool()
  local bp=LP.Backpack; local ch=LP.Character; if not bp or not ch then return end
  for _,t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then t.Parent=ch break end end
  for _,t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then pcall(function() t:Activate() end) end end
end

local function TweenTo(cf,speed)
  local r=HRP(); if not r then return end
  local dist=(r.Position-cf.Position).Magnitude; local t=math.clamp(dist/(speed or 110),0.05,1.4)
  TS:Create(r,TweenInfo.new(t,Enum.EasingStyle.Linear),{CFrame=cf}):Play()
end

local function FirePP(p) if p and p:IsA("ProximityPrompt") then p.HoldDuration=0; p:InputHoldBegin(); task.wait(0.05); p:InputHoldEnd() end end

local function ClearESP() for _,v in ipairs(ESPFolder:GetChildren()) do v:Destroy() end end
local function AddESP(part,text)
  local bb=Instance.new("BillboardGui",ESPFolder)
  bb.AlwaysOnTop=true; bb.Size=UDim2.new(0,220,0,36); bb.Adornee=part; bb.ExtentsOffsetWorldSpace=Vector3.new(0,3,0)
  local tl=Instance.new("TextLabel",bb); tl.BackgroundTransparency=1; tl.Size=UDim2.new(1,0,1,0)
  tl.TextScaled=true; tl.Font=Enum.Font.GothamBlack; tl.Text=text; tl.TextColor3=Color3.fromRGB(255,255,255)
end

local function IterTargets(tbl,maxd)
  local r=HRP(); if not r then return {} end
  local out={}
  for _,o in ipairs(workspace:GetDescendants()) do
    if tbl[o.Name] then
      local part=(o:IsA("Model") and (o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart"))) or (o:IsA("BasePart") and o)
      if part and part:IsA("BasePart") then
        local d=(part.Position-r.Position).Magnitude
        if not maxd or d<=maxd then table.insert(out,{obj=o,part=part,dist=d}) end
      end
    end
  end
  table.sort(out,function(a,b) return a.dist<b.dist end)
  return out
end

--=============[ Simple UI (Custom, Draggable, Tabs) ]=============
local UI=Instance.new("ScreenGui",CG); UI.Name="DragonV2_UI"; UI.ResetOnSpawn=false

local function MakeFrame(parent,size,pos,bg)
  local f=Instance.new("Frame",parent); f.Size=size; f.Position=pos; f.BackgroundColor3=bg or Color3.fromRGB(16,16,22)
  local c=Instance.new("UICorner",f); c.CornerRadius=UDim.new(0,14)
  local s=Instance.new("UIStroke",f); s.Thickness=2; s.Color=Color3.fromRGB(70,70,90)
  return f
end
local Main=MakeFrame(UI,UDim2.new(0,560,0,600),UDim2.new(0,80,0,100))
Main.Active=true; Main.Draggable=true

-- Header
local Header=MakeFrame(Main,UDim2.new(1,0,0,84),UDim2.new(0,0,0,0),Color3.fromRGB(26,26,34))
local Logo=Instance.new("ImageLabel",Header); Logo.BackgroundColor3=Color3.fromRGB(20,20,28)
Logo.Size=UDim2.new(0,64,0,64); Logo.Position=UDim2.new(0,10,0,10)
Instance.new("UICorner",Logo).CornerRadius=UDim.new(0,10)
local dragonIds={"rbxassetid://7196908455","rbxassetid://11403006374","rbxassetid://5100307014"}
Logo.Image=dragonIds[math.random(1,#dragonIds)]; Logo.ScaleType=Enum.ScaleType.Fit

local Title=Instance.new("TextLabel",Header); Title.BackgroundTransparency=1
Title.Position=UDim2.new(0,90,0,8); Title.Size=UDim2.new(1,-100,0,34)
Title.Text="🐉 DragonV2 Hub — 99 Night in the Forest"; Title.TextScaled=true
Title.Font=Enum.Font.GothamBlack; Title.TextColor3=Color3.fromRGB(240,240,255)

local Sub=Instance.new("TextLabel",Header); Sub.BackgroundTransparency=1
Sub.Position=UDim2.new(0,90,0,46); Sub.Size=UDim2.new(1,-100,0,24)
Sub.Text="Key • Combat • Farm • ESP • Movement • Scanner • Teleport • Misc"; Sub.TextScaled=true
Sub.Font=Enum.Font.Gotham; Sub.TextColor3=Color3.fromRGB(200,200,220)

-- Tabs
local Tabs=Instance.new("Frame",Main); Tabs.Size=UDim2.new(1,-20,0,40); Tabs.Position=UDim2.new(0,10,0,96); Tabs.BackgroundTransparency=1
local Pages=Instance.new("Frame",Main); Pages.Size=UDim2.new(1,-20,1,-150); Pages.Position=UDim2.new(0,10,0,140); Pages.BackgroundTransparency=1
local TabNames={"Key","Combat","Collect","ESP","Movement","Scanner","Teleport","Misc"}
local Buttons,PagesMap={},{}
local nextX=0
local function NewPage(name)
  local f=Instance.new("ScrollingFrame",Pages); f.Visible=false; f.Size=UDim2.new(1,0,1,0)
  f.CanvasSize=UDim2.new(0,0,0,0); f.ScrollBarThickness=6; f.BackgroundTransparency=1
  local lay=Instance.new("UIListLayout",f); lay.Padding=UDim.new(0,8); lay.HorizontalAlignment=Enum.HorizontalAlignment.Left
  return f
end
local function ShowTab(name) for n,p in pairs(PagesMap) do p.Visible=(n==name) end end

for _,n in ipairs(TabNames) do
  local b=Instance.new("TextButton",Tabs)
  b.Size=UDim2.new(0,120,0,38); b.Position=UDim2.new(0,nextX,0,0); nextX+=124
  b.Text=n; b.TextScaled=true; b.Font=Enum.Font.GothamBold
  b.BackgroundColor3=Color3.fromRGB(34,34,44); b.TextColor3=Color3.fromRGB(255,255,255)
  Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)
  Buttons[n]=b; PagesMap[n]=NewPage(n)
  b.MouseButton1Click:Connect(function() ShowTab(n) end)
end
ShowTab("Key")

-- UI components
local function Row(parent,h)
  local r=Instance.new("Frame",parent); r.Size=UDim2.new(1,-10,0,h or 40); r.BackgroundColor3=Color3.fromRGB(26,26,34)
  Instance.new("UICorner",r).CornerRadius=UDim.new(0,10); return r
end
local function Label(parent,text)
  local l=Instance.new("TextLabel",parent); l.BackgroundTransparency=1; l.Size=UDim2.new(1,-12,1,-8); l.Position=UDim2.new(0,10,0,4)
  l.Text=text; l.TextScaled=true; l.Font=Enum.Font.Gotham; l.TextColor3=Color3.fromRGB(230,230,240); return l
end
local function Button(parent,text,cb)
  local b=Instance.new("TextButton",parent); b.Size=UDim2.new(0,200,0,34); b.Position=UDim2.new(0,10,0,3)
  b.Text=text; b.TextScaled=true; b.Font=Enum.Font.GothamBold; b.BackgroundColor3=Color3.fromRGB(48,48,56); b.TextColor3=Color3.fromRGB(255,255,255)
  Instance.new("UICorner",b).CornerRadius=UDim.new(0,10); b.MouseButton1Click:Connect(cb); return b
end
local function Toggle(parent,text,flagKey)
  local r=Row(parent,40); Label(r,text)
  local b=Instance.new("TextButton",r); b.Size=UDim2.new(0,110,0,30); b.Position=UDim2.new(1,-120,0,5)
  b.Text=(FLAGS[flagKey] and "ON" or "OFF"); b.TextScaled=true; b.Font=Enum.Font.GothamBold
  b.BackgroundColor3=FLAGS[flagKey] and Color3.fromRGB(36,82,48) or Color3.fromRGB(42,42,54); b.TextColor3=Color3.fromRGB(255,255,255)
  Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)
  b.MouseButton1Click:Connect(function()
    FLAGS[flagKey]=not FLAGS[flagKey]
    b.Text=(FLAGS[flagKey] and "ON" or "OFF")
    b.BackgroundColor3=FLAGS[flagKey] and Color3.fromRGB(36,82,48) or Color3.fromRGB(42,42,54)
    Note(text..": "..(FLAGS[flagKey] and "ON" or "OFF"))
  end)
  return r
end
local function Slider(parent,labelText,min,max,default,onchange)
  local r=Row(parent,52); local lb=Label(r,labelText.." ("..default..")")
  local box=Instance.new("TextBox",r); box.Size=UDim2.new(0,90,0,30); box.Position=UDim2.new(1,-100,0,9)
  box.Text=tostring(default); box.TextScaled=true; box.Font=Enum.Font.GothamBold; box.BackgroundColor3=Color3.fromRGB(36,36,48); box.TextColor3=Color3.fromRGB(255,255,255)
  Instance.new("UICorner",box).CornerRadius=UDim.new(0,10)
  box.FocusLost:Connect(function()
    local v=tonumber(box.Text) or default
    v=math.clamp(v,min,max); box.Text=tostring(v); lb.Text=labelText.." ("..v..")"
    pcall(onchange,v)
  end)
  return r, box
end

--=============[ KEY TAB ]=============
do
  local P=PagesMap["Key"]
  local r1=Row(P,60); Label(r1,"🔑 Nhập Key để mở Hub (Key: freebypass1332483 | bypass)")
  local box=Instance.new("TextBox",r1); box.Size=UDim2.new(0,260,0,34); box.Position=UDim2.new(0,10,0,20)
  box.PlaceholderText="Nhập key..."; box.TextScaled=true; box.Font=Enum.Font.GothamBold
  box.BackgroundColor3=Color3.fromRGB(30,30,40); box.TextColor3=Color3.fromRGB(255,255,255); Instance.new("UICorner",box).CornerRadius=UDim.new(0,10)
  local btn=Button(r1,"Unlock",function()
    local k=(box.Text or ""):lower():gsub("^%s+",""):gsub("%s+$","")
    if k=="bypass" or k=="freebypass1332483" then AUTH=true; Note("Key OK! Mở các tab khác."); ShowTab("Combat")
    else Note("Sai key!"); end
  end); btn.Position=UDim2.new(1,-220,0,13)

  local r2=Row(P,60); Label(r2,"🖼️ Logo Dragon ID (vuông bo tròn)")
  local logoBox=Instance.new("TextBox",r2); logoBox.Size=UDim2.new(0,260,0,34); logoBox.Position=UDim2.new(0,10,0,20)
  logoBox.Text=Logo.Image; logoBox.TextScaled=true; logoBox.ClearTextOnFocus=false; logoBox.Font=Enum.Font.GothamBold
  logoBox.BackgroundColor3=Color3.fromRGB(30,30,40); logoBox.TextColor3=Color3.fromRGB(255,255,255); Instance.new("UICorner",logoBox).CornerRadius=UDim.new(0,10)
  local apply=Button(r2,"Apply Logo",function() Logo.Image=logoBox.Text; Note("Đã đổi logo.") end)
  apply.Position=UDim2.new(1,-220,0,13)
end

local function Guard() if not AUTH then Note("🔑 Hãy nhập key ở tab Key trước!") return false end return true end

--=============[ COMBAT TAB ]=============
do
  local P=PagesMap["Combat"]
  local t1=Toggle(P,"⚔️ Kill Aura (đánh mục tiêu gần)", "KillAura")
  local t2=Toggle(P,"🌲 Chop Aura (chặt cây gần)", "ChopAura")
  local _,rangeBox=Slider(P,"Range",40,1000,SETTINGS.Range,function(v) SETTINGS.Range=v end)
  local _,delayBox=Slider(P,"Aura Delay (s)",0.02,1,SETTINGS.AuraDelay,function(v) SETTINGS.AuraDelay=v end)
  local r=Row(P,44); local b=Button(r,"Equip Tool",function() if Guard() then EquipTool() end end); b.Position=UDim2.new(0,10,0,5)
end

--=============[ COLLECT TAB ]=============
do
  local P=PagesMap["Collect"]
  Toggle(P,"📦 Auto Chests","AutoChest")
  Toggle(P,"💎 Auto Diamonds","AutoDia")
  local _,cdb=Slider(P,"Collect Delay (s)",0.02,1,SETTINGS.CollectDelay,function(v) SETTINGS.CollectDelay=v end)
end

--=============[ ESP TAB ]=============
do
  local P=PagesMap["ESP"]
  Toggle(P,"👤 ESP Players","ESP_Player")
  Toggle(P,"👾 ESP Mobs","ESP_Mob")
  Toggle(P,"📦 ESP Chests","ESP_Chest")
  Toggle(P,"💎 ESP Diamonds","ESP_Dia")
  Toggle(P,"🌲 ESP Trees","ESP_Tree")
  local r=Row(P,44); local b=Button(r,"Refresh ESP (scan)",function()
    if not Guard() then return end
    ClearESP()
    local function tag(tbl,label)
      for _,o in ipairs(workspace:GetDescendants()) do
        if tbl[o.Name] then
          local part=(o:IsA("Model") and (o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart"))) or (o:IsA("BasePart") and o)
          if part and part:IsA("BasePart") then AddESP(part,label.." "..o.Name) end
        end
      end
    end
    if FLAGS.ESP_Mob   then tag(TARGETS.Mobs,"[MOB]") end
    if FLAGS.ESP_Chest then tag(TARGETS.Chests,"[CHEST]") end
    if FLAGS.ESP_Dia   then tag(TARGETS.Diamonds,"[DIA]") end
    if FLAGS.ESP_Tree  then tag(TARGETS.Trees,"[TREE]") end
    if FLAGS.ESP_Player then
      for _,pl in ipairs(PS:GetPlayers()) do
        if pl~=LP and pl.Character and pl.Character:FindFirstChild("Head") then AddESP(pl.Character.Head,"[P] "..pl.Name) end
      end
    end
  end); b.Position=UDim2.new(0,10,0,5)
  local b2=Button(r,"Clear ESP",function() ClearESP() end); b2.Position=UDim2.new(0,220,0,5)
end

--=============[ MOVEMENT TAB ]=============
do
  local P=PagesMap["Movement"]
  local _,spb=Slider(P,"WalkSpeed",10,500,SETTINGS.Speed,function(v) SETTINGS.Speed=v; if HUM() then HUM().WalkSpeed=v end end)
  local _,jpb=Slider(P,"JumpPower",10,500,SETTINGS.Jump,function(v) SETTINGS.Jump=v; if HUM() then HUM().JumpPower=v end end)
  Slider(P,"Fly Speed",10,300,SETTINGS.FlySpeed,function(v) SETTINGS.FlySpeed=v end)
  Toggle(P,"✈️ Fly (WASD + Space/Ctrl)","Fly")
  Toggle(P,"🚪 NoClip (xuyên tường)","Noclip")
  Toggle(P,"♾️ Infinite Jump","InfJump")
  local r=Row(P,44)
  local up=Button(r,"TP lên 100m",function() if Guard() and HRP() then HRP().CFrame=HRP().CFrame+Vector3.new(0,100,0) end end); up.Position=UDim2.new(0,10,0,5)
  local dn=Button(r,"TP xuống 50m",function() if Guard() and HRP() then HRP().CFrame=HRP().CFrame-Vector3.new(0,50,0) end end); dn.Position=UDim2.new(0,220,0,5)
end

--=============[ SCANNER TAB ]=============
local ScannerList; do
  local P=PagesMap["Scanner"]
  ScannerList=Row(P,360); ScannerList.BackgroundColor3=Color3.fromRGB(28,28,36); ScannerList.Size=UDim2.new(1,-10,0,360)
  local lay=Instance.new("UIListLayout",ScannerList); lay.Padding=UDim.new(0,6)
  local bar=Row(P,44)
  local scan=Button(bar,"Refresh (scan 600m)",function()
    if not Guard() then return end
    for _,c in ipairs(ScannerList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    local r=HRP(); if not r then return end
    local cand={}
    for _,o in ipairs(workspace:GetDescendants()) do
      if (o:IsA("Model") or o:IsA("BasePart")) then
        local part=o:IsA("Model") and (o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart")) or (o:IsA("BasePart") and o)
        if part and part:IsA("BasePart") then
          local d=(part.Position-r.Position).Magnitude
          if d<=600 then table.insert(cand,{name=o.Name, part=part, obj=o, dist=d}) end
        end
      end
    end
    table.sort(cand,function(a,b) return a.dist<b.dist end)
    local n=0
    for _,c in ipairs(cand) do
      if n>=120 then break end; n+=1
      local row=Row(ScannerList,32)
      local lb=Label(row, c.name.." ("..math.floor(c.dist).."m)")
      local function small(text,x,cb) local b=Button(row,text,cb); b.Size=UDim2.new(0,90,0,26); b.Position=UDim2.new(0,x,0,3) end
      small("[+Mob]",210,function() TARGETS.Mobs[c.name]=true; Note("Added Mob: "..c.name) end)
      small("[+Chest]",305,function() TARGETS.Chests[c.name]=true; Note("Added Chest: "..c.name) end)
      small("[+Dia]",400,function() TARGETS.Diamonds[c.name]=true; Note("Added Dia: "..c.name) end)
      small("[+Tree]",495,function() TARGETS.Trees[c.name]=true; Note("Added Tree: "..c.name) end)
      small("[TP]",590,function() if HRP() then TweenTo(c.part.CFrame+Vector3.new(0,3,0),120) end end)
    end
  end); scan.Position=UDim2.new(0,10,0,5)
  local preset=Button(bar,"Forest Preset (auto add)",function()
    if not Guard() then return end
    local mobW={"Mob","Enemy","Monster","Demon","Ghost","Wolf","Beast"}
    local chestW={"Chest","Crate","Box","Loot","Cache"}
    local diaW={"Gem","Diamond","Crystal","Shard","Coin"}
    local treeW={"Tree","Wood","Pine","Oak","Log","Trunk"}
    local function match(nm,ws) for _,w in ipairs(ws) do if nm:lower():find(w:lower()) then return true end end end
    local add=0
    for _,o in ipairs(workspace:GetDescendants()) do
      local nm=o.Name
      if match(nm,mobW)   then TARGETS.Mobs[nm]=true; add+=1 end
      if match(nm,chestW) then TARGETS.Chests[nm]=true; add+=1 end
      if match(nm,diaW)   then TARGETS.Diamonds[nm]=true; add+=1 end
      if match(nm,treeW)  then TARGETS.Trees[nm]=true; add+=1 end
    end
    Note("Preset added ~"..add.." entries.")
  end); preset.Position=UDim2.new(0,220,0,5)
  local reset=Button(bar,"Reset Targets",function() TARGETS={Mobs={},Chests={},Diamonds={},Trees={}}; Note("Targets reset.") end)
  reset.Position=UDim2.new(0,450,0,5)
end

--=============[ TELEPORT TAB ]=============
do
  local P=PagesMap["Teleport"]
  local r=Row(P,44)
  local b1=Button(r,"Rejoin",function() if Guard() then pcall(function() TP:Teleport(game.PlaceId,LP) end) end end); b1.Position=UDim2.new(0,10,0,5)
  local b2=Button(r,"Hop (random server)",function() if Guard() then pcall(function() TP:Teleport(game.PlaceId) end) end end); b2.Position=UDim2.new(0,220,0,5)
  local b3=Button(r,"TP tới Mob gần nhất",function()
    if not Guard() then return end
    local list=IterTargets(TARGETS.Mobs,900); if #list>0 then TweenTo(list[1].part.CFrame+Vector3.new(0,2,-3),120) else Note("Chưa add Mob trong Scanner!") end
  end); b3.Position=UDim2.new(0,430,0,5)
  local r2=Row(P,44)
  local b4=Button(r2,"TP tới Chest gần nhất",function()
    if not Guard() then return end
    local list=IterTargets(TARGETS.Chests,900); if #list>0 then TweenTo(list[1].part.CFrame+Vector3.new(0,2,0),120) else Note("Chưa add Chest trong Scanner!") end
  end); b4.Position=UDim2.new(0,10,0,5)
  local b5=Button(r2,"TP tới Diamond gần nhất",function()
    if not Guard() then return end
    local list=IterTargets(TARGETS.Diamonds,900); if #list>0 then TweenTo(list[1].part.CFrame+Vector3.new(0,2,0),120) else Note("Chưa add Diamond trong Scanner!") end
  end); b5.Position=UDim2.new(0,220,0,5)
  local b6=Button(r2,"TP tới Tree gần nhất",function()
    if not Guard() then return end
    local list=IterTargets(TARGETS.Trees,900); if #list>0 then TweenTo(list[1].part.CFrame+Vector3.new(0,2,0),120) else Note("Chưa add Tree trong Scanner!") end
  end); b6.Position=UDim2.new(0,430,0,5)
end

--=============[ MISC TAB ]=============
do
  local P=PagesMap["Misc"]
  Toggle(P,"🎯 FPS Boost (giảm hiệu ứng)","FPSBoost")
  local r=Row(P,44)
  local clr=Button(r,"Destroy UI",function() UI:Destroy(); ClearESP() end); clr.Position=UDim2.new(0,10,0,5)
  local info=Label(Row(P,64),"Cách dùng: Vào Scanner → Refresh/Preset → [+Mob/Chest/Dia/Tree] các object cần → bật Kill/Chop/Collect/ESP ở các tab.")
end

--=============[ RUNTIME LOOPS ]=============
-- Kill Aura
task.spawn(function()
  while UI.Parent do task.wait(0.05)
    if FLAGS.KillAura and Guard() then
      local list=IterTargets(TARGETS.Mobs,SETTINGS.Range)
      if #list>0 and HRP() then
        EquipTool(); local t=list[1]
        TweenTo(t.part.CFrame * CFrame.new(0,2,-3), 120)
        for _,tool in ipairs(LP.Character:GetChildren()) do if tool:IsA("Tool") then pcall(function() tool:Activate() end) end end
      end
      task.wait(SETTINGS.AuraDelay)
    end
  end
end)

-- Chop Aura
task.spawn(function()
  while UI.Parent do task.wait(0.05)
    if FLAGS.ChopAura and Guard() then
      local list=IterTargets(TARGETS.Trees,SETTINGS.Range)
      if #list>0 and HRP() then
        EquipTool(); local t=list[1]
        TweenTo(t.part.CFrame * CFrame.new(0,2,-3), 120)
        for _,pp in ipairs(t.obj:GetDescendants()) do if pp:IsA("ProximityPrompt") then FirePP(pp) end end
        for _,tool in ipairs(LP.Character:GetChildren()) do if tool:IsA("Tool") then pcall(function() tool:Activate() end) end end
      end
      task.wait(SETTINGS.AuraDelay)
    end
  end
end)

-- Auto Collect
task.spawn(function()
  while UI.Parent do
    if Guard() and (FLAGS.AutoChest or FLAGS.AutoDia) then
      if FLAGS.AutoChest then
        for _,t in ipairs(IterTargets(TARGETS.Chests,650)) do
          TweenTo(t.part.CFrame+Vector3.new(0,3,0),120)
          for _,pp in ipairs(t.obj:GetDescendants()) do if pp:IsA("ProximityPrompt") then FirePP(pp) end end
          local r=HRP(); local p=t.part; if r and p then pcall(function() firetouchinterest(r,p,0) firetouchinterest(r,p,1) end) end
          task.wait(SETTINGS.CollectDelay)
        end
      end
      if FLAGS.AutoDia then
        for _,t in ipairs(IterTargets(TARGETS.Diamonds,700)) do
          TweenTo(t.part.CFrame+Vector3.new(0,3,0),120)
          for _,pp in ipairs(t.obj:GetDescendants()) do if pp:IsA("ProximityPrompt") then FirePP(pp) end end
          local r=HRP(); local p=t.part; if r and p then pcall(function() firetouchinterest(r,p,0) firetouchinterest(r,p,1) end) end
          task.wait(SETTINGS.CollectDelay)
        end
      end
    end
    task.wait(0.05)
  end
end)

-- ESP auto refresh
task.spawn(function()
  while UI.Parent do
    if Guard() and (FLAGS.ESP_Player or FLAGS.ESP_Mob or FLAGS.ESP_Chest or FLAGS.ESP_Dia or FLAGS.ESP_Tree) then
      ClearESP()
      if FLAGS.ESP_Player then
        for _,pl in ipairs(PS:GetPlayers()) do
          if pl~=LP and pl.Character and pl.Character:FindFirstChild("Head") then AddESP(pl.Character.Head,"[P] "..pl.Name) end
        end
      end
      if FLAGS.ESP_Mob then for _,t in ipairs(IterTargets(TARGETS.Mobs,900)) do AddESP(t.part,"[MOB] "..t.obj.Name) end end
      if FLAGS.ESP_Chest then for _,t in ipairs(IterTargets(TARGETS.Chests,900)) do AddESP(t.part,"[CHEST] "..t.obj.Name) end end
      if FLAGS.ESP_Dia then for _,t in ipairs(IterTargets(TARGETS.Diamonds,900)) do AddESP(t.part,"[DIA] "..t.obj.Name) end end
      if FLAGS.ESP_Tree then for _,t in ipairs(IterTargets(TARGETS.Trees,900)) do AddESP(t.part,"[TREE] "..t.obj.Name) end end
    end
    task.wait(2.0)
  end
end)

-- Fly / Noclip / InfJump / Speed Jump apply
local flyVel=nil
RS.Heartbeat:Connect(function(dt)
  local r=HRP(); local h=HUM(); if not r or not h then return end
  -- Speed/Jump keep
  h.WalkSpeed=SETTINGS.Speed; h.JumpPower=SETTINGS.Jump
  -- Fly
  if FLAGS.Fly then
    h.PlatformStand=true
    if not flyVel then flyVel=Instance.new("BodyVelocity"); flyVel.MaxForce=Vector3.new(9e9,9e9,9e9); flyVel.Parent=r end
    local cam=workspace.CurrentCamera; local dir=Vector3.new()
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir+=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir-=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir-=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir+=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir+=Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir+=Vector3.new(0,-1,0) end
    if dir.Magnitude>0 then flyVel.Velocity=dir.Unit*SETTINGS.FlySpeed else flyVel.Velocity=Vector3.new() end
  else
    h.PlatformStand=false
    if flyVel then flyVel:Destroy(); flyVel=nil end
  end
  -- Noclip
  if FLAGS.Noclip then for _,v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide=false end end end
end)

-- Infinite Jump bind
UIS.JumpRequest:Connect(function() if FLAGS.InfJump and HUM() then HUM():ChangeState("Jumping") end end)

-- FPS Boost
task.spawn(function()
  local Lighting=game:GetService("Lighting")
  while UI.Parent do
    if FLAGS.FPSBoost then
      pcall(function()
        Lighting.GlobalShadows=false; Lighting.FogEnd=9e9; Lighting.Brightness=1
        for _,v in ipairs(workspace:GetDescendants()) do
          if v:IsA("BasePart") then v.Material=Enum.Material.SmoothPlastic; v.Reflectance=0 end
          if v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled=false end
        end
      end)
    end
    task.wait(2)
  end
end)

Note("DragonV2 loaded! Vào tab Key nhập key → Scanner preset/refresh → add targets → bật các toggle để dùng.")
