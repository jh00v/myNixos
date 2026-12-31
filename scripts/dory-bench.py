"""Run a short, seeded comparison on the active Dory profile."""

import json
import time
import urllib.request
from pathlib import Path

key = (Path.home() / ".local/share/dory/api-key").read_text().strip()


def ask(prompt, limit, **options):
    payload = {
        "model": "dory",
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": limit,
        "seed": 42,
        "temperature": 1.0,
        "top_p": 0.95,
        **options,
    }
    request = urllib.request.Request(
        "http://127.0.0.1:11436/v1/chat/completions",
        json.dumps(payload).encode(),
        {"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
    )
    start = time.monotonic()
    with urllib.request.urlopen(request, timeout=300) as response:
        data = json.load(response)
    elapsed = time.monotonic() - start
    timing = data["timings"]
    message = data["choices"][0]["message"]
    print(
        f"{elapsed:6.2f}s  {timing['predicted_n']:4} tokens  "
        f"{timing['predicted_per_second']:5.1f} tok/s",
        flush=True,
    )
    return message


print("Warmup and two generation samples")
ask("Write a detailed guide to sorting algorithms.", 64)
for i in range(2):
    ask(f"{i}\n" + "The red boat crossed the river. " * 150
        + "\nWrite a detailed story continuing this scene.", 128)

cases = [
    ("What is the value of sum(i*i for i in range(2,10,3)) in Python?", "93"),
    ("A two-digit number is 27 greater than its reversal. Its digits sum to 11. "
     "What is the number?", "74"),
    ("Given x = [1,2,3,4], what does Python print for print(x[::-2] + x[1::2])?",
     "[4, 2, 2, 4]"),
    ("A pipe fills a tank in 6 hours. A drain empties it in 9 hours. "
     "Both start with the tank one third full. How many hours until full?", "12"),
]
for question, expected in cases:
    answer = ask(question + " Return only the final value.", 2048)
    print(f"Expected {expected}, got {answer.get('content')!r}")

tool = {
    "type": "function",
    "function": {
        "name": "lookup",
        "description": "Look up ticket",
        "parameters": {
            "type": "object",
            "properties": {"id": {"type": "integer"}},
            "required": ["id"],
        },
    },
}
answer = ask("Use lookup to check ticket 713. Do not guess.", 512, tools=[tool])
print("Expected lookup(id=713), got", answer.get("tool_calls"))
