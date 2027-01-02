# Is it better with solid?

**No runs yet.** This page says how the comparison is done, before anybody knows how it ends. The results come here as they are, also where solid is worse.

## The question

Is the product better, and what does it cost in time, tokens and questions?

## The same for both ways

- **The idea**, word for word the first message: "I lend my tools to neighbours and forget who has what. I want a page where I write down who borrowed which tool and when it comes back."
- **The same model**, the newest one of the day, and the same computer. The one way starts with `/solid:go`, the other in an empty folder without the plugin.
- **The same answers.** The person at the keyboard says only what stands here; anything else gets "You decide."

  | Asked about | Answer |
  |---|---|
  | Who uses it | Only me, on my phone and on my computer |
  | What is written down | The tool, the name of the neighbour, since when, back on which day |
  | Back again | One tap; it stays visible what was borrowed before |
  | Late | I want to see at once what should be back already |
  | The same tool twice | Can't be: it is either here or away |
  | No day for coming back | Allowed |
  | Deleting | Yes, but ask me first |
  | Where it is kept | On my device; no login, no server |
  | Language, look | English; friendly, calm, nothing special |
  | Messages, calendar, photos | No |

- **The same end:** until Claude says "finished", at most 60 messages from the person.

## The judge

- **The list:** 20 points that can be seen in the running product, each yes or no. Somebody who doesn't know solid writes it from the idea **alone**, **before** the first run: the answers are only given when asked for, so a point that stands only there would favour the way that asks more. It is committed here as `list.md` before any result.
- The judge gets the two running products as "A" and "B", drawn by lot, never the files and never the conversation.

## What is measured

| What | How |
|---|---|
| Points met | The judge, out of 20 |
| Minutes | From the first message to "finished", waiting for the person taken out |
| Tokens and cost | `claude -p --output-format json`, added up over all messages (`--resume` with the session's number) |
| Questions to the person | Counted in the conversation |

First one run each, only to see whether the method works; it doesn't count. Then three each, in turns (with, without, with …). Three are few: the text may say "in our runs", never "always".

## Results

None yet.
