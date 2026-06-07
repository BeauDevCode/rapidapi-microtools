local ServerStorage = game:GetService("ServerStorage")

local TestServiceRunner = {}

function TestServiceRunner.RunAll()
	local testsFolder = ServerStorage:FindFirstChild("Tests")
	if not testsFolder then
		warn("[TestService] No ServerStorage.Tests folder found. Sync with Rojo first.")
		return false
	end

	local results = {}
	local allPassed = true

	for _, module in ipairs(testsFolder:GetDescendants()) do
		if module:IsA("ModuleScript") and module.Name:match("Spec$") then
			local ok, testModule = pcall(require, module)
			if not ok then
				allPassed = false
				table.insert(results, { name = module:GetFullName(), ok = false, message = tostring(testModule) })
				continue
			end

			local passed, message = pcall(testModule.run)
			if not passed then
				allPassed = false
			end
			table.insert(results, { name = module:GetFullName(), ok = passed, message = tostring(message or "ok") })
		end
	end

	for _, result in ipairs(results) do
		print(("[TestService] %s %s %s"):format(result.ok and "PASS" or "FAIL", result.name, result.message))
	end

	return allPassed, results
end

return TestServiceRunner

