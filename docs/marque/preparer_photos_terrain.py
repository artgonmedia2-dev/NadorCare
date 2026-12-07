"""Prépare les photos de terrain du site (accueil, « Nos interventions à domicile »).

Photos prises par l'équipe pendant de vrais soins, publiées avec l'accord des patients, des
familles et des soignants (confirmé par le client le 2026-12-07). Par prudence, rien ne doit
permettre de reconnaître quelqu'un : visages, portraits de famille et documents au mur sont
floutés, et l'ancien logo est recouvert par celui d'Azul Santé.

    python preparer_photos_terrain.py <photo du lit> <photo du fauteuil> <photo du soin au lit>

Les originaux ne sont pas dans le dépôt. Zones en pixels de l'original : (gauche, haut, droite, bas).
"""
import sys
from pathlib import Path

from PIL import Image, ImageFilter

import generer_icones

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'web' / 'public' / 'images'

# nom publié, zones à flouter, cadrage 4:3, emplacement du logo à recouvrir
PHOTOS = [
    ('terrain-lit-medicalise', [(180, 0, 510, 440)], None, None),
    ('terrain-confort', [(625, 110, 735, 275)], (0, 120, 916, 807), None),
    ('terrain-soin-au-lit', [(575, 20, 720, 180), (430, 0, 620, 95), (880, 150, 1020, 320)], (0, 0, 1020, 765), (752, 0, 952, 148)),
]


def blur(image, box):
    region = image.crop(box).filter(ImageFilter.GaussianBlur(28))
    image.paste(region, box)


for path, (name, zones, crop, logo) in zip(sys.argv[1:4], PHOTOS, strict=True):
    image = Image.open(path).convert('RGB')
    for zone in zones:
        blur(image, zone)
    if logo:
        left, top, right, bottom = logo
        size = right - left
        mark = generer_icones.render(size, 'patient', shape='full', transparent=False).convert('RGB')
        image.paste((255, 255, 255), logo)
        image.paste(mark.resize((size, bottom - top)), (left, top))
    if crop:
        image = image.crop(crop)
    for width in (1200, 640):
        image.resize((width, width * 3 // 4), Image.LANCZOS).save(OUT / f'{name}-{width}.webp', quality=80, method=6)
    print('ok', name)
