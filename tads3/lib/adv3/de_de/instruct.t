#charset "utf-8"

/* 
 *   Copyright (c) 2000, 2006 Michael J. Roberts.  All Rights Reserved. 
 *   
 *   TADS 3 Library: Instructions for new players
 *   
 *   This module defines the INSTRUCTIONS command, which provides the
 *   player with an overview of how to play IF games in general.  These
 *   instructions are especially designed as an introduction to IF for
 *   inexperienced players.  The instructions given here are meant to be
 *   general enough to apply to most games that follow the common IF
 *   conventions. 
 *   
 *   This module defines the German version of the instructions.
 *   
 *   In most cases, each author should customize these general-purpose
 *   instructions at least a little for the specific game.  We provide a
 *   few hooks for some specific parameter-driven customizations that don't
 *   require modifying the original text in this file.  Authors should also
 *   feel free to make more extensive customizations as needed to address
 *   areas where the game diverges from the common conventions described
 *   here.
 *   
 *   One of the most important things you should do to customize these
 *   instructions for your game is to add a list of any special verbs or
 *   command phrasings that your game uses.  Of course, you might think
 *   you'll be spoiling part of the challenge for the player if you do
 *   this; you might worry that you'll give away a puzzle if you don't keep
 *   a certain verb secret.  Be warned, though, that many players - maybe
 *   even most - don't think "guess the verb" puzzles are good challenges;
 *   a lot of players feel that puzzles that hinge on finding the right
 *   verb or phrasing are simply bad design that make a game less
 *   enjoyable.  You should think carefully about exactly why you don't
 *   want to disclose a particular verb in the instructions.  If you want
 *   to withhold a verb because the entire puzzle is to figure out what
 *   command to use, then you have created a classic guess-the-verb puzzle,
 *   and most everyone in the IF community will feel this is simply a bad
 *   puzzle that you should omit from your game.  If you want to withhold a
 *   verb because it's too suggestive of a particular solution, then you
 *   should at least make sure that a more common verb - one that you are
 *   willing to disclose in the instructions, and one that will make as
 *   much sense to players as your secret verb - can achieve the same
 *   result.  You don't have to disclose every *accepted* verb or phrasing
 *   - as long as you disclose every *required* verb *and* phrasing, you
 *   will have a defense against accusations of using guess-the-verb
 *   puzzles.
 *   
 *   You might also want to mention the "cruelty" level of the game, so
 *   that players will know how frequently they should save the game.  It's
 *   helpful to point out whether or not it's possible for the player
 *   character to be killed; whether it's possible to get into situations
 *   where the game becomes "unwinnable"; and, if the game can become
 *   unwinnable, whether or not this will become immediately clear.  The
 *   kindest games never kill the PC and are always winnable, no matter
 *   what actions the player takes; it's never necessary to save these
 *   games except to suspend a session for later resumption.  The cruelest
 *   games kill the PC without warning (although if they offer an UNDO
 *   command from a "death" prompt, then even this doesn't constitute true
 *   cruelty), and can become unwinnable in ways that aren't readily and
 *   immediately apparent to the player, which means that the player could
 *   proceed for quite some time (and thus invest substantial effort) after
 *   the game is already effectively lost.  Note that unwinnable situations
 *   can often be very subtle, and might not even be intended by the
 *   author; for example, if the player needs a candle to perform an
 *   exorcism at some point, but the candle can also be used for
 *   illumination in dark areas, the player could make the game unwinnable
 *   simply by using up the candle early on while exploring some dark
 *   tunnels, and might not discover the problem until much further into
 *   the game.  
 */

#include "adv3.h"
#include "de_de.h"

/*
 *   The INSTRUCTIONS command.  Make this a "system" action, because it's
 *   a meta-action outside of the story.  System actions don't consume any
 *   game time.  
 */
