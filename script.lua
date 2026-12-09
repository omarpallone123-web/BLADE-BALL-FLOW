--[[  NovaUI – libreria UI moderna in stile Wind UI  ]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Theme = {
    Background = Color3.fromRGB(15, 16, 21),
    Element    = Color3.fromRGB(24, 26, 34),
    Hover      = Color3.fromRGB(32, 35, 46),
    Stroke     = Color3.fromRGB(44, 47, 61),
    Accent     = Color3.fromRGB(92, 132, 255),
    Text       = Color3.fromRGB(236, 239, 246),
    SubText    = Color3.fromRGB(140, 146, 166),
    Danger     = Color3.fromRGB(235, 87, 87),
}

---------------------------------------------------------------------
-- Utility
---------------------------------------------------------------------
local function Create(class, props, children)
    local obj = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else obj[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = obj end
    if parent then obj.Parent = parent end
    return obj
end

local function Corner(r) return Create("UICorner", {CornerRadius = UDim.new(0, r)}) end
local function Stroke(c) return Create("UIStroke", {Color = c or Theme.Stroke, Thickness = 1}) end

local function Tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Fire(cb, ...)
    if typeof(cb) == "function" then task.spawn(cb, ...) end
end

local function GetGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local ok2, core = pcall(function()
        local cg = game:GetService("CoreGui")
        local test = Instance.new("Folder")
        test.Parent = cg
        test:Destroy()
        return cg
    end)
    if ok2 and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

---------------------------------------------------------------------
-- Libreria
---------------------------------------------------------------------
local Nova = {}

function Nova:CreateWindow(cfg)
    cfg = cfg or {}
    local size = cfg.Size or Vector2.new(600, 410)
    local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift

    local Window = {Tabs = {}, Connections = {}}
    local parent = GetGuiParent()
    local old = parent:FindFirstChild("NovaUI")
    if old then old:Destroy() end

    local Gui = Create("ScreenGui", {
        Name = "NovaUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = parent,
    })

    local Main = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size.X, size.Y), BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0, ClipsDescendants = true, Parent = Gui,
    }, {Corner(12), Stroke()})
    local Scale = Create("UIScale", {Scale = 0.8, Parent = Main})
    Tween(Scale, 0.45, {Scale = 1}, Enum.EasingStyle.Back)

    -- Topbar
    local Topbar = Create("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Parent = Main})
    Create("Frame", {
        Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -110, 1, 0),
        BackgroundTransparency = 1, Parent = Topbar,
    }, {
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
            VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
        }),
        Create("Frame", {Size = UDim2.fromOffset(10, 10), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, LayoutOrder = 1}, {Corner(5)}),
        Create("TextLabel", {
            Text = cfg.Title or "Nova UI", Font = Enum.Font.GothamBold, TextSize = 15,
            TextColor3 = Theme.Text, BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), LayoutOrder = 2,
        }),
        Create("TextLabel", {
            Text = cfg.SubTitle or "", Font = Enum.Font.Gotham, TextSize = 13,
            TextColor3 = Theme.SubText, BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), LayoutOrder = 3,
        }),
    })
    Create("Frame", {Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = Main})

    local function TopButton(text, offset, hoverColor)
        local b = Create("TextButton", {
            Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.SubText,
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, offset, 0.5, 0),
            Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Theme.Element,
            BackgroundTransparency = 1, AutoButtonColor = false, Parent = Topbar,
        }, {Corner(8)})
        b.MouseEnter:Connect(function() Tween(b, 0.2, {BackgroundTransparency = 0, TextColor3 = hoverColor}) end)
        b.MouseLeave:Connect(function() Tween(b, 0.2, {BackgroundTransparency = 1, TextColor3 = Theme.SubText}) end)
        return b
    end
    local CloseBtn = TopButton("X", -10, Theme.Danger)
    local MinBtn = TopButton("-", -42, Theme.Text)

    -- Sidebar + pagine
    local Sidebar = Create("Frame", {
        Position = UDim2.fromOffset(0, 47), Size = UDim2.new(0, 150, 1, -47),
        BackgroundTransparency = 1, Parent = Main,
    }, {
        Create("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
        Create("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
    })
    Create("Frame", {Position = UDim2.fromOffset(150, 47), Size = UDim2.new(0, 1, 1, -47), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = Main})
    local Pages = Create("Frame", {
        Position = UDim2.fromOffset(151, 47), Size = UDim2.new(1, -151, 1, -47),
        BackgroundTransparency = 1, Parent = Main,
    })

    -- Notifiche
    local NotifHolder = Create("Frame", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.new(0, 280, 1, -32), BackgroundTransparency = 1, Parent = Gui,
    }, {
        Create("UIListLayout", {
            Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })

    function Window:Notify(o)
        o = o or {}
        local duration = o.Duration or 4
        local wrap = Create("Frame", {Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, Parent = NotifHolder})
        local card = Create("Frame", {
            Position = UDim2.fromScale(1.3, 0), Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Theme.Element, BorderSizePixel = 0, ClipsDescendants = true, Parent = wrap,
        }, {
            Corner(10), Stroke(),
            Create("TextLabel", {
                Text = o.Title or "Notifica", Font = Enum.Font.GothamBold, TextSize = 14,
                TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
                BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 16),
            }),
            Create("TextLabel", {
                Text = o.Content or "", Font = Enum.Font.Gotham, TextSize = 13,
                TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
                BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -28, 0, 30),
            }),
        })
        local bar = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = card,
        })
        Tween(card, 0.45, {Position = UDim2.fromScale(0, 0)})
        Tween(bar, duration, {Size = UDim2.new(0, 0, 0, 2)}, Enum.EasingStyle.Linear)
        task.delay(duration, function()
            Tween(card, 0.4, {Position = UDim2.fromScale(1.3, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            task.wait(0.4)
            wrap:Destroy()
        end)
    end

    -- Drag
    local dragging, dragStart, startPos
    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    table.insert(Window.Connections, UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            Tween(Main, 0.12, {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)})
        end
    end))

    -- Mostra/nascondi con tasto
    table.insert(Window.Connections, UIS.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == toggleKey then Gui.Enabled = not Gui.Enabled end
    end))

    -- Minimizza / chiudi
    local minimized = false
    MinBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        Tween(Main, 0.35, {Size = UDim2.fromOffset(size.X, minimized and 46 or size.Y)})
    end)

    function Window:Destroy()
        for _, c in ipairs(Window.Connections) do c:Disconnect() end
        Tween(Scale, 0.3, {Scale = 0}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        task.wait(0.3)
        Gui:Destroy()
    end
    CloseBtn.MouseButton1Click:Connect(function() Window:Destroy() end)

    -----------------------------------------------------------------
    -- Tab
    -----------------------------------------------------------------
    function Window:Tab(name)
        local Tab = {}

        local btn = Create("TextButton", {
            Text = "", Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.Element,
            BackgroundTransparency = 1, AutoButtonColor = false, Parent = Sidebar,
        }, {Corner(8)})
        local label = Create("TextLabel", {
            Text = name, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Theme.SubText,
            TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -14, 1, 0), Parent = btn,
        })
        local indicator = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(3, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = btn,
        }, {Corner(2)})

        local page = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false, Parent = Pages,
        }, {
            Create("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
                PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
            }),
        })

        local entry = {btn = btn, label = label, indicator = indicator, page = page}
        table.insert(Window.Tabs, entry)

        local function Select()
            for _, t in ipairs(Window.Tabs) do
                t.page.Visible = false
                Tween(t.btn, 0.25, {BackgroundTransparency = 1})
                Tween(t.label, 0.25, {TextColor3 = Theme.SubText})
                Tween(t.indicator, 0.25, {Size = UDim2.fromOffset(3, 0)})
            end
            page.Visible = true
            Tween(btn, 0.25, {BackgroundTransparency = 0})
            Tween(label, 0.25, {TextColor3 = Theme.Text})
            Tween(indicator, 0.25, {Size = UDim2.fromOffset(3, 16)})
        end
        btn.MouseButton1Click:Connect(Select)
        if #Window.Tabs == 1 then Select() end

        -- Helper elementi
        local function Base(height)
            return Create("Frame", {
                Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Element,
                BorderSizePixel = 0, Parent = page,
            }, {Corner(8), Stroke()})
        end
        local function Title(parent, text, h)
            return Create("TextLabel", {
                Text = text, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
                Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, h or 42), Parent = parent,
            })
        end
        local function Overlay(parent, h)
            local b = Create("TextButton", {
                Text = "", BackgroundTransparency = 1, Size = h and UDim2.new(1, 0, 0, h) or UDim2.fromScale(1, 1),
                ZIndex = 5, Parent = parent,
            })
            b.MouseEnter:Connect(function() Tween(parent, 0.2, {BackgroundColor3 = Theme.Hover}) end)
            b.MouseLeave:Connect(function() Tween(parent, 0.2, {BackgroundColor3 = Theme.Element}) end)
            return b
        end

        function Tab:Section(text)
            Create("TextLabel", {
                Text = string.upper(text), Font = Enum.Font.GothamBold, TextSize = 11,
                TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left,
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), Parent = page,
            })
        end

        function Tab:Paragraph(o)
            Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Element, BorderSizePixel = 0, Parent = page,
            }, {
                Corner(8), Stroke(),
                Create("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
                Create("UIPadding", {
                    PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
                    PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
                }),
                Create("TextLabel", {
                    Text = o.Title or "", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1,
                }),
                Create("TextLabel", {
                    Text = o.Content or "", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Theme.SubText,
                    TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
                }),
            })
        end

        function Tab:Button(o)
            local f = Base(42)
            Title(f, o.Title or "Button")
            Create("TextLabel", {
                Text = ">", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.SubText,
                TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
                Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), Parent = f,
            })
            local b = Overlay(f)
            b.MouseButton1Click:Connect(function()
                Tween(f, 0.1, {BackgroundColor3 = Theme.Accent})
                task.delay(0.1, function() Tween(f, 0.3, {BackgroundColor3 = Theme.Hover}) end)
                Fire(o.Callback)
            end)
        end

        function Tab:Toggle(o)
            local state = o.Default or false
            local f = Base(42)
            Title(f, o.Title or "Toggle")
            local switch = Create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset(38, 20), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = f,
            }, {Corner(10)})
            local knob = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
                Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = switch,
            }, {Corner(7)})

            local Toggle = {}
            function Toggle:Set(v, silent)
                state = v
                Tween(switch, 0.25, {BackgroundColor3 = state and Theme.Accent or Theme.Stroke})
                Tween(knob, 0.25, {Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)})
                if not silent then Fire(o.Callback, state) end
            end
            Overlay(f).MouseButton1Click:Connect(function() Toggle:Set(not state) end)
            Toggle:Set(state, true)
            return Toggle
        end

        function Tab:Slider(o)
            local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
            local value = o.Default or min
            local f = Base(58)
            Title(f, o.Title or "Slider", 36)
            local valLabel = Create("TextLabel", {
                Text = "", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Theme.SubText,
                TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
                Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 36), Parent = f,
            })
            local bar = Create("Frame", {
                Position = UDim2.new(0, 14, 0, 40), Size = UDim2.new(1, -28, 0, 6),
                BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = f,
            }, {Corner(3)})
            local fill = Create("Frame", {
                Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = bar,
            }, {Corner(3)})
            Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = fill,
            }, {Corner(7)})
            local hit = Create("TextButton", {
                Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 30),
                Size = UDim2.new(1, -28, 0, 26), ZIndex = 5, Parent = f,
            })

            local Slider = {}
            function Slider:Set(v, silent)
                v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
                value = v
                valLabel.Text = tostring(math.floor(v * 100 + 0.5) / 100)
                Tween(fill, 0.15, {Size = UDim2.fromScale((v - min) / (max - min), 1)})
                if not silent then Fire(o.Callback, v) end
            end

            local sliding = false
            local function Update(input)
                local pct = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                Slider:Set(min + (max - min) * pct)
            end
            hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.
