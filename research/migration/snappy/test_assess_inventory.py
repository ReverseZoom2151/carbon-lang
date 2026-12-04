"""Test header ownership and public declarations in the Clang inventory."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import os
import tempfile
import unittest
from pathlib import Path

from assess import inventory


class InventoryTest(unittest.TestCase):
    def test_header_locations_and_lexical_scopes(self) -> None:
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            work = root / "ast"
            work.mkdir()
            header = root / "target.h"
            (root / "extras.inc").write_text(
                "#define DECLARE(name) int name(int);\n"
                "int external_first(int);\n"
                "int external_second(int);\n"
                "int external_third(int);\n"
            )
            header.write_text(
                "namespace selected {\n"
                "int first(int);\n"
                '#include "extras.inc"\n'
                "DECLARE(from_macro)\n"
                'extern "C" { int selected_c_call(int); }\n'
                "struct Box {\n"
                "  int visible(int);\n"
                " private: int hidden(int);\n"
                "};\n"
                "inline int Box::hidden(int x) { return x; }\n"
                "namespace nested { int inner(int); }\n"
                "int after(int);\n"
                "}\n"
                "namespace other { namespace selected { int decoy(int); } }\n"
            )
            items = inventory(
                os.environ.get("CLANGXX", "clang++"),
                ["-std=c++17"],
                root,
                header,
                "selected",
                work,
            )
            self.assertEqual(
                {i["name"]: (i["line"], i["column"]) for i in items},
                {
                    "selected::first": (2, 5),
                    "selected::from_macro": (4, 1),
                    "selected::selected_c_call": (5, 18),
                    "selected::Box::visible": (7, 7),
                    "selected::nested::inner": (11, 24),
                    "selected::after": (12, 5),
                },
            )
            c_function = next(
                i for i in items if i["name"] == "selected::selected_c_call"
            )
            self.assertEqual(c_function["symbol"], "selected_c_call")


if __name__ == "__main__":
    unittest.main()
