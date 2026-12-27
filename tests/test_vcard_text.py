"""Synthetic text-format tests; no contact data access or file output."""
import importlib.util
from pathlib import Path
import unittest

SOURCE = Path(__file__).resolve().parents[1] / "scripts" / "generate_vcf.py"
spec = importlib.util.spec_from_file_location("generate_vcf", SOURCE)
generator = importlib.util.module_from_spec(spec)
spec.loader.exec_module(generator)


class VCardTextTests(unittest.TestCase):
    def test_plain_fields_unchanged(self):
        card = generator.make_vcard({"fn": "Fixture", "tel": "+000000000"})
        self.assertIn("FN:Fixture", card.splitlines())
        self.assertIn("N:;Fixture;;;", card.splitlines())

    def test_structured_name_escapes_delimiters(self):
        card = generator.make_vcard({
            "fn": "Fixture; Label, \\Tag",
            "tel": "+000000000",
        })
        lines = card.splitlines()
        self.assertIn(r"FN:Fixture\; Label\, \\Tag", lines)
        self.assertIn(r"N:;Fixture\; Label\, \\Tag;;;", lines)

    def test_note_newlines_are_literal_escaped_text(self):
        card = generator.make_vcard({
            "fn": "Fixture",
            "tel": "+000000000",
            "note": "line one\r\nline two\rline three\nEND:VCARD",
        })
        lines = card.splitlines()
        self.assertIn(r"NOTE:line one\nline two\nline three\nEND:VCARD", lines)
        self.assertEqual(lines.count("END:VCARD"), 1)

    def test_name_and_email_cannot_add_property_lines(self):
        card = generator.make_vcard({
            "fn": "Fixture\nX-FIXTURE:in-name",
            "tel": "+000000000",
            "email": "fixture@example.invalid\r\nX-FIXTURE:in-email",
        })
        lines = card.splitlines()
        self.assertIn(r"FN:Fixture\nX-FIXTURE:in-name", lines)
        self.assertIn(r"N:;Fixture\nX-FIXTURE:in-name;;;", lines)
        self.assertIn(r"EMAIL:fixture@example.invalid\nX-FIXTURE:in-email", lines)
        self.assertFalse(any(line.startswith("X-FIXTURE:") for line in lines))

    def test_note_preserves_unicode_and_escapes_text_delimiters(self):
        card = generator.make_vcard({
            "fn": "Fixture",
            "tel": "+000000000",
            "note": "é, ; \\ synthetic",
        })
        self.assertIn(r"NOTE:é\, \; \\ synthetic", card.splitlines())


if __name__ == "__main__":
    unittest.main()
