# Restoring the two large archives

Run from the root of a branch1 checkout using Bash. Each command joins the numbered parts in order and verifies the original SHA-256. Keep all parts together. Use a clean directory to avoid overwriting a local copy.

```bash
set -eC
cat assets/characters/Melody-Couture-31-40-Editable.zip.part[0-9][0-9][0-9] > assets/characters/Melody-Couture-31-40-Editable.zip
echo '129f70bbd27af87c83e8c2c8ac6c679d376bf481a1f3ef1559026915c528e438  assets/characters/Melody-Couture-31-40-Editable.zip' | sha256sum -c -
cat assets/characters/Melody-Atelier-20-Fluid-Animated-Models.zip.part[0-9][0-9][0-9] > assets/characters/Melody-Atelier-20-Fluid-Animated-Models.zip
echo '689aa1b3b41dc7b665f7b383e3518dd6d213e3fbbfabcfebb8dad499ac0d2cf6  assets/characters/Melody-Atelier-20-Fluid-Animated-Models.zip' | sha256sum -c -
```
