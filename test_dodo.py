from pathlib import Path

from dodo import generate_flat_index
from dodo import path_sort_key


def test_index_files_sort_longest_stem_first(tmp_path: Path) -> None:
    stems = ["Transfeminine Gymder Fluid", "Transfeminine Gymder Fluid Zero", "Horchata"]
    paths: list[Path] = []
    for stem in stems:
        path = tmp_path / f"{stem}.typ"
        path.touch()
        paths.append(path)

    expected_order = [
        tmp_path / "Horchata.typ",
        tmp_path / "Transfeminine Gymder Fluid.typ",
        tmp_path / "Transfeminine Gymder Fluid Zero.typ",
    ]

    assert sorted(paths, key=path_sort_key) == expected_order


def test_generated_index_is_also_sorted(tmp_path: Path) -> None:
    (tmp_path / "a.typ").touch()
    (tmp_path / "a b.typ").touch()
    (tmp_path / "b.tar.typ").touch()

    assert list(generate_flat_index(tmp_path)) == ["a.typ", "a b.typ", "b.tar.typ"]
