local Virovirokun, super = Class(Encounter)

function Virovirokun:init()
    super.init(self)

    self.text = "* Virovirokun floated in!"
    self.background = true

    self:addEnemy("virovirokun", 530, 148)
    self:addEnemy("virovirokun", 560, 262)
end

return Virovirokun