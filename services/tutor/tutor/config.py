"""Settings, all from the environment. Keys live in the host's secret store only."""

from __future__ import annotations

import os
from dataclasses import dataclass, field


@dataclass(frozen=True)
class Config:
    openrouter_key: str = field(default="", repr=False)
    model: str = "anthropic/claude-haiku-5.5"
    model_seconds: float = 4.0
    elevenlabs_key: str = field(default="", repr=False)
    agent_id: str = ""
    # What ElevenLabs sends us to prove it is our agent calling.
    agent_secret: str = field(default="", repr=False)
    # What a tester types to open a live session. Live is off while it is empty.
    tester_code: str = field(default="", repr=False)
    daily_calls: int = 2000

    @property
    def live(self) -> bool:
        return all((self.elevenlabs_key, self.agent_id, self.agent_secret, self.tester_code))


def load() -> Config:
    e = os.environ.get
    return Config(
        openrouter_key=e("OPENROUTER_API_KEY", ""),
        model=e("TUTOR_MODEL", Config.model),
        elevenlabs_key=e("ELEVENLABS_API_KEY", ""),
        agent_id=e("ELEVENLABS_AGENT_ID", ""),
        agent_secret=e("TUTOR_AGENT_SECRET", ""),
        tester_code=e("TUTOR_TESTER_CODE", ""),
        daily_calls=int(e("TUTOR_DAILY_CALLS", str(Config.daily_calls))),
    )
