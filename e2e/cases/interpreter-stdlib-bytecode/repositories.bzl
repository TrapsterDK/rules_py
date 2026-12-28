"""Interpreter repositories that hold the bytecode of their standard library."""

load("@rules_py//py/private/interpreter:repository.bzl", "python_interpreter")

# Python 3.10 is the newest version whose bytecode depends on the hash seed.
_VERSION = "3.10.21"
_URL = "https://github.com/astral-sh/python-build-standalone/releases/download/20260814/cpython-{}+20260814-{}-install_only_stripped.tar.gz"

_SHA256 = {
    "aarch64-apple-darwin": "caac2a0459052a3f62857fe29809a8fc4a9da87ca5ac860120c7ce710fc43842",
    "aarch64-unknown-linux-gnu": "686077ed8d668e3446f03f202bc3c99955d350a0db0ace5f8ce45f1b451b54b7",
    "x86_64-apple-darwin": "735ec45b5315c1255d425582b63a7819d660783ba0f5402793998908d70a7893",
    "x86_64-pc-windows-msvc": "35645afc6bac0a8b74f16d36df1a98e36afa71eb8ba64acb7944b3135bcba1c4",
    "x86_64-unknown-linux-gnu": "807bb6746dd8b7a347fe833ee1cc2543457e5c2c98059dc454600468ee7cae7b",
}

def _stdlib_bytecode_impl(module_ctx):
    for name, platform in {
        "stdlib_bytecode_linux": "x86_64-unknown-linux-gnu",
        "stdlib_bytecode_windows": "x86_64-pc-windows-msvc",
    }.items():
        python_interpreter(
            name = name,
            abi_flags = "",
            bytecode_compilers = {
                triple: [_URL.format(_VERSION, triple), sha256]
                for triple, sha256 in _SHA256.items()
            },
            platform = platform,
            python_version = _VERSION,
            sha256 = _SHA256[platform],
            strip_prefix = "python",
            url = _URL.format(_VERSION, platform),
        )
    return module_ctx.extension_metadata(reproducible = True)

stdlib_bytecode = module_extension(implementation = _stdlib_bytecode_impl)
