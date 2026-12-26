#!/bin/bash

lua=luajit
os=$(uname)
lpp_path=./libs/LPP/preprocess-cl.lua
gv=$(git log -1 --format='v%cd.%h' --date=short 2>/dev/null)
data=dev
handler=handler.lua
padding=4

dir_modules=modules
dir_res=res
dir_output=output_dev
dir_res_atlases="./res/images/atlases"
dir_source=src

dir_sub=(assemblages components shaders states systems)
love_identity=rememberinghome
case "$(uname)" in
	Darwin) appdata="$HOME/Library/Application Support/LOVE/$love_identity" ;;
	*)      appdata="$HOME/.local/share/love/$love_identity" ;;
esac

meta_exclude_modules=(
	spec docs example test rockspecs main.lua .travis
	.git examples .travis.yml changelog.txt README.md MakeSingle.mak bench
	CHANGELOG.md *.rockspec config.ld performance_test.lua USAGE.md img
)
exclude_modules=()
for e in "${meta_exclude_modules[@]}"; do
	exclude_modules+=("--exclude=$e")
done

meta_exclude_res=(
	'*.ase'
	'*.aseprite'
)
exclude_res=()
for e in "${meta_exclude_res[@]}"; do
	exclude_res+=("--exclude=$e")
done

function create_output_dir()
{
	if [ ! -d "$dir_output" ]; then
		echo "creating $dir_output..."
		mkdir $dir_output && echo "created $dir_output"
	fi
}

function process_src()
{
	for file in "$1"/*; do
		if [ -d "$file" ]; then
			local subd=$(echo "$file" | rev | cut -d'/' -f-1 | rev)
			if [ ! -d "$dir_output"/"$subd" ]; then
				mkdir "$dir_output"/"$subd"
			fi
			process_src "$file" "$subd"
		elif [ -f "$file" ]; then
			process_file "$file" "$2"
		fi
	done
}

function process_file()
{
	local filename="${1##*/}"
	local file=$(basename "$filename" .lua2p)
	local ext="${filename##*.}"
	local out=$dir_output/$2/$file

	if [ "$ext" == "lua2p" ]; then
		$lua "$lpp_path" --handler="$handler" --data="$data $gv $padding" --outputpaths "$1" "$out".lua --silent;
		if [ $? -ne 0 ]; then
			echo "error in $1"
			exit;
		fi
	else
		cp "$1" "$out"
	fi
}

