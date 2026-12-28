# ADR 0002: The repository is public
Date 2026-12-28. Owner A. Status: accepted (owner instruction).

The master plan (sections 0, 4.6, 4.9) asks for a private repository. The owner asked for a public one.
This ADR overrides those lines. Consequences: all code, docs and committed art source are world readable and
stay in forks and caches even if the repo is later made private. Never commit secrets, player data, private
IDs, or art whose license forbids redistribution. Public read access is not write access: B still needs a
collaborator invite to push branches.
