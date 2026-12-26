# Local data and safety

Bloodmark needs no account, server or analytics. No document or diagnostic upload runs in the application. Local drafts, disk baselines and paths are stored unencrypted in ~/.bloodmark. Protect this directory and retain separate backups. Session locks allow one instance per home. Recovery can miss edits within the timer delay.

Markdown is parsed locally. The preview renders text and controls, never embedded scripts. HTML export uses the safe renderer and a restrictive CSP. Images are not fetched by the native preview. External HTTP(S) links require a confirmation. Relative Markdown navigation permits a limited subset. Only fixed platform commands are used, with separate arguments. Do not open untrusted workspaces as a privileged user.

Save checks the existing content, mode and path type, writes an exclusive sibling, rechecks content and requests a stable commit. Changed or unreadable files require reload or Save as. Last-component symlinks are refused. Ancestor links, ACL preservation, hard-link semantics and simultaneous external changes are not fully mediated. A directory sync can fail after publication. Inspect the disk file before retrying. An interrupted first save may leave a partial new file. Prefer a fresh destination if in doubt.

Theme and locale inputs use bounded no-follow reads. Theme parsing has depth, size, ID and inheritance limits. The converter ignores includes and script-like values. No extension is installed. Do not put secrets in theme metadata, shared screenshots, reports or issue trackers. Report suspected data loss with disposable reproductions and preserve originals.
