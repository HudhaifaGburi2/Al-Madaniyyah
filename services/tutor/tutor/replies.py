"""From a meaning to the next lines. Plain rules, no model.

Both functions return a list of (line id, letter id). The family session keeps no state
of its own: what the tutor already said is the state.
"""

from __future__ import annotations

Said = tuple[str, str | None]

MAX_TUTOR_TURNS = 30


def in_lesson(meaning: str, letter: str) -> list[Said]:
    """A child asks something during a lesson about one letter."""
    return {
        "again": [("this_is", letter)],
        "which_letter": [("this_is", letter)],
        "how_many": [("how_many", None)],
        "help": [("grown_up", None)],
        "yes": [("repeat", None)],
        "no": [("repeat", None)],
        "stop": [("fam_bye", None)],
        "unclear": [("not_heard", None)],
    }.get(meaning, [("only_qaida", None)])


def in_family(history: list[list[Said]], meaning: str, letters: list[str]) -> list[Said]:
    """The tutor's next turn. `history` is its own earlier turns, oldest first."""
    if not history:
        return [("fam_hello", None)]
    if meaning == "help":
        return [("grown_up", None), ("fam_bye", None)]
    if meaning == "stop" or len(history) >= MAX_TUTOR_TURNS:
        return [("fam_bye", None)]

    asked = next((turn[-1] for turn in reversed(history) if turn), ("fam_hello", None))
    line, letter = asked
    if line in ("fam_bye", "fam_later"):
        return [("fam_bye", None)]

    if meaning == "again":
        return [asked]
    if meaning == "unclear":
        return [("not_heard", None), asked]
    if meaning == "how_many":
        return [("how_many", None), asked]
    if meaning == "which_letter" and letter:
        return [("this_is", letter), asked]
    if meaning not in ("yes", "no"):
        return [("only_qaida", None), asked]

    if line in ("fam_hello", "fam_call"):
        if meaning == "yes":
            return [("fam_welcome", None), ("fam_read", letters[0])]
        return [("fam_call", None)] if line == "fam_hello" else [("fam_later", None)]

    done = [x for turn in history for x in turn]
    if line == "fam_read" and meaning == "no":
        return [("fam_again", letter)]
    if line in ("fam_read", "fam_again"):
        # Correct, or tried twice: go on either way. The app brings a hard letter back.
        kind = [("fam_well_done", None)]
        left = [x for x in letters if ("fam_read", x) not in done]
        return kind + [("fam_read", left[0]) if left else ("fam_draw", letters[-1])]
    if meaning == "no":
        return [("fam_wait", None)]
    return [("fam_bye", None)]
