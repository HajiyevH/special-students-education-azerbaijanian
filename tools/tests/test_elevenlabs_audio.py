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
    def test_mvp_includes_all_selected_forms_and_excludes_other_words(self):
        seed = {'cards': [
            {'id': 'home', 'label_az': 'Ev'}, {'id': 'go', 'label_az': 'Get'},
            {'id': 'bread', 'label_az': 'Çörək'},
        ], 'grammar_variations': [
            {'word_id': 'home', 'form': 'evə'}, {'word_id': 'home', 'form': 'evdən'},
            {'word_id': 'go', 'form': 'gedirəm'}, {'word_id': 'go', 'form': 'getməyəcəklər'},
            {'word_id': 'bread', 'form': 'çörəyi'},
        ]}
        plan = audio.jobs(seed, 'voice', 'eleven_v3', mvp=True)
        texts = [job['text'] for job in plan]
        self.assertEqual(texts, ['Ev', 'Get', 'evə', 'evdən', 'gedirəm', 'getməyəcəklər'])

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

    def test_parallel_generation_preserves_successful_cache_without_retries(self):
        with tempfile.TemporaryDirectory() as temp:
            output = Path(temp)
            selected = [{'text': str(i), 'filename': f'{i}.mp3'} for i in range(6)]
            with patch.object(audio, 'request_audio', return_value=b'audio') as request:
                audio.generate_audio(selected, output, 'key', 'voice', 'eleven_v3', workers=2)
            self.assertEqual(request.call_count, 6)
            self.assertEqual(len(list(output.glob('*.mp3'))), 6)
            self.assertEqual(len(list(output.glob('*.tmp'))), 0)

    def test_smooth_apply_uses_aac_cache_and_preserves_uncached_forms(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / 'app/assets/data').mkdir(parents=True)
            (root / 'data').mkdir()
            output = root / 'generated'
            (output / 'smooth').mkdir(parents=True)
            plan = audio.jobs(self.seed, 'voice', 'eleven_v3')
            filename = Path(plan[0]['filename']).with_suffix('.m4a').name
            (output / 'smooth' / filename).write_bytes(b'prepared audio')
            with patch.object(audio, 'ROOT', root), patch.object(audio, 'SEED', root / 'app/assets/data/seed.json'):
                self.assertEqual(audio.apply_audio(self.seed, plan, output, smooth=True), 2)
            self.assertTrue(self.seed['cards'][0]['audio_uri'].endswith('.m4a'))
            self.assertIsNone(self.seed['grammar_variations'][0]['audio_uri'])


if __name__ == '__main__':
    unittest.main()
