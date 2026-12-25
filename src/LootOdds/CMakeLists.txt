include(MMOServerExecutable)

# Shows what the loot tables of a database give, without a zone (docs/LOOT.md).
AddMMOServerExecutable(loot_odds
    MMOSERVER_DEPS
        Utils
        Common
        DatabaseManager
)
