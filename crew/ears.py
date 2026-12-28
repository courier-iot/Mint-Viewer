#!/usr/bin/python3 -I
"""Hears what devices in the home network say about themselves, for the shield.

  ears.py listen <seconds>     only listens. Many devices tell their name and what they can do by themselves
  ears.py ask <router> <address> ...   asks these devices politely: for their name, and for the page about
                               themselves that TVs, speakers and printers have. It asks the router for
                               their names as well

It writes lines like "clue 192.168.1.20 name Living room". What devices say is theirs to say, so it is cut
short and cleaned, and nobody should believe all of it. Nothing leaves the home network.
"""
import ipaddress
import re
import select
import socket
import struct
import sys
import time
import urllib.parse

MDNS, SSDP = ("224.0.0.251", 5353), ("239.255.255.250", 1900)
told = {}


def clue(address, what, words):
    words = "".join(c if c.isprintable() else " " for c in str(words))
    words = " ".join(words.split())[:80]
    # Devices repeat themselves a lot. Once a minute is enough.
    known = (address, what, words)
    if words and time.time() - told.get(known, 0) > 60 and (known in told or len(told) < 5000):
        told[known] = time.time()
        print("clue", address, what, words, flush=True)


# ---- the names that devices call out: mDNS, which has the form of DNS ----

def name_at(data, at):
    """A name and where it ends. Names may point at others, but only backwards here, so it always ends."""
    parts, end, lowest = [], None, at
    while True:
        size = data[at]
        if size == 0:
            return parts, at + 1 if end is None else end
        if size >= 0xC0:
            goal = (size & 0x3F) << 8 | data[at + 1]
            end = at + 2 if end is None else end
            if goal >= lowest:
                raise ValueError("a name goes in circles")
            at = lowest = goal
            continue
        if size > 63 or len(parts) > 20:
            raise ValueError("not a name")
        parts.append(data[at + 1:at + 1 + size].decode("utf-8", "replace"))
        at += 1 + size


def records(data):
    asked, *counts = struct.unpack(">4H", data[4:12])
    at = 12
    for _ in range(asked):
        _, at = name_at(data, at)
        at += 4
    for _ in range(min(sum(counts), 200)):
        name, at = name_at(data, at)
        kind, _, _, size = struct.unpack(">HHIH", data[at:at + 10])
        at += 10
        yield name, kind, at, data[at:at + size]
        at += size


def hear_mdns(address, data):
    if len(data) < 12 or not data[2] & 0x80:
        return  # a question, not an answer
    try:
        for name, kind, at, body in records(data):
            service = next((p for p in name if p.startswith("_") and p not in ("_tcp", "_udp", "_sub")), "")
            if kind == 1 and len(body) == 4 and socket.inet_ntoa(body) == address and name:
                clue(address, "name", name[0])
            elif kind == 12:
                goal, _ = name_at(data, at)
                if name[-2:] == ["in-addr", "arpa"]:
                    if ".".join(reversed(name[:4])) == address and goal:
                        clue(address, "name", goal[0])
                elif service == "_services":
                    if goal and goal[0].startswith("_"):
                        clue(address, "can", goal[0][1:])
                elif service:
                    clue(address, "can", service[1:])
                    if goal and not goal[0].startswith("_"):
                        clue(address, "name", goal[0])
            elif kind == 33 and service:
                clue(address, "can", service[1:])
            elif kind == 16:
                if service:
                    clue(address, "can", service[1:])
                i = 0
                while i < len(body):
                    entry = body[i + 1:i + 1 + body[i]].decode("utf-8", "replace")
                    i += 1 + body[i]
                    key, _, value = entry.partition("=")
                    if key in ("fn", "n"):
                        clue(address, "says", value)
                    elif key in ("md", "ty", "model", "am", "product"):
                        clue(address, "model", value.strip("()"))
                    elif key in ("manufacturer", "usb_MFG", "mf"):
                        clue(address, "maker", value)
    except (ValueError, IndexError, struct.error):
        pass


def question(names, kind=0x8001):
    out = struct.pack(">6H", 0, 0, len(names), 0, 0, 0)
    for name in names:
        for part in name.split("."):
            out += bytes([len(part)]) + part.encode()
        # The highest bit asks for an answer to us alone, where many hear the question.
        out += b"\0" + struct.pack(">HH", 12, kind)
    return out


# ---- the page that devices have about themselves: SSDP and UPnP ----

def hear_ssdp(address, data):
    """Gives where that page is, if the device said so."""
    lines = data.decode("utf-8", "replace").split("\r\n")
    if not lines[0].startswith(("NOTIFY", "HTTP/1.1 200")):
        return None
    heads = dict((a.strip().lower(), b.strip()) for a, _, b in (l.partition(":") for l in lines[1:]))
    if heads.get("server"):
        clue(address, "server", heads["server"])
    kind = heads.get("nt") or heads.get("st") or ""
    found = re.search(r":device:([A-Za-z]+):", kind)
    if found:
        clue(address, "can", "upnp-" + found.group(1))
    return heads.get("location")