DefineSystemAction(Instructions)
    /*
     *   This property tells us how complete the verb list is.  By default,
     *   we'll assume that the instructions fail to disclose every required
     *   verb in the game, because the generic set we use here doesn't even
     *   try to anticipate the special verbs that most games include.  If
     *   you provide your own list of game-specific verbs, and your custom
     *   list (taken together with the generic list) discloses every verb
     *   required to complete the game, you should set this property to
     *   true; if you set this to true, the instructions will assure the
     *   player that they will not need to think of any verbs besides the
     *   ones listed in the instructions.  Authors are strongly encouraged
     *   to disclose a list of verbs that is sufficient by itself to
     *   complete the game, and to set this property to true once they've
     *   done so.  
     */
    allRequiredVerbsDisclosed = nil

    /*
     *   A list of custom verbs.  Each game should set this to a list of
     *   single-quoted strings; each string gives an example of a verb to
     *   display in the list of sample verbs.  Something like this:
     *
     *   customVerbs = ['PUTZ DIR DIE ZÄHNE', 'KNACK DAS SCHLOSS']
     */
    customVerbs = []

    /*
     *   Verbs relating specifically to character interaction.  This is in
     *   the same format as customVerbs, and has essentially the same
     *   purpose; however, we call these out separately to allow each game
     *   not only to supplement the default list we provide but to replace
     *   our default list.  This is desirable for conversation-related
     *   commands in particular because some games will not use the
     *   ASK/TELL conversation system at all and will thus want to remove
     *   any mention of the standard set of verbs.
     */
    conversationVerbs =
    [
        'FRAG DEN ZAUBERER NACH DEM ZAUBERSTAB',
        'BITTE DEN ZAUBERER UM DEN TRANK',
        'ERZÄHL DEM ZAUBERER VON DEM ALTEN BUCH',
        'ZEIG DEM ZAUBERER DIE SCHRIFTROLLE',
        'GIB DEM ZAUBERER DEN ZAUBERSTAB',
        'JA (oder NEIN)'
    ]

    /* conversation verb abbreviations */
    conversationAbbr = "\n\tFRAG NACH (Thema) kann zu F (Thema) abgekürzt
                        werden
                        \n\tERZÄHL VON (Thema) kann zu E (Thema) abgekürzt
                        werden"

    /*
     *   Truncation length. If the game's parser allows words to be
     *   abbreviated to some minimum number of letters, this should
     *   indicate the minimum length.  The German parser uses a truncation
     *   length of 6 letters by default.
     *
     *   Set this to nil if the game doesn't allow truncation at all.
     */
    truncationLength = 6

    /*
     *   This property should be set on a game-by-game basis to indicate
     *   the "cruelty level" of the game, which is a rough estimation of
     *   how likely it is that the player will encounter an unwinnable
     *   position in the game.
     *
     *   Level 0 is "kind," which means that the player character can
     *   never be killed, and it's impossible to make the game unwinnable.
     *   When this setting is used, the instructions will reassure the
     *   player that saving is necessary only to suspend the session.
     *
     *   Level 1 is "standard," which means that the player character can
     *   be killed, and/or that unwinnable positions are possible, but
     *   that there are no especially bad unwinnable situations.  When
     *   this setting is selected, we'll warn the player that they should
     *   save every so often.
     *
     *   Level 2 is "cruel," which means that the game can become
     *   unwinnable in especially bad ways (where the mistake only becomes
     *   apparent much later).  If this level is selected, we'll warn the
     *   player more sternly to save frequently.
     *
     *   We set this to 1 ("standard") by default, because even games that
     *   aren't intentionally designed to be cruel often have subtle
     *   situations where the game becomes unwinnable.
     */
    crueltyLevel = 1

    /*
     *   Does this game have any real-time features?  If so, set this to
     *   true.  By default, we'll explain that game time passes only in
     *   response to command input.
     */
    isRealTime = nil

    /*
     *   Conversation system description.  If the game uses the standard
     *   ASK/TELL system, it can leave this unchanged; if the game uses a
     *   different system, it can replace this with its own instructions.
     *
     *   We'll include information on the TALK TO command if there are any
     *   in-conversation state objects in the game, on the TOPICS command
     *   if there are any SuggestedTopic instances, and on special topics
     *   if there are any SpecialTopic objects defined.
     */
    conversationInstructions =
        "Du kannst mit anderen Figuren sprechen, indem du sie nach Dingen
        in der Geschichte fragst oder ihnen davon erzählst.  Zum Beispiel
        könntest du FRAG DEN ZAUBERER NACH DEM ZAUBERSTAB oder ERZÄHL DER
        WACHE VON DEM ALARM eingeben.  Halte dich immer an die Form FRAG
        NACH oder ERZÄHL VON; andere Formen versteht die Geschichte nicht.
        Du musst dir also keine komplizierten Fragen ausdenken wie
        <q>frag die Wache, wie man das Fenster öffnet</q>.
        Meistens erfährst du am meisten, wenn du nach bestimmten
        Gegenständen oder Figuren fragst, denen du in der Geschichte
        begegnet bist, und nicht nach abstrakten Themen wie dem SINN DES
        LEBENS.  Wenn dich aber etwas in der Geschichte auf die Idee
        bringt, nach einem bestimmten abstrakten Thema zu fragen, schadet
        ein Versuch nicht.

        \bWenn du dieselbe Person nacheinander nach mehreren Dingen fragst
        oder ihr von mehreren Dingen erzählst, kannst du dir Tipparbeit
        sparen: FRAG NACH lässt sich zu F abkürzen und ERZÄHL VON zu E.
        Sobald du zum Beispiel mit dem Zauberer sprichst, kannst du statt
        FRAG DEN ZAUBERER NACH DEM AMULETT einfach F AMULETT eingeben.  Die
        Frage geht dann an dieselbe Figur wie beim letzten FRAG oder ERZÄHL.

        <<firstObj(InConversationState, ObjInstances) != nil ?
          "\bUm eine andere Figur anzusprechen, gib REDE MIT (Person) ein.
          Damit versuchst du, die Aufmerksamkeit der Figur zu gewinnen und
          ein Gespräch zu beginnen.  REDE MIT ist nie nötig, denn du kannst
          auch gleich mit FRAG oder ERZÄHL beginnen." : "">>

        <<firstObj(SpecialTopic, ObjInstances) != nil ?
          "\bAb und zu schlägt dir die Geschichte besondere Antworten im
          Gespräch vor, etwa so:

          \b\t(Du könntest dich entschuldigen oder die Sache mit den
          Außerirdischen erklären.)

          \bWenn du möchtest, kannst du einen dieser Vorschläge nutzen,
          indem du ihn genau so eingibst.  Lange Vorschläge kannst du meist
          auf die ersten paar Wörter abkürzen.

          \b\t&gt;ENTSCHULDIGE DICH
          \n\t&gt;ERKLÄRE DIE SACHE MIT DEN AUSSERIRDISCHEN

          \bSolche Vorschläge gelten nur in dem Moment, in dem sie
          angeboten werden.  Du musst sie dir also nicht merken oder zu
          anderen Zeiten ausprobieren.  Es sind keine neuen Befehle, die du
          lernen musst, sondern nur zusätzliche Möglichkeiten in einer
          bestimmten Lage, und die Geschichte sagt dir immer, wann es sie
          gibt.  Sie schränken dich auch nicht ein: Du kannst statt eines
          Vorschlags jederzeit einen ganz normalen Befehl eingeben." : "">>

        <<firstObj(SuggestedTopic, ObjInstances) != nil ?
          "\bWenn du nicht weißt, worüber du reden sollst, kannst du während
          eines Gesprächs jederzeit THEMEN eingeben.  Dann siehst du eine
          Liste der Dinge, über die deine Figur mit der anderen Person
          sprechen möchte.  THEMEN zeigt meistens nicht alles, worüber man
          reden kann; probier also ruhig auch andere Themen aus." : "">>

        \bDu kannst mit anderen Figuren auch über Gegenstände umgehen.
        Vielleicht kannst du jemandem etwas geben, etwa mit GIB DEM
        VERKÄUFER DAS GELD, oder jemandem etwas zeigen, etwa mit ZEIG DER
        PROFESSORIN DIE STATUE.  Manchmal kannst du auch mit anderen
        Figuren kämpfen, etwa mit GREIF DEN TROLL MIT DEM SCHWERT AN oder
        WIRF DIE AXT NACH DEM ZWERG.

        \bIn manchen Fällen kannst du einer Figur sagen, dass sie etwas für
        dich tun soll.  Dazu gibst du den Namen der Figur ein, dann ein
        Komma und dann den Befehl, den die Figur ausführen soll, in
        denselben Worten wie bei einem Befehl an deine eigene Figur.  Zum
        Beispiel:

        \b\t&gt;ROBOTER, GEH NACH NORDEN

        \bDenk aber daran, dass andere Figuren deine Befehle nicht immer
        befolgen.  Die meisten Figuren haben ihren eigenen Kopf und tun
        nicht einfach alles, worum du sie bittest. "

    /* execute the command */
    execSystemAction()
    {
        local origElapsedTime;

        /*
         *   note the elapsed game time on the real-time clock before we
         *   start, so that we can reset the game time when we're done; we
         *   don't want the instructions display to consume any real game
         *   time
         */
        origElapsedTime = realTimeManager.getElapsedTime();

        /* show the instructions */
        showInstructions();

        /* reset the real-time game clock */
        realTimeManager.setElapsedTime(origElapsedTime);
    }

