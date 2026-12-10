#!/bin/bash
# Scaffold a new playable room. See NOTES.md for the full workflow.
#
# Usage: ./run.sh new_room PascalCaseName [snake_case_name]
# Example: ./run.sh new_room DiningRoom dining_room

set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
pascal="${1:-}"
snake="${2:-}"

if [ -z "$pascal" ]; then
	echo "Usage: ./run.sh new_room PascalCaseName [snake_case_name]"
	echo "Example: ./run.sh new_room DiningRoom dining_room"
	exit 1
fi

pascal_to_snake() {
	echo "$1" | sed 's/\([A-Z]\)/_\1/g' | sed 's/^_//' | tr '[:upper:]' '[:lower:]'
}

if [ -z "$snake" ]; then
	snake="$(pascal_to_snake "$pascal")"
fi

lower="$(echo "$pascal" | tr '[:upper:]' '[:lower:]')"
state_file="$root/src/states/${lower}.lua"
assemblage_file="$root/src/assemblages/${lower}.lua"
room_doc_file="$root/src/data/rooms/${snake}.lua"

for f in "$state_file" "$assemblage_file" "$room_doc_file"; do
	if [ -f "$f" ]; then
		echo "Refusing to overwrite existing file: $f"
		exit 1
	fi
done

mkdir -p "$(dirname "$state_file")" "$(dirname "$assemblage_file")"

cat >"$state_file" <<EOF
local ${pascal} = Concord.system()

SceneBootstrap.define_interior_state(${pascal}, Enums.game_state.${pascal})

return ${pascal}
EOF

cat >"$assemblage_file" <<EOF
local ${pascal} = {
	lights = {},
}

local pl = Data.Rooms.get_lights(Enums.game_state.${pascal}).pl
for i, pos in ipairs(pl.pos) do
	${pascal}.lights["pl" .. i] = function(e)
		e:assemble(Assemblages.Light.point, pos.x, pos.y, pl.lz, pl.ls, Palette.get_diffuse("${snake}_side"))
			:give("id", "pl" .. i)
			:give("light_group", "side_pl")
			:give("light_switch_id", "top")
			:give("light_fading", pl.fade, -1)
	end
end

return ${pascal}
EOF

mkdir -p "$(dirname "$room_doc_file")"

cat >"$room_doc_file" <<EOF
return {
	scene = "${snake}",
	kind = "@enums.room_kind.interior",

	bg = { key = "${snake}", container = "array_images" },

	navigation = {
		default_spawn = { 360, 64 },
		doors = {},
	},

	bounds = {
		left = { width = 16 },
		right = { width = 16 },
		ground = { height = 16 },
		ceiling = {
			bottom_y = 21,
			emitter_h = 10,
			emitter_margin_x = 48,
			zones = {},
		},
	},

	entities = {},

	lights = {
		pl = {
			lz = 48,
			ls = 128,
			fade = 6,
			fixture_drop = 6,
			pos = {
				{ x = 86 },
				{ x = 386 },
			},
		},
	},

	scene_config = {
		ambiance_key = "ambiance_${snake}",
		post_process = {
			"@shaders.ngrading:lut_dusk",
			"@shaders.film_grain",
			"@shaders.blur",
			"@shaders.glitch",
		},
		player_caps = { move = true, interact = true, run = true },
	},

	events = {},
}
EOF

insert_after_line() {
	local pattern="$1"
	local file="$2"
	local block="$3"
	if grep -qF "$pattern" "$file" 2>/dev/null; then
		echo "Already present in $file: $pattern"
		return
	fi
	perl -i -0pe "s/(${pattern}\n)/\${1}${block}/s" "$file"
}

insert_after_line "	Kitchen = require(\"assemblages.kitchen\")," \
	"$root/src/global.lua" \
	"	${pascal} = require(\"assemblages.${lower}\"),\n"

if ! grep -q "state_systems.${pascal}" "$root/src/ecs.lua"; then
	perl -i -0pe "s/(state_systems\.Kitchen = \{.*?\n\}\n)/\${1}\nstate_systems.${pascal} = tablex.copy(state_systems.Kitchen)\n/s" "$root/src/ecs.lua"
fi

if ! grep -q "ResourcesList.${pascal}" "$root/src/data/resources_list.lua"; then
	cat >>"$root/src/data/resources_list.lua" <<EOF

ResourcesList.${pascal} = {
	images = {
		{ "bg_inventory",     "res/images/inventory_notes/bg_inventory.png" },
		{ "bg_desc",          "res/images/inventory_notes/bg_desc.png" },
		{ "flashlight",       "res/images/inventory_notes/flashlight.png" },
		{ "inventory_border", "res/images/inventory_notes/border.png" },
		{ "bg_notes",         "res/images/inventory_notes/bg_notes.png" },
		{ "note_cursor",      "res/images/inventory_notes/note_cursor.png" },
		{ "atlas_keys",       "res/ui/atlas_keys.png" },
		unpack(textures),
	},
	array_images = {
		{ "${snake}",             "res/images/${snake}/${snake}.png" },
		{ "${snake}_gen",         "res/images/${snake}/${snake}_gen.png" },
		{ "atlas_${snake}_items", "res/images/atlases/${snake}.png" },
		unpack(player),
	},
	image_data = {
		{ "lut_dusk_16", "res/lut/lut_dusk_16.png" },
		{ "lut_dusk_64", "res/lut/lut_dusk_64.png" },
	},
	fonts = {
		{ "item_name",        "res/fonts/DigitalDisco.ttf", 20, "default" },
		{ "item_desc",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "note_list",        "res/fonts/DigitalDisco.ttf", 16, "default" },
		{ "inventory_choice", "res/fonts/DigitalDisco.ttf", 24, "default" },
		unpack(fnt_common),
	},
}
EOF
fi

insert_after_line "		Kitchen = require(\"data.rooms.kitchen\")," \
	"$root/src/global.lua" \
	"		${pascal} = require(\"data.rooms.${snake}\"),\n"

echo "Created room scaffold: ${pascal} (${snake})"
echo ""
echo "Files created:"
echo "  $state_file"
echo "  $assemblage_file"
echo ""
echo "Updated:"
echo "  src/global.lua"
echo "  src/ecs.lua"
echo "  src/data/resources_list.lua"
echo "  $room_doc_file"
echo ""
echo "Manual steps remaining:"
echo "  1. Add art to res/images/${snake}/ and export layers to res/exported/${snake}/"
echo "  2. Run: ./run.sh gen_atlas ${snake} && ./run.sh copy_res"
echo "  3. Add entities in src/data/rooms/${snake}.lua (see kitchen.lua)"
echo "  4. Wire door edges and spawn points in src/data/rooms/${snake}.lua"
echo "  5. Add Palette entries for ambiance_${snake} and ${snake}_side if needed"
echo "  6. Add Enums.game_state.${pascal} and state_systems entry in src/ecs.lua"
echo "  7. Test with: GameStates.switch(Enums.game_state.${pascal})"