def page(address, where):
    """Read that page, but only from the device itself, and not more than a little."""
    at = urllib.parse.urlsplit(where)
    if at.scheme != "http" or at.hostname != address:
        return
    path = (at.path or "/") + ("?" + at.query if at.query else "")
    if not re.fullmatch(r"[!-~]+", path):
        return
    end, got = time.time() + 3, b""
    with socket.create_connection((address, at.port or 80), 2) as s:
        s.sendall(f"GET {path} HTTP/1.0\r\nHost: {address}\r\nConnection: close\r\n\r\n".encode())
        while len(got) < 65536 and time.time() < end:
            s.settimeout(max(0.1, end - time.time()))
            more = s.recv(8192)
            if not more:
                break
            got += more
    # Only the part about the device itself; others that it contains come later.
    words = got.decode("utf-8", "replace")
    for tag, what in (("friendlyName", "says"), ("manufacturer", "maker"), ("modelName", "model")):
        found = re.search(rf"<{tag}>\s*([^<]*?)\s*</{tag}>", words)
        if found:
            text = found.group(1)
            for sign, letter in (("&lt;", "<"), ("&gt;", ">"), ("&quot;", '"'), ("&apos;", "'"), ("&amp;", "&")):
                text = text.replace(sign, letter)
            clue(address, what, text)


# ---- Windows computers ----

NETBIOS = struct.pack(">6H", 0x5045, 0, 1, 0, 0, 0) + b"\x20CK" + b"A" * 30 + b"\0" + struct.pack(">HH", 33, 1)


def hear_netbios(address, data):
    try:
        for i in range(min(data[56], 20)):
            one = data[57 + i * 18:75 + i * 18]
            if one[15] == 0 and not one[16] & 0x80:
                clue(address, "name", one[:15].decode("ascii", "replace").strip())
                clue(address, "can", "netbios")
    except IndexError:
        pass


# ---- the two ways to hear ----

def ear(group, port):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    # Others on this computer listen there too.
    if hasattr(socket, "SO_REUSEPORT"):
        try:
            s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1)
        except OSError:
            pass
    s.bind((group, port))
    s.setsockopt(socket.IPPROTO_IP, socket.IP_ADD_MEMBERSHIP, socket.inet_aton(group) + b"\0\0\0\0")
    return s


def near(address):
    return ipaddress.ip_address(address).is_private


def listen(seconds):
    ears = {}
    for (group, port), hear in ((MDNS, hear_mdns), (SSDP, hear_ssdp)):
        try:
            ears[ear(group, port)] = hear
        except OSError as problem:
            print("deaf", port, problem, flush=True)
    end = time.time() + seconds
    while ears and time.time() < end:
        for s in select.select(list(ears), [], [], max(0, end - time.time()))[0]:
            data, (address, _) = s.recvfrom(9000)
            if near(address):
                ears[s](address, data)


def ask(router, addresses):
    addresses = [a for a in addresses if near(a)][:40]
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    pages = {}
    for turn in range(2):
        for a in addresses:
            back = ".".join(reversed(a.split("."))) + ".in-addr.arpa"
            search = f"M-SEARCH * HTTP/1.1\r\nHOST: {a}:1900\r\nMAN: \"ssdp:discover\"\r\nMX: 1\r\nST: upnp:rootdevice\r\n\r\n"
            for port, words in ((5353, question([back, "_services._dns-sd._udp.local"])), (1900, search.encode()),
                                (137, NETBIOS)):
                try:
                    s.sendto(words, (a, port))
                except OSError:
                    pass
        end = time.time() + 1.6
        while time.time() < end:
            if not select.select([s], [], [], max(0, end - time.time()))[0]:
                break
            try:
                data, (a, port) = s.recvfrom(9000)
            except OSError:
                continue
            if a not in addresses:
                continue
            if port == 5353:
                hear_mdns(a, data)
            elif port == 137:
                hear_netbios(a, data)
            else:
                where = hear_ssdp(a, data)
                if where:
                    pages[a] = where
    end = time.time() + 15
    for a, where in pages.items():
        try:
            if time.time() < end:
                page(a, where)
        except (OSError, ValueError):
            pass
    # The router often knows the names that devices gave when they joined. Ask it and nobody else, so
    # that the question stays at home.
    if not near(router):
        return
    for i, a in enumerate(addresses):
        back = question([".".join(reversed(a.split("."))) + ".in-addr.arpa"], 1)
        try:
            s.sendto(struct.pack(">HH", 0x5000 + i, 0x0100) + back[4:], (router, 53))
        except OSError:
            pass
    end = time.time() + 1.5
    while time.time() < end and select.select([s], [], [], max(0, end - time.time()))[0]:
        try:
            data, (a, port) = s.recvfrom(9000)
            if a == router and port == 53:
                for name, kind, at, _ in records(data):
                    if kind == 12 and name[-2:] == ["in-addr", "arpa"]:
                        address = ".".join(reversed(name[:4]))
                        goal, _ = name_at(data, at)
                        if address in addresses and goal and goal[0] and not goal[0][0].isdigit():
                            clue(address, "name", goal[0])
        except (OSError, ValueError, IndexError, struct.error):
            pass


if __name__ == "__main__":
    if sys.argv[1:2] == ["listen"] and len(sys.argv) == 3:
        listen(min(3600.0, float(sys.argv[2])))
    elif sys.argv[1:2] == ["ask"] and len(sys.argv) > 3:
        ask(sys.argv[2], sys.argv[3:])
    else:
        sys.exit(__doc__)
