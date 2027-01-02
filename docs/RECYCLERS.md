# Recyclers

Five machines (Publish 12, January 2005) that make one resource out of the leftovers of many: whatever is dropped onto one comes back as the recycled resource of its kind, as much as it was. All values of a recycled resource are 200, so it is
good for practice and for what nobody experiments on, and all of it goes on one pile.

`data/script/games/recyclers.cs`; migration 413, written by `tools/reference/recyclers_sql.py` (edit that, not the migration), has the schematics, the machines, the 24 resources and which one becomes which (`recycler_kinds`); `sf_Recycle` does
the exchange at once.

| Machine | Set to | Out comes | Its schematic |
|---|---|---|---|
| Chemical Recycler | water; chemicals; solid fuel; radioactive | Water Solution; Chemical Compound; Degraded Solid Petrochem Fuel; Combined Radioactive Isotopes | A'aukuans |
| Creature Recycler | milk; meat; seafood; bone; horn; hide | Homogenized Milk; Processed Meat; Processed Seafood; Ground Bones; Ground Horn; Synthesized Hides | Alkhara bandits |
| Flora Recycler | cereal; fruit; vegetables; wood | Processed Cereal; Mixed Fruits; Mixed Vegetables; Blended Wood | Blood Razors |
| Metal Recycler | ferrous; non-ferrous | Smelted Steel or Iron; Smelted Aluminum or Copper | Canyon Corsairs |
| Ore Recycler | igneous; sedimentary; gemstones | Low Grade Ore (igneous), (sedimentary) or (siliclastic); Low Quality Gemstones | Kobola |

- **"Choose Recycle Type"** in the machine's menu sets it; it stays so until somebody sets it anew. Anything else is refused, with the client's words for it. Fish are seafood, not meat.
- **To recycle** drop a container of the resource onto the machine. Both have to be in the inventory.
- Recycled resources can't be recycled again. They are never found in the ground.
- In the inventory the container has the name of its kind ("Steel", "Meats"), like every other; the recycled resource's own name is in Examine.
- **To make one:** Engineering I, a looted schematic with one use (docs/SCHEMATICS.md), resources, and the parts that NPCs drop (motors, feed tubes, blades, heating elements and so on).

Sources: the swganh wiki ("Using Recycler (Game Mechanics)", the pages of the five schematics, "Looted Schematic Listing (Game Mechanics)"); the client's resource tree has the recycled resources with all their values, and its schematics the slots.

Our own choice: 1% of these NPCs have a schematic. The client opens the machine like a bag, where the original also took the resource; here it has to be dropped onto it.
