# A copy outside this computer

The project is only on this computer: a broken disk takes everything with it. Offer a private copy on the internet **once**, in everyday words:
"Your project is saved only on this computer. Shall I put a private copy on GitHub? Nobody else can see it. It needs a free account there, which you create yourself."

1. **No, or later** → write the line into `PLAN.md` section 8: `Copy outside this computer: not wanted (<date>)`. Don't ask again.
2. **Yes** → `sh tool/secrets.sh --history` first. It finds something → stop, nothing is uploaded until the key is invalid and the owner has decided.
3. `gh auth status`: not there or not signed in → explain how, the owner does it themself. Never ask for a password or a token.
4. Show the name of the account, the name of the copy and the word **private**, and ask for a clear yes to exactly that. Then `gh repo create <name> --private --source . --push`, and read back with `gh repo view --json visibility,url` that it is private.
5. Write `Copy outside this computer: <address>` into `PLAN.md` section 8; it goes along with the next commit.

Once, after the copy is there: `ci.md` (next to this file), "Starting it".

From then on, "Save it" does not upload by itself: after a commit ask "Upload it to your private copy too?" the first time, and note the answer behind the address ("after every commit" or "only when asked").
