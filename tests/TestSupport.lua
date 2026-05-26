local TestSupport = {}

function TestSupport.fakePlayer(userId, name)
	return {
		UserId = userId,
		Name = name or ("Player" .. tostring(userId)),
	}
end

function TestSupport.assertTrue(value, message)
	assert(value == true, message or "expected true")
end

function TestSupport.assertFalse(value, message)
	assert(value == false, message or "expected false")
end

function TestSupport.assertEqual(actual, expected, message)
	assert(actual == expected, (message or "values differ") .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

function TestSupport.assertBetween(actual, minValue, maxValue, message)
	assert(actual >= minValue and actual <= maxValue, (message or "value out of range") .. ": " .. tostring(actual))
end

return TestSupport

