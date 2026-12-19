# de_de: German language module for adv3

This module lets you write TADS 3 adv3 games in German. The player is addressed with "du", in the present tense. It was written from scratch on top of the English module (en_us) of adv3 3.1.3, because G-TADS (Michael Baltes's German adv3) is no longer available.

## Using it

Compile with `-D LANGUAGE=de_de` and add `de_de` to the include path. The game includes `de_de.h` instead of `en_us.h`:

```
t3make -a -FL tads3/lib -FI tads3/include -I tads3/lib/adv3 -I tads3/lib/adv3/de_de \
  -D LANGUAGE=de_de -D MESSAGESTYLE=neu -o game.t3 -lib system -lib adv3/adv3 game.t
```

[tests/german/build.sh](../../../../tests/german/build.sh) does this for the test game.

## Writing objects

- `name` is the indefinite nominative: `'roter Ball'`, `'alte Lampe'`. The library declines it for each case and article ("den roten Ball", "dem roten Ball", "des roten Balls").
- The gender is set with `isHim = true` (masculine) or `isHer = true` (feminine). Neuter is the default; `isPlural = true` makes it plural.
- Vocabulary takes the adjective stem: `'rot Ball*Bälle'`. The parser accepts the inflected forms ("rote", "roten", ...).
- Message parameters:
  - Names: `{der obj}`, `{den obj}`, `{dem obj}`, `{des obj}`, `{ein obj}`, `{einen obj}`, ... and `{kein obj}`.
  - Pronouns: `{er obj}`, `{ihn obj}`, `{ihm obj}`, `{sein obj}`, `{sich}`.
  - The actor: `{du}`, `{dich}`, `{dir}`, `{dein}`.
  - Prepositions with contraction: `{in_dem obj}` gives "im"/"in der", and likewise `{auf_den obj}`, `{von_dem obj}`, `{zu_dem obj}`, ...
  - Verbs: common verbs by their 3rd person singular (`{ist}`, `{kann}`, `{sieht}`), any other verb as `{2sg/3sg/pl}`, e.g. `{siehst/sieht/sehen}`.
  - A capital initial (`{Der obj}`) capitalizes the output.
- A `verbPhrase` reads `'infinitive/2sg/3sg (prep case question)...'`. Examples: `'nehmen/nimmst/nimmt (akk was)'` and `'auf|schließen/schließt/schließt (akk was) (mit dat womit)'`. `|` marks a separable prefix. A complement starting with `sich` makes the verb reflexive: `'setzen/setzt/setzt sich (auf akk wohin)'`.
- The player can type "ae", "oe", "ue" and "ss" for "ä", "ö", "ü" and "ß". The dictionary's comparator handles this, so vocabulary and grammar literals only need the umlaut spelling.

## Status (milestone 1, "playable core")

**Done:**
- de_de.t: grammar, inflection (cases, genders, articles, adjective endings), the parser's German words, and all 205 verb rules. Imperative and infinitive forms are accepted, as are separable verbs ("schließ die Tür auf", "die Tür aufschließen").
- msg_neu.t: all library messages, listers and finish options.
- instruct.t: the INSTRUCTIONS command (ANLEITUNG), with German example commands that the parser accepts. The menu version (`-D INSTRUCTIONS_MENU`) has German chapter titles.
- The parser uses the article's case to tell the objects apart: "zeig dem Zauberer die Rolle" and "zeig die Rolle dem Zauberer" both show the scroll to the wizard. Without articles ("gib Wache Geld"), the recipient comes first, as usual in German. "gib den Ball der Wache" (thing first, no preposition) is accepted too.
- "sie" refers to the most recently mentioned feminine object or list: after "nimm alles. lass alles fallen. nimm die Lampe", "untersuche sie" examines the lamp.
- Numbers: spelled-out numbers ("einundzwanzig", "zwei Millionen"), ordinals ("dritte", "3."), "." as the thousands separator and "," as the decimal point.
- `<q>` is rendered as „…“, and nested quotes as ‚…‘.
- tests/german: a test game (test.t) and a regtest transcript (test.t3.regtest), run by tests/runtests.sh.

**Checked:**
- t3make builds the test game with 0 errors and 0 warnings (Windows, the build in build/default; tests/german/build.sh and run.sh take another one from `TADS_BIN`).
- The regtest passes on Linux (WSL) against tadsr with Remglk: `python3 regtest.py -i build/tadsr german/test.t3.regtest -t 20` from tests/. It covers looking, inventory, taking and dropping, disambiguation, wearing, containers, surfaces, locked doors with keys, postures, devices, eating, an NPC with topics and orders, the system commands, numbers, the object order of ZEIG and GIB, "sie" after a plural command, ANLEITUNG, and NEU STARTEN with "j".
- More commands were tried by hand with t3run (`-plain -cs utf-8`): about 150 inputs in all. Among them were the remaining verb groups (push, pull, turn, break, clean, attach, screw, jump, climb, exits modes, footnotes, tips, notify, inventory tall) and ASCII spellings ("druecke", "oeffne", "schluessel").

**Not checked:**
- All example commands in instruct.t were run in a game with matching objects. Only the plain-text version of the instructions was shown, not the menu version.
- Many verb rules only compiled: consult, type, enter on, pour, plug, fasten, push travel, the record and replay commands, save and restore with a file name.
- Hints, menus, scoring with achievements, footnotes in use, and the HTML interpreters (only plain text was run).
- Games with a third-person or past-tense narrator: the messages are written for "du" in the present tense.

**Worth knowing:**
- Not supported: the possessive genitive with names ("Bobs Buch").
- Two objects without articles and the thing first ("zeig Rolle Zauberer") are read the other way round, since nothing marks the case. With articles, both orders work.
- Yes/no questions accept "j" (and "y"). The game's metadata language (GameInfo) is de-DE.
- The verb table for `{verb}` parameters only covers common verbs. For anything else, write the slash form.
- Suggested topic names (`SuggestedAskTopic` and the like) must be written in the case their preposition takes: "nach dem Schlüssel" takes the dative, so the name is `'dem Schlüssel'`.
- The finish options now use German keywords: NEU STARTEN, LADEN, ZURÜCKNEHMEN, BEENDEN, DANKSAGUNG, ALLE PUNKTE.
- The test game must be rebuilt (tests/german/build.sh) after changes to the module, and test.t3 committed, because CI only runs the compiled game.
