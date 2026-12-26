creative_init:
    type: world
    debug: false
    events:
        on player joins:
        - if !<player.has_flag[Max_Claims]>:
            - flag player Max_Claims:1

creative_cali:
    type: assignment
    actions:
        on assignment:
        - trigger name:proximity state:true radius:5
        - trigger name:chat state:true cooldown:false radius:5
        - trigger name:click state:true
    interact scripts:
    - creative_cali_main

creative_cali_main:
    type: interact
    debug: false
    steps:

        ## npc intro, offer the tutorial on proximety
        1:
            proximity trigger:
                entry:
                    script:
                    - ratelimit <player> 100s
                    # Welcome player if its their first time
                    - if !<player.has_flag[cali_first_join]>:
                        - narrate "<&8>[<&d>Dreamer<&8>] <&6>Cali<&f>: Hello <player.name>! Welcome to HollowDreams! To get started, you can use <&6>/plot auto <&f>for a plot or claim land in the custom world with a <&6>golden shovel<&f>!"
                        - give golden_shovel
                        - give wooden_axe
                        - execute as_server 'sigil give <player.name> 30'
                    - flag <player> cali_first_join




## Creative Sigil Shop
sigil_shop_npc:
    type: assignment
    actions:
        on assignment:
        - trigger name:click state:true
    interact scripts:
    - sigil_shop_npc_main

sigil_shop_npc_main:
    type: interact
    debug: false
    steps:
        1:
            click trigger:
                script:
                - inventory open d:creative_sigil_shop


creative_sigil_shop:
    type: inventory
    inventory: hopper
    title: Sigil Shop
    gui: true
    slots:
    - [] [plot_button] [claim_button] [claim_block_button] []

plot_button:
    type: item
    material: grass_block
    display name: <&r><&l>Plot <&r>(+1)
    lore:
    - <&6>Price: 100<&l>ღ
    - <&7><&o>Purchase an additional plot
    - <&7><&o>slot! (5 Max)

claim_button:
    type: item
    material: gold_block
    display name: <&r><&l>Claim <&r>(+1)
    lore:
    - <&6>Price: 60<&l>ღ
    - <&7><&o>Purchase the ability to stake
    - <&7><&o>out another claim! (3 Max)

claim_block_button:
    type: item
    material: yellow_stained_glass
    display name: <&r><&l>Claim Blocks <&r>(+500)
    lore:
    - <&6>Price: 10<&l>ღ
    - <&7><&o>Expand an existing claim by
    - <&7><&o>purchasing claim blocks!

sigil_shop_inventory_gui:
    type: world
    events:
        after player clicks plot_button in creative_sigil_shop:
        - inventory close
        - if <player.flag[Sigils]> < 100:
            - narrate "You don't have enough sigils to complete this transaction!"

        # Plot Logic
        - else:
            - if <player.has_permission[plots.plot.5]>:
                - narrate "You have the maximum number of plots!"
                - stop
            - if <player.has_permission[plots.plot.4]>:
                - execute as_server "lp user <player.name> permission set plots.plot.5 true server=HollowDreams"
            - else if <player.has_permission[plots.plot.3]>:
                - execute as_server "lp user <player.name> permission set plots.plot.4 true server=HollowDreams"
            - else if <player.has_permission[plots.plot.2]>:
                - execute as_server "lp user <player.name> permission set plots.plot.3 true server=HollowDreams"
            - else:
                - execute as_server "lp user <player.name> permission set plots.plot.2 true server=HollowDreams"

            - playsound <player> sound:ui.loom.ui.loom.take_result
            - execute as_server 'sigil take <player.name> 100'

        after player clicks claim_button in creative_sigil_shop:
        - inventory close
        - if <player.flag[Sigils]> < 60:
            - narrate "You don't have enough sigils to complete this transaction!"
            - stop

        # Claim Logic
        - else:
            - if <player.has_permission[griefprevention.maxclaims.3]>:
                - narrate "You have the maximum number of claims!"
                - stop

            - else if <player.has_permission[griefprevention.maxclaims.2]>:
                - execute as_server "lp user <player.name> permission set griefprevention.maxclaims.3 true server=HollowDreams"
                - flag <player> Max_Claims:3

            - else:
                - execute as_server "lp user <player.name> permission set griefprevention.maxclaims.2 true server=HollowDreams"
                - flag <player> Max_Claims:2

            - playsound <player> sound:ui.loom.ui.loom.take_result
            - execute as_server 'sigil take <player.name> 60'

        after player clicks claim_block_button in creative_sigil_shop:
        - inventory close
        - if <player.flag[Sigils]> < 10:
            - narrate "You don't have enough sigils to complete this transaction!"

        # Claim Block Logic
        - else:
            - execute as_server 'sigil take <player.name> 10'
            - execute as_server 'adjustbonusclaimblocks <player.name> 500'
            - playsound <player> sound:ui.loom.ui.loom.take_result
