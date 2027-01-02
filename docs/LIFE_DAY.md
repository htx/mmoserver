# Life Day

The Wookiees' holiday as it was in December 2004 (Publish 11.5). From 15 December to 7 January three Wookiees in red stand on Vreni Island (Corellia), at the Lake Retreat (Naboo) and in Anchorhead (Tatooine). Whoever asks Kkatamik gets a waypoint to a
family that celebrates: on Dathomir, Endor or Yavin IV. Whoever asks for the way again may be sent to another one ("Sometimes we have to move around to escape persecution").

1. **Oraalarri the Elder,** the white one in the hut, welcomes him and sends him to the three others. Before that they don't tell anything, and to somebody whom no one has sent it is a private gathering.
2. **The three** tell about the renewal of life, the remembrance of those who are gone, and where the day comes from; what somebody of the Empire hears is less friendly.
3. **The Elder** then has a gift for everybody whose account is at least 30 days old: by chance a Life Day orb or one of three paintings (the matriarch, the patriarch, Kashyyyk). A Wookiee can have a robe instead.
4. Once in a season.

Who understands Shyriiwook (Wookiees, and whoever has learned some of it) reads their words as they are, others the translation; both are in the client.

`data/script/quests/life_day/life_day.cs`; migration 414, written by `tools/reference/life_day_sql.py` (edit that, not the migration). Table `life_day_settings`: `from` and `until`, month and day ("12-15", "01-07"; the same day twice: all year), and
`account_days`. Zones look every ten minutes and need no restart.

Sources: every word is the client's (`conversation/lifeday04a` to `e`), and the camps stand in its worlds all year: huts, couches, the orbs beside them, an oven before the door. Where the three in red are: update notes of 15 December 2004. Their names,
the camps, "two outside and two inside" and early January as the end: a players' guide of that month and a player's log. The gifts: swganh wiki.

Our own choice or reconstructed: where exactly the three in red stand in their towns, who of the family stands where, which of the three women and men tells what, that each gift is as likely as the others. Three sentences of the third storyteller are
doubled in the client and not used.

Not there: the gift boxes that were sent to everybody at the end of 2003.
