#!/usr/bin/env bash
# Build the React client and publish it to the S3 origin behind CloudFront.
#
# Run from the tf directory after a successful terraform apply:
#   ./scripts/deploy-frontend.sh
set -euo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
client=$(cd "$here/../react-client" && pwd)

bucket=$(terraform -chdir="$here" output -raw spa_bucket)
distribution=$(terraform -chdir="$here" output -raw cloudfront_distribution_id)

# The client ships with an absolute localhost base URL. CloudFront serves the
# app and the API from one origin, so the base URL becomes a relative path.
if grep -q 'baseURL: "http://localhost:8080/api"' "$client/src/http-common.js"; then
  echo "Rewriting the API base URL to /api"
  sed -i.bak 's|baseURL: "http://localhost:8080/api"|baseURL: "/api"|' \
    "$client/src/http-common.js"
  rm -f "$client/src/http-common.js.bak"
fi

echo "Building the client"
npm --prefix "$client" install
npm --prefix "$client" run build

echo "Uploading fingerprinted assets to s3://$bucket"
aws s3 sync "$client/build/" "s3://$bucket/" \
  --delete \
  --exclude "index.html" \
  --cache-control "public,max-age=31536000,immutable"

# index.html is the one file that must never be served stale, because it names
# the current bundle.
echo "Uploading index.html"
aws s3 cp "$client/build/index.html" "s3://$bucket/index.html" \
  --cache-control "no-cache,must-revalidate"

echo "Invalidating the CloudFront cache"
aws cloudfront create-invalidation \
  --distribution-id "$distribution" \
  --paths "/" "/index.html" \
  --query 'Invalidation.Id' --output text

echo "Done. Open: $(terraform -chdir="$here" output -raw application_url)"
