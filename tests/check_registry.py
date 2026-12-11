"""Check that SOMA discovers the installed Bandit target."""
from soma_retargeter.robotics.robot_registry import (
    list_available_targets,
    register_robots_path,
)

register_robots_path("assets/robotics")
targets = list_available_targets()
print("Available robot targets:", targets)
if "bandit" not in targets:
    raise SystemExit("FAIL: bandit not discovered under assets/robotics")
print("PASS: bandit discovered by SOMA")
