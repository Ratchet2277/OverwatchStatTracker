import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class ComposeEnvironmentValidationTests(unittest.TestCase):
    def run_validator(self, compose_override=None):
        temporary_directory = tempfile.TemporaryDirectory()
        self.addCleanup(temporary_directory.cleanup)
        project = Path(temporary_directory.name)
        (project / "scripts").mkdir()

        for relative_path in (
            ".env.example",
            "docker-compose.yml",
            "docker-compose.dev.yml",
            "scripts/validate-compose-env.sh",
        ):
            shutil.copy2(ROOT / relative_path, project / relative_path)

        if compose_override is not None:
            compose_path = project / "docker-compose.yml"
            compose_path.write_text(compose_path.read_text().replace(
                'ConnectionStrings__TrackerDB: "${TRACKER_DB_CONNECTION_STRING}"',
                compose_override,
            ))

        return subprocess.run(
            ["bash", "scripts/validate-compose-env.sh"],
            cwd=project,
            check=False,
            capture_output=True,
            text=True,
        )

    def test_accepts_compose_parsed_quoted_connection_string(self):
        result = self.run_validator()

        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("environment mappings are valid", result.stdout)

    def test_rejects_a_broken_connection_string_mapping(self):
        result = self.run_validator(
            'ConnectionStrings__Wrong: "${TRACKER_DB_CONNECTION_STRING}"'
        )

        self.assertNotEqual(result.returncode, 0)
        self.assertIn(
            "Production Compose did not map TRACKER_DB_CONNECTION_STRING",
            result.stderr,
        )


if __name__ == "__main__":
    unittest.main()