# Source provenance

`blood-0.0.23-src.tar.gz` contains the runtime source subset of [anomalyco/blood v0.0.23](https://github.com/anomalyco/blood/tree/v0.0.23/pkg), fetched through GitHub's repository API. See ../licenses for upstream notices. The SHA-256 file checks local archive integrity.

This includes the native host code shipped with Blood. The editor itself is written in Blood. The archive includes the workspace manifest used for offline testing. It omits upstream tests, unrelated packages and examples. Package manifests omit test-only dependencies and batch filters that reference excluded upstream tests. No upstream runtime code was rewritten. The offline script copies the editor sources into a temporary workspace and removes remote source declarations and the remote-only callback permission from the temporary application manifest. Online builds use the original .Blood dependencies.
The checked-in shaders.metallib comes from the same tag under pkg/ui/mac. Its SHA-256 matches the generated shaders_metallib.inc.
