local NovaLibrary = {
	API = {},
	Connections = {},
}

local RunService = game:GetService('RunService')
local HttpService = game:GetService('HttpService')
local TweenService = game:GetService('TweenService')
local UserInputService = game:GetService('UserInputService')

function NovaLibrary.Initialize()
	if shared.NovaLoaded then
		return end;
	
	shared.NovaLoaded = true;
	
	local ScreenGui = Instance.new('ScreenGui')
	ScreenGui.Parent = game:GetService('CoreGui')
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ResetOnSpawn = false
	local ArrayFrame = Instance.new('Frame')
	ArrayFrame.Parent = ScreenGui
	ArrayFrame.Position = UDim2.fromScale(0.79, 0.2)
	ArrayFrame.Size = UDim2.fromScale(0.2, 0.7)
	ArrayFrame.BackgroundTransparency = 1
	local ArraySort = Instance.new('UIListLayout')
	ArraySort.Parent = ArrayFrame
	ArraySort.SortOrder = Enum.SortOrder.LayoutOrder

	NovaLibrary.ScreenGui = ScreenGui
	
	if not RunService:IsStudio() then
		if not isfolder('NovaUI') then
			makefolder('NovaUI')
			makefolder('NovaUI/Games')
			makefolder('NovaUI/Configs')
			makefolder('NovaUI/Libraries')
		end
	end
	
	local Config = {}
	local ConfigSys = {
		canSave = true,
		file = 'NovaUI/Configs/'..game.PlaceId..'.json',
		saveConfig = function(self)
			if RunService:IsStudio() then
				return end;
			
			if not self.canSave then
				return end;
			
			if isfile(self.file) then
				delfile(self.file)
				task.wait(0.05)
			end
			writefile(self.file, HttpService:JSONEncode(Config))
		end,
		loadConfig = function(self)
			if RunService:IsStudio() then
				return end;
			
			if isfile(self.file) then
				local success, result = pcall(function()
					return HttpService:JSONDecode(readfile(self.file))
				end)
				
				if success and type(result) == "table" then
					Config = result
					print("[Nova] Config loaded successfully")
				else
					-- Config is corrupt, delete it
					warn("[Nova] Corrupt config detected, deleting and starting fresh")
					delfile(self.file)
					Config = {}
				end
			end
		end,
	}
	
	ConfigSys:loadConfig();
	task.wait(0.1)
	
	local TooltipFrame = Instance.new('Frame')
	TooltipFrame.Parent = ScreenGui
	TooltipFrame.Size = UDim2.new(0, 200, 0, 0)
	TooltipFrame.AutomaticSize = Enum.AutomaticSize.Y
	TooltipFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	TooltipFrame.BorderSizePixel = 1
	TooltipFrame.BorderColor3 = Color3.fromRGB(0, 200, 255)
	TooltipFrame.Visible = false
	TooltipFrame.ZIndex = 1000
	
	local TooltipText = Instance.new('TextLabel')
	TooltipText.Parent = TooltipFrame
	TooltipText.Size = UDim2.new(1, -10, 1, -10)
	TooltipText.Position = UDim2.fromOffset(5, 5)
	TooltipText.BackgroundTransparency = 1
	TooltipText.TextColor3 = Color3.fromRGB(255, 255, 255)
	TooltipText.TextSize = 11
	TooltipText.TextWrapped = true
	TooltipText.TextXAlignment = Enum.TextXAlignment.Left
	TooltipText.TextYAlignment = Enum.TextYAlignment.Top
	TooltipText.Text = ""
	TooltipText.Font = Enum.Font.SourceSans
	TooltipText.ZIndex = 1001
	
	local TooltipPadding = Instance.new('UIPadding')
	TooltipPadding.Parent = TooltipText
	TooltipPadding.PaddingLeft = UDim.new(0, 5)
	TooltipPadding.PaddingRight = UDim.new(0, 5)
	TooltipPadding.PaddingTop = UDim.new(0, 5)
	TooltipPadding.PaddingBottom = UDim.new(0, 5)
	
	local function ShowTooltip(text, element)
		if text and text ~= "" then
			TooltipText.Text = text
			TooltipFrame.Visible = true
			
			table.insert(NovaLibrary.Connections, RunService.RenderStepped:Connect(function()
				if not TooltipFrame.Visible then return end
				local mousePos = UserInputService:GetMouseLocation()
				TooltipFrame.Position = UDim2.fromOffset(mousePos.X + 15, mousePos.Y + 15)
			end))
		end
	end
	
	local function HideTooltip()
		TooltipFrame.Visible = false
	end
	
	local NotificationFrame = Instance.new('Frame')
	NotificationFrame.Parent = ScreenGui
	NotificationFrame.Position = UDim2.fromScale(1, 0.98)
	NotificationFrame.AnchorPoint = Vector2.new(1, 1)
	NotificationFrame.Size = UDim2.fromScale(0.25, 0.8)
	NotificationFrame.BackgroundTransparency = 1
	
	local NotificationList = Instance.new('UIListLayout')
	NotificationList.Parent = NotificationFrame
	NotificationList.SortOrder = Enum.SortOrder.LayoutOrder
	NotificationList.Padding = UDim.new(0, 5)
	NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	NotificationList.VerticalAlignment = Enum.VerticalAlignment.Bottom
	
	NovaLibrary.API.Notify = function(options)
		local title = options.Title or "Notification"
		local text = options.Text or ""
		local duration = options.Duration or 3
		
		local NotifBox = Instance.new('Frame')
		NotifBox.Parent = NotificationFrame
		NotifBox.Size = UDim2.new(1, 0, 0, 80)
		NotifBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
		NotifBox.BorderSizePixel = 1
		NotifBox.BorderColor3 = Color3.fromRGB(0, 200, 255)
		NotifBox.BackgroundTransparency = 0
		
		local NotifTitle = Instance.new('TextLabel')
		NotifTitle.Parent = NotifBox
		NotifTitle.Size = UDim2.new(1, -10, 0, 22)
		NotifTitle.Position = UDim2.fromOffset(5, 5)
		NotifTitle.BackgroundTransparency = 1
		NotifTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
		NotifTitle.TextSize = 13
		NotifTitle.Font = Enum.Font.SourceSansBold
		NotifTitle.TextXAlignment = Enum.TextXAlignment.Left
		NotifTitle.Text = title
		
		local NotifTitleGradient = Instance.new('UIGradient')
		NotifTitleGradient.Parent = NotifTitle
		NotifTitleGradient.Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
		}
		
		local NotifText = Instance.new('TextLabel')
		NotifText.Parent = NotifBox
		NotifText.Size = UDim2.new(1, -10, 0, 48)
		NotifText.Position = UDim2.fromOffset(5, 27)
		NotifText.BackgroundTransparency = 1
		NotifText.TextColor3 = Color3.fromRGB(200, 200, 200)
		NotifText.TextSize = 12
		NotifText.Font = Enum.Font.SourceSans
		NotifText.TextXAlignment = Enum.TextXAlignment.Left
		NotifText.TextYAlignment = Enum.TextYAlignment.Top
		NotifText.TextWrapped = true
		NotifText.Text = text
		
		NotifBox.Position = UDim2.fromScale(1.5, 0)
		TweenService:Create(NotifBox, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0, 0)
		}):Play()
		
		task.delay(duration, function()
			TweenService:Create(NotifBox, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(1.5, 0)
			}):Play()
			task.wait(0.3)
			NotifBox:Destroy()
		end)
	end
	
	local function GetConfigValue(moduleName, valueType, valueName, default)
		if Config[moduleName] then
			if valueType == "Enabled" then
				return Config[moduleName].Enabled or false
			elseif valueType == "Keybind" then
				return Config[moduleName].Keybind or "Unknown"
			elseif valueType == "Toggle" then
				if Config[moduleName].Toggles and Config[moduleName].Toggles[valueName] then
					return Config[moduleName].Toggles[valueName].Enabled or false
				end
			elseif valueType == "Picker" then
				if Config[moduleName].Pickers and Config[moduleName].Pickers[valueName] then
					return Config[moduleName].Pickers[valueName].Value or default
				end
			elseif valueType == "Slider" then
				if Config[moduleName].Sliders and Config[moduleName].Sliders[valueName] then
					return Config[moduleName].Sliders[valueName].Value or default
				end
			end
		end
		return default
	end
	
	local Index = 0
	local Windows = {}
	local WindowPositions = {}
	
	local function UpdateWindowPositions()
		local totalWindows = #WindowPositions
		local startX = 0.5 - (totalWindows * 0.065)
		
		for i, windowFrame in ipairs(WindowPositions) do
			windowFrame.Position = UDim2.fromScale(startX + ((i - 1) * 0.13), 0.2)
		end
	end
	
	NovaLibrary.API.Uninject = function()
		ConfigSys.canSave = false
		
		for i,v in NovaLibrary.Connections do
			v:Disconnect();
		end
		
		for _, Window in Windows do
			for MName, MTable in Window.Modules do
				if MTable.Enabled then
					MTable:Toggle()
				end
			end
		end
		
		ScreenGui:Destroy()
		
		shared.NovaLoaded = false
		shared.NovaLibrary = nil
		NovaLibrary = nil
	end
	NovaLibrary.API.GetWindow = function(Name: string)
		return Windows[Name]
	end
	NovaLibrary.API.CreateWindow = function(Name: string)
		local WindowFrame = Instance.new('Frame')
		WindowFrame.Parent = ScreenGui
		WindowFrame.Position = UDim2.fromScale(0.5, 0.2)
		WindowFrame.Size = UDim2.new(0.12, 0, 0, 32)
		WindowFrame.BorderSizePixel = 0
		WindowFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
		local WindowLabel = Instance.new('TextLabel')
		WindowLabel.Parent = WindowFrame
		WindowLabel.Size = UDim2.fromScale(1, 1)
		WindowLabel.Position = UDim2.fromScale(0.05, 0)
		WindowLabel.BackgroundTransparency = 1
		WindowLabel.TextXAlignment = Enum.TextXAlignment.Left
		WindowLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
		WindowLabel.TextSize = 11
		WindowLabel.Text = Name
		local WindowLabelGradient = Instance.new('UIGradient')
		WindowLabelGradient.Parent = WindowLabel
		WindowLabelGradient.Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
		}
		local ModuleFrame = Instance.new('Frame')
		ModuleFrame.Parent = WindowFrame
		ModuleFrame.Position = UDim2.fromScale(0, 1)
		ModuleFrame.Size = UDim2.fromScale(1, 0)
		ModuleFrame.AutomaticSize = Enum.AutomaticSize.Y
		ModuleFrame.BackgroundTransparency = 1
		local ModuleSort = Instance.new('UIListLayout')
		ModuleSort.Parent = ModuleFrame
		ModuleSort.SortOrder = Enum.SortOrder.LayoutOrder
		
		table.insert(NovaLibrary.Connections, UserInputService.InputBegan:Connect(function(Key, Gpe)
			if Key.KeyCode == Enum.KeyCode.RightShift then
				WindowFrame.Visible = not WindowFrame.Visible
			end
		end))
		
		table.insert(WindowPositions, WindowFrame)
		UpdateWindowPositions()
		
		Index += 1
		
		Windows[Name] = {
			Modules = {},
			CreateButton = function(self, Table)
				local ButtonFrame = Instance.new('Frame')
				ButtonFrame.Parent = ModuleFrame
				ButtonFrame.Size = UDim2.new(1, 0, 0, 32)
				ButtonFrame.BorderSizePixel = 0
				ButtonFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
				local ButtonText = Instance.new('TextButton')
				ButtonText.Parent = ButtonFrame
				ButtonText.Position = UDim2.fromScale(0.05, 0)
				ButtonText.Size = UDim2.fromScale(0.9, 1)
				ButtonText.BackgroundTransparency = 1
				ButtonText.TextXAlignment = Enum.TextXAlignment.Left
				ButtonText.TextColor3 = Color3.fromRGB(255, 255, 255)
				ButtonText.TextSize = 11
				ButtonText.Text = Table['Name']
				
				local ButtonTextGradient = Instance.new('UIGradient')
				ButtonTextGradient.Parent = ButtonText
				ButtonTextGradient.Color = ColorSequence.new{
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
				}
				
				if Table['Tooltip'] then
					table.insert(NovaLibrary.Connections, ButtonText.MouseEnter:Connect(function()
						ShowTooltip(Table['Tooltip'], ButtonText)
					end))
					table.insert(NovaLibrary.Connections, ButtonText.MouseLeave:Connect(function()
						HideTooltip()
					end))
				end
				
				local ButtonReturn = {
					Inst = ButtonFrame,
					Click = function(self)
						ButtonTextGradient.Color = ColorSequence.new{
							ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 150, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
						}
						
						if Table['Function'] then
							task.spawn(Table['Function'])
						end
						
						task.delay(0.2, function()
							ButtonTextGradient.Color = ColorSequence.new{
								ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
							}
						end)
					end,
				}
				
				table.insert(NovaLibrary.Connections, ButtonText.MouseButton1Down:Connect(function()
					ButtonReturn:Click();
				end))
				
				return ButtonReturn
			end,
			CreateModule = function(self, Table)
				if not Config[Table.Name] then
					Config[Table.Name] = {
						Enabled = false,
						Keybind = 'Unknown',
						Toggles = {},
						Pickers = {},
						Sliders = {},
					}
				end
				
				local ModuleButton = Instance.new('Frame')
				ModuleButton.Parent = ModuleFrame
				ModuleButton.Size = UDim2.new(1, 0, 0, 32)
				ModuleButton.BorderSizePixel = 0
				ModuleButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
				local ModuleText = Instance.new('TextButton')
				ModuleText.Parent = ModuleButton
				ModuleText.Position = UDim2.fromScale(0.05, 0)
				ModuleText.Size = UDim2.fromScale(1, 1)
				ModuleText.BackgroundTransparency = 1
				ModuleText.TextXAlignment = Enum.TextXAlignment.Left
				ModuleText.TextColor3 = Color3.fromRGB(255, 255, 255)
				ModuleText.TextSize = 11
				ModuleText.Text = Table['Name']
				
				local ModuleTextGradient = Instance.new('UIGradient')
				ModuleTextGradient.Parent = ModuleText
				ModuleTextGradient.Color = ColorSequence.new{
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
				}
				
				if Table['Tooltip'] then
					table.insert(NovaLibrary.Connections, ModuleText.MouseEnter:Connect(function()
						ShowTooltip(Table['Tooltip'], ModuleText)
					end))
					table.insert(NovaLibrary.Connections, ModuleText.MouseLeave:Connect(function()
						HideTooltip()
					end))
				end
				
				local DropdownFrame = Instance.new('Frame')
				DropdownFrame.Parent = ModuleFrame
				DropdownFrame.Size = UDim2.fromScale(1, 0)
				DropdownFrame.AutomaticSize = Enum.AutomaticSize.Y
				DropdownFrame.BackgroundTransparency = 1
				DropdownFrame.Visible = not DropdownFrame.Visible
				local DropdownSort = Instance.new('UIListLayout')
				DropdownSort.Parent = DropdownFrame
				DropdownSort.SortOrder = Enum.SortOrder.LayoutOrder

				local KeybindFrame = Instance.new('Frame')
				KeybindFrame.Parent = DropdownFrame
				KeybindFrame.Size = UDim2.new(1, 0, 0, 32)
				KeybindFrame.BorderSizePixel = 0
				KeybindFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
				local KeybindText = Instance.new('TextButton')
				KeybindText.Parent = KeybindFrame
				KeybindText.Position = UDim2.fromScale(0.05, 0)
				KeybindText.Size = UDim2.fromScale(1, 1)
				KeybindText.BackgroundTransparency = 1
				KeybindText.TextXAlignment = Enum.TextXAlignment.Left
				KeybindText.TextColor3 = Color3.fromRGB(255, 255, 255)
				KeybindText.TextSize = 10
				KeybindText.Text = 'Keybind'
				local BindChosenText = Instance.new('TextLabel')
				BindChosenText.Parent = KeybindFrame
				BindChosenText.Position = UDim2.fromScale(0.05, 0)
				BindChosenText.Size = UDim2.fromScale(0.9, 1)
				BindChosenText.BackgroundTransparency = 1
				BindChosenText.TextXAlignment = Enum.TextXAlignment.Right
				BindChosenText.TextColor3 = Color3.fromRGB(150, 150, 150)
				BindChosenText.TextSize = 10
				BindChosenText.Text = GetConfigValue(Table.Name, "Keybind", nil, "Unknown")

				table.insert(NovaLibrary.Connections, KeybindText.MouseButton1Click:Connect(function()
					local conn
					conn = UserInputService.InputBegan:Connect(function(Key, Gpe)
						task.wait(0.01)
						if not Gpe and Key.KeyCode ~= Enum.KeyCode.Unknown then
							Config[Table.Name].Keybind = tostring(Key.KeyCode):gsub('Enum.KeyCode.', '')
							BindChosenText.Text = Config[Table.Name].Keybind
							conn:Disconnect()
						end
					end)
				end))

				local ModuleReturn = {
					Enabled = false,
					Toggle = function(self)
						self.Enabled = not self.Enabled
						Config[Table.Name].Enabled = self.Enabled
						
						local gradient = ModuleText:FindFirstChildOfClass('UIGradient')
						
						if self.Enabled then
							gradient.Color = ColorSequence.new{
								ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 150, 255)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
							}
							
							self:StartConnections()
							
							if Table['Function'] then
								task.spawn(Table['Function'], self.Enabled)
							end
						else
							gradient.Color = ColorSequence.new{
								ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
							}
							
							self:End();
							
							if Table['Function'] then
								task.spawn(Table['Function'], self.Enabled)
							end
						end
						
						ConfigSys:saveConfig();
					end,
				}
				
				function ModuleReturn.CreateToggle(Tab)
					if not Config[Table.Name].Toggles[Tab.Name] then
						Config[Table.Name].Toggles[Tab.Name] = {Enabled = false}
					end
					
					local ToggleFrame = Instance.new('Frame')
					ToggleFrame.Parent = DropdownFrame
					ToggleFrame.Size = UDim2.new(1, 0, 0, 32)
					ToggleFrame.BorderSizePixel = 0
					ToggleFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
					local ToggleText = Instance.new('TextButton')
					ToggleText.Parent = ToggleFrame
					ToggleText.Position = UDim2.fromScale(0.05, 0)
					ToggleText.Size = UDim2.fromScale(1, 1)
					ToggleText.BackgroundTransparency = 1
					ToggleText.TextXAlignment = Enum.TextXAlignment.Left
					ToggleText.TextColor3 = Color3.fromRGB(255, 255, 255)
					ToggleText.TextSize = 10
					ToggleText.Text = Tab['Name']
					local ToggleTextGradient = Instance.new('UIGradient')
					ToggleTextGradient.Parent = ToggleText
					ToggleTextGradient.Color = ColorSequence.new{
						ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
					}
					
					if Tab['Tooltip'] then
						table.insert(NovaLibrary.Connections, ToggleText.MouseEnter:Connect(function()
							ShowTooltip(Tab['Tooltip'], ToggleText)
						end))
						table.insert(NovaLibrary.Connections, ToggleText.MouseLeave:Connect(function()
							HideTooltip()
						end))
					end
					
					local ToggleReturn = {
						Enabled = false,
						Inst = ToggleFrame,
						Toggle = function(self)
							self.Enabled = not self.Enabled
							Config[Table.Name].Toggles[Tab.Name].Enabled = self.Enabled
							
							if self.Enabled then
								ToggleTextGradient.Color = ColorSequence.new{
									ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 150, 255)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
								}
							else
								ToggleTextGradient.Color = ColorSequence.new{
									ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
								}
							end
							
							if Tab['Function'] then
								task.spawn(Tab['Function'], self.Enabled)
							end
							
							ConfigSys:saveConfig();
						end,
					}
					
					table.insert(NovaLibrary.Connections, ToggleText.MouseButton1Down:Connect(function()
						ToggleReturn:Toggle();
					end))
					
					if GetConfigValue(Table.Name, "Toggle", Tab.Name, false) then
						task.delay(0.15, function()
							if not ToggleReturn.Enabled then
								ToggleReturn:Toggle();
							end
						end)
					end
					
					return ToggleReturn
				end
				
				function ModuleReturn.CreatePicker(Tab)
					if not Config[Table.Name].Pickers[Tab.Name] then
						Config[Table.Name].Pickers[Tab.Name] = {Value = Tab['Default'] or Tab['Options'][1]}
					end
					
					local PickerFrame = Instance.new('Frame')
					PickerFrame.Parent = DropdownFrame
					PickerFrame.Size = UDim2.new(1, 0, 0, 32)
					PickerFrame.BorderSizePixel = 0
					PickerFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
					local PickerText = Instance.new('TextButton')
					PickerText.Parent = PickerFrame
					PickerText.Position = UDim2.fromScale(0.05, 0)
					PickerText.Size = UDim2.fromScale(1, 1)
					PickerText.BackgroundTransparency = 1
					PickerText.TextXAlignment = Enum.TextXAlignment.Left
					PickerText.TextColor3 = Color3.fromRGB(255, 255, 255)
					PickerText.TextSize = 10
					PickerText.Text = Tab['Name']
					local PickerTextGradient = Instance.new('UIGradient')
					PickerTextGradient.Parent = PickerText
					PickerTextGradient.Color = ColorSequence.new{
						ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
					}
					
					if Tab['Tooltip'] then
						table.insert(NovaLibrary.Connections, PickerText.MouseEnter:Connect(function()
							ShowTooltip(Tab['Tooltip'], PickerText)
						end))
						table.insert(NovaLibrary.Connections, PickerText.MouseLeave:Connect(function()
							HideTooltip()
						end))
					end
					
					local OptionText = Instance.new('TextLabel')
					OptionText.Parent = PickerFrame
					OptionText.Position = UDim2.fromScale(0.05, 0)
					OptionText.Size = UDim2.fromScale(0.9, 1)
					OptionText.BackgroundTransparency = 1
					OptionText.TextXAlignment = Enum.TextXAlignment.Right
					OptionText.TextColor3 = Color3.fromRGB(150, 150, 150)
					OptionText.TextSize = 10
					OptionText.Text = GetConfigValue(Table.Name, "Picker", Tab.Name, Tab['Default'] or Tab['Options'][1])
					
					local Index = 1
					local PickerReturn = {
						Value = GetConfigValue(Table.Name, "Picker", Tab.Name, Tab['Default'] or Tab['Options'][1]),
						Inst = PickerFrame,
						Set = function(self, ind)
							Index = ind
							
							self.Value = Tab['Options'][Index]
							OptionText.Text = Tab['Options'][Index]
							Config[Table.Name].Pickers[Tab.Name].Value = Tab['Options'][Index]
							
							ConfigSys:saveConfig();
						end,
					}
					
					for i,v in Tab['Options'] do
						if PickerReturn.Value == v then
							Index = i
						end
					end
					
					table.insert(NovaLibrary.Connections, PickerText.MouseButton1Down:Connect(function()
						Index += 1

						if Index > #Tab['Options'] then
							Index = 1
						end

						PickerReturn:Set(Index)
					end))
					table.insert(NovaLibrary.Connections, PickerText.MouseButton2Down:Connect(function()
						Index -= 1

						if Index < 1 then
							Index = #Tab['Options']
						end

						PickerReturn:Set(Index)
					end))
					
					return PickerReturn
				end
				
				function ModuleReturn.CreateSlider(Tab)
					if not Config[Table.Name].Sliders[Tab.Name] then
						Config[Table.Name].Sliders[Tab.Name] = {Value = Tab['Default'] or 0}
					end
					
					local SliderFrame = Instance.new('Frame')
					SliderFrame.Parent = DropdownFrame
					SliderFrame.Size = UDim2.new(1, 0, 0, 50)
					SliderFrame.BorderSizePixel = 0
					SliderFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
					
					local SliderText = Instance.new('TextLabel')
					SliderText.Parent = SliderFrame
					SliderText.Position = UDim2.fromScale(0.05, 0.1)
					SliderText.Size = UDim2.fromScale(0.9, 0.3)
					SliderText.BackgroundTransparency = 1
					SliderText.TextXAlignment = Enum.TextXAlignment.Left
					SliderText.TextColor3 = Color3.fromRGB(255, 255, 255)
					SliderText.TextSize = 10
					SliderText.Text = Tab['Name']
					local SliderTextGradient = Instance.new('UIGradient')
					SliderTextGradient.Parent = SliderText
					SliderTextGradient.Color = ColorSequence.new{
						ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
					}
					
					if Tab['Tooltip'] then
						table.insert(NovaLibrary.Connections, SliderText.MouseEnter:Connect(function()
							ShowTooltip(Tab['Tooltip'], SliderText)
						end))
						table.insert(NovaLibrary.Connections, SliderText.MouseLeave:Connect(function()
							HideTooltip()
						end))
					end
					
					local ValueText = Instance.new('TextLabel')
					ValueText.Parent = SliderFrame
					ValueText.Position = UDim2.fromScale(0.05, 0.1)
					ValueText.Size = UDim2.fromScale(0.9, 0.3)
					ValueText.BackgroundTransparency = 1
					ValueText.TextXAlignment = Enum.TextXAlignment.Right
					ValueText.TextColor3 = Color3.fromRGB(150, 150, 150)
					ValueText.TextSize = 10
					ValueText.Text = tostring(GetConfigValue(Table.Name, "Slider", Tab.Name, Tab['Default'] or 0))
					
					local ButtonContainer = Instance.new('Frame')
					ButtonContainer.Parent = SliderFrame
					ButtonContainer.Position = UDim2.fromScale(0.05, 0.5)
					ButtonContainer.Size = UDim2.fromScale(0.9, 0.4)
					ButtonContainer.BackgroundTransparency = 1
					
					local SliderReturn = {
						Value = GetConfigValue(Table.Name, "Slider", Tab.Name, Tab['Default'] or 0),
						Inst = SliderFrame,
						Set = function(self, val)
							local min = Tab['Min'] or 0
							local max = Tab['Max'] or 100
							self.Value = math.clamp(val, min, max)
							
							ValueText.Text = tostring(self.Value)
							Config[Table.Name].Sliders[Tab.Name].Value = self.Value
							
							if Tab['Function'] then
								task.spawn(Tab['Function'], self.Value)
							end
							
							ConfigSys:saveConfig();
						end,
					}
					
					local MinusButton = Instance.new('TextButton')
					MinusButton.Parent = ButtonContainer
					MinusButton.Position = UDim2.fromScale(0, 0)
					MinusButton.Size = UDim2.fromScale(0.3, 1)
					MinusButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
					MinusButton.BorderSizePixel = 0
					MinusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					MinusButton.TextSize = 12
					MinusButton.Text = "-"
					
					local PlusButton = Instance.new('TextButton')
					PlusButton.Parent = ButtonContainer
					PlusButton.Position = UDim2.fromScale(0.7, 0)
					PlusButton.Size = UDim2.fromScale(0.3, 1)
					PlusButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
					PlusButton.BorderSizePixel = 0
					PlusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					PlusButton.TextSize = 12
					PlusButton.Text = "+"
					
					table.insert(NovaLibrary.Connections, MinusButton.MouseButton1Down:Connect(function()
						SliderReturn:Set(SliderReturn.Value - (Tab['Increment'] or 1))
					end))
					
					table.insert(NovaLibrary.Connections, PlusButton.MouseButton1Down:Connect(function()
						SliderReturn:Set(SliderReturn.Value + (Tab['Increment'] or 1))
					end))
					
					return SliderReturn
				end
				
				function ModuleReturn.CreateButton(Tab)
					local ButtonFrame = Instance.new('Frame')
					ButtonFrame.Parent = DropdownFrame
					ButtonFrame.Size = UDim2.new(1, 0, 0, 32)
					ButtonFrame.BorderSizePixel = 0
					ButtonFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
					local ButtonText = Instance.new('TextButton')
					ButtonText.Parent = ButtonFrame
					ButtonText.Position = UDim2.fromScale(0.05, 0)
					ButtonText.Size = UDim2.fromScale(0.9, 1)
					ButtonText.BackgroundTransparency = 1
					ButtonText.TextXAlignment = Enum.TextXAlignment.Left
					ButtonText.TextColor3 = Color3.fromRGB(255, 255, 255)
					ButtonText.TextSize = 10
					ButtonText.Text = Tab['Name']
					local ButtonTextGradient = Instance.new('UIGradient')
					ButtonTextGradient.Parent = ButtonText
					ButtonTextGradient.Color = ColorSequence.new{
						ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
					}
					
					if Tab['Tooltip'] then
						table.insert(NovaLibrary.Connections, ButtonText.MouseEnter:Connect(function()
							ShowTooltip(Tab['Tooltip'], ButtonText)
						end))
						table.insert(NovaLibrary.Connections, ButtonText.MouseLeave:Connect(function()
							HideTooltip()
						end))
					end
					
					local ButtonReturn = {
						Inst = ButtonFrame,
						Click = function(self)
							ButtonTextGradient.Color = ColorSequence.new{
								ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 150, 255)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
							}
							
							if Tab['Function'] then
								task.spawn(Tab['Function'])
							end
							
							task.delay(0.2, function()
								ButtonTextGradient.Color = ColorSequence.new{
									ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 150)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
								}
							end)
						end,
					}
					
					table.insert(NovaLibrary.Connections, ButtonText.MouseButton1Down:Connect(function()
						ButtonReturn:Click();
					end))
					
					return ButtonReturn
				end
				
				local Connections = {}
				local StartFunctions = {}
				
				function ModuleReturn:Start(func)
					table.insert(StartFunctions, func)
				end
				
				function ModuleReturn:End(func)
					for i,v in Connections do
						v:Disconnect()
					end
					Connections = {}
					
					if func then
						task.spawn(func)
					end
				end
				
				function ModuleReturn:StartConnections()
					for _, func in ipairs(StartFunctions) do
						table.insert(Connections, RunService.Heartbeat:Connect(func))
					end
				end

				table.insert(NovaLibrary.Connections, ModuleText.MouseButton1Down:Connect(function()
					ModuleReturn:Toggle();
				end))
				table.insert(NovaLibrary.Connections, ModuleText.MouseButton2Down:Connect(function()
					DropdownFrame.Visible = not DropdownFrame.Visible
				end))

				table.insert(NovaLibrary.Connections, UserInputService.InputBegan:Connect(function(Key, Gpe)
					if not Gpe and Key.KeyCode ~= Enum.KeyCode.Unknown and Key.KeyCode == Enum.KeyCode[Config[Table.Name].Keybind] then
						ModuleReturn:Toggle();
					end
				end))
				
				if GetConfigValue(Table.Name, "Enabled", nil, false) then
					task.delay(0.15, function()
						if not ModuleReturn.Enabled then
							ModuleReturn:Toggle();
						end
					end)
				end
				
				self.Modules[Table.Name] = ModuleReturn

				return ModuleReturn
			end,
		}
		
		return Windows[Name]
	end
end

shared.NovaLibrary = NovaLibrary

return NovaLibrary
