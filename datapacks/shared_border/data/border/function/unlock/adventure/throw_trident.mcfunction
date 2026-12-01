scoreboard players set #adventure/throw_trident bab 1
scoreboard players add #count bab 1
worldborder add 10
tellraw @a [{"selector": "@a[advancements={minecraft:adventure/throw_trident=true}]", "color": "yellow"}, {"text": " haalde ", "color": "gold"}, {"text": "[", "color": "green", "extra": [{"translate": "advancements.adventure.throw_trident.title"}, "]"]}, {"text": "! Iedereen krijgt hem, border +10 (", "color": "gold"}, {"score": {"name": "#count", "objective": "bab"}, "color": "gold"}, {"text": " advancements)", "color": "gold"}]
