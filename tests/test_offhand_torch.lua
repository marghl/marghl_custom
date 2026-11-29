local script = debug.getinfo(1, "S").source:sub(2)
local root = script:match("^(.*)/tests/[^/]+$") or "."

local armor_callbacks = {equip = {}, unequip = {}, update = {}}
local registered_entity
local override
local armor_list = {}
local added_entities = 0

table.copy = table.copy or function(source)
	local result = {}
	for key, value in pairs(source) do
		result[key] = value
	end
	return result
end

local function stack(name, count)
	local value = {name = name or "", count = count or (name and 1 or 0)}
	function value:get_name()
		return self.name
	end
	function value:is_empty()
		return self.name == "" or self.count == 0
	end
	function value:take_item(amount)
		self.count = math.max(0, self.count - amount)
		if self.count == 0 then
			self.name = ""
		end
	end
	return value
end

ItemStack = function(spec)
	return stack(spec, 1)
end

local armor_inv = {
	contains_item = function(_, listname, itemname)
		return armor_list[itemname] == true
	end,
}

local main_inv = {
	add_item = function(_, listname, itemstack)
		return stack()
	end,
}

local player = {
	get_player_name = function()
		return "alice"
	end,
	get_pos = function()
		return {x = 0, y = 0, z = 0}
	end,
	get_inventory = function()
		return main_inv
	end,
	is_player = function()
		return true
	end,
}

minetest = {
	registered_items = {
		["default:torch"] = {
			groups = {torch = 1, flammable = 1},
		},
	},
	get_inventory = function()
		return armor_inv
	end,
	register_entity = function(name, definition)
		registered_entity = {name = name, definition = definition}
	end,
	override_item = function(name, definition)
		override = {name = name, definition = definition}
	end,
	add_entity = function()
		added_entities = added_entities + 1
		local alive = true
		return {
			get_pos = function()
				return alive and {x = 0, y = 0, z = 0} or nil
			end,
			set_attach = function() end,
			remove = function()
				alive = false
			end,
		}
	end,
	add_item = function() end,
	register_on_leaveplayer = function() end,
}

armor = {
	register_on_equip = function(_, callback)
		armor_callbacks.equip[#armor_callbacks.equip + 1] = callback
	end,
	register_on_unequip = function(_, callback)
		armor_callbacks.unequip[#armor_callbacks.unequip + 1] = callback
	end,
	register_on_update = function(_, callback)
		armor_callbacks.update[#armor_callbacks.update + 1] = callback
	end,
	equip = function(_, wearer, itemstack)
		armor_list["default:torch"] = true
		armor_callbacks.equip[1](wearer, 1, itemstack)
		return stack()
	end,
}

dofile(root .. "/marghl_custom/offhand_torch.lua")

assert(registered_entity.name == "marghl_custom:offhand_torch", "attachment entity missing")
assert(override.name == "default:torch", "default torch must be extended directly")
assert(override.definition.groups.armor_shield == 1, "torch must use shield slot")
assert(override.definition.armor_groups.fleshy == 0, "torch must not provide protection")
assert(override.definition.texture == "", "torch must not add an armor skin overlay")

local wielded = stack("default:torch", 10)
override.definition.on_secondary_use(wielded, player)
assert(wielded.count == 9, "equipping must consume exactly one torch from the stack")
assert(added_entities == 1, "equipping must attach one visible torch")

armor_callbacks.update[1](player)
assert(added_entities == 1, "armor updates must not duplicate the attachment")

armor_list["default:torch"] = nil
armor_callbacks.unequip[1](player, 1, stack("default:torch", 1))
armor_callbacks.update[1](player)
assert(added_entities == 1, "unequipping must not create another attachment")

print("Offhand torch validation passed: shield slot, no armor, single attachment, stack handling.")
