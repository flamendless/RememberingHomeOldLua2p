local Session = {
	bags = {},
}

function Session.put(namespace, data)
	assert:type(namespace, T_STR)
	assert:type(data, T_TAB)
	Session.bags[namespace] = data
end

function Session.peek(namespace)
	assert:type(namespace, T_STR)
	return Session.bags[namespace]
end

function Session.take(namespace)
	assert:type(namespace, T_STR)
	local data = Session.bags[namespace]
	Session.bags[namespace] = nil
	return data
end

function Session.clear(namespace)
	assert:type(namespace, T_STR)
	Session.bags[namespace] = nil
end

return Session
