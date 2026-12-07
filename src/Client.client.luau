const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")
const UserInputService = game:GetService("UserInputService")

-- Enable Dev Mode and React DevTools in Studio
if RunService:IsStudio() then
	const ReactGlobals = require("@Packages/react-globals")
	ReactGlobals.__DEV__ = true
	ReactGlobals.__PROFILE__ = true
	require("@Packages/react-devtools")
end

const React = require("@Packages/react")
const ReactRoblox = require("@Packages/react-roblox")
const closeInventory = require("@Api/closeInventory")

const App = require("@Components/App")
const useBackpack = require("@Components/useBackpack")
const useBackpackInput = require("@Components/useBackpackInput")

const DESIGN_SHEET = script.Parent.Design.SatchelStyleSheet

const e = React.createElement
const useState = React.useState
const useEffect = React.useEffect
const useCallback = React.useCallback

const player = Players.LocalPlayer :: Player
const playerGui = player:WaitForChild("PlayerGui") :: PlayerGui

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

const handle = Instance.new("ScreenGui")
handle.Name = "SatchelGui"
handle.ResetOnSpawn = false
handle.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
handle:SetAttribute("HotbarSlotCount", 10)
handle.Parent = playerGui

const root = ReactRoblox.createRoot(handle)

const function Satchel()
	-- Open and close backpack based on bindable events
	const opened, setOpened = useState(false)
	const selectionRoot, setSelectionRoot = useState(nil :: GuiObject?)
	const onSelectionRootChanged = useCallback(function(rootGui: GuiObject?)
		setSelectionRoot(rootGui)
	end, {})

	useEffect(function()
		const bindableEvents = script.Parent.BindableEvents

		const inventoryOpenedSignal = bindableEvents.InventoryOpened.Event:Connect(function()
			setOpened(true)
		end)
		const inventoryClosedSignal = bindableEvents.InventoryClosed.Event:Connect(function()
			setOpened(false)
		end)
		const menuOpenedSignal = GuiService.MenuOpened:Connect(function()
			closeInventory()
		end)

		return function()
			inventoryOpenedSignal:Disconnect()
			inventoryClosedSignal:Disconnect()
			menuOpenedSignal:Disconnect()
		end
	end, {})

	-- Close backpack when clicking outside of it
	useEffect(function()
		const inputSignal = UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
			const inputType = input.UserInputType
			if not gameProcessedEvent then
				if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
					closeInventory()
				end
			end
		end)

		return function()
			inputSignal:Disconnect()
		end
	end, {})

	-- Change slots based on viewport display size
	const slots, setSlots = useState(10)
	const rows, setRows = useState(4)
	const tenFootInterface, setTenFootInterface = useState(false)

	useEffect(function()
		handle:SetAttribute("HotbarSlotCount", slots)
	end, { slots })

	useEffect(function()
		const function updateBackpackSize()
			const screenOrientation = playerGui.CurrentScreenOrientation
			const viewportSize = GuiService.ViewportDisplaySize

			setTenFootInterface(GuiService:IsTenFootInterface() or viewportSize == Enum.DisplaySize.Large)

			if screenOrientation == Enum.ScreenOrientation.Portrait then
				setSlots(3)
				setRows(3)
			elseif viewportSize == Enum.DisplaySize.Small then
				setSlots(5)
				setRows(2)
			else
				setSlots(10)
				setRows(4)
			end
		end

		updateBackpackSize()
		const viewportSignal = GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(updateBackpackSize)
		const orientationSignal =
			playerGui:GetPropertyChangedSignal("CurrentScreenOrientation"):Connect(updateBackpackSize)

		return function()
			viewportSignal:Disconnect()
			orientationSignal:Disconnect()
		end
	end, {})

	const backpack = useBackpack(player, slots)
	const input = useBackpackInput({
		opened = opened,
		hotbarSlotCount = slots,
		items = backpack.items,
		selectionRoot = selectionRoot,
		equipSlot = backpack.equipSlot,
		cycleHotbar = backpack.cycleHotbar,
		unequipAll = backpack.unequipAll,
		removeFromHotbar = backpack.removeFromHotbar,
		move = backpack.move,
	})

	return e(App, {
		slots = slots,
		rows = rows,
		tenFootInterface = tenFootInterface,
		opened = opened,
		items = backpack.items,
		swapSourceIndex = input.swapSourceIndex,
		onSelectionRootChanged = onSelectionRootChanged,
		onSlotActivated = backpack.onSlotActivated,
		onSelectSwap = input.onGamepadSlotActivated,
		onMove = backpack.move,
	})
end

root:render(e(React.Fragment, nil, {
	StyleLink = e("StyleLink", {
		StyleSheet = DESIGN_SHEET,
	}),
	App = e(Satchel),
}))