#ifdef INSTRUCTIONS_MENU
    /*
     *   Show the instructions, using a menu-based table of contents.
     */
    showInstructions()
    {
        /* run the instructions menu */
        topInstructionsMenu.display();

        /* show an acknowledgment */
        "Fertig. ";
    }

#else /* INSTRUCTIONS_MENU */

    /*
     *   Show the instructions as a standard text display.  Give the user
     *   the option of turning on a SCRIPT file to capture the text.
     */
    showInstructions()
    {
        local startedScript;

        /* presume we won't start a new script file */
        startedScript = nil;

        /* show the introductory message */
        "Es folgt jetzt eine vollständige Anleitung, die vor allem für
        Leute gedacht ist, die noch keine Textadventures kennen.  Die
        Anleitung ist lang";

        /*
         *   Check to see if we're already scripting.  If we aren't, offer
         *   to save the instructions to a file.
         */
        if (scriptStatus.scriptFile == nil)
        {
            local str;

            /*
             *   they're not already logging; ask if they'd like to start
             *   doing so
             */
            ". Vielleicht möchtest du sie deshalb in einer Datei
            mitschreiben (um sie zum Beispiel auszudrucken).  Möchtest du
            fortfahren?
            \n(<<aHref('ja', 'J')>> heißt ja, oder gib
            <<aHref('mitschrift', 'MITSCHRIFT')>> ein, um sie in eine Datei
            zu schreiben) &gt; ";

            /* ask for input */
            str = inputManager.getInputLine(nil, nil);

            /*
             *   If they want to capture them to a file, set up scripting.
             *   Accept any abbreviation of MITSCHRIFT, and SCRIPT for
             *   players used to English games.
             */
            if (rexMatch('<nocase><space>*(m(i(t(s(c(h(r(i(f(t)?)?)?)?)?)?)?)?)?'
                         + '|s(c(r(i(pt?)?)?)?)?)<space>*', str)
                == str.length())
            {
                /* try setting up a scripting file */
                ScriptAction.setUpScripting(nil);

                /* if that failed, don't proceed */
                if (scriptStatus.scriptFile == nil)
                    return;

                /* note that we've started a script file */
                startedScript = true;
            }
            else if (rexMatch('<nocase><space>*[jy].*', str) != str.length())
            {
                "Abgebrochen. ";
                return;
            }
        }
        else
        {
            /*
             *   they're already logging; just confirm that they want to
             *   see the instructions
             */
            ". Möchtest du fortfahren?
            \n(J heißt ja) &gt; ";

            /* stop if they don't want to proceed */
            if (!yesOrNo())
            {
                "Abgebrochen. ";
                return;
            }
        }

        /* make sure we have something for the next "\b" to skip from */
        "\ ";

        /* show each chapter in turn */
        showCommandsChapter();
        showAbbrevChapter();
        showTravelChapter();
        showObjectsChapter();
        showConversationChapter();
        showTimeChapter();
        showSaveRestoreChapter();
        showSpecialCmdChapter();
        showUnknownWordsChapter();
        showAmbiguousCmdChapter();
        showAdvancedCmdChapter();
        showTipsChapter();

        /* if we started a script file, close it */
        if (startedScript)
            ScriptOffAction.turnOffScripting(nil);
    }

