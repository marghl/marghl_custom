local TORCH = "default:torch"
local ENTITY = "marghl_custom:offhand_torch"

local torch_def = assert(minetest.registered_items[TORCH])
local torch_groups = table.copy(torch_def.groups or {})
torch_groups.armor_shield = 1
torch_groups.armor_use = 0

local attached = {}

local function get_armor_inventory(player)
	local name = player:get_player_name()
	return minetest.get_inventory({
		type = "detached",
		name = name .. "_armor",
	})
end

local function is_equipped(player)
	local inv = get_armor_inventory(player)
	return inv and inv:contains_item("armor", TORCH)
end

local function remove_attachment(name)
	local object = attached[name]
	if object and object:get_pos() then
		object:remove()
	end
	attached[name] = nil
end

local function add_attachment(player)
	local name = player:get_player_name()
	local object = attached[name]
	if object and object:get_pos() then
		return
	end

	object = minetest.add_entity(player:get_pos(), ENTITY)
	if not object then
		return
	end
	object:set_attach(player, "Arm_Left", {x = 0, y = 3, z = 1}, {
		x = 90,
		y = 0,
		z = 0,
	})
	attached[name] = object
end

local function sync_attachment(player)
	if is_equipped(player) then
		add_attachment(player)
	else
		remove_attachment(player:get_player_name())
	end
end

local function return_item(player, stack)
	if stack:is_empty() then
		return
	end
	local inv = player:get_inventory()
	local leftover = inv:add_item("main", stack)
	if not leftover:is_empty() then
		minetest.add_item(player:get_pos(), leftover)
	end
end

local function equip_one_torch(itemstack, player)
	if not player or not player:is_player() or is_equipped(player) then
		return itemstack
	end

	local single_torch = ItemStack(TORCH)
	local previous = armor:equip(player, single_torch)
	if previous:get_name() == TORCH then
		return itemstack
	end

	itemstack:take_item(1)
	return_item(player, previous)
	return itemstack
end

minetest.register_entity(ENTITY, {
	initial_properties = {
		visual = "wielditem",
		visual_size = {x = 0.35, y = 0.35},
		textures = {TORCH},
		physical = false,
		pointable = false,
		collide_with_objects = false,
		static_save = false,
		glow = 12,
	},
})

minetest.override_item(TORCH, {
	groups = torch_groups,
	armor_groups = {fleshy = 0},
	texture = "",
	preview = "",
	on_secondary_use = equip_one_torch,
})

armor:register_on_equip(function(player, index, stack)
	if stack:get_name() == TORCH then
		add_attachment(player)
	end
end)

armor:register_on_unequip(function(player, index, stack)
	if stack:get_name() == TORCH then
		remove_attachment(player:get_player_name())
	end
end)

armor:register_on_update(sync_attachment)

minetest.register_on_leaveplayer(function(player)
	remove_attachment(player:get_player_name())
end)
