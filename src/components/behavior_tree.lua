Concord.component("behavior_tree", function(c, beehive, nodes)
	assert:type(beehive, T_FUN)
	assert:type(nodes, T_TAB)
	c.beehive = beehive
	c.nodes = nodes
	c.current_node = nil
	c.result = ""
end)
