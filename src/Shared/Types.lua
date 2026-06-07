export type CurrencyReason = string

export type Crop = {
	id: string,
	kind: string,
	stage: string,
	plantedAt: number,
	lastCollectedAt: number,
	shieldUntil: number?,
}

export type Pet = {
	id: string,
	name: string,
	level: number,
	hp: number,
	attack: number,
	abilityCooldown: number,
}

export type Slime = {
	id: string,
	kind: string,
	rarity: string,
	baseValue: number,
	generationRate: number,
}

export type PlayerProfile = {
	coins: number,
	inventory: { [string]: number },
	unlockedGames: { [string]: boolean },
	crops: { Crop },
	pets: { Pet },
	slimes: { Slime },
	outfits: { [string]: any },
	upgrades: { [string]: number },
	timestamps: { [string]: number },
	transactionLog: { string },
}

return {}