#endif /* INSTRUCTIONS_MENU */

    /* Entering Commands chapter */
    showCommandsChapter()
    {
        "\b<b>Befehle eingeben</b>\b
        Du hast sicher schon bemerkt, dass du mit der Geschichte umgehst,
        indem du einen Befehl eingibst, sobald die <q>Eingabeaufforderung</q>
        erscheint.  Sie sieht meistens so aus:
        \b";

        gLibMessages.mainCommandPrompt(rmcCommand);

        "\bJetzt denkst du vermutlich eines von zwei Dingen: <q>Prima, ich
        kann einfach alles eingeben, was ich will, in ganz normalem
        Deutsch, und die Geschichte tut, was ich sage</q>, oder <q>Prima,
        jetzt muss ich auch noch eine furchtbar komplizierte Befehlssprache
        für ein Computerprogramm lernen; da spiele ich lieber Minesweeper.</q>
        Nun, keins von beiden stimmt so ganz.

        \bBeim Spielen brauchst du nur recht wenige Befehle, und die sind
        größtenteils normales Deutsch.  Du musst also nicht viel lernen
        oder dir merken.  Auch wenn die Eingabeaufforderung einschüchternd
        aussieht, lass dich davon nicht abschrecken &mdash; du musst nur ein
        paar einfache Dinge wissen.

        \bErstens musst du dich fast nie auf etwas beziehen, das in der
        Geschichte nicht ausdrücklich erwähnt wird.  Es ist schließlich
        eine Geschichte und kein Ratespiel, bei dem du dir alles ausdenken
        musst, was zu einem beliebigen Gegenstand gehören könnte.  Wenn du
        zum Beispiel eine Jacke trägst, könntest du annehmen, dass sie
        Taschen, Knöpfe oder einen Reißverschluss hat &mdash; aber wenn die
        Geschichte nie davon spricht, musst du dich nicht darum kümmern.

        \bZweitens musst du dir nicht jede denkbare Handlung ausdenken.
        Es geht in dem Spiel nicht darum, Verben zu erraten.  Du brauchst
        nur eine recht kleine Zahl einfacher, alltäglicher Handlungen.
        Damit du eine Vorstellung davon bekommst, hier ein paar der Befehle,
        die du verwenden kannst:";

        "\b
        \n\t SCHAU DICH UM
        \n\t INVENTAR
        \n\t GEH NACH NORDEN (oder OSTEN, SÜDWESTEN und so weiter, oder
            HOCH, RUNTER, REIN, RAUS)
        \n\t WARTE
        \n\t NIMM DIE KISTE
        \n\t LASS DIE DISKETTE FALLEN
        \n\t UNTERSUCHE DIE DISKETTE
        \n\t LIES DAS BUCH
        \n\t ÖFFNE DIE KISTE
        \n\t SCHLIESS DIE KISTE
        \n\t SCHAU IN DIE KISTE
        \n\t SCHAU DURCH DAS FENSTER
        \n\t LEG DIE DISKETTE IN DIE KISTE
        \n\t STELL DIE KISTE AUF DEN TISCH
        \n\t ZIEH DEN SPITZEN HUT AN
        \n\t ZIEH DEN HUT AUS
        \n\t SCHALTE DIE LATERNE EIN
        \n\t ZÜND DAS STREICHHOLZ AN
        \n\t ZÜND DIE KERZE MIT DEM STREICHHOLZ AN
        \n\t DRÜCK DEN KNOPF
        \n\t ZIEH AM HEBEL
        \n\t DREH DEN KNAUF
        \n\t STELL DEN REGLER AUF 11
        \n\t ISS DEN KEKS
        \n\t TRINK DIE MILCH
        \n\t WIRF DIE TORTE NACH DEM CLOWN
        \n\t GREIF DEN TROLL MIT DEM SCHWERT AN
        \n\t SCHLIESS DIE TÜR MIT DEM SCHLÜSSEL AUF
        \n\t SCHLIESS DIE TÜR MIT DEM SCHLÜSSEL AB
        \n\t KLETTER AUF DIE LEITER
        \n\t STEIG IN DAS AUTO
        \n\t SETZ DICH AUF DEN STUHL
        \n\t STELL DICH AUF DEN TISCH
        \n\t STELL DICH IN DAS BLUMENBEET
        \n\t LEG DICH AUF DAS BETT
        \n\t TIPPE HALLO AM COMPUTER
        \n\t SCHLAG BOB IM TELEFONBUCH NACH";

        /* show the conversation-related verbs */
        foreach (local cur in conversationVerbs)
            "\n\t <<cur>>";

        /* show the custom verbs */
        foreach (local cur in customVerbs)
            "\n\t <<cur>>";

        /*
         *   if the list is exhaustive, say so; otherwise, mention that
         *   there might be some other verbs to find
         */
        if (allRequiredVerbsDisclosed)
            "\bDas ist alles &mdash; jedes Verb und jede Befehlsform, die du
            brauchst, um die Geschichte zu beenden, steht oben.  Wenn du
            einmal feststeckst und das Gefühl hast, die Geschichte erwarte
            etwas völlig Unerwartetes von dir, denk daran: Was immer du tun
            musst, du kannst es mit einem oder mehreren der Befehle oben
            tun.  Du musst also nie wahllos Befehle ausprobieren, um das
            Zauberwort zu finden, denn alles, was du brauchst, steht oben. ";
        else
            "\bDie meisten Verben, die du für die Geschichte brauchst, stehen
            oben.  Ab und zu brauchst du vielleicht noch ein paar weitere
            Befehle, aber die haben dieselbe einfache Form wie die Befehle
            oben.";

        "\bEin paar dieser Befehle verdienen eine Erklärung.  SCHAU DICH UM
        (abgekürzt SCHAU oder einfach L) zeigt die Beschreibung des Ortes,
        an dem du gerade bist.  Das hilft, wenn du dich erinnern willst,
        wie es um deine Figur herum aussieht.  INVENTAR (oder einfach I)
        zeigt alles, was deine Figur bei sich trägt.  WARTE (oder Z) lässt
        in der Geschichte einfach etwas Zeit vergehen.";
    }

    /* Abbreviations chapter */
    showAbbrevChapter()
    {
        "\b<b>Abkürzungen</b>
        \bEinige Befehle wirst du sehr oft brauchen.  Damit du weniger
        tippen musst, kannst du die häufigsten abkürzen:

        \b
        \n\t SCHAU DICH UM kann zu SCHAU oder einfach L abgekürzt werden
        \n\t INVENTAR kann einfach I sein
        \n\t GEH NACH NORDEN kann man als NORDEN oder sogar nur N schreiben
            (ebenso O, W, S, NO, SO, NW, SW, H für HOCH und R für RUNTER)
        \n\t UNTERSUCHE DIE DISKETTE kann man als X DISKETTE oder U DISKETTE
            eingeben
        \n\t WARTE kann zu Z abgekürzt werden
        <<conversationAbbr>>

        \b<b>Noch ein paar Einzelheiten zu Befehlen</b>
        \bBei der Eingabe kannst du Groß- und Kleinbuchstaben beliebig
        mischen.  Artikel wie DER, DIE, DAS oder EIN kannst du verwenden,
        wenn sie passen, du kannst sie aber auch weglassen.  Statt Ä, Ö, Ü
        und ß kannst du auch AE, OE, UE und SS schreiben, zum Beispiel
        OEFFNE DIE TUER.  Die Verben kannst du in der Befehlsform eingeben
        (NIMM DEN BALL) oder in der Grundform (DEN BALL NEHMEN). ";

        if (truncationLength != nil)
        {
            "Du kannst jedes Wort auf seine ersten <<
            spellInt(truncationLength)>> Buchstaben abkürzen.  Wenn du
            nicht abkürzt, achtet die Geschichte aber auf alles, was du
            wirklich eingibst.  Das heißt zum Beispiel, dass du
            DONAUDAMPFSCHIFFAHRTSGESELLSCHAFT zu <<
            'DONAUDAMPFSCHIFFAHRTSGESELLSCHAFT'.substr(1, truncationLength)
            >> oder <<
            'DONAUDAMPFSCHIFFAHRTSGESELLSCHAFT'.substr(1, truncationLength+2)
            >> abkürzen kannst, aber nicht zu <<
            'DONAUDAMPFSCHIFFAHRTSGESELLSCHAFT'.substr(1, truncationLength)
            >>XYZ. ";
        }
    }

    /* Travel chapter */
    showTravelChapter()
    {
        "\b<b>Sich bewegen</b>
        \bDeine Figur befindet sich in der Geschichte immer an einem
        <q>Ort</q>.  Die Geschichte beschreibt den Ort, wenn deine Figur
        ihn zum ersten Mal betritt, und jedes Mal, wenn du SCHAU eingibst.
        Jeder Ort hat meistens einen kurzen Namen, der vor seiner
        Beschreibung steht.  Der Name hilft beim Zeichnen einer Karte und
        dabei, dich zurechtzufinden.

        \bJeder Ort ist ein eigener Raum, ein großes Gelände im Freien
        oder etwas Ähnliches.  (Manchmal ist ein einzelner Raum so groß,
        dass er im Spiel mehrere Orte umfasst, aber das ist recht selten.)
        Meistens reicht es, an einen Ort zu gehen; genauer musst du dich
        nicht bewegen.  Ist deine Figur an einem Ort, kann sie dort
        normalerweise alles sehen und erreichen, du musst dich also nicht
        darum kümmern, wo genau im Raum sie steht.  Ab und zu ist etwas
        außer Reichweite, etwa weil es auf einem hohen Regal liegt oder
        auf der anderen Seite eines Grabens.  Dann hilft es manchmal, genauer
        anzugeben, wo deine Figur ist, zum Beispiel indem sie sich auf etwas
        stellt (etwa mit STELL DICH AUF DEN TISCH).

        \bVon einem Ort zum anderen kommst du meistens mit einem
        Richtungsbefehl: GEH NACH NORDEN, GEH NACH NORDOSTEN, GEH HOCH und
        so weiter.  (Die Himmelsrichtungen sowie hoch und runter kannst du
        auf je einen Buchstaben abkürzen &mdash; N, S, O, W, H, R &mdash;
        und die Zwischenrichtungen auf zwei: NO, NW, SO, SW.)  Die
        Geschichte sollte dir immer sagen, in welche Richtungen du gehen
        kannst, wenn sie einen Ort beschreibt.  Du musst also nie alle
        übrigen Richtungen ausprobieren, um zu sehen, ob sie irgendwohin
        führen.

        \bMeistens bringt dich der umgekehrte Weg (also die Gegenrichtung
        von der, aus der du gekommen bist) wieder dorthin zurück, wo du
        losgegangen bist, auch wenn manche Gänge Biegungen haben.

        \bWenn die Geschichte eine Tür oder einen Durchgang beschreibt,
        musst du die Tür meistens nicht erst öffnen, um hindurchzugehen;
        das erledigt die Geschichte für dich.  Nur wenn die Geschichte
        ausdrücklich sagt, dass dir eine Tür den Weg versperrt, musst du
        dich in der Regel selbst um die Tür kümmern.";
    }

    /* Objects chapter */
    showObjectsChapter()
    {
        "\b<b>Mit Gegenständen umgehen</b>
        \bIn der Geschichte findest du vielleicht Gegenstände, die deine
        Figur tragen oder anders benutzen kann.  Wenn du etwas mitnehmen
        willst, gib NIMM und den Namen des Gegenstands ein: NIMM BUCH.
        Wenn du etwas ablegen willst, das deine Figur trägt, lass es mit
        LASS BUCH FALLEN fallen.

        \bMeistens musst du nicht genau angeben, wie deine Figur etwas
        trägt oder hält; du musst dir also keine Gedanken machen, welche
        Hand was hält.  Manchmal ist es aber nützlich, einen Gegenstand in
        oder auf einen anderen zu legen, zum Beispiel mit LEG DAS BUCH IN
        DIE EINKAUFSTASCHE oder STELL DIE VASE AUF DEN TISCH.  Wenn deine
        Figur die Hände voll hat, kann es helfen, ein paar Dinge in einen
        Behälter zu packen &mdash; so wie du auch im echten Leben mehr
        tragen kannst, wenn es in einer Tasche oder Kiste ist.

        \bOft erfährst du viel mehr (und manchmal entscheidende Hinweise),
        wenn du Gegenstände untersuchst.  Das geht mit UNTERSUCHE, abgekürzt
        X oder U, wie in X GEMÄLDE.  Die meisten erfahrenen Spieler
        gewöhnen sich an, an einem neuen Ort gleich alles zu untersuchen. ";
    }

    /* show the Conversation chapter */
    showConversationChapter()
    {
        "\b<b>Mit anderen Figuren umgehen</b>
        \bDeine Figur trifft in der Geschichte vielleicht auf andere
        Menschen oder Wesen.  Manchmal kannst du mit diesen Figuren etwas
        anfangen.\b";

        /* show the customizable conversation instructions */
        conversationInstructions;
    }

    /* Time chapter */
    showTimeChapter()
    {
        "\b<b>Zeit</b>";

        if (isRealTime)
        {
            "\bIn der Geschichte vergeht Zeit, wenn du Befehle eingibst.
            Außerdem laufen manche Teile der Geschichte vielleicht in
            <q>Echtzeit</q> ab.  Das heißt, dass auch etwas passieren kann,
            während du noch über deinen nächsten Zug nachdenkst.

            \bWenn du die Uhr anhalten willst, weil du kurz weg musst
            (oder einfach Zeit zum Nachdenken brauchst), gib PAUSE ein.";
        }
        else
        {
            "\bIn der Geschichte vergeht Zeit nur, wenn du Befehle eingibst.
            Solange die Geschichte auf deine Eingabe wartet, passiert also
            nichts.  Jeder Befehl dauert in der Geschichte ungefähr gleich
            lang.  Wenn du ausdrücklich etwas Zeit vergehen lassen willst,
            weil du glaubst, dass gleich etwas passiert, gib WARTE (oder
            einfach Z) ein. ";
        }
    }

    /* Saving, Restoring, and Undo chapter */
    showSaveRestoreChapter()
    {
        "\b<b>Speichern und Laden</b>
        \bDu kannst jederzeit einen Spielstand speichern, um später genau
        an diese Stelle der Geschichte zurückzukehren.  Der Spielstand wird
        in einer Datei auf deinem Computer gespeichert, und du kannst so
        viele verschiedene Spielstände speichern, wie du möchtest (soweit
        der Platz reicht).\b";

        switch (crueltyLevel)
        {
        case 0:
            "In dieser Geschichte stirbt deine Figur nie, und du gerätst
            nie in eine Lage, in der du die Geschichte nicht mehr beenden
            kannst.  Was auch immer deiner Figur passiert, du findest immer
            einen Weg zum Ende.  Anders als in vielen Textspielen musst du
            also nicht speichern, um dich vor ausweglosen Lagen zu schützen.
            Natürlich kannst du trotzdem so oft speichern, wie du willst,
            um das Spiel zu unterbrechen und später weiterzuspielen, oder um
            Stellen festzuhalten, zu denen du vielleicht zurückwillst.";
            break;

        case 1:
        case 2:
            "Es kann sein, dass deine Figur in der Geschichte stirbt oder in
            eine ausweglose Lage gerät, in der du die Geschichte nicht mehr
            beenden kannst.  Speichere deshalb
            <<crueltyLevel == 1 ? 'ab und zu' : 'oft'>>, damit du in so
            einem Fall nicht zu weit zurückgehen musst. ";

            if (crueltyLevel == 2)
                "(Heb am besten auch alle deine alten Spielstände auf, denn
                du merkst vielleicht nicht immer sofort, wenn eine Lage
                ausweglos geworden ist.  Manchmal musst du weiter
                zurückgehen als bis zu dem Spielstand, den du für sicher
                <i>gehalten</i> hast.)";

            break;
        }

        "\bUm zu speichern, gib SPEICHERN ein.  Die Geschichte fragt dich
        dann nach dem Namen der Datei, in der der Spielstand gespeichert
        werden soll.  Der Dateiname muss zu deinem Computer passen, und auf
        dem Datenträger muss genug Platz sein; wenn es beim Speichern ein
        Problem gibt, erfährst du es.  Nimm am besten einen Dateinamen, den
        es noch nicht gibt, denn eine vorhandene Datei mit demselben Namen
        wird überschrieben.

        \bEinen gespeicherten Spielstand kannst du jederzeit mit LADEN
        wiederherstellen.  Die Geschichte fragt dich nach dem Namen der
        Datei.  Danach ist in der Geschichte alles genau so wie zu dem
        Zeitpunkt, als du die Datei gespeichert hast.";

        "\b<b>Zurücknehmen</b>
        \bAuch wenn du schon länger nicht gespeichert hast, kannst du
        meistens deine letzten paar Befehle mit ZURÜCKNEHMEN (oder UNDO)
        rückgängig machen.  Jedes Mal macht die Geschichte die Wirkung eines
        Befehls rückgängig und stellt den Zustand vor diesem Befehl wieder
        her.  Das geht nur für die letzten paar Befehle, ersetzt also nicht
        SPEICHERN und LADEN.  Es ist aber sehr praktisch, wenn deine Figur
        unerwartet in Gefahr gerät oder dir ein Fehler unterlaufen ist.";
    }

    /* Other Special Commands chapter */
    showSpecialCmdChapter()
    {
        "\b<b>Weitere besondere Befehle</b>
        \bDie Geschichte versteht noch ein paar andere besondere Befehle,
        die nützlich sein können.

        \bNOCHMAL (oder einfach G): Wiederholt den letzten Befehl.  (Standen
        in deiner letzten Eingabe mehrere Befehle, wird nur der letzte
        davon wiederholt.)
        \bINVENTAR (oder einfach I): Zeigt, was deine Figur bei sich trägt.
        \bSCHAU (oder einfach L): Zeigt die vollständige Beschreibung des
        Ortes, an dem deine Figur gerade ist.";

        /* if the exit lister module is active, mention the EXITS command */
        if (gExitLister != nil)
            "\bAUSGÄNGE: Zeigt die sichtbaren Ausgänge des aktuellen Ortes.
            \bAUSGÄNGE AN/AUS/STATUS/SCHAU: Legt fest, wie das Spiel die
            Ausgänge anzeigt.  AUSGÄNGE AN zeigt die Ausgänge in der
            Statuszeile und in jeder Raumbeschreibung.  AUSGÄNGE AUS schaltet
            beides ab.  AUSGÄNGE STATUS zeigt sie nur in der Statuszeile und
            AUSGÄNGE SCHAU nur in den Raumbeschreibungen.";

        "\bOOPS: Verbessert ein einzelnes falsch geschriebenes Wort in
        einem Befehl, ohne dass du den ganzen Befehl noch einmal eingeben
        musst.  OOPS geht nur direkt nachdem die Geschichte dir gesagt hat,
        dass sie ein Wort in deinem letzten Befehl nicht kennt.  Gib OOPS
        und dann das richtige Wort ein.
        \bBEENDEN (oder einfach Q): Beendet die Geschichte.
        \bNEU STARTEN: Fängt die Geschichte von vorn an.
        \bLADEN: Lädt einen Spielstand, den du mit SPEICHERN gespeichert
        hast.
        \bSPEICHERN: Speichert den aktuellen Spielstand in einer Datei.
        \bMITSCHRIFT: Schreibt alles, was die Geschichte von nun an zeigt,
        in eine Datei, damit du es später nachlesen oder ausdrucken kannst.
        \bMITSCHRIFT AUS: Beendet eine Mitschrift, die du mit MITSCHRIFT
        begonnen hast.
        \bZURÜCKNEHMEN: Nimmt den letzten Befehl zurück.
        \bSPEICHERN VOREINSTELLUNGEN: Speichert deine aktuellen
        Einstellungen, etwa für HINWEISE, AUSGÄNGE und FUSSNOTEN, als
        Voreinstellungen.  Sie werden dann automatisch übernommen, wenn du
        das nächste Mal ein Spiel beginnst oder dieses NEU STARTEST.
        \bLADEN VOREINSTELLUNGEN: Stellt die Einstellungen wieder her, die
        du zuvor mit SPEICHERN VOREINSTELLUNGEN gespeichert hast. ";
    }

    /* Unknown Words chapter */
    showUnknownWordsChapter()
    {
        "\b<b>Unbekannte Wörter</b>
        \bDie Geschichte tut nicht so, als würde sie jedes deutsche Wort
        kennen.  Es kann sogar vorkommen, dass sie in ihren eigenen
        Beschreibungen Wörter verwendet, die sie in Befehlen nicht versteht.
        Wenn du einen Befehl mit einem Wort eingibst, das die Geschichte
        nicht kennt, sagt sie dir, welches Wort sie nicht erkannt hat.
        Kennt die Geschichte kein Wort für etwas, das sie beschrieben hat,
        und auch keine Synonyme dafür, kannst du meistens davon ausgehen,
        dass der Gegenstand nur zur Kulisse gehört und für die Geschichte
        unwichtig ist. ";
    }

    /* Ambiguous Commands chapter */
    showAmbiguousCmdChapter()
    {
        "\b<b>Unklare Befehle</b>
        \bWenn in einem Befehl wichtige Angaben fehlen, versucht die
        Geschichte so gut wie möglich herauszufinden, was du meinst.  Ist
        aus dem Zusammenhang einigermaßen klar, was gemeint ist, ergänzt
        die Geschichte die fehlende Angabe und führt den Befehl aus.  Sie
        sagt dir dann, was sie angenommen hat, damit es keine
        Missverständnisse gibt.  Zum Beispiel:

        \b
        \n\t &gt;BEFESTIGE DAS SEIL
        \n\t (am Haken)
        \n\t Das Seil ist jetzt am Haken befestigt.  Sein Ende
        \n\t reicht fast bis auf den Boden der Grube.

        \bIst der Befehl so unklar, dass die Geschichte nichts Sicheres
        annehmen kann, fragt sie dich nach weiteren Angaben.  Du kannst
        diese Fragen beantworten, indem du die fehlende Angabe eingibst.

        \b
        \n\t &gt;SCHLIESS DIE TÜR AUF
        \n\t Womit willst du die Tür aufschließen?
        \b
        \n\t &gt;SCHLÜSSEL
        \n\t Was ist gemeint: der goldene Schlüssel oder der silberne
        \n\t Schlüssel?
        \b
        \n\t &gt;GOLDENEN
        \n\t Aufgeschlossen.

        \bWenn dir die Geschichte so eine Frage stellt und du den
        ursprünglichen Befehl doch nicht ausführen willst, kannst du statt
        einer Antwort einfach einen ganz neuen Befehl eingeben.";
    }

    /* Advance Command Formats chapter */
    showAdvancedCmdChapter()
    {
        "\b<b>Fortgeschrittene Befehlsformen</b>
        \bWenn du dich an das Eingeben von Befehlen gewöhnt hast,
        interessieren dich vielleicht ein paar kompliziertere Befehlsformen,
        die die Geschichte auch versteht.  Sie sind alle freiwillig, denn du
        kannst dasselbe immer auch mit den einfachen Formen erreichen, die
        wir bisher besprochen haben.  Erfahrene Spieler mögen sie aber oft,
        weil sie ein wenig Tipparbeit sparen.

        \b<b>Mehrere Gegenstände auf einmal</b>
        \bIn den meisten Befehlen kannst du mehrere Gegenstände auf einmal
        angeben.  Trenne sie mit dem Wort UND oder mit einem Komma:

        \b
        \n\t NIMM DIE KISTE, DIE DISKETTE UND DAS SEIL
        \n\t LEG DISKETTE UND SEIL IN DIE KISTE
        \n\t LASS KISTE UND SEIL FALLEN

        \bMit den Wörtern ALLES und ALLE beziehst du dich auf alles, was zu
        deinem Befehl passt, und mit AUSSER (direkt nach ALLES) nimmst du
        einzelne Gegenstände aus:

        \b
        \n\t NIMM ALLES
        \n\t LEG ALLES AUSSER DISKETTE UND SEIL IN DIE KISTE
        \n\t NIMM ALLES AUS DER KISTE
        \n\t NIMM ALLES VOM REGAL

        \bALLES meint alles, was für deinen Befehl Sinn ergibt, aber nicht
        die Dinge, die in anderen von ALLES erfassten Gegenständen liegen.
        Wenn du zum Beispiel eine Kiste und ein Seil trägst und in der
        Kiste eine Diskette liegt, lässt LASS ALLES FALLEN die Kiste und das
        Seil fallen, und die Diskette bleibt in der Kiste.

        \b<b><q>Es</q>, <q>ihn</q>, <q>sie</q></b>
        \bMit ES, IHN, SIE und IHM beziehst du dich auf den Gegenstand oder
        die Gegenstände, die du im letzten Befehl verwendet hast.  Nimm das
        Fürwort, das zu dem Gegenstand passt:

        \b
        \n\t NIMM DIE KISTE
        \n\t ÖFFNE SIE
        \n\t NIMM DIE DISKETTE UND DAS SEIL
        \n\t LEG SIE IN DIE KISTE

        \b<b>Mehrere Befehle auf einmal</b>
        \bDu kannst mehrere Befehle in eine Eingabezeile schreiben, wenn du
        sie mit Punkten oder dem Wort DANN trennst, oder mit einem Komma
        oder UND.  Zum Beispiel:

        \b
        \n\t NIMM DIE DISKETTE UND LEG SIE IN DIE KISTE
        \n\t NIMM DIE KISTE. ÖFFNE SIE.
        \n\t SCHLIESS DIE TÜR MIT DEM SCHLÜSSEL AUF. ÖFFNE SIE, DANN GEH NACH
            NORDEN.

        \b Versteht die Geschichte einen der Befehle nicht, sagt sie dir,
        was sie nicht verstanden hat, und lässt den Rest der Zeile weg.";
    }

    /* General Tips chapter */
    showTipsChapter()
    {
        "\b<b>Ein paar Tipps</b>
        \bJetzt, wo du weißt, wie man Befehle eingibt, interessieren dich
        vielleicht ein paar Ratschläge zum Vorgehen.  Hier sind ein paar
        Methoden, die erfahrene Spieler von Textadventures anwenden.

        \bUNTERSUCHE alles, besonders wenn du einen Ort zum ersten Mal
        betrittst.  Wenn du dir Gegenstände ansiehst, entdeckst du oft
        Einzelheiten, die in der Beschreibung des Ortes nicht vorkommen.
        Erwähnt die Beschreibung eines Gegenstands einzelne Teile davon,
        untersuche auch diese.

        \bZeichne eine Karte, wenn die Geschichte mehr als ein paar Orte
        hat.  Notiere bei jedem neuen Ort alle Ausgänge; so siehst du auf
        einen Blick, ob es Ausgänge gibt, die du noch nicht erkundet hast.
        Wenn du feststeckst, kannst du auf der Karte nach unerforschten
        Gegenden suchen, in denen du vielleicht findest, was du suchst.

        \bErkennt die Geschichte ein Wort und alle seine Synonyme nicht, ist
        der Gegenstand, mit dem du etwas tun willst, wahrscheinlich
        unwichtig.  Antwortet die Geschichte auf einen Versuch mit etwas wie
        <q>Das ist unwichtig</q>, kannst du den Gegenstand vermutlich
        übergehen; er gehört höchstwahrscheinlich nur zur Kulisse, damit die
        Umgebung lebendiger wirkt.

        \bWenn du etwas erreichen willst und nichts zu klappen scheint, achte
        darauf, was schiefgeht.  Wird alles, was du versuchst, glatt
        abgewiesen (<q>Nichts passiert</q> oder <q>Das kannst du nicht
        öffnen</q>), bist du vielleicht einfach auf dem falschen Weg; tritt
        einen Schritt zurück und überleg dir andere Wege.  Ist die Antwort
        genauer, kann sie ein Hinweis sein.  <q>Die Wache sagt <q>Das wird
        hier nicht geöffnet!</q>\ und reißt dir die Kiste aus den
        Händen</q> &mdash; das könnte zum Beispiel heißen, dass du die Wache
        loswerden musst oder dass du die Kiste woanders öffnen solltest.

        \bWenn du gar nicht weiterkommst, leg das aktuelle Rätsel eine Weile
        beiseite und kümmere dich um etwas anderes.  Vielleicht willst du
        auch speichern und eine Pause einlegen.  Die Lösung für das Problem,
        das dich aufhält, fällt dir vielleicht ganz plötzlich ein, wenn du
        am wenigsten damit rechnest, und solche Momente sind unglaublich
        befriedigend.  Manche Geschichten genießt man am besten über Tage,
        Wochen oder sogar Monate hinweg; wenn dir die Geschichte gefällt,
        warum solltest du hindurchhetzen?

        \bWenn gar nichts mehr hilft, kannst du um Hilfe bitten.  Ein guter
        Ort für Tipps ist das (englischsprachige) Forum
        <a href='https://intfiction.org'>intfiction.org</a>. ";

        "\n";
    }

    /* INSTRUCTIONS doesn't affect UNDO or AGAIN */
    isRepeatable = nil
    includeInUndo = nil
