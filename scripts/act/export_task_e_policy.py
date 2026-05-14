"""Export a Task E ACT checkpoint to the demo submission path."""

from __future__ import annotations

import argparse
import os
import shutil
import sys

import torch


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--checkpoint",
        required=True,
        help="Path to a checkpoint produced by train_task_e.py.",
    )
    parser.add_argument(
        "--output",
        default=os.path.join("demo", "policy_act.pt"),
        help="Destination checkpoint used by demo/solution.py.",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    ckpt = torch.load(args.checkpoint, map_location="cpu")
    missing = {"norm_stats", "agent", "ema_agent"} - set(ckpt)
    if missing:
        print(f"[ERROR] Invalid ACT checkpoint, missing keys: {sorted(missing)}", file=sys.stderr)
        return 2

    os.makedirs(os.path.dirname(os.path.abspath(args.output)), exist_ok=True)
    shutil.copy2(args.checkpoint, args.output)
    size_mb = os.path.getsize(args.output) / (1024 * 1024)
    print(f"[INFO] Exported {args.checkpoint} -> {args.output} ({size_mb:.1f} MiB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
