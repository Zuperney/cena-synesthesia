"""Ferramenta de estudo: manda e escuta OSC sem instalar nada (so Python 3).

  python osc.py enviar /controls/gradiente/cena/raw 4
  python osc.py enviar /controls/gradiente/tempodacena/raw 2.5
  python osc.py clipe 1 2              clica no clipe 2 da camada 1 do Arena
  python osc.py escutar 20             mostra o que chega na porta 7001 por 20 s

ATENCAO: enquanto escuta, esta ferramenta pode roubar as mensagens do Synesthesia,
porque os dois usam a mesma porta. Feche-a antes de tocar.
"""
import socket
import struct
import sys
import time

LOCAL = "127.0.0.1"
PORTA_SYNESTHESIA = 7001
PORTA_ARENA = 7000


def texto(s):
    """OSC guarda texto com um zero no fim, completado ate multiplo de 4 bytes."""
    b = s.encode()
    return b + b"\0" * (4 - len(b) % 4)


def montar(endereco, valor):
    if isinstance(valor, int):
        return texto(endereco) + texto(",i") + struct.pack(">i", valor)
    return texto(endereco) + texto(",f") + struct.pack(">f", valor)


def ler_texto(d, i):
    fim = d.index(b"\0", i)
    return d[i:fim].decode(), (fim // 4 + 1) * 4


def ler(d):
    endereco, i = ler_texto(d, 0)
    tipos, i = ler_texto(d, i)
    valores = []
    for t in tipos[1:]:
        if t in "if":
            valores.append(round(struct.unpack(">" + t, d[i:i + 4])[0], 3))
            i += 4
        elif t == "s":
            v, i = ler_texto(d, i)
            valores.append(v)
    return endereco, valores


def enviar(porta, endereco, valor):
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.sendto(montar(endereco, valor), (LOCAL, porta))


def escutar(segundos):
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        s.bind((LOCAL, PORTA_SYNESTHESIA))
        s.settimeout(0.2)
        inicio = time.time()
        while time.time() - inicio < segundos:
            try:
                d = s.recv(65536)
            except socket.timeout:
                continue
            endereco, valores = ler(d)
            print("%7.3f  %s  %s" % (time.time() - inicio, endereco, valores), flush=True)


def main(a):
    if len(a) == 3 and a[0] == "enviar":
        enviar(PORTA_SYNESTHESIA, a[1], float(a[2]) if "." in a[2] else int(a[2]))
    elif len(a) == 3 and a[0] == "clipe":
        alvo = "/composition/layers/%d/clips/%d/connect" % (int(a[1]), int(a[2]))
        enviar(PORTA_ARENA, alvo, 1)  # aperta
        time.sleep(0.04)
        enviar(PORTA_ARENA, alvo, 0)  # solta
    elif a and a[0] == "escutar":
        escutar(float(a[1]) if len(a) > 1 else 20)
    else:
        print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