;


/* ------------------------------------------------------------------------ */
/*
 *   define the INSTRUCTIONS command's grammar
 */
VerbRule(instructions)
    'anleitung' | 'spielanleitung' | 'anleitungen' | 'instructions'
    : InstructionsAction
;


/* ------------------------------------------------------------------------ */
/*
 *   The instructions, rendered in menu form.  The menu format helps break
 *   up the instructions by dividing the instructions into chapters, and
 *   displaying a menu that lists the chapters.  This way, players can
 *   easily go directly to the chapters they're most interested in, but
 *   can also still read through the whole thing fairly easily.
 *
 *   To avoid creating an unnecessary dependency on the menu subsystem for
 *   games that don't want the menu-style instructions, we'll only define
 *   the menu objects if the preprocessor symbol INSTRUCTIONS_MENU is
 *   defined.  So, if you want to use the menu-style instructions, just
 *   add -D INSTRUCTIONS_MENU to your project makefile.
 */
#ifdef INSTRUCTIONS_MENU

/* a base class for the instruction chapter menus */
class InstructionsMenu: MenuLongTopicItem
    /*
     *   present the instructions in "chapter" format, so that we can
     *   navigate from one chapter directly to the next
     */
    isChapterMenu = true

    /* the InstructionsAction property that we invoke to show our chapter */
    chapterProp = nil

    /* don't use a heading, as we provide our own internal chapter titles */
    heading = ''

    /* show our chapter text */
    menuContents = (InstructionsAction.(self.chapterProp)())