function check()
{
	# https://luacheck.readthedocs.io/en/stable/cli.html
	local file="src"
	if [ $# -eq 2 ]; then
		file="$2"
	fi
	luacheck "$file" -q --config .luacheckrc
}

function new_room()
{
	chmod +x ./scripts/new_room.sh
	./scripts/new_room.sh "$@"
}

function gen_atlas()
{
	eta_path=./libs/ExportTextureAtlas/
	output_path=./res/images/atlases
	source_path=./res/exported
	exported_dirs=("$@")
	input_dirs=()
	output_dirs=()
	data_dirs=()
	ignores=()

	for cur_dir in "${exported_dirs[@]}"; do
		in_dir="$source_path/$cur_dir/"
		out_dir="$output_path/$cur_dir.png"
		data_dir="./src/atlases/atlas_$cur_dir.lua"
		ignore="$source_path/$cur_dir/$cur_dir.png"

		input_dirs+=("$in_dir")
		output_dirs+=("$out_dir")
		data_dirs+=("$data_dir")
		ignores+=("$ignore")

		echo "gen atlas: '$in_dir' -> '$out_dir' + '$data_dir' !'$ignore'"
	done

	love "$eta_path" \
		-input "${input_dirs[@]}" \
		-output "${output_dirs[@]}" \
		-dataOutput "${data_dirs[@]}" \
		-ignore "${ignores[@]}" \
		-removeFileExtension \
		-padding "$padding" \
		-template "./scripts/atlas_template.lua"
}

function copy_modules()
{
	echo "copying modules..."
	rsync -a "$dir_modules" "$dir_output" "${exclude_modules[@]}" && echo "copied modules to ${dir_output}"
	rsync -a "$dir_modules" "$dir_source" "${exclude_modules[@]}" && echo "copied modules to ${dir_source}"
}

function copy_res()
{
	echo "copying resources..."
	rsync -a "$dir_res" "$dir_output" "${exclude_res[@]}" && echo "copied resources to ${dir_output}"
	rsync -a "$dir_res" "$dir_source" "${exclude_res[@]}" && echo "copied resources to ${dir_source}"
	rsync -a "$dir_source/slab.style" "$dir_output" && echo "copied slab.style"
	find "$dir_output/res" "$dir_source/res" \( -name '*.ase' -o -name '*.aseprite' \) -type f -delete 2>/dev/null
}

function clean()
{
	echo "cleaning $dir_output..."
	rm -rf $dir_output/* && echo "cleaned $dir_output"
}

function clean_logs()
{
	echo "cleaning $appdata..."
	rm -f "$appdata"/* && echo "removed logs in $appdata"
}

function clean_save()
{
	local save_data="$appdata/save_data"
	local data_store="$appdata/data_store"
	echo "removing save data in $appdata..."
	rm -f "$save_data" "$data_store"
	if [ -e "$save_data" ] || [ -e "$data_store" ]; then
		echo "failed to remove save files (check permissions)"
		return 1
	fi
	echo "removed save_data and data_store"
}

function init()
{
	create_output_dir
	copy_modules
	process_src "$dir_source"
	local exported_dirs=(
		intro
		kitchen
		living_room
		outside
		shed
		storage_room
		utility_room
		office1
		# items
	)
	if [ ! -d "$dir_res_atlases" ]; then
		echo "creating $dir_res_atlases..."
		mkdir $dir_res_atlases && echo "created $dir_res_atlases"
	fi
	gen_atlas "${exported_dirs[@]}"
	copy_res
}

function rebuild()
{
	clean
	init
}

function run2p()
{
	echo "Running run.sh"
	process_src "$dir_source"
	if [ $(uname -r | sed -n 's/.*\( *Microsoft *\).*/\1/ip') ]; then
		echo "This is Windows WSL!"
		./build_win.sh run
	else
		echo "This is Linux"
		love "$dir_output"
	fi
	echo "Completed run.sh"
}

function get_git_tag()
{
	echo "--git=$(git rev-parse --verify HEAD)"
}

function run()
{
	love "$dir_source" --dev "$(get_git_tag)" "$@"
}

function dev()
{
	love "$dir_source" --dev --editor "$(get_git_tag)" "$@"
}

function gen_bg_assets()
{
	echo "Generating BG assets (_gen.png)..."
	love "$dir_source" --dev --gen-bg-assets
}

function profile()
{
	data=prof
	dir_output=output_dev
	love "$dir_source" --dev --prof "$(get_git_tag)" && prof_viewer
}

function test()
{
	local scenario
	scenario="$1"
	if [ -z "$scenario" ]; then
		echo "You did not pass a scenario. Defaulting to 'all'"
		scenario="all"
	fi

	local speed
	speed="$2"
	if [ -z "$speed" ]; then
		echo "You did not pass a speed. Defaulting to '20'"
		speed="20"
	fi

	echo "Running autoplay test: ${scenario}"
	love "$dir_source" --test="${scenario}" --speed="${speed}" --seed=1
	local code=$?
	if [ $code -eq 0 ]; then
		echo "TEST PASSED"
	else
		echo "TEST FAILED (exit $code)"
	fi
	return $code
}

function prof_viewer()
{
	if [ $(uname -r | sed -n 's/.*\( *Microsoft *\).*/\1/ip') ]; then
		echo "This is Windows WSL!"
		./build_win.sh prof_viewer
	elif [[ $(uname) == "Darwin" ]]; then
		echo "This is MacOS"
		love modules/jprof rememberinghome prof.mpack
	else
		echo "This is Linux"
		love modules/jprof rememberinghome prof.mpack
	fi
}

function get_love_build()
{
	if [[ $(uname) == "Darwin" ]]; then
		local OUT="libs/love-build.zip"
		wget -O "${OUT}" "https://github.com/ellraiser/love-build/releases/download/v0.9/love-build-0.9-macos.zip"
		unzip "${OUT}" -d "libs/"
		chmod u+rwx "libs/love-build.app"
		chmod -R u+rwX "libs/love-build.app"
		xattr -dr com.apple.quarantine "libs/love-build.app"
		chmod +x "libs/love-build.app/Contents/MacOS/love"
		mkdir -p "release"
	else
		echo "Not yet implemented for this OS"
	fi
}

function lovebuild() {
	"libs/love-build.app/Contents/MacOS/love" "src/main.lua"
}

if [ $# -eq 0 ]; then
	echo "Must pass command:"
	echo "  init, rebuild, clean, clean_save, clean_logs, run, dev [--start=STATE], test"
	echo "  --start examples: --start=Splash, --start=Menu, --start=Shed"
	echo "  gen_atlas, gen_bg_assets, copy_res, copy_modules, new_room, check"
else
	"$@"
fi
