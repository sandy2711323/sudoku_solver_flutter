# GitFlow-lite

- `main`: production-ready release branch.
- `develop`: integration branch.
- `feature/<short-name>`: product work.
- `release/<version>`: stabilization and release preparation.
- `hotfix/<short-name>`: production fixes.

Suggested flow:

```text
feature/* → develop → release/* → main
                         └──────→ develop
hotfix/* → main + develop
```

CI builds all supported platform artifacts. Configure signing credentials as encrypted GitHub secrets before store publishing.
