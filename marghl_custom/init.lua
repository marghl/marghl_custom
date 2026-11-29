marghl_custom = rawget(_G, "marghl_custom") or {}
marghl_custom.storage = minetest.get_mod_storage()
marghl_custom.S = minetest.get_translator(minetest.get_current_modname())

dofile(minetest.get_modpath(minetest.get_current_modname()) .. "/tutorial.lua")
dofile(minetest.get_modpath(minetest.get_current_modname()) .. "/afk_kick.lua")

if minetest.get_modpath("default") and minetest.get_modpath("3d_armor") and
		minetest.get_modpath("shields") then
	dofile(minetest.get_modpath(minetest.get_current_modname()) .. "/offhand_torch.lua")
end
