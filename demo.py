"""Print a fictional snapshot. Pipe to a local file for the menu app."""
import json
import time

now = time.time()
print(json.dumps([{
    "id": "demo", "mark": "Demo",
    "five": {"remaining": 64, "at": now, "reset": now + 10800},
    "week": {"remaining": 30, "at": now, "reset": now + 302400}
}], indent=2))
