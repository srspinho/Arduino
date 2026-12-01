#!/usr/bin/env python3
"""Compila o simulador, roda e gera as imagens de previa em docs/.

Uso: python3 gerar_previa.py   (precisa de g++ e pillow)
"""
import glob
import os
import shutil
import subprocess
import sys
import tempfile
from PIL import Image

AQUI = os.path.dirname(os.path.abspath(__file__))
FIRMWARE = os.path.join(AQUI, "..", "..", "firmware", "MiniPad")
DOCS = os.path.join(AQUI, "..", "..", "docs")
ZOOM = 3
MODELOS = {"190": "1.9\" 320x170", "180": "1.8\" 160x128", "96": "0.96\" 160x80", "144": "1.44\" 128x128"}


def moldura(img):
    """Aumenta (pixels visiveis) e poe uma borda escura, como o modulo."""
    big = img.resize((img.width * ZOOM, img.height * ZOOM), Image.NEAREST)
    pad = 6 * ZOOM // 3
    out = Image.new("RGB", (big.width + pad * 2, big.height + pad * 2), (22, 22, 26))
    out.paste(big, (pad, pad))
    return out


def rodar(modelo, tmp):
    exe = os.path.join(tmp, "sim" + modelo)
    pasta = os.path.join(tmp, modelo)
    os.makedirs(pasta, exist_ok=True)
    subprocess.check_call(["g++", "-O2", "-std=c++17", f"-DLCD_MODEL={modelo}",
                           "-I" + os.path.join(AQUI, "stub"), "-I" + FIRMWARE,
                           os.path.join(AQUI, "simulador.cpp"), "-o", exe])
    subprocess.check_call([exe, pasta])
    return pasta


def folha_telas(pasta, nomes, cols, destino):
    telas = [moldura(Image.open(os.path.join(pasta, n + ".ppm")).convert("RGB")) for n in nomes]
    w, h = telas[0].size
    rows = (len(telas) + cols - 1) // cols
    folha = Image.new("RGB", (cols * (w + 12) + 12, rows * (h + 12) + 12), (12, 12, 14))
    for i, t in enumerate(telas):
        folha.paste(t, (12 + (i % cols) * (w + 12), 12 + (i // cols) * (h + 12)))
    folha.save(destino)


def gif(pasta, destino):
    quadros = sorted(glob.glob(os.path.join(pasta, "anim_*.ppm")))
    primeiro = Image.open(quadros[0])
    k = 2 if primeiro.width <= 160 else 1
    imgs = [Image.open(q).convert("RGB") for q in quadros]
    imgs = [i.resize((i.width * k, i.height * k), Image.NEAREST).quantize(colors=255, method=Image.Quantize.MEDIANCUT) for i in imgs]
    imgs[0].save(destino, save_all=True, append_images=imgs[1:], duration=40, loop=0, optimize=True)


NOMES = ["abertura", "midia", "tecla", "encoder", "segurando",
         "trocando", "reuniao", "edicao", "f13", "descanso"]


def main():
    os.makedirs(DOCS, exist_ok=True)
    tmp = tempfile.mkdtemp()
    try:
        # 0.96" (160x80)
        pasta = rodar("96", tmp)
        folha_telas(pasta, NOMES, 5, os.path.join(DOCS, "telas.png"))
        gif(pasta, os.path.join(DOCS, "animacao.gif"))
        # 1.9" (320x170)
        pasta = rodar("190", tmp)
        folha_telas(pasta, NOMES, 2, os.path.join(DOCS, "telas_190.png"))
        gif(pasta, os.path.join(DOCS, "animacao_190.gif"))
        # outros tamanhos
        outras = []
        for m in ("180", "144"):
            p = rodar(m, tmp)
            outras += [moldura(Image.open(os.path.join(p, n + ".ppm")).convert("RGB")) for n in ("midia", "encoder", "reuniao")]
        w2 = max(o.width for o in outras)
        h2 = max(o.height for o in outras)
        folha2 = Image.new("RGB", (3 * (w2 + 12) + 12, 2 * (h2 + 12) + 12), (12, 12, 14))
        for i, t in enumerate(outras):
            folha2.paste(t, (12 + (i % 3) * (w2 + 12), 12 + (i // 3) * (h2 + 12)))
        folha2.save(os.path.join(DOCS, "outras_telas.png"))
        print("imagens em", os.path.abspath(DOCS))
    finally:
        shutil.rmtree(tmp)


if __name__ == "__main__":
    sys.exit(main())
