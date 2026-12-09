# Ligature

ER and UML class diagrams for school, with the SQL they make. Free software (GPL-3.0-or-later)
for Linux and Windows. Since 0.23 the app is written in Rust in
[suite-rs](https://github.com/Quezka/suite-rs) (`crates/ligature`); this repository holds its packaging and
releases, and the Python version (frozen at 0.22) in `ligature/`.

- **ER diagrams** in Chen or crow's foot notation, switchable at any time.
- **SQL** from your ER diagram: the logical schema and `CREATE TABLE` statements for MySQL,
  PostgreSQL, SQLite or standard SQL.
- **UML class diagrams** with visibility, static and abstract members, interfaces,
  inheritance, aggregation and composition.
- **Editable pictures**: exported PNG and SVG files carry the diagram inside them. Paste one
  into your notes (e.g. in [Quire](https://github.com/Quezka/quire)) and open it in Ligature
  again to change it.

## Install

Download the latest release from the [releases page](https://github.com/Quezka/ligature/releases):
the `.deb` for Debian/Ubuntu (`sudo apt install ./ligature_*_amd64.deb`), or the setup `.exe`
for Windows.

## Run from source

Ligature is written in Rust. The code lives in [suite-rs](https://github.com/Quezka/suite-rs) (`crates/ligature`), with the
rest of the suite; this repository holds the release builds, which CI makes from the suite-rs commit in
`suite-rs.ref`, and the frozen Python version in `ligature/`, kept only as the reference for file compatibility.

```sh
git clone https://github.com/Quezka/suite-rs && cd suite-rs
cargo run --release -p ligature -- --demo
cargo test -p ligature
```

Releases (Linux `.deb`, Windows setup) are on the [releases page](https://github.com/Quezka/ligature/releases), or
install and update Ligature with Quay.

## Architecture

Clean Architecture, enforced by `tests/test_architecture.py`:

- `ligature/domain`: the diagram model and the ER → tables → SQL rules. No Qt, no I/O.
- `ligature/application`: the editor use case (every edit, undo/redo, saving), ports, and the
  read-only records and inputs the UI exchanges with it.
- `ligature/infrastructure`: the file format (JSON, and pictures with the diagram inside).
- `ligature/presentation`: the Qt interface. Wired together in `ligature/bootstrap.py`.

### File format

A `.ligature` file is JSON (`"format": "ligature", "version": 1`). PNG exports store the same
JSON compressed in a `zTXt` chunk with the keyword `ligature`; SVG exports store it base64
encoded in `<metadata id="ligature-diagram">`.
