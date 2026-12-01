execute unless score #forced island matches 1 run forceload add -16 -16 15 15
scoreboard players set #forced island 1
execute if loaded -8 64 -8 if loaded 8 64 8 if loaded -8 64 8 if loaded 8 64 -8 run function island:build
