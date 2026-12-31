Concord.component("ui_element")

Concord.component("ui_hint_anim", function(c, drift_speed, drift_amount, damage_drift_amount)
	assert:type_or_nil(drift_speed, T_NUM)
	assert:type_or_nil(drift_amount, T_NUM)
	assert:type_or_nil(damage_drift_amount, T_NUM)
	drift_amount = drift_amount or 0.06
	c.drift_speed = drift_speed or 1.1
	c.drift_amount = drift_amount
	c.damage_drift_amount = damage_drift_amount or drift_amount
end)

Concord.component("layer", function(c, id, n)
	assert:type(id, T_STR)
	assert:type_or_nil(n, T_NUM)
	c.id = id
	c.n = n or 0
end)
