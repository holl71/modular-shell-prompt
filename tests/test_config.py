import subprocess
import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class PromptConfigTest(unittest.TestCase):
    def setUp(self):
        with (ROOT / 'prompt.toml').open('rb') as handle:
            self.config = tomllib.load(handle)

    def test_sections(self):
        self.assertEqual(set(self.config), {'prompt', 'git', 'exit'})

    def test_prompt_values(self):
        prompt = self.config['prompt']
        self.assertEqual(prompt['symbol'], '$')
        self.assertEqual(prompt['separator'], ' ')
        self.assertTrue(prompt['show_git'])
        self.assertTrue(prompt['show_exit'])
        self.assertGreaterEqual(prompt['max_branch_len'], 8)

    def test_git_values(self):
        git = self.config['git']
        self.assertTrue(git['prefix'].startswith('git'))
        self.assertEqual(len(git['dirty_mark']), 1)

    def test_exit_prefix(self):
        self.assertEqual(self.config['exit']['prefix'], 'exit:')

    def test_shell_syntax(self):
        for path in sorted(ROOT.rglob('*.sh')):
            with self.subTest(path=path.name):
                result = subprocess.run(
                    ['bash', '-n', str(path)],
                    capture_output=True,
                    text=True,
                    check=False,
                )
                self.assertEqual(result.returncode, 0, result.stderr)

    def test_shell_declarations(self):
        allowed = {'#!/usr/bin/env bash', '# shellcheck shell=bash'}
        for path in sorted(ROOT.rglob('*.sh')):
            with self.subTest(path=path.name):
                first = path.read_text(encoding='utf-8').splitlines()[0]
                self.assertIn(first, allowed)

if __name__ == '__main__':
    unittest.main()
