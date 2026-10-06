import copy
import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    'elevenlabs_audio', Path(__file__).resolve().parents[1] / 'generate_elevenlabs_audio.py')
audio = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audio)


class ElevenLabsWorkflowTests(unittest.TestCase):
    def setUp(self):
        self.seed = {'cards': [
            {'id': 'want', 'label_az': 'İstəyirəm', 'grammar_role': 'verb', 'audio_uri': None},
            {'id': 'want-copy', 'label_az': 'İstəyirəm', 'grammar_role': 'verb', 'audio_uri': None},
        ], 'grammar_variations': [{'id': 'past', 'form': 'istədim', 'audio_uri': None}]}

    def test_cache_deduplicates_text_and_changes_with_voice_or_text(self):
        plan = audio.jobs(self.seed, 'voice', 'eleven_v3')
        self.assertEqual(len(plan), 2)
        other_voice = audio.jobs(self.seed, 'other', 'eleven_v3')
        self.assertNotEqual(plan[0]['filename'], other_voice[0]['filename'])
        updated = copy.deepcopy(self.seed)
        updated['cards'][0]['label_az'] = 'Ver'
        self.assertNotEqual(plan[0]['filename'], audio.jobs(updated, 'voice', 'eleven_v3')[0]['filename'])

    def test_apply_changes_only_generated_matching_audio_and_preserves_grammar(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / 'app/assets/data').mkdir(parents=True)
            (root / 'data').mkdir()
            output = root / 'generated'; output.mkdir()
            plan = audio.jobs(self.seed, 'voice', 'eleven_v3')
            (output / plan[0]['filename']).write_bytes(b'reviewed audio')
            with patch.object(audio, 'ROOT', root), patch.object(audio, 'SEED', root / 'app/assets/data/seed.json'):
                self.assertEqual(audio.apply_audio(self.seed, plan, output), 2)
            self.assertEqual(self.seed['cards'][0]['grammar_role'], 'verb')
            self.assertIsNone(self.seed['grammar_variations'][0]['audio_uri'])
            self.assertEqual((root / 'data/seed.json').read_bytes(), (root / 'app/assets/data/seed.json').read_bytes())
            self.assertTrue((root / 'app/assets/audio/elevenlabs' / plan[0]['filename']).exists())


if __name__ == '__main__':
    unittest.main()