;

InstructionsMenu template 'title' ->chapterProp;

/*
 *   The main instructions menu.  This can be used as a top-level menu;
 *   just call the 'display()' method on this object to display the menu.
 *   This can also be used as a sub-menu of any other menu, simply by
 *   inserting this menu into a parent menu's 'contents' list.
 */
topInstructionsMenu: MenuItem 'So spielt man Textadventures';

/* the chapter menus */
+ MenuLongTopicItem
    isChapterMenu = true
    title = 'Einleitung'
    heading = nil
    menuContents()
    {
        "\b<b>Einleitung</b>
        \bWillkommen!  Wenn du noch nie ein Textadventure gespielt hast,
        helfen dir diese Anleitungen beim Einstieg.  Wenn du diese Art von
        Spiel schon kennst, kannst du die ausführliche Anleitung vermutlich
        überspringen.  Vielleicht möchtest du aber INFO eingeben, um eine
        Übersicht über die Besonderheiten dieser Geschichte zu bekommen.
        \b
        Damit du dich in der Anleitung leichter zurechtfindest, ist sie in
        Kapitel aufgeteilt. ";

        if (curKeyList != nil && curKeyList.length() > 0)
            "Drück am Ende jedes Kapitels einfach
            <b><<curKeyList[M_SEL][1].toUpper()>></b>, um zum nächsten
            Kapitel zu gelangen, oder <b><<curKeyList[M_PREV][1].toUpper()>></b>,
            um zur Liste der Kapitel zurückzukehren. ";
        else
            "Um durch die Kapitel zu blättern, klick auf die Links oder
            benutze die Pfeiltasten nach links und rechts. ";
    }
;

+ InstructionsMenu 'Befehle eingeben' ->(&showCommandsChapter);
+ InstructionsMenu 'Abkürzungen' ->(&showAbbrevChapter);
+ InstructionsMenu 'Sich bewegen' ->(&showTravelChapter);
+ InstructionsMenu 'Mit Gegenständen umgehen' ->(&showObjectsChapter);
+ InstructionsMenu 'Mit anderen Figuren umgehen'
    ->(&showConversationChapter);
+ InstructionsMenu 'Zeit' ->(&showTimeChapter);
+ InstructionsMenu 'Speichern und Laden' ->(&showSaveRestoreChapter);
+ InstructionsMenu 'Weitere besondere Befehle' ->(&showSpecialCmdChapter);
+ InstructionsMenu 'Unbekannte Wörter' ->(&showUnknownWordsChapter);
+ InstructionsMenu 'Unklare Befehle' ->(&showAmbiguousCmdChapter);
+ InstructionsMenu 'Fortgeschrittene Befehlsformen'
    ->(&showAdvancedCmdChapter);
+ InstructionsMenu 'Ein paar Tipps' ->(&showTipsChapter);

#endif /* INSTRUCTIONS_MENU */

