# Cloudflare deployment

Both the portfolio and transition planner build from this repository, with the planner HTML and assets under `/transitionplanner/`. This preserves the canonical `www.elijahcharo.com` origin (and therefore local browser storage). `/charostudios` routes are also preserved. The asset-first Worker handles missing nested app routes; the zone has an apex-to-www redirect rule preserving path and query.

Build: `bash scripts/build-cloudflare.sh`. Preview locally: `npx wrangler dev`. Deploy after reviewing the build and production domain: `npx wrangler deploy` with an account- and Worker-scoped credential. The build reduces the existing oversized video to fit the 25 MiB static asset cap. The original source media is unchanged. No credentials are committed, and domain settings are managed separately. For Git-connected Workers Builds, use the same build command and deploy command on the chosen production branch. Do not deploy an untested branch over production.
