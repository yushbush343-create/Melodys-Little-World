"""Static negative coverage tests; fabricated text here is only test-fixture
input for the gate validator, not a runtime evidence report."""
from pathlib import Path
import sys, unittest
# This test is installed under game/tests; the temporary private copy has the
# checker beside it during development.
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'scripts'))
from check_atelier_shard import confirm,expected_models

def fixture(spec):
    ids=expected_models(spec);n=len(ids)
    return [f'ATELIER_MODEL id={i} passed=true' for i in ids]+[
        f'ATELIER_MODELS_RESULT checks=101 failed=0 completed={n} requested={n} shard={spec}'
    ]

class AtelierShardGateTests(unittest.TestCase):
    def test_every_model_exactly_once_in_release_shards(self):
        covered=[]
        for i in range(60):
            spec=f'{i}/60'
            confirm(spec,fixture(spec))
            covered.extend(expected_models(spec))
        self.assertEqual(covered,[f'atelier_{i:02d}' for i in range(1,61)])
    def test_duplicate_model_missing_wrong_and_reordered_rejected(self):
        lines=fixture('0/4')
        for bad in [lines[1:],[lines[0]]+lines,[lines[1],lines[0]]+lines[2:],
                    [lines[0].replace('atelier_01','atelier_02')]+lines[1:]]:
            with self.subTest(bad=bad[:2]),self.assertRaises(ValueError):confirm('0/4',bad)
    def test_missing_repeated_wrong_summary_rejected(self):
        lines=fixture('0/60')
        for bad in [lines[:-1],lines+[lines[-1]],[lines[0],lines[-1].replace('completed=1','completed=0')],
                    [lines[0],lines[-1].replace('shard=0/60','shard=1/60')]]:
            with self.subTest(bad=bad),self.assertRaises(ValueError):confirm('0/60',bad)
    def test_failure_absent_nonzero_or_bad_shards_rejected(self):
        lines=fixture('0/60')
        for bad in [lines+['FAIL actual model'],[lines[0].replace('true','false'),lines[-1]],
                    [lines[0],lines[-1].replace('checks=101','checks=0')]]:
            with self.subTest(bad=bad),self.assertRaises(ValueError):confirm('0/60',bad)
        for spec in ['60/60','0/0','0/61','00/60','-1/60','wrong']:
            with self.subTest(spec=spec),self.assertRaises(ValueError):expected_models(spec)

if __name__=='__main__':unittest.main()
