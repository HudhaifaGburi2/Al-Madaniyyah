"""Import rules: how text is split into items and how styles mark kinds. See README.md."""
from __future__ import annotations

import tomllib
from dataclasses import dataclass, field
from pathlib import Path

SPLITS = ("frame", "paragraph", "token")
KINDS = ("letter", "syllable", "word", "ayah")
MADD_POLICIES = ("ask", "syllable", "word")


@dataclass(frozen=True)
class StyleRule:
    paragraph: str | None = None
    character: str | None = None
    split: str | None = None
    kind: str | None = None
    ignore: bool = False

    def matches(self, para_names: list[str], char_names: list[str]) -> bool:
        if self.paragraph is not None and self.paragraph not in para_names:
            return False
        if self.character is not None and self.character not in char_names:
            return False
        return True

    def describe(self) -> str:
        on = [f'paragraph style "{self.paragraph}"' if self.paragraph else None,
              f'character style "{self.character}"' if self.character else None]
        return " + ".join(x for x in on if x)


@dataclass
class Config:
    split: str = "frame"
    madd: str = "ask"
    arabic_fonts: tuple[str, ...] = ()
    rules: list[StyleRule] = field(default_factory=list)
    source: str | None = None

    def rule_for(self, para_names: list[str], char_names: list[str]) -> StyleRule | None:
        for r in self.rules:
            if r.matches(para_names, char_names):
                return r
        return None


class ConfigError(ValueError):
    pass


def load_config(path: Path | None, split_override: str | None = None) -> Config:
    cfg = Config()
    if path is not None:
        data = tomllib.loads(path.read_text(encoding="utf-8"))
        cfg.source = str(path)
        unknown = set(data) - {"split", "classify", "style"}
        if unknown:
            raise ConfigError(f"{path}: unknown settings {sorted(unknown)}")
        cfg.split = data.get("split", cfg.split)
        classify = data.get("classify", {})
        unknown = set(classify) - {"madd", "arabic_fonts"}
        if unknown:
            raise ConfigError(f"{path}: unknown [classify] settings {sorted(unknown)}")
        cfg.madd = classify.get("madd", cfg.madd)
        cfg.arabic_fonts = tuple(classify.get("arabic_fonts", ()))
        for i, r in enumerate(data.get("style", [])):
            unknown = set(r) - {"paragraph", "character", "split", "kind", "ignore"}
            if unknown:
                raise ConfigError(f"{path}: [[style]] number {i + 1} has unknown keys {sorted(unknown)}")
            rule = StyleRule(r.get("paragraph"), r.get("character"), r.get("split"), r.get("kind"), bool(r.get("ignore", False)))
            if rule.paragraph is None and rule.character is None:
                raise ConfigError(f"{path}: [[style]] number {i + 1} needs paragraph or character")
            if rule.split is not None and rule.split not in SPLITS:
                raise ConfigError(f"{path}: [[style]] number {i + 1}: split must be one of {SPLITS}")
            if rule.kind is not None and rule.kind not in KINDS:
                raise ConfigError(f"{path}: [[style]] number {i + 1}: kind must be one of {KINDS}")
            cfg.rules.append(rule)
    if split_override:
        cfg.split = split_override
    if cfg.split not in SPLITS:
        raise ConfigError(f"split must be one of {SPLITS}, got {cfg.split!r}")
    if cfg.madd not in MADD_POLICIES:
        raise ConfigError(f"[classify] madd must be one of {MADD_POLICIES}, got {cfg.madd!r}")
    return cfg
