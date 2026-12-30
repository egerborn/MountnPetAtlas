![Mount'n'Pet Atlas — an emerald whelpling on a map and a saddled white saber cat beneath the aurora](docs/banner.png)

<div align="center">

**Project Ebonhold · World of Warcraft 3.3.5a · v1.2.0**

**[Download MountnPetAtlas-1.2.0.zip](https://github.com/egerborn/MountnPetAtlas/releases/download/v1.2.0/MountnPetAtlas-1.2.0.zip)** · [Release notes](https://github.com/egerborn/MountnPetAtlas/releases/tag/v1.2.0) · [Report a problem](https://github.com/egerborn/MountnPetAtlas/issues/new)

</div>

**Mount'n'Pet Atlas** helps you find the next mount or companion to collect. Browse **263 mounts and 156 pets**, hide the ones you already know, and save a hunt list for each character. Start with the 305 entries linked to Ebonhold sources or explore standard Wrath leads and special rewards separately.

## Install

1. Close WoW and download **[MountnPetAtlas-1.2.0.zip](https://github.com/egerborn/MountnPetAtlas/releases/download/v1.2.0/MountnPetAtlas-1.2.0.zip)**.
2. Extract the **MountnPetAtlas** folder into `Interface\AddOns`. Check that `Interface\AddOns\MountnPetAtlas\MountnPetAtlas.toc` exists.
3. Start the game and click the raptor icon on the minimap or type `/mpa`. TomTom is optional.

## Waystone travel

Select a mapped mount or pet to see the nearest Ebonhold waystone and the estimated distance from there to the farm. Click **Teleport** to travel. Browsing never moves your character.

- A grey **Locked** button means the nearest waystone is undiscovered. Group-shared waystones work while your group grants access. Open the world map to refresh access if needed.
- **Set waypoint** marks the farm in TomTom for the final leg. Teleport works independently of TomTom.
- Distances are straight-line estimates within the same region. Terrain, elevation and instance access may affect your route. Ebonhold applies its normal travel restrictions.

## Loot alerts

A four-second popup shows the name and icon when you personally loot a catalogued mount or companion item. It works with the atlas closed. Items on your hunt list get a label. Your ownership status changes when you learn the spell.

Use `/mpa test` to preview a popup or `/mpa alerts` to toggle alerts for this character. The popup follows the client's personal loot messages. It skips loot rolls, other players' drops and ordinary purchases.

## Find a farm

Left-click the raptor button on the minimap or type `/mpa`. Drag the button around the rim to move it. Right-click it or use `/mpa here` to match your current zone or subzone against Ebonhold entries. Nearby uses text matching and does not calculate distances.

- Type `/mpa raven lord` to search across all sources. The search field accepts names, NPCs, places, methods, spells and item IDs. Try `Dalaran vendor` or `Sethekk`.
- Click the filter buttons to cycle forward. Shift-click cycles back. Scroll the mouse wheel to turn pages.
- Select an entry to see its route and add it to your hunt list. Use `/mpa pins` to see saved targets, including completed ones.
- Use `/mpa missing` for unlearned Ebonhold entries, `/mpa owned` for all learned entries or `/mpa reset` for the default view.

## Waypoints and ownership

- Click a row to view its details. Browsing leaves your current destination alone. Click **Set waypoint** to send the selected destination to TomTom.
- TomTom is optional. The atlas displays coordinates even with TomTom disabled. Use a Wrath version with GetCZ and AddZWaypoint. The arrow follows TomTom's own visibility settings.
- **Sort** cycles through name, missing first and owned first. Each group is alphabetical. **Hide owned** removes learned entries, including completed hunts. Both preferences are saved per character. Choosing Owned turns hiding off. Reset restores alphabetical order and shows all states.
- 341 entries have a destination, including 303 of 305 Ebonhold listings. The Mechanical Squirrel and Lifelike Toad use world-drop schematics without a fixed farm. Entries with no destination leave the active waypoint alone.
- One suggested destination is shown per entry, with faction alternatives where applicable. Instances use an entrance or approach. Patrol, event, vendor and fishing locations are guides. They do not predict live spawns or track an NPC. The Frostveil pin only marks central Dalaran. Check active events, Wintergrasp control and faction access.
- Coordinate sources include the Wrath client's map bounds and AzerothCore's [NPC spawns](https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/base/db_world/creature.sql), [object spawns](https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/base/db_world/gameobject.sql) and [instance exits](https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/base/db_world/areatrigger_teleport.sql). Ebonhold may move these locations.

## Coverage

| Source | Mounts | Pets | Meaning |
| --- | ---: | ---: | --- |
| Ebonhold | 200 | 105 | Server database lists a source or a precursor item |
| Wrath | 43 | 13 | Standard game leads, unconfirmed on this realm |
| Special | 20 | 38 | Legacy, promotional or otherwise uncertain rewards |
| Journal | Dynamic | Dynamic | Extra learned spells reported by this character |

The header counts learned spells from the client's MOUNT and CRITTER lists. The smaller total counts matching entries before applying the ownership or hunt-list filter. Faction variants with different spells count separately. Some entries require another faction, class, profession, season or content release.

Ownership uses exact spell IDs. An item in your bags, an account appearance or an alternate spell ID may differ from a learned companion. Companion pets exclude hunter combat pets. Unknown learned spells appear in Journal and Owned. The addon cannot infer unlearned custom collectibles missing from public data.

## Data and testing

The [Ebonhold database](https://www.project-ebonhold.com/support/database) snapshot dated 2026-12-02 supplied server item links, vendor listings, prices, loot and reward sources. [AzerothCore item data](https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/base/db_world/item_template.sql) and client spell records informed Wrath IDs and faction hints. Directions and suggested difficulties include standard Wrath guidance. Listed rates can be conditional on a specific chest, difficulty or encounter. Check the live realm for restrictions and changes.

Atlas.lua holds the data in the field order described on its first line. Waystone travel uses Ebonhold’s built-in checkpoint service. TomTom is optional. Hunt lists and minimap angles use per-character SavedVariables. Lua 5.1 simulation covered loading, filtering, learning, navigation and minimap clicks. Waystone travel was tested in game at the Argent Tournament Grounds, Shadowfang Keep and Dalaran. Other destinations may vary by server configuration.
