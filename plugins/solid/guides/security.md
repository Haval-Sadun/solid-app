# The security look before going online

For the `solid:reviewer` agent with the target `security`. When: before the product goes online for the first time, and before every upload that holds a row or a repair with "(risky)" in its name. Projects taken over with `/solid:adopt` too: `sh tool/upload.sh solid` refuses without it.

**Only against the copy on this computer**: start it as `docs/<kit>.md` says, on `localhost`, with data you made up; remember its process number and stop exactly that one at the end. It can't be stopped → the number stands in the report. Never send a request to the real address, a provider or anybody else's server, not even a harmless one.
Look at the whole product, not at one change: `SPEC.md` (who may do what, which data), `PLAN.md` (calls, decisions), then the code.

Go through the points that fit this product; a website without a form or a server needs only 5, 6 and 9. **Try** what can be tried, read the rest.
1. **Somebody else's data:** logged in as one person, ask for another one's by changing the number or name in the address, in the call and in the form. Also lists, files, exports.
2. **Rights on the server:** make each call that needs a right without a login, and with one that lacks the right, straight to the server, not through the page. A button that is only hidden protects nothing. Can somebody set a field that is not theirs (a role, a price, an owner)?
3. **Input that runs as code:** put `<b onclick=alert(1)>x</b>` and `' OR '1'='1` into every field: shown as text, everywhere it appears, in the office page and in emails too? Search the code for input put into a database call, a command, a file path or an address the server opens.
4. **Logins and limits:** many wrong passwords, many calls that send an email or cost money → refused at some point? A login ends after logging out and after a new password. The answer to a wrong name and a wrong password is the same.
5. **Secrets:** `sh tool/secrets.sh --history`; what a browser or an app gets to see (its files, its settings) holds no key that only the server may know.
6. **Packages with known holes:** the tool of the technology (`npm audit --omit=dev`, `dotnet list package --vulnerable --include-transitive`, `pip-audit`, `flutter pub outdated`), if it is there. Only what goes into the product counts.
7. **Personal data:** in logs, in addresses, in error reports, sent to others than the spec names, kept longer than it says?
8. **What is open that shouldn't be:** the office page, pages for developers, `DEBUG`, lists of files, test logins. An error page names no path, version or line of code.
9. **Backup:** there is one (a website: git), and somebody has restored it once.

Report, at most one page, instead of the usual one:
```
PASS | FAIL — security
<number> <point>: tried | read | NOT CHECKED (why) — <what came out, with file:line or the request and its answer>
BLOCKERS: <somebody can see, change or delete what is not theirs, run code, or get a secret>
SMALLER: <what is weaker than it should be, and what it would cost>
```
FAIL if there is a BLOCKER: the product doesn't go online. A point you could not look at is never "fine". Nothing in the report shows a real key, password or person.

**Whoever leads** shows the owner the result in everyday words and always says: this is a careful look, no professional security test. Money, health data or many people's data → recommend one before the start. A BLOCKER → `/solid:fix`, then the look at this point again. Something SMALLER stays only if the owner accepts it: a `D..` row with the reason. A PASS goes into section 9 of `PLAN.md` as `Security look: PASS <short number of the commit it looked at>, <date>`; `tool/upload.sh` reads that line.
