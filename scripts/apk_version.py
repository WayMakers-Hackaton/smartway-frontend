"""Resolve Android version, API target and artifact identity for GitHub Actions."""

import json
import os
from pathlib import Path
import re


SEMVER = r"(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)"
MAX_VERSION_CODE = 2_100_000_000
API_URLS = {
    "production": "https://smartway.devopsenac.com/api",
    "develop": "https://smartway-develop.devopsenac.com/api",
}


def resolve_version(pubspec, ref, run_number, run_attempt, sha):
    match = re.search(
        rf"^version:\s*({SEMVER})\+([1-9][0-9]*)\s*$", pubspec, re.MULTILINE
    )
    if not match:
        raise ValueError("pubspec.yaml must declare version: MAJOR.MINOR.PATCH+BUILD")
    base_version = match.group(1)
    version_code = int(run_number)
    attempt = int(run_attempt)
    if not 1 <= version_code <= MAX_VERSION_CODE or attempt < 1:
        raise ValueError("Invalid Android versionCode or run attempt")
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise ValueError("GITHUB_SHA must contain the full commit SHA")

    if ref.startswith("refs/tags/"):
        tag = ref.removeprefix("refs/tags/")
        if tag != f"v{base_version}":
            raise ValueError(f"Release tag must be v{base_version}, matching pubspec.yaml")
        channel = "release"
        version_name = base_version
    elif ref.startswith("refs/heads/"):
        branch = ref.removeprefix("refs/heads/")
        channel = branch if branch in ("develop", "main") else "preview"
        version_name = f"{base_version}-{channel}.{version_code}"
    else:
        raise ValueError("APK builds require a branch or version tag")

    artifact_name = (
        f"smartway-{version_name}-build.{version_code}"
        f"-attempt.{attempt}-{sha[:7]}"
    )
    api_environment = "production" if channel in ("main", "release") else "develop"
    return {
        "base_version": base_version,
        "version_name": version_name,
        "version_code": version_code,
        "channel": channel,
        "commit": sha,
        "ref": ref,
        "run_attempt": attempt,
        "artifact_name": artifact_name,
        "apk_name": f"{artifact_name}.apk",
        "api_environment": api_environment,
        "api_base_url": API_URLS[api_environment],
        "remote_config": False,
    }


def main():
    metadata = resolve_version(
        Path("pubspec.yaml").read_text(),
        os.environ["GITHUB_REF"],
        os.environ["GITHUB_RUN_NUMBER"],
        os.environ["GITHUB_RUN_ATTEMPT"],
        os.environ["GITHUB_SHA"],
    )
    metadata["build_url"] = (
        f"{os.environ['GITHUB_SERVER_URL']}/{os.environ['GITHUB_REPOSITORY']}"
        f"/actions/runs/{os.environ['GITHUB_RUN_ID']}"
    )
    metadata["flutter_version"] = os.environ["FLUTTER_VERSION"]
    Path("dist").mkdir(exist_ok=True)
    Path("dist/build-metadata.json").write_text(
        json.dumps(metadata, indent=2, ensure_ascii=False) + "\n"
    )
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        for key in ("version_name", "version_code", "artifact_name", "apk_name"):
            output.write(f"{key}={metadata[key]}\n")
    with open(os.environ["GITHUB_ENV"], "a") as environment:
        environment.write(f"API_BASE_URL={metadata['api_base_url']}\n")
        environment.write(f"API_ENVIRONMENT={metadata['api_environment']}\n")
    print(json.dumps(metadata, indent=2))


if __name__ == "__main__":
    main()
