# Rows that are different

## `Owner: you`
Check first what is already there. Only what really stops the next row counts; a warning of a tool does not,
and neither does a phone that isn't connected: checks and pictures run without one, trying it out stays a manual check. Then
explain what is missing, one step per message, and how to see that it worked. How to set up a computer or a phone: `kits/<kit>/first-setup.md` of this plugin (next to the folder `guides/` this file lies in); a project that was taken over has none, its README says it. The owner says it is done → set it to
`done` and go straight on with the next row.

## Skeleton
First run the command for the skeleton (it stands in the build skill, where you came from) in the project folder (folder: `app`, `web` or `backend`; the ID and
the name as `docs/<kit>.md` or the kit's profile in the plugin says). It creates the part, git, the kit's checks, `docs/<kit>.md` and the commit block.
It has no behaviour, so no tests come first. After the check also the test build named under "Commands" in `docs/<kit>.md`: the check does not see whether the product can be built.

## "Protect: tests for F.."
The code is there and works. Write the tests from the rows of the spec, not from the code; they are green at once. See each one red by breaking its rule in the code for a moment, and put the code back exactly.
One stays red → it found a fault: take it out, log an `FB-NN`, change no code. Its rows leave `solid/known.txt`. Then go on with step 5; there is no picture to compare.
