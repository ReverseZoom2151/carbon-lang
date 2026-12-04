"""Inventory a C++ namespace and link Carbon clients for simple APIs."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import hashlib
import json
import re
import shlex
import subprocess
import tempfile
from collections import Counter
from collections.abc import Iterator
from pathlib import Path
from typing import Any, TypedDict


class Declaration(TypedDict):
    name: str
    kind: str
    signature: str
    parameters: list[str]
    symbol: str | None
    line: int
    column: int | None
    lifetime: str


def compilation_flags(database: Path, source: Path) -> tuple[Path, list[str]]:
    rows = json.loads(database.read_text())
    matches = [
        row
        for row in rows
        if (Path(row["directory"]) / row["file"]).resolve() == source
    ]
    if len(matches) != 1:
        raise ValueError(
            f"Expected one command for {source}, found {len(matches)}"
        )
    row = matches[0]
    cwd = Path(row["directory"]).resolve()
    argv = row.get("arguments") or shlex.split(row["command"])
    args = iter(argv[1:])
    flags = []
    include_options = (
        "-isystem",
        "-iquote",
        "-idirafter",
        "-imacros",
        "-include",
        "-I",
        "-D",
        "-U",
    )
    for arg in args:
        if arg in {"-o", "-MF", "-MT", "-MQ", "-MJ", "--serialize-diagnostics"}:
            next(args)
        elif (
            arg in {"-c", "-MD", "-MMD", "-MP"}
            or arg.startswith(("-MF", "-MT", "-MQ", "-MJ"))
            or ("output" in row and arg == "-o" + row["output"])
        ):
            continue
        elif not arg.startswith("-") and (cwd / arg).resolve() == source:
            continue
        elif arg in include_options:
            flags.extend([arg, next(args)])
        elif (
            arg.startswith((*include_options, "-std=", "-stdlib="))
            or re.fullmatch(
                r"-W[\w=+.-]+|-O[0-3sgz]|-g(?:[0-3]|gdb[0-3]?)?", arg
            )
            or arg
            in {
                "-fexceptions",
                "-fno-exceptions",
                "-frtti",
                "-fno-rtti",
                "-fPIC",
                "-fpic",
                "-fPIE",
                "-fpie",
                "-pthread",
                "-pedantic",
                "-pedantic-errors",
                "-pipe",
            }
        ):
            flags.append(arg)
        else:
            raise ValueError(f"Unsupported native C++ compiler option: {arg!r}")
    return cwd, flags


def ast_declarations(
    node: dict[str, Any],
    namespace: str,
    header: Path,
    cwd: Path,
    scope: tuple[str, ...] = (),
) -> Iterator[Declaration]:
    """Yield public functions from the selected header and namespace."""
    kind = node.get("kind")
    name = node.get("name", "")
    if node.get("isImplicit"):
        return
    if kind == "NamespaceDecl":
        if not name or (not scope and name != namespace):
            return
        scope = (*scope, name)
    elif kind in {"TranslationUnitDecl", "LinkageSpecDecl", "ExportDecl"}:
        pass
    elif not scope:
        return
    elif kind == "CXXRecordDecl":
        if not name or not node.get("completeDefinition"):
            return
        scope = (*scope, name)
    elif kind in {
        "FunctionDecl",
        "CXXMethodDecl",
        "CXXConstructorDecl",
        "CXXDestructorDecl",
        "CXXConversionDecl",
        "FunctionTemplateDecl",
    }:
        # A macro declares its API at the invocation in the including header.
        location = node.get("loc", {})
        location = location.get("expansionLoc", location)
        if (
            not location.get("file")
            or (cwd / location["file"]).resolve() != header
        ):
            return
        # An out-of-line method definition is already represented by its
        # declaration in the class, where its access and scope are available.
        if node.get("parentDeclContextId"):
            return
        decl = node
        if kind == "FunctionTemplateDecl":
            decl = next(
                (
                    child
                    for child in node.get("inner", [])
                    if child["kind"] in {"FunctionDecl", "CXXMethodDecl"}
                ),
                node,
            )
        params = [
            p["type"]["qualType"]
            for p in decl.get("inner", [])
            if p["kind"] == "ParmVarDecl"
        ]
        yield {
            "name": "::".join([*scope, name]),
            "kind": kind,
            "signature": decl.get("type", {}).get("qualType", ""),
            "parameters": params,
            "symbol": decl.get("mangledName"),
            "line": location["line"],
            "column": location.get("col"),
            "lifetime": "unknown"
            if any(c in decl.get("type", {}).get("qualType", "") for c in "*&")
            else "no explicit pointer or reference",
        }
        return
    else:
        return
    public = node.get("tagUsed") != "class"
    for child in node.get("inner", []):
        if child["kind"] == "AccessSpecDecl":
            public = child["access"] == "public"
        elif public:
            yield from ast_declarations(child, namespace, header, cwd, scope)


def inventory(
    clang: str | Path,
    flags: list[str],
    cwd: Path,
    header: Path,
    namespace: str,
    work: Path,
) -> list[Declaration]:
    include = f"#include {json.dumps(str(header))}\n"
    translation_unit = work / "public_header.cpp"
    translation_unit.write_text(include)
    result = subprocess.run(
        [
            clang,
            *flags,
            "-fsyntax-only",
            "-Xclang",
            "-ast-dump=json",
            translation_unit,
        ],
        cwd=cwd,
        text=True,
        capture_output=True,
    )
    if result.returncode:
        raise ValueError(result.stderr)
    # Clang omits repeated file and line values across consecutive locations
    # in the JSON stream, including range endpoints and macro spelling sites.
    # Restore them in emission order before selecting declarations by scope.
    last_file = last_line = None

    def restore_location(obj: dict[str, Any]) -> dict[str, Any]:
        nonlocal last_file, last_line
        if "offset" in obj and "tokLen" in obj:
            last_file = obj.setdefault("file", last_file)
            last_line = obj.setdefault("line", last_line)
        return obj

    tree = json.loads(result.stdout, object_hook=restore_location)
    declarations = {}
    for item in ast_declarations(tree, namespace, header, cwd):
        declarations.setdefault((item["name"], item["signature"]), item)
    if not declarations:
        raise ValueError(f"No public declarations for {namespace} in {header}")
    return sorted(
        declarations.values(), key=lambda item: (item["line"], item["name"])
    )


SCALAR = re.compile(
    r"(?:(?:const|volatile) )*(?:void|bool|char|signed char|unsigned char|"
    r"(?:(?:signed|unsigned) )?(?:short|int|long|long long)(?: int)?|unsigned|"
    r"float|double|(?:std::)?(?:size_t|ptrdiff_t|u?int(?:8|16|32|64)_t))"
    r"(?:\s*\*\s*(?:const|volatile)?)*"
)


def undefined_symbols(obj: Path) -> set[str]:
    symbols = subprocess.check_output(["nm", "-u", obj], text=True)
    return {line.split()[-1] for line in symbols.splitlines() if line.strip()}


def probe(
    carbon: Path,
    flags: list[str],
    cwd: Path,
    header: Path,
    libraries: list[Path],
    item: Declaration,
    work: Path,
) -> dict[str, str]:
    if item["kind"] != "FunctionDecl":
        return {
            "status": "unassessed",
            "reason": "requires a member or template client",
        }
    params = item["parameters"]
    signature = item["signature"]
    result_type = signature.split("(", 1)[0].strip()
    if (
        not item["symbol"]
        or "..." in signature
        or not all(SCALAR.fullmatch(t) for t in [result_type, *params])
    ):
        return {
            "status": "unassessed",
            "reason": "outside scalar and primitive-pointer coverage",
        }
    alias_header = work / "probe_types.h"
    aliases = [f"using P{i} = {t};" for i, t in enumerate(params)]
    if result_type != "void":
        aliases.append(f"using Result = {result_type};")
    alias_header.write_text(
        f"#include {json.dumps(str(header))}\nnamespace migration_probe {{\n"
        + "\n".join(aliases)
        + "\n}\n"
    )
    arguments = ", ".join(
        f"x{i}: Cpp.migration_probe.P{i}" for i in range(len(params))
    )
    values = ", ".join(f"x{i}" for i in range(len(params)))
    call = "Cpp." + item["name"].replace("::", ".") + f"({values})"
    returns = " -> Cpp.migration_probe.Result" if result_type != "void" else ""
    statement = ("return " if returns else "") + call + ";"
    client = work / "client.carbon"
    client.write_text(
        'import Cpp library "probe_types.h";\n'
        + f"fn Probe({arguments}){returns} {{ {statement} }}\n"
        + "fn Run() -> i32 { return 0; }\n"
    )
    obj = work / "client.o"
    for stage, args in [
        (
            "compile",
            [
                carbon,
                "compile",
                "--optimize=none",
                f"--output={obj}",
                client,
                "--",
                *flags,
                f"-I{work}",
            ],
        ),
        (
            "link",
            [
                carbon,
                "link",
                f"--output={work}/client",
                obj,
                "--",
                "-Wl,--no-gc-sections",
                *libraries,
            ],
        ),
    ]:
        p = subprocess.run(args, cwd=cwd, text=True, capture_output=True)
        if p.returncode:
            diagnostic = [
                line.strip()
                for line in p.stderr.splitlines()
                if "error:" in line
            ]
            return {
                "status": stage + "_failed",
                "diagnostic": (
                    diagnostic or p.stderr.splitlines() or ["unknown error"]
                )[0].replace(str(work), "<probe>"),
            }
        if stage == "compile":
            if item["symbol"] not in undefined_symbols(obj):
                return {
                    "status": "unassessed",
                    "reason": "no external reference to the selected overload",
                }
    return {"status": "linked"}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    for option in ("carbon", "database", "source", "header", "output"):
        parser.add_argument("--" + option, type=Path, required=True)
    parser.add_argument(
        "--namespace", required=True, help="Top-level C++ namespace"
    )
    parser.add_argument("--library", type=Path, action="append", default=[])
    parser.add_argument(
        "--reference-object",
        type=Path,
        action="append",
        default=[],
        help="Existing caller object to compare with the generated probes",
    )
    args = parser.parse_args()
    if not re.fullmatch(r"[a-zA-Z_]\w*", args.namespace):
        parser.error("--namespace requires a single top-level namespace")
    carbon = args.carbon.absolute()
    header = args.header.resolve()
    cwd, flags = compilation_flags(args.database, args.source.resolve())
    clang = carbon.parent.parent / "lib/carbon/llvm/bin/clang++"
    libs = [path.resolve() for path in args.library]
    with tempfile.TemporaryDirectory(prefix="carbon-migration-") as directory:
        work = Path(directory)
        entries = []
        for item in inventory(clang, flags, cwd, header, args.namespace, work):
            outcome = probe(carbon, flags, cwd, header, libs, item, work)
            entries.append({**item, **outcome})
    references = []
    for obj in args.reference_object:
        symbols = undefined_symbols(obj)
        references.append(
            {
                "object": obj.name,
                "header_symbols": [
                    item["symbol"]
                    for item in entries
                    if item["symbol"] in symbols
                ],
            }
        )
    report = {
        "header": header.name,
        "header_sha256": hashlib.sha256(header.read_bytes()).hexdigest(),
        "namespace": args.namespace,
        "translation_unit": args.source.name,
        "libraries": [p.name for p in libs],
        "counts": dict(sorted(Counter(i["status"] for i in entries).items())),
        "reference_objects": references,
        "declarations": entries,
    }
    args.output.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report["counts"]))


if __name__ == "__main__":
    main()
