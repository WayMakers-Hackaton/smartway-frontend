import sys
from pathlib import Path
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from apk_version import MAX_VERSION_CODE, resolve_version


class ApkVersionTest(unittest.TestCase):
    def resolve(self, ref="refs/heads/develop", run=42, attempt=1, pubspec="version: 1.2.3+1\n"):
        return resolve_version(pubspec, ref, run, attempt, "a" * 40)

    def test_develop_version_and_artifact_identify_build_and_commit(self):
        result = self.resolve()
        self.assertEqual(result["version_name"], "1.2.3-develop.42")
        self.assertEqual(result["version_code"], 42)
        self.assertEqual(result["apk_name"], "smartway-1.2.3-develop.42-build.42-attempt.1-aaaaaaa.apk")

    def test_matching_tag_produces_stable_version(self):
        self.assertEqual(self.resolve(ref="refs/tags/v1.2.3")["version_name"], "1.2.3")

    def test_mismatched_or_prerelease_tag_is_rejected(self):
        for tag in ("v1.2.4", "v1.2.3-rc.1", "1.2.3"):
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                self.resolve(ref=f"refs/tags/{tag}")

    def test_main_and_feature_builds_have_distinct_channels(self):
        self.assertEqual(self.resolve(ref="refs/heads/main")["version_name"], "1.2.3-main.42")
        self.assertEqual(self.resolve(ref="refs/heads/feat/apk")["version_name"], "1.2.3-preview.42")

    def test_new_run_increases_android_code_even_when_source_version_is_older(self):
        newer = self.resolve(run=43, pubspec="version: 1.0.0+1\n")
        self.assertGreater(newer["version_code"], self.resolve()["version_code"])

    def test_rerun_preserves_android_code_and_changes_artifact_identity(self):
        first, retry = self.resolve(), self.resolve(attempt=2)
        self.assertEqual(first["version_code"], retry["version_code"])
        self.assertNotEqual(first["artifact_name"], retry["artifact_name"])

    def test_invalid_versions_are_rejected(self):
        for version in ("1.0", "01.2.3+1", "1.2.3", "1.2.3+0", "1.2.3-beta+1"):
            with self.subTest(version=version), self.assertRaises(ValueError):
                self.resolve(pubspec=f"version: {version}\n")

    def test_android_code_limits_are_enforced(self):
        for run in (0, -1, MAX_VERSION_CODE + 1):
            with self.subTest(run=run), self.assertRaises(ValueError):
                self.resolve(run=run)

    def test_pull_request_ref_cannot_be_used_as_distribution_build(self):
        with self.assertRaises(ValueError):
            self.resolve(ref="refs/pull/5/merge")

    def test_main_and_stable_tags_select_production_api(self):
        for ref in ("refs/heads/main", "refs/tags/v1.2.3"):
            with self.subTest(ref=ref):
                result = self.resolve(ref=ref)
                self.assertEqual(result["api_environment"], "production")
                self.assertEqual(result["api_base_url"], "https://smartway.devopsenac.com/api")

    def test_develop_and_feature_builds_select_development_api(self):
        for ref in ("refs/heads/develop", "refs/heads/feat/api-targets"):
            with self.subTest(ref=ref):
                result = self.resolve(ref=ref)
                self.assertEqual(result["api_environment"], "develop")
                self.assertEqual(result["api_base_url"], "https://smartway-develop.devopsenac.com/api")

    def test_ci_builds_disable_remote_api_overrides(self):
        for ref in ("refs/heads/main", "refs/heads/develop", "refs/tags/v1.2.3"):
            with self.subTest(ref=ref):
                self.assertIs(self.resolve(ref=ref)["remote_config"], False)


if __name__ == "__main__":
    unittest.main()
