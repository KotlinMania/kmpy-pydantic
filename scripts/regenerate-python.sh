#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${PYTHON_KOTLIN_ANTLR:-"$root/../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe"}
source_root="$root/tmp/pydantic-2.14.4/pydantic"
output_root="$root/src/common/commonMain/kotlin"
provenance_prefix="upstream-python: pydantic v2.14.4 pydantic-2.14.4/pydantic/"
modules=(
    __init__.py
    _internal/__init__.py
    _internal/_config.py
    _internal/_contextlib.py
    _internal/_core_metadata.py
    _internal/_core_utils.py
    _internal/_dataclasses.py
    _internal/_decorators.py
    _internal/_decorators_v1.py
    _internal/_discriminated_union.py
    _internal/_docs_extraction.py
    _internal/_fields.py
    _internal/_forward_ref.py
    _internal/_generate_schema.py
    _internal/_generics.py
    _internal/_git.py
    _internal/_import_utils.py
    _internal/_known_annotated_metadata.py
    _internal/_mock_val_ser.py
    _internal/_model_construction.py
    _internal/_namespace_utils.py
    _internal/_repr.py
    _internal/_schema_gather.py
    _internal/_schema_generation_shared.py
    _internal/_serializers.py
    _internal/_signature.py
    _internal/_type_refs.py
    _internal/_typing_extra.py
    _internal/_utils.py
    _internal/_validate_call.py
    _internal/_validators.py
    _migration.py
    alias_generators.py
    aliases.py
    annotated_handlers.py
    class_validators.py
    color.py
    config.py
    dataclasses.py
    datetime_parse.py
    decorator.py
    deprecated/__init__.py
    deprecated/class_validators.py
    deprecated/config.py
    deprecated/copy_internals.py
    deprecated/decorator.py
    deprecated/json.py
    deprecated/parse.py
    deprecated/tools.py
    env_settings.py
    error_wrappers.py
    errors.py
    experimental/__init__.py
    experimental/arguments_schema.py
    experimental/missing_sentinel.py
    experimental/pipeline.py
    fields.py
    functional_serializers.py
    functional_validators.py
    generics.py
    json.py
    json_schema.py
    main.py
    mypy.py
    networks.py
    parse.py
    plugin/__init__.py
    plugin/_loader.py
    plugin/_schema_validator.py
    root_model.py
    schema.py
    tools.py
    type_adapter.py
    types.py
    typing.py
    utils.py
    v1/__init__.py
    v1/_hypothesis_plugin.py
    v1/annotated_types.py
    v1/class_validators.py
    v1/color.py
    v1/config.py
    v1/dataclasses.py
    v1/datetime_parse.py
    v1/decorator.py
    v1/env_settings.py
    v1/error_wrappers.py
    v1/errors.py
    v1/fields.py
    v1/generics.py
    v1/json.py
    v1/main.py
    v1/mypy.py
    v1/networks.py
    v1/parse.py
    v1/schema.py
    v1/tools.py
    v1/types.py
    v1/typing.py
    v1/utils.py
    v1/validators.py
    v1/version.py
    validate_call_decorator.py
    validators.py
    version.py
    warnings.py
)
module=
check=false
while (($#)); do
    case $1 in
        --check) check=true; shift ;;
        --module)
            if [[ -z ${2:-} ]]; then
                echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2
                exit 2
            fi
            found=false
            for m in "${modules[@]}"; do
                if [[ $m == "$2" ]]; then found=true; break; fi
            done
            $found || { echo "Unknown pydantic module: $2" >&2; exit 2; }
            module=$2; shift 2 ;;
        *) echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2; exit 2 ;;
    esac
done
mkdir -p "$root/build"
scratch=$(mktemp -d "$root/build/regenerate-python.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
"$cli" plan-modules io.github.kotlinmania.pydantic "${modules[@]}" > "$scratch/layout"
selected_outputs=()
while IFS=$'\t' read -r input package output kind; do
    [[ "$kind" == source ]] || { echo "Stub emission is not supported: $input" >&2; exit 2; }
    mkdir -p "$scratch/${output%/*}"
    if [[ -z $module || $module == "$input" ]]; then
        selected_outputs+=("$input"$'\t'"$output")
    fi
done < "$scratch/layout"
(("${#selected_outputs[@]}" > 0))
"$cli" translate-batch \
    --package-prefix io.github.kotlinmania.pydantic \
    --source-root "$source_root" \
    --external-root "annotated_types:io.github.kotlinmania.annotatedtypes=$root/../kmpy-annotated-types/tmp/annotated_types-0.8.0/annotated_types" \
    --external-root "pydantic_core:io.github.kotlinmania.pydanticcore=$root/../kmpy-pydantic-core/tmp/pydantic_core-2.50.5/python/pydantic_core" \
    --external-root "typing_extensions:io.github.kotlinmania.typingextensions=$root/../kmpy-typing-extensions/tmp/typing_extensions-4.16.0/src" \
    --external-root "typing_inspection:io.github.kotlinmania.typinginspection=$root/../kmpy-typing-inspection/tmp/typing_inspection-0.4.5/src/typing_inspection" \
    --output-root "$scratch" \
    --provenance-prefix "$provenance_prefix" \
    "${modules[@]}"
for entry in "${selected_outputs[@]}"; do
    input=${entry%%$'\t'*}
    output=${entry#*$'\t'}
    dest="$output_root/$output"
    provenance="// $provenance_prefix$input"
    if [[ -e $dest || -L $dest ]]; then
        if [[ ! -f $dest || -L $dest ]] || [[ $(head -n 1 -- "$dest") != "$provenance" ]]; then
            echo "Refusing to replace a file without matching provenance: $dest" >&2
            exit 2
        fi
    fi
    if $check; then
        cmp "$scratch/$output" "$dest"
    else
        mkdir -p "$output_root/${output%/*}"
        mv -f -- "$scratch/$output" "$dest"
    fi
done
