# Comparing the product with its approved drawing

`sh tool/look.sh s01 …` writes one picture per state to `build/look/`: approved design, product, difference (black = the same), and says how far the worst small square of each is off.

1. Under each one marked **"OPEN"** stands in words what differs ("Save": 6 lower): correct it by these words, without opening the picture. What they don't explain is on **one** small picture, `build/look/spots.png` (design | product): open that.
2. Nothing is said although it is "OPEN", or "most of the page differs" → open the picture itself.
3. Fix all you found in one go and run it again: this time only what is "OPEN" and not "(unchanged)" counts; only parts that a later row brings may be missing.
4. At the end **one real look**, however good the words are: the normal state of each screen, several in one message, from top to bottom: order, colours, sizes, spacing, borders and lines, texts.

Everything bright in the difference needs its reason: letters a pixel apart are normal, a missing line or edge is not (the tool names lost lines itself; often a child is painted over the border).
States that are not "OPEN" differ only in soft letter edges. A picture whose example data differ on purpose stays "OPEN": that is fine, say so in your report.
Say in your report which pictures you opened and what still differs.
