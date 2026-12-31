# Vehicles

Speeders and swoops live in the datapad and are called from there (`VehicleController`, `Companions`). What isn't written down here yet: `KNOWN_ISSUES.md`.

## Paint

"Players can use these customizations kits to customize both the body color and striping color of vehicles" (update notes, 11 February 2004). `VehiclePaint`, migration 390.

- **The vehicle customization kit** (`item_types` 2271) is made by master artisans and has 1 to 10 charges, by conductivity and overall quality in equal parts. Target the vehicle, then "Use" on the kit: the frame or
  the trim, then the colour in the client's own window (`Script.ColorPicker`). Each colour takes one charge.
- **Whose:** one's own, or that of somebody who has given his `/consent`; within 6 m, as for droids. He hears of it.
- **Which colours:** all of the vehicle's palettes, which the client knows. The jet pack has none.
- **It lasts 200 calls** from the datapad, counted anew with each colour; examining the vehicle there shows them ("Customization Lifespan"). From the fifth last one on the owner is told that it fades. After the last one
  the vehicle keeps its colours until it is stored.

Sources: the client's texts (`tool/customizer`, `pet/pet_menu`), swganh wiki, "Using Vehicle Customization tools" and "Vehicle Customization Kit". The 6 m are our own choice.

The droids' kit asks with the same window now (`DROIDS.md`); it was a number to type before.
