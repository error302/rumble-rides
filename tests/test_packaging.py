from pathlib import Path
import importlib.util
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('builder', ROOT / 'tools/build_installer.py')
builder = importlib.util.module_from_spec(spec)
spec.loader.exec_module(builder)


class PackagingTests(unittest.TestCase):
    def test_installer_contains_every_current_source_exactly(self):
        installer = (ROOT / 'src/setup/MasterInstaller.luau').read_text(encoding='utf-8')
        for section, name, kind, source in builder.entries():
            with self.subTest(section=section, name=name):
                self.assertTrue('source=' + builder.literal(source) in installer,
                                f'Installer is stale: {section}/{name}; run tools/build_installer.py')

    def test_embedded_delimiters_are_escaped(self):
        self.assertEqual(builder.literal('a]=]b'), '[==[a]=]b]==]')


if __name__ == '__main__':
    unittest.main()
