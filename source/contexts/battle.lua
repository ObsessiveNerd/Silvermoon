import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"

import "player"
import "enemies/enemy_factory"
import "contexts/reload"

local pd = playdate
local gfx = playdate.graphics
local enemyFactory = EnemyFactory()
-- local reloadContext = Reload()

class('Battle').extends()

kKnifeIndex = 0
kGunIndex = 1
kBlockIndex = 2

function Battle:init()
    self.x = 200
    self.y = 120
    self.isReloading = false
end

reloadContext = nil

function Battle:setup()
    self.selectionFrameSize = 40
    self.selectedItemIndex = 0
    self.selectedFrameStartX = 105

    pd.display.setScale(1)
    reloadContext = Reload()

    self.background = gfx.image.new("sprites/forest")
    self.backgroundSprite = gfx.sprite.new(self.background)
    self.backgroundSprite:moveTo(200, 120)
    self.backgroundSprite:add()

    self:createEnemies()

    local cowboyIcon = gfx.image.new("sprites/battle_info")
    self.cowboySprite = gfx.sprite.new(cowboyIcon)
    self.cowboySprite:moveTo(200, 120)
    self.cowboySprite:add()

    local health, maxHealth = player:getHealthValues()
    self.playerHealthBar = StatusBar(150, 160, health, maxHealth, gfx.image.new("sprites/heart"), 1)

    self.selectionFrame = gfx.image.new("sprites/selection_frame")
    self.selectionFrameSprite = gfx.sprite.new(self.selectionFrame)
    self.selectionFrameSprite:moveTo(self.selectedFrameStartX, 195)
    self.selectionFrameSprite:add()

    reloadContext:setupScaled(0.6, 80, 80)
    reloadContext:ignoreCloseButton()

end

function Battle:createEnemies()
    --Here's where we'll create enemies
    self.numberoOfEnemies = 1
    self.numberOfEnemiesDefeated = 0
    self.enemy = enemyFactory:createEnemy("werewolf")
    self.enemy:setDefaultPosition(300, 135)
    self.enemy:setScale(1.5)
    self.enemy:addDiedListener(function() 
        print("Enemy died!")
        self.numberOfEnemiesDefeated = self.numberOfEnemiesDefeated + 1
    end)
end

function Battle:update()
    gfx.sprite.update()

    self:checkItemSelection()

    if pd.isCrankDocked() then
        if pd.buttonJustPressed(pd.kButtonA) then
            if self.selectedItemIndex == kGunIndex then
                local hasBullet = reloadContext:battleFire()
                if hasBullet then
                    self.enemy:takeDamage(10)
                end
            end
        end 
    else
        reloadContext:update()
    end

    self:checkBattleEnd()

    self.playerHealthBar:setValue(player.health)
end

-- function pd.crankUndocked()
    
-- end

function Battle:checkItemSelection()
    if pd.buttonJustPressed(pd.kButtonLeft) then
        self.selectedItemIndex = self.selectedItemIndex - 1
        if self.selectedItemIndex < 0 then
            self.selectedItemIndex = 2
        end
    end

    if pd.buttonJustPressed(pd.kButtonRight) then
        self.selectedItemIndex = self.selectedItemIndex + 1
        if self.selectedItemIndex > 2 then
            self.selectedItemIndex = 0
        end
    end
    self.selectionFrameSprite:moveTo(self.selectedFrameStartX + (self.selectedItemIndex * self.selectionFrameSize), 195)
end

function Battle:checkBattleEnd()
    if self.numberOfEnemiesDefeated >= self.numberoOfEnemies then
        print("All enemies defeated! Returning to world.")
        setContext('World')
    end
end

function Battle:tearDown()
    self.enemy:tearDown()
    self.playerHealthBar:tearDown()
    reloadContext:tearDown()

    -- self.battleScreenSprite:remove()
    self.selectionFrameSprite:remove()
    self.backgroundSprite:remove()
    self.cowboySprite:remove()
end

function Battle:getContextName()
    return "Battle"
end