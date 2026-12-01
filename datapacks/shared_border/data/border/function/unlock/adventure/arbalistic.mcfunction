scoreboard players set #adventure/arbalistic bab 1
scoreboard players add #count bab 1
worldborder add 10
tellraw @a [{"selector": "@a[advancements={minecraft:adventure/arbalistic=true}]", "color": "yellow"}, {"text": " haalde ", "color": "gold"}, {"text": "[", "color": "green", "extra": [{"translate": "advancements.adventure.arbalistic.title"}, "]"]}, {"text": "! Iedereen krijgt hem, border +10 (", "color": "gold"}, {"score": {"name": "#count", "objective": "bab"}, "color": "gold"}, {"text": " advancements)", "color": "gold"}]
