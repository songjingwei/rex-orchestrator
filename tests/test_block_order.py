#!/usr/bin/env python3
"""Mirror of orchestrator.layout assign_block_ids / expected order (no Rex required)."""

from __future__ import annotations

WORKER_LABELS = ["W1", "W2", "W3", "W4"]
WORKER_COUNT = 4


def expected_block_labels() -> list[str]:
    return ["lead", *WORKER_LABELS[:WORKER_COUNT]]


def assign_block_ids(block_ids: list[str]) -> tuple[str, dict[str, str]]:
    n = min(WORKER_COUNT, len(WORKER_LABELS))
    workers = {WORKER_LABELS[i]: block_ids[i + 1] for i in range(n)}
    return block_ids[0], workers


def main() -> None:
    order = expected_block_labels()
    assert order == ["lead", "W1", "W2", "W3", "W4"], order

    fake = [f"block:{i:032x}" for i in range(1, 6)]
    lead, workers = assign_block_ids(fake)
    assert lead == fake[0]
    assert workers == {
        "W1": fake[1],
        "W2": fake[2],
        "W3": fake[3],
        "W4": fake[4],
    }
    print("block_order: ok")


if __name__ == "__main__":
    main()
