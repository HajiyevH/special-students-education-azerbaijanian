from array import array
import importlib.util
import math
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location('prepare_audio', Path(__file__).resolve().parents[1] / 'prepare_audio.py')
audio = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audio)


class AudioPreparationTests(unittest.TestCase):
    def tone(self, amplitude, count=1000):
        return [round(amplitude * math.sin(i * 0.4)) for i in range(count)]

    def test_trims_boundary_silence_but_keeps_protective_margins(self):
        samples = array('h', [0] * 200 + self.tone(4000) + [0] * 200)
        result, stats = audio.smooth_pcm(samples, 1000)
        self.assertGreaterEqual(len(result), 1070)
        self.assertLess(len(result), len(samples))
        self.assertGreater(stats['removed_seconds'], 0.2)
        self.assertEqual(result[0], 0)
        self.assertEqual(result[-1], 0)

    def test_brings_different_volumes_to_the_same_average_without_clipping(self):
        levels = []
        for amplitude in [2000, 16000]:
            result, _ = audio.smooth_pcm(array('h', self.tone(amplitude)), 1000)
            levels.append(math.sqrt(sum(x * x for x in result) / len(result)))
            self.assertLessEqual(max(abs(x) for x in result), 32767 * 10 ** (-1.5 / 20) + 1)
        self.assertLess(abs(levels[0] - levels[1]), 5)

    def test_rejects_empty_or_silent_clips_instead_of_bundling_them(self):
        for samples in [array('h'), array('h', [0] * 100)]:
            with self.assertRaises(ValueError):
                audio.smooth_pcm(samples, 1000)


if __name__ == '__main__':
    unittest.main()
