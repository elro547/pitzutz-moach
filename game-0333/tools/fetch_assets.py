"""Downloads the CC0 models, textures and skies of the game from polyhaven.com.
Run from the game folder: python3 tools/fetch_assets.py"""
import json, os, urllib.request
from concurrent.futures import ThreadPoolExecutor
UA = {'User-Agent': 'game-0333-asset-fetch/1.0'}
MODELS_2K = 'Sofa_01 ArmChair_01 modern_coffee_table_01 dining_table dining_chair_02 vintage_cabinet_01 vintage_grandfather_clock_01 Television_01 wooden_bookshelf_worn painted_wooden_nightstand old_bed_frame modular_urban_apartments_facade korean_public_payphone_01 covered_car street_lamp_01'.split()
MODELS_1K = 'rollershutter_door rollershutter_window_01 modular_street_seating security_camera_01 clipboard chess_set postcard_set_01 modular_electricity_poles potted_plant_01 modular_metal_gutter Shelf_01 painted_wooden_cabinet cardboard_box_01 wooden_crate_01 metal_trash_can trashbag plastic_crate_01 alarm_clock_01 cassette_player desk_lamp_arm_01 modern_ceiling_lamp_01 vintage_flashlight electric_stove vintage_electric_kettle vintage_microwave wooden_ladder football baseball_bat rubber_duck_toy ceramic_vase_02 hanging_picture_frame_01 hanging_picture_frame_02 hanging_picture_frame_03 fancy_picture_frame_02 standing_picture_frame_01 standing_picture_frame_02 throw_pillows_01 wall_clock ornate_mirror_01 potted_plant_02 pachira_aquatica_01 wine_bottles_01 brass_pan_01 pot_enamel_01 tea_set_01 wooden_bowl_01 carved_wooden_plate food_apple_01 food_pomegranate_01 bananas book_encyclopedia_set_01 round_spectacles vintage_suitcase exterior_aircon_unit power_box_01 utility_box_01 utility_box_02 water_manhole_cover fire_hydrant industrial_wall_lamp old_tyre concrete_road_barrier planter_box_01 shrub_02 plastic_broom Megaphone_01 plunger ladder_sectioned_01 plastic_monobloc_chair_01'.split()
TEXTURES = 'marble_mosaic_tiles asphalt_02 concrete_pavers_02 concrete_floor_worn_001 terrazzo_tiles painted_plaster_wall white_plaster_02 worn_plaster_wall beige_wall_001 white_stucco peeling_painted_wall ceiling_interior rectangular_parquet long_white_tiles dirty_carpet decrepit_wallpaper wood_table_worn dark_wood concrete_wall_004 rusty_painted_metal painted_metal_shutter rough_linen marble_tiles granite_tile plywood'.split()
HDRI = [('qwantani_night_puresky', '2k'), ('satara_night_no_lamps', '2k')]
def get(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120).read()
def save(url, path):
    if os.path.exists(path) and os.path.getsize(path): return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = get(url)
    open(path, 'wb').write(data)
def model(a):
    n, r = a
    try:
        g = json.loads(get(f'https://api.polyhaven.com/files/{n}'))['gltf']
        g = (g.get(r) or g['1k'])['gltf']
        d = f'assets/models/{n}'
        for p, i in g['include'].items(): save(i['url'], f'{d}/{p}')
        save(g['url'], f'{d}/{n}.gltf')
    except Exception as e: return f'{n}: {e}'
def tex(n):
    try:
        f = json.loads(get(f'https://api.polyhaven.com/files/{n}'))
        for k, s in (('Diffuse', 'diff'), ('nor_gl', 'nor'), ('arm', 'arm')):
            if k in f: save(f[k]['2k']['jpg']['url'], f'assets/tex/{n}_{s}.jpg')
            elif k == 'arm' and 'Rough' in f: save(f['Rough']['2k']['jpg']['url'], f'assets/tex/{n}_rough.jpg')
    except Exception as e: return f'{n}: {e}'
def sky(a):
    n, r = a
    try: save(json.loads(get(f'https://api.polyhaven.com/files/{n}'))['hdri'][r]['hdr']['url'], f'assets/tex/{n}.hdr')
    except Exception as e: return f'{n}: {e}'
with ThreadPoolExecutor(8) as ex:
    out = list(ex.map(model, [(m, '2k') for m in MODELS_2K] + [(m, '1k') for m in MODELS_1K])) + list(ex.map(tex, TEXTURES)) + list(ex.map(sky, HDRI))
print('failed:', [o for o in out if o])
