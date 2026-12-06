#!/usr/bin/env python3
"""Lists types, fields, methods and parameter names from an IL2CPP
global-metadata.dat (v29). Parameter/return types are not resolved.

usage: dump_metadata.py <global-metadata.dat> <out.txt>
"""
import struct
import sys

# Header: magic (uint32), version (int32), then (offset, size) int32 pairs in this order
HEADER_SECTIONS = [
    "stringLiteral", "stringLiteralData", "string", "events", "properties",
    "methods", "parameterDefaultValues", "fieldDefaultValues",
    "fieldAndParameterDefaultValueData", "fieldMarshaledSizes", "parameters",
    "fields", "genericParameters", "genericParameterConstraints",
    "genericContainers", "nestedTypes", "interfaces", "vtableMethods",
    "interfaceOffsets", "typeDefinitions", "images", "assemblies",
]


def main(path, out):
    with open(path, "rb") as f:
        data = f.read()
    magic, version = struct.unpack_from("<Ii", data, 0)
    assert magic == 0xFAB11BAF, "not an il2cpp metadata file"
    assert version == 29, f"written for v29, got v{version}"
    sec = {}
    for i, name in enumerate(HEADER_SECTIONS):
        sec[name] = struct.unpack_from("<ii", data, 8 + i * 8)

    s_off = sec["string"][0]

    def s(idx):
        end = data.index(b"\0", s_off + idx)
        return data[s_off + idx:end].decode("utf-8", "replace")

    # Il2CppTypeDefinition, v29: 16 int32 + 8 uint16 + bitfield + token = 88 bytes
    # [0] name, [1] namespace, [8] fieldStart, [9] methodStart, [16] methodCount, [18] fieldCount
    TD = "<16i8HII"
    td_size = struct.calcsize(TD)
    # Il2CppMethodDefinition, v29: 6 int32 + 4 uint16 = 32 bytes
    # [0] name, [3] parameterStart, [9] parameterCount
    MD = "<6i4H"
    md_size = struct.calcsize(MD)
    # Il2CppParameterDefinition: nameIndex, token, typeIndex
    PD = "<3i"
    pd_size = struct.calcsize(PD)
    # Il2CppFieldDefinition: nameIndex, typeIndex, token
    FD = "<3i"
    fd_size = struct.calcsize(FD)
    for name, size in (("typeDefinitions", td_size), ("methods", md_size),
                       ("parameters", pd_size), ("fields", fd_size)):
        assert sec[name][1] % size == 0, f"{name}: struct size mismatch"

    def rec(name, fmt, size, i):
        return struct.unpack_from(fmt, data, sec[name][0] + i * size)

    n_types = sec["typeDefinitions"][1] // td_size
    types = [rec("typeDefinitions", TD, td_size, i) for i in range(n_types)]

    def full_name(t):
        # Nested types have an empty namespace
        name, ns = s(t[0]), s(t[1])
        return f"{ns}.{name}" if ns else name

    # Il2CppImageDefinition, v29: 10 int32 = 40 bytes
    # [0] name, [1] assemblyIndex, [2] typeStart, [3] typeCount
    image_of = {}
    for k in range(sec["images"][1] // 40):
        n, _a, ts, tc = struct.unpack_from("<4i", data, sec["images"][0] + k * 40)
        for t in range(ts, ts + tc):
            image_of[t] = s(n)

    with open(out, "w") as f:
        for i, t in enumerate(types):
            f.write(f"type {full_name(t)}  [{image_of.get(i, '?')}]\n")
            field_start, method_start = t[8], t[9]
            method_count, _prop_c, field_count = t[16], t[17], t[18]
            for k in range(field_count):
                fn = rec("fields", FD, fd_size, field_start + k)
                f.write(f"  field {s(fn[0])}\n")
            for k in range(method_count):
                m = rec("methods", MD, md_size, method_start + k)
                pstart, pcount = m[3], m[9]
                params = [s(rec("parameters", PD, pd_size, pstart + p)[0])
                          for p in range(pcount)]
                f.write(f"  method {s(m[0])}({', '.join(params)})\n")
    print(f"{n_types} types written to {out}")


if __name__ == "__main__":
    main(*sys.argv[1:3])
