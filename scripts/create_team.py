#!/usr/bin/env python3

import re
import sys
from pathlib import Path

if len(sys.argv) != 2:
    raise SystemExit(
        "Usage: python3 scripts/create_team.py team-NAME"
    )

team = sys.argv[1]

if not re.fullmatch(
    r"team-[a-z](?:[a-z0-9-]{0,29}[a-z0-9])?",
    team
):
    raise SystemExit("Invalid team name")

root = Path(__file__).resolve().parent.parent
short = team.removeprefix("team-")

environment = root / "platform" / "teams" / team
repository = Path.home() / "team-repositories" / f"{team}-apps"

app_files = [
    root / "platform" / "apps" / f"{team}{suffix}.yaml"
    for suffix in ["", "-project", "-workloads"]
]

if environment.exists() or repository.exists() or any(
    p.exists() for p in app_files
):
    raise SystemExit("Team already exists")

environment.mkdir(parents=True)
repository.mkdir(parents=True)

# Generate team security configuration
template = root / "platform" / "teams" / "team-alpha"

for file in template.glob("*.yaml"):
    content = file.read_text().replace("team-alpha", team)
    destination = environment / file.name
    destination.write_text(content)
    print("Created:", destination)

# Generate Argo CD applications and project
for suffix in ["", "-project", "-workloads"]:

    source = (
        root / "platform" / "apps"
        / f"team-alpha{suffix}.yaml"
    )

    destination = (
        root / "platform" / "apps"
        / f"{team}{suffix}.yaml"
    )

    content = source.read_text().replace("team-alpha", team)
    destination.write_text(content)

    print("Created:", destination)

# Generate initial WebApp
webapp = f"""apiVersion: platform.example.org/v1alpha1
kind: WebApp
metadata:
  name: {short}-web
  namespace: {team}
spec:
  replicas: 1
  image: busybox:1.37
  message: "Welcome to {team}"
"""

(repository / "webapp.yaml").write_text(webapp)

print()
print("Team configuration generated successfully")
print("Team:", team)
print("Local repository:", repository)
print(
    "Remote repository:",
    f"https://github.com/LorakV9/{team}-apps.git"
)
print()
print("Create and push the team repository before")
print("pushing the central platform configuration.")
