# Contributing to the openvelinux rasdaemon branch

This repository maintains a downstream packaging branch of
[rasdaemon](https://github.com/mchehab/rasdaemon) for Debian 12 (amd64/arm64).
Generic features and bug fixes belong upstream first.

## Change flow

1. **Upstream first.** Platform support (Intel/AMD/NVIDIA/ARM/CXL) and general
   fixes should be submitted to upstream mchehab/rasdaemon. This branch only
   backports commits that are already accepted upstream, plus the minimum
   release/packaging changes needed for Debian.
2. **Backports.** Backport accepted upstream commits with
   `git cherry-pick -x <upstream-sha>` so the original commit and author are
   recorded. Debian changes are organized with quilt under `debian/patches/`:
   - `upstream/` — backports, with the real author and DEP-3 `Origin` /
     `Applied-Upstream` headers;
   - `fixes/` — release-line fixes not yet upstream, each describing trigger,
     impact, tests and a real `Forwarded` status;
   - `build/`, `release/` — build and packaging/version changes, kept separate
     from functional fixes.
3. **One logical change per commit**, so each change can be reviewed and
   reverted independently and applied with `git am`.

## Requirements for every pull request

- Real name and a valid **Developer Certificate of Origin**
  `Signed-off-by: Name <email>` with a reachable address; do not forge
  `Reviewed-by` or `Tested-by`.
- `checkpatch.pl --strict` passes and the code follows the Linux kernel coding
  style used upstream.
- Builds pass on both **amd64 and arm64**; functional or platform changes
  include the relevant build and test evidence.
- At least **two reviewers** approve; maintenance branches are protected
  against force push.
- Keep third-party copyright and license headers intact, and do not add credentials, non-public hostnames or URLs, or
  vendor-specific protocols and encodings that are not publicly documented
  upstream.
