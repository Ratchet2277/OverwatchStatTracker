import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
API_DLL = Path(os.environ.get(
    "OPENAPI_API_DLL",
    ROOT / "OverwatchTracker.Api/bin/Release/net10.0/OverwatchTracker.Api.dll",
))


class OpenApiExportTests(unittest.TestCase):
    def test_exports_the_api_contract_without_database_configuration(self):
        self.assertTrue(API_DLL.is_file(), f"Build the API before running this test: {API_DLL}")

        environment = os.environ.copy()
        for key in (
            "ConnectionStrings__TrackerDB",
            "Database__AutoMigrate",
            "Database__Seed",
            "OpenApi__Enabled",
            "Auth__Jwt__SigningKey",
            "Auth__Oidc__Enabled",
        ):
            environment.pop(key, None)

        with tempfile.TemporaryDirectory() as temporary_directory:
            output_file = Path(temporary_directory) / "openapi.json"
            environment["TMPDIR"] = temporary_directory
            result = subprocess.run(
                ["dotnet", str(API_DLL), "export-openapi", str(output_file)],
                cwd=ROOT,
                env=environment,
                check=False,
                capture_output=True,
                text=True,
                timeout=120,
            )

            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            document = json.loads(output_file.read_text())
            leftover_key_rings = list(Path(temporary_directory).glob("overwatch-openapi-export-*"))

        self.assertIn("/api/games", document["paths"])
        self.assertIn("Bearer", document["components"]["securitySchemes"])
        self.assertTrue(document["paths"])
        self.assertEqual(leftover_key_rings, [])


if __name__ == "__main__":
    unittest.main()