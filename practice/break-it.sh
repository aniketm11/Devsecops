
#!/usr/bin/env bash

set -euo pipefail

# Move to project root
cd "$(dirname "$0")/.."

echo "Starting DevSecOps security failure exercise..."

# --------------------------------------------------
# 1. Insert a fake AWS-looking credential
# --------------------------------------------------

python3 - <<'PY'
from pathlib import Path

path = Path("app/app.py")

source = path.read_text()

marker = 'VERSION = os.environ.get("VERSION", "dev")'

fake_secret = (
    'AWS_ACCESS_KEY_ID = "AKIAIOSFODNN7EXAMPLE"\n'
)

if marker not in source:
    raise SystemExit("Expected VERSION line not found.")

if "AWS_ACCESS_KEY_ID" not in source:
    source = source.replace(marker, fake_secret + marker, 1)
    path.write_text(source)

print("Fake credential example inserted.")
PY

# --------------------------------------------------
# 2. Replace secure Dockerfile
# --------------------------------------------------

cp practice/Dockerfile-unsafe Dockerfile

echo "Unsafe Dockerfile installed."

# --------------------------------------------------
# 3. Replace secure Kubernetes YAML
# --------------------------------------------------

cp practice/shop-unsafe.yaml k8s/shop.yaml

echo "Unsafe Kubernetes configuration installed."

echo "------------------------------------------"
echo "Security practice changes completed."
echo "Review the changes before committing."
echo "------------------------------------------"

