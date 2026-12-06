import importlib.util
import struct
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("dump_metadata", ROOT / "tools" / "dump_metadata.py")
dump_metadata = importlib.util.module_from_spec(spec)
spec.loader.exec_module(dump_metadata)

HEADER_SIZE = 8 + len(dump_metadata.HEADER_SECTIONS) * 8


def build_metadata(version=29):
    """Builds a v29 metadata file with one type, field, method and two parameters."""
    strings = bytearray()

    def string(text):
        index = len(strings)
        strings.extend(text.encode() + b"\0")
        return index

    ns, type_name = string("Game"), string("TalkSystem")
    field_name, method_name = string("barkCooldown"), string("TriggerBark")
    p1, p2, image_name = string("barkGUID"), string("ignoreDelay"), string("TED.Runtime.dll")

    sections = {
        "string": bytes(strings),
        # Il2CppTypeDefinition: [0] name, [1] namespace, [8] fieldStart, [9] methodStart,
        # [16] methodCount, [18] fieldCount
        "typeDefinitions": struct.pack(
            "<16i8HII", type_name, ns, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            1, 0, 1, 0, 0, 0, 0, 0, 0, 0),
        # Il2CppMethodDefinition: [0] name, [3] parameterStart, [9] parameterCount
        "methods": struct.pack("<6i4H", method_name, 0, 0, 0, -1, 0, 0, 0, 0, 2),
        "parameters": struct.pack("<3i", p1, 0, 0) + struct.pack("<3i", p2, 0, 0),
        "fields": struct.pack("<3i", field_name, 0, 0),
        # Il2CppImageDefinition: [0] name, [2] typeStart, [3] typeCount
        "images": struct.pack("<10i", image_name, 0, 0, 1, 0, 0, -1, 0, 0, 0),
    }

    header = bytearray(struct.pack("<Ii", 0xFAB11BAF, version))
    body = bytearray()
    for name in dump_metadata.HEADER_SECTIONS:
        blob = sections.get(name, b"")
        header += struct.pack("<ii", HEADER_SIZE + len(body), len(blob))
        body += blob
    return bytes(header + body)


class DumpMetadataTest(unittest.TestCase):
    def run_dump(self, data):
        with tempfile.TemporaryDirectory() as tmp:
            src, out = Path(tmp, "global-metadata.dat"), Path(tmp, "types.txt")
            src.write_bytes(data)
            dump_metadata.main(str(src), str(out))
            return out.read_text().splitlines()

    def test_dumps_type_field_and_method(self):
        self.assertEqual(self.run_dump(build_metadata()), [
            "type Game.TalkSystem  [TED.Runtime.dll]",
            "  field barkCooldown",
            "  method TriggerBark(barkGUID, ignoreDelay)",
        ])

    def test_rejects_other_versions(self):
        with self.assertRaises(AssertionError):
            self.run_dump(build_metadata(version=31))

    def test_rejects_non_metadata(self):
        with self.assertRaises(AssertionError):
            self.run_dump(b"\0" * HEADER_SIZE)


if __name__ == "__main__":
    unittest.main()
