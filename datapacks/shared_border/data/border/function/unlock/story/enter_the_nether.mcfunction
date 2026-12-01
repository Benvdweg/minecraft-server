scoreboard players set #story/enter_the_nether bab 1
scoreboard players add #count bab 1
worldborder add 10
tellraw @a [{"selector": "@a[advancements={minecraft:story/enter_the_nether=true}]", "color": "yellow"}, {"text": " haalde ", "color": "gold"}, {"text": "[", "color": "green", "extra": [{"translate": "advancements.story.enter_the_nether.title"}, "]"]}, {"text": "! Iedereen krijgt hem, border +10 (", "color": "gold"}, {"score": {"name": "#count", "objective": "bab"}, "color": "gold"}, {"text": " advancements)", "color": "gold"}]
