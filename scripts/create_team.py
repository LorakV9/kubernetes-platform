#!/usr/bin/env python3

import sys
import re
from pathlib import Path

if len(sys.argv) != 2:
    raise SystemExit(
        "Usage: python3 scripts/create_team.py team-NAME"
    )

team = sys.argv[1]

if not re.fullmatch(r"team-[a-z][a-z0-9-]{0,30}", team):
    raise SystemExit("Invalid team name")

root = Path(__file__).resolve().parent.parent

source = root / "platform/teams/team-alpha"
target = root / "platform/teams" / team
workloads = root / "teams" / team

apps = [
    (
        root / "platform/apps/team-alpha.yaml",
        root / f"platform/apps/{team}.yaml"
    ),
    (
        root / "platform/apps/team-alpha-project.yaml",
        root / f"platform/apps/{team}-project.yaml"
    ),
    (
        root / "platform/apps/team-alpha-workloads.yaml",
        root / f"platform/apps/{team}-workloads.yaml"
    )
]

if target.exists() or workloads.exists() or any(
    dst.exists() for _, dst in apps
):
    raise SystemExit("Team already exists")

target.mkdir(parents=True)
workloads.mkdir(parents=True)

for file in sorted(source.glob("*.yaml")):
    output = target / file.name
    output.write_text(
        file.read_text().replace("team-alpha", team)
    )
    print("Created:", output.relative_to(root))

for src, dst in apps:
    dst.write_text(
        src.read_text().replace("team-alpha", team)
    )
    print("Created:", dst.relative_to(root))

short_name = team.removeprefix("team-")

webapp = f"""apiVersion: platform.example.org/v1alpha1
kind: WebApp
metadata:
  name: {short_name}-web
  namespace: {team}
spec:
  replicas: 1
  image: busybox:1.37
  message: "Welcome to {team}"
"""

(workloads / "webapp.yaml").write_text(webapp)

print("Created:", (workloads / "webapp.yaml").relative_to(root))
print()
print("Team configuration generated:", team)
print("Review files, commit and push to deploy.")
