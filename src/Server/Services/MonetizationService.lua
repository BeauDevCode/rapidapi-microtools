local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local MonetizationService = {}

-- Replace these placeholder zeroes with real MarketplaceService product IDs
-- inside Roblox Creator Dashboard before enabling purchases.
MonetizationService.ProductIds = Config.ProductPlaceholders

local function placeholderPurchase(name)
	return {
		ok = false,
		reason = "placeholder-product-id",
		product = name,
		productId = MonetizationService.ProductIds[name] or 0,
	}
end

function MonetizationService.buyCoinsSmall()
	return placeholderPurchase("CoinsSmall")
end

function MonetizationService.buyLuckySeed()
	return placeholderPurchase("LuckySeed")
end

function MonetizationService.buyExtraCropSlot()
	return placeholderPurchase("ExtraCropSlot")
end

function MonetizationService.buyShieldRefill()
	return placeholderPurchase("ShieldRefill")
end

function MonetizationService.buyVIPGreenhouse()
	return placeholderPurchase("VIPGreenhouse")
end

function MonetizationService.buyPetEgg()
	return placeholderPurchase("PetEgg")
end

function MonetizationService.buyFashionPack()
	return placeholderPurchase("FashionPack")
end

function MonetizationService.buySlimeBoost()
	return placeholderPurchase("SlimeBoost")
end

return MonetizationService

