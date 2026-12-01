scoreboard players set #size bab 10
scoreboard players operation #size bab *= #count bab
scoreboard players add #size bab 10
execute store result storage border:s size int 1 run scoreboard players get #size bab
function border:apply with storage border:s
