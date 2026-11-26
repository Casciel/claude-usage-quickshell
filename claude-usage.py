#!/usr/bin/env python3
"""Claude plan usage (5-hour session + weekly) as one line of JSON.

Reads the OAuth token Claude Code keeps in ~/.claude/.credentials.json and
asks the same endpoint Claude Code's `/usage` uses. The token is only sent
to api.anthropic.com. Claude Code refreshes the token itself whenever it
runs; this script never refreshes it, so after a long time without using
Claude Code it answers with the cached data marked "stale".

It ALWAYS prints JSON:
  {"plan": "pro", "session": {"pct": 12, "resets": "<ISO 8601>"},
   "weekly": {"pct": 49, "resets": "<ISO 8601>"}, "stale": false}
On failure it prints the last good response with "stale": true; with no
cache either, an object with "error". It has no loop: the QML Timer in
ClaudeUsage.qml decides the cadence.

Environment overrides:
  CLAUDE_CREDENTIALS   path to the credentials file
  CLAUDE_USAGE_CACHE   path to the cache file
"""

import json
import os
import sys
import urllib.request

CRED = os.environ.get("CLAUDE_CREDENTIALS",
                      os.path.expanduser("~/.claude/.credentials.json"))
CACHE = os.environ.get("CLAUDE_USAGE_CACHE",
                       os.path.expanduser("~/.cache/claude-usage-quickshell/usage.json"))
URL = "https://api.anthropic.com/api/oauth/usage"


def window(d):
    if not isinstance(d, dict) or d.get("utilization") is None:
        return None
    return {"pct": round(float(d["utilization"])), "resets": d.get("resets_at") or ""}


def fetch():
    with open(CRED) as f:
        oauth = json.load(f)["claudeAiOauth"]
    req = urllib.request.Request(URL, headers={
        "Authorization": "Bearer " + oauth["accessToken"],
        "anthropic-beta": "oauth-2025-04-20",
        "User-Agent": "claude-code/2.0",
        "Accept": "application/json",
    })
    with urllib.request.urlopen(req, timeout=10) as r:
        d = json.load(r)
    return {
        "plan": oauth.get("subscriptionType") or "",
        "session": window(d.get("five_hour")),
        "weekly": window(d.get("seven_day")),
        "stale": False,
    }


def main():
    try:
        out = fetch()
        os.makedirs(os.path.dirname(CACHE), exist_ok=True)
        with open(CACHE, "w") as f:
            json.dump(out, f)
    except Exception as e:
        try:
            with open(CACHE) as f:
                out = json.load(f)
            out["stale"] = True
        except Exception:
            out = {"error": str(e)[:120], "session": None, "weekly": None, "stale": True}
    sys.stdout.write(json.dumps(out) + "\n")


if __name__ == "__main__":
    main()
