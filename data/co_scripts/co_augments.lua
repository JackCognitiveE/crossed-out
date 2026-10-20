mods.co = {}


local userdata_table = mods.multiverse.userdata_table
local vter = mods.multiverse.vter
--[[
script.on_internal_event(Defines.InternalEvents.SHIP_LOOP, function(ship)
    if ship:HasAugmentation("CO_RAVAGER_ENERSHIELD")>0 then

        local shieldPower = ship.shieldSystem.shields.power
        local coShdPw = shieldPower.second
        --print("You could have", coShdPw, "bubbles rn")
        if shieldPower.first > 0 then
            for coEshd = 1, coShdPw do
                shieldPower.first = math.max(0, shieldPower.first - 1)
                ship.shieldSystem:AddSuperShield(ship.shieldSystem.superUpLoc)
            end
        end
    end
end)

script.on_internal_event(Defines.InternalEvents.GET_AUGMENTATION_VALUE, function(ship, augName, augValue)
    if augName == "SHIELD_RECHARGE" and ship:HasAugmentation("CO_RAVAGER_ENERSHIELD")>0 then
        local shieldPower = ship:GetShieldPower()
        augValue = augValue + (shieldPower.second*0.25)
        --print(shieldPower.second)
    end
    return Defines.Chain.CONTINUE, augValue
end, -100)]]

script.on_internal_event(Defines.InternalEvents.SHIP_LOOP, function(ship)
    if ship:HasAugmentation("CO_RAVAGER_PLATING_FORGOTTEN") > 0 then
        local maxHull = Hyperspace.ships(ship.iShipId).ship.hullIntegrity.second
        local currentHull = Hyperspace.ships(ship.iShipId).ship.hullIntegrity.first
        local hullDif = maxHull - currentHull
        if hullDif == 5 then
            Hyperspace.ships(ship.iShipId).ship.hullIntegrity.second = currentHull
        elseif hullDif > 5 then
            Hyperspace.ships(ship.iShipId).ship.hullIntegrity.second = maxHull - 5
        end
    end
end)


local function handle_reduction_armor(ship, projectile, location, damage)
    if ship:HasAugmentation("CO_RAVAGER_PLATING_FORGOTTEN") > 0 then
        if damage.iDamage > 1 then
            damage.iDamage = 1
        end
    end
end
script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA, handle_reduction_armor)
script.on_internal_event(Defines.InternalEvents.DAMAGE_BEAM, function(ship, projectile, location, damage, realNewTile, beamHitType)
    if beamHitType == Defines.BeamHit.NEW_ROOM then
        handle_reduction_armor(ship, projectile, location, damage)
    end
end)


mods.co.humpbackArmor = {
    CO_RAVAGER_PLATING_HUMPBACK_WEAK = {
        damageReq = 10,
        buffChance = 0.15
    },
    CO_RAVAGER_PLATING_HUMPBACK = {
        damageReq = 12,
        buffChance = 0.3
    }
}
local humpbackArmor = mods.co.humpbackArmor

local function handle_humpback_armor(ship, projectile, location, damage)
    for augName, armorData in pairs(humpbackArmor) do
        if Hyperspace.ships(1 - ship.iShipId):HasAugmentation(augName) > 0 then

            local maxHull = Hyperspace.ships(1 - ship.iShipId).ship.hullIntegrity.second
            local currentHull = Hyperspace.ships(1 - ship.iShipId).ship.hullIntegrity.first

            local hullDif = math.min(armorData.damageReq, maxHull - currentHull)
            local dmgUpChance = armorData.buffChance/armorData.damageReq * hullDif

            local random = math.random()
            print("hullDif: "..hullDif..", dmgUpChance: "..dmgUpChance..", random: "..random)

            if dmgUpChance > random then
                damage.iDamage = damage.iDamage + 1
            end
        end
    end
end

script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA, handle_humpback_armor)
script.on_internal_event(Defines.InternalEvents.DAMAGE_BEAM, function(ship, projectile, location, damage, realNewTile, beamHitType)
    if beamHitType == Defines.BeamHit.NEW_ROOM then
        handle_humpback_armor(ship, projectile, location, damage, true)
    end
end)