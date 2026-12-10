Concord.component("enemy", function(c, enemy_type)
	assert:type(enemy_type, T_STR)
	c.enemy_type = enemy_type
end)
