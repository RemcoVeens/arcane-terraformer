#!/usr/bin/env bash
echo
echo "🏛️  Habitat $(terraform output -raw id), commanded by $(terraform output -raw commander)"
echo "   oxygen to stock: $(terraform output -raw oxygen_kg) kg"
echo
echo "📜 Manifest ($(terraform output -raw manifest_path)):"
f=$(terraform output -raw manifest_path)
if command -v jq >/dev/null; then jq . "$f"; else cat "$f"; echo; fi
echo
echo "🛡️  And the proof that the sigil works:"
terraform test
