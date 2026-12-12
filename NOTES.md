# Systems

- Flashlight + Animation Sync = flashlight bobbing on player movement
- Behavior Tree + Enemy Controller = needed for enemy

---

# Scenes/Rooms

In section lists the steps and files that are needed to create a new room.

1. Put room background image and `.aseprite` in `res/images/{new_room}/`
2. In `aseprite`, export layers to multiple images to `res/exported/{new_room}/`
3. Generate via `./run.sh gen_atlas {new_room}` then copy with `./run.sh copy_res`
4. Create assemblage in `src/assemblages/{new_room}.lua`
5. Add `entities` in `src/data/rooms/{new_room}.lua` (see `kitchen.lua`)
6. Create state in `src/states/{new_room}.lua`
7. Add entry to the following (or run `./run.sh new_room PascalCaseName snake_case` to scaffold steps 4–7 and data stubs):
- `src/data/resources_list.lua`
- `src/global.lua`
- `src/ecs.lua`
- `src/data/rooms.lua` (and register via `src/data/room_registry.lua`; room `lights` + `navigation` live in each `src/data/rooms/{room}.lua`)
