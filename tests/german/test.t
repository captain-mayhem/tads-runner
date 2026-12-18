#charset "utf-8"

/*
 *   Test game for the German library (de_de).  It exercises names in the
 *   four cases, adjective endings, the parser's articles and inflected
 *   words, separable verbs, containers and doors.
 */

#include <adv3.h>
#include <de_de.h>

versionInfo: GameID
    name = 'Testspiel'
    byline = 'von Robotha'
    version = '1'
    IFID = '7d1c2a5e-3b8f-4c1a-9e2d-0f5a6b7c8d90'
;

gameMain: GameMainDef
    initialPlayerChar = ich
;

zelle: Room 'Zelle'
    "Eine kahle Zelle mit grauen Wänden. Im Norden ist eine Tür. "
    north = zellentuer
    isHer = true
;

+ ich: Actor;

+ lampe: Thing 'alt rostig Lampe*Lampen' 'alte Lampe'
    "Eine alte, rostige Lampe. "
    isHer = true
;

+ ball: Thing 'rot Ball*Bälle' 'roter Ball'
    "Ein roter Ball. "
    isHim = true
;

+ buch: Readable 'blau Buch*Bücher' 'blaues Buch'
    "Ein blaues Buch mit dem Titel <q>Robotik</q>. "
    readDesc = "Darin geht es um Roboter. "
;

+ kiste: OpenableContainer 'hölzern Kiste' 'hölzerne Kiste'
    "Eine Kiste aus Holz. "
    isHer = true
;

++ schluessel: Key 'klein Schlüssel' 'kleiner Schlüssel'
    "Ein kleiner Schlüssel. "
    isHim = true
;

+ tisch: Surface, Fixture 'Tisch' 'Tisch'
    "Ein einfacher Tisch. "
    isHim = true
;

+ muetze: Wearable 'grau Mütze' 'graue Mütze'
    "Eine graue Mütze. "
    isHer = true
;

+ zellentuer: LockableWithKey, Door 'Tür' 'Tür'
    "Eine schwere Tür. "
    isHer = true
    keyList = [schluessel]
;

flur: Room 'Flur'
    "Ein langer Flur. Im Süden ist die Zelle. "
    south = flurtuer
    isHim = true
;

+ flurtuer: Door ->zellentuer 'Tür' 'Tür'
    "Die Tür zur Zelle. "
    isHer = true
;

/* added for the second round of tests: postures, devices, food, an NPC */
stuhl: Chair 'wacklig Stuhl*Stühle' 'wackliger Stuhl' @zelle
    "Ein wackliger Stuhl. "
    isHim = true
;

pritsche: Bed 'hart Pritsche' 'harte Pritsche' @zelle
    "Eine harte Pritsche. "
    isHer = true
;

taschenlampe: Flashlight 'klein Taschenlampe' 'kleine Taschenlampe' @zelle
    "Eine kleine Taschenlampe. "
    isHer = true
;

apfel: Food 'grün Apfel' 'grüner Apfel' @zelle
    "Ein grüner Apfel. "
    isHim = true
;

wache: Person 'müd Wache' 'müde Wache' @flur
    "Eine müde Wache. "
    isHer = true
;

+ AskTopic @schluessel
    "<q>Den Schlüssel hast du nicht von mir</q>, sagt die Wache. "
;

+ DefaultAnyTopic
    "Die Wache gähnt nur. "
;

/* a test command that prints spelled-out numbers */
DefineIAction(Zahlen)
    execAction()
    {
        foreach (local n in [0, 1, 7, 12, 16, 17, 21, 31, 99, 100, 101, 111,
                             1000, 1001, 1100, 1900, 2024, 1000000, 2000000,
                             -5])
            "<<n>>: <<spellInt(n)>>\n";
        foreach (local n in [1, 2, 3, 7, 8, 19, 20, 21, 100])
            "<<n>>: <<spellIntOrdinal(n)>>, <<intOrdinal(n)>>\n";
    }
;

VerbRule(Zahlen) 'zahlen' : ZahlenAction
    verbPhrase = 'zählen/zählst/zählt'
;

rotesBuch: Thing 'rot Buch*Bücher' 'rotes Buch' @zelle
    "Ein rotes Buch. "
;
