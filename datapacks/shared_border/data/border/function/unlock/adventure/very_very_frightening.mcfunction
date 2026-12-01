scoreboard players set #adventure/very_very_frightening bab 1
scoreboard players add #count bab 1
worldborder add 10
tellraw @a [{"selector": "@a[advancements={minecraft:adventure/very_very_frightening=true}]", "color": "yellow"}, {"text": " haalde ", "color": "gold"}, {"text": "[", "color": "green", "extra": [{"translate": "advancements.adventure.very_very_frightening.title"}, "]"]}, {"text": "! Iedereen krijgt hem, border +10 (", "color": "gold"}, {"score": {"name": "#count", "objective": "bab"}, "color": "gold"}, {"text": " advancements)", "color": "gold"}]
