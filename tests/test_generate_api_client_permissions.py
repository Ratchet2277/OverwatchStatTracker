import json
import os
import shlex
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(shutil.which("docker"), "Docker is required for this integration test")
class OpenApiGeneratorPermissionsTests(unittest.TestCase):
    def test_generator_uses_host_user_and_temporary_directory_is_removed(self):
        with tempfile.TemporaryDirectory() as temporary_directory:
            project = Path(temporary_directory) / "project"
            scripts = project / "scripts"
            front = project / "front"
            fake_bin = Path(temporary_directory) / "bin"
            scripts.mkdir(parents=True)
            front.mkdir()
            fake_bin.mkdir()

            shutil.copy2(ROOT / "scripts/generate-api-client.sh", scripts)
            shutil.copy2(ROOT / "front/openapi-generator.yaml", front)
            spec_file = Path(temporary_directory) / "openapi.json"
            spec_file.write_text(json.dumps({
                "openapi": "3.0.3",
                "info": {"title": "Permission check", "version": "1.0.0"},
                "paths": {},
                "components": {
                    "schemas": {
                        "PermissionProbe": {
                            "type": "object",
                            "properties": {"name": {"type": "string"}},
                        }
                    }
                },
            }))

            captured_directories = Path(temporary_directory) / "mktemp-directories.txt"
            real_mktemp = shutil.which("mktemp")
            self.assertIsNotNone(real_mktemp)
            (fake_bin / "mktemp").write_text(
                "#!/bin/sh\n"
                f"temporary_directory=$({shlex.quote(real_mktemp)} \"$@\")\n"
                "printf '%s\\n' \"$temporary_directory\" >> \"$CAPTURED_MKTEMP_DIRECTORIES\"\n"
                "printf '%s\\n' \"$temporary_directory\"\n"
            )
            (fake_bin / "flutter").write_text("#!/bin/sh\nexit 0\n")
            (fake_bin / "dart").write_text("#!/bin/sh\nexit 0\n")
            for executable in ("mktemp", "flutter", "dart"):
                (fake_bin / executable).chmod(0o755)

            environment = os.environ.copy()
            environment.update({
                "PATH": f"{fake_bin}{os.pathsep}{environment['PATH']}",
                "OPENAPI_SPEC_FILE": str(spec_file),
                "OPENAPI_GENERATOR_VERSION": "7.12.0",
                "CAPTURED_MKTEMP_DIRECTORIES": str(captured_directories),
            })
            result = subprocess.run(
                ["bash", "scripts/generate-api-client.sh"],
                cwd=project,
                env=environment,
                check=False,
                capture_output=True,
                text=True,
                timeout=600,
            )

            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            model_files = list((front / "lib/api/generated/model").glob("*.dart"))
            self.assertTrue(model_files, "OpenAPI Generator did not emit any Dart model files")
            for model_file in model_files:
                self.assertEqual(model_file.stat().st_uid, os.getuid(), model_file)
                self.assertEqual(model_file.stat().st_gid, os.getgid(), model_file)

            temporary_directories = captured_directories.read_text().splitlines()
            self.assertEqual(len(temporary_directories), 1)
            self.assertFalse(Path(temporary_directories[0]).exists())


if __name__ == "__main__":
    unittest.main()