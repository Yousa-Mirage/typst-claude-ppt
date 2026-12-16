# Compile with the bundled Anthropic fonts, so they need not be installed system-wide.
typst-args := "--root . --font-path fonts"
# A dev namespace that links @local/typst-claude-ppt to this checkout.
package-path := justfile_directory() / ".packages"
opener := if os() == "macos" { "open" } else { "xdg-open" }

# Default: List all available recipes.
default:
    @just --list

# Compile the showcase PDF.
build:
    typst compile {{ typst-args }} examples/showcase.typ

# Compile the showcase PDF and open it.
demo: build
    {{ opener }} examples/showcase.pdf

# Recompile the showcase PDF on every change.
watch:
    typst watch {{ typst-args }} examples/showcase.typ

# Render the Quarto example against this checkout instead of the installed package.
quarto: link
    TYPST_PACKAGE_PATH={{ quote(package-path) }} quarto render examples/quarto.qmd

# Regenerate the README screenshots from the showcase.
docs:
    #!/usr/bin/env bash
    set -euo pipefail
    for shot in cover:1 cards-callout:4 table-equation:7 code:11; do
      typst compile {{ typst-args }} --ppi 174.2 --pages "${shot#*:}" examples/showcase.typ "docs/${shot%%:*}.png"
    done

# Rebuild every example PDF and screenshot.
all: build quarto docs

alias fmt := format

# The other Quarto partials hold Pandoc template syntax, which typstyle cannot parse.
# Format the Typst sources with typstyle.
format:
    typstyle --inplace --line-width 120 src template examples _extensions/claude-ppt/typst-template.typ

# Install the current package into the @local namespace.
install:
    typship install local

# Link this checkout into the dev package namespace used by `just quarto`.
[private]
link:
    mkdir -p .packages/local/typst-claude-ppt
    ln -sfn ../../.. .packages/local/typst-claude-ppt/0.1.0

# Remove generated intermediates.
clean:
    rm -rf src/*.pdf examples/quarto.typ examples/quarto_files .packages/local/typst-claude-ppt/0.1.0
