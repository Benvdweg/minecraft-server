scoreboard players set #adventure/hero_of_the_village bab 1
scoreboard players add #count bab 1
worldborder add 10
tellraw @a [{"selector": "@a[advancements={minecraft:adventure/hero_of_the_village=true}]", "color": "yellow"}, {"text": " haalde ", "color": "gold"}, {"text": "[", "color": "green", "extra": [{"translate": "advancements.adventure.hero_of_the_village.title"}, "]"]}, {"text": "! Iedereen krijgt hem, border +10 (", "color": "gold"}, {"score": {"name": "#count", "objective": "bab"}, "color": "gold"}, {"text": " advancements)", "color": "gold"}]
