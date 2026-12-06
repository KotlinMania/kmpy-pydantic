# kmpy-pydantic

Kotlin Multiplatform transliteration scaffold for [pydantic `v2.14.4`][upstream].

- **Upstream archive**: `pydantic-2.14.4.tar.gz`
- **SHA-256**: `7c19f1d46f8accf55a4617a6116e1ade64840870f397b846a2c53fb9019414ba`
- **License**: `MIT`
- **Kotlin namespace**: `io.github.kotlinmania.pydantic`
- **Package source root**: `tmp/pydantic-2.14.4/pydantic/` (106 package `.py` modules)
- **Upstream source inventory (excl. tests/docs)**: 106 `.py`
- **Sibling `kmpy-*` dependencies**: `kmpy-annotated-types`, `kmpy-pydantic-core`, `kmpy-typing-extensions`, `kmpy-typing-inspection`

## Transliteration & Verification

```sh
./scripts/regenerate-python.sh
./scripts/regenerate-python.sh --check
./gradlew test
./gradlew build
```

[upstream]: https://github.com/pydantic/pydantic
