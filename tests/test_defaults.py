import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class DefaultsTest(unittest.TestCase):
    def test_separator_is_space(self):
        with (ROOT / 'prompt.toml').open('rb') as handle:
            data = tomllib.load(handle)
        self.assertEqual(data['prompt']['separator'], ' ')

    def test_git_prefix_has_no_space(self):
        with (ROOT / 'prompt.toml').open('rb') as handle:
            data = tomllib.load(handle)
        self.assertNotIn(' ', data['git']['prefix'])

if __name__ == '__main__':
    unittest.main()
