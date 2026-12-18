#charset "utf-8"

/*
 *   Copyright (c) 2000, 2006 Michael J. Roberts.  All Rights Reserved.
 *
 *   TADS 3 Library - "neutral" messages for German
 *
 *   This module provides standard library messages with a parser/narrator
 *   that's as invisible (neutral) as possible.  These messages are designed
 *   to reduce the presence of the computer as mediator in the story, to
 *   give the player the most direct contact that we can with the scenario.
 *
 *   The parser almost always refers to itself in the third person (by
 *   calling itself something like "die Geschichte") rather than in the
 *   first person, and, whenever possible, avoids referring to itself in the
 *   first place.  The player character is addressed as "du", in the
 *   present tense.
 *
 *   The messages use the German message parameters of de_de.t: {der dobj},
 *   {den dobj}, {dem dobj} name an object with the definite article in a
 *   case, {ein dobj}, {einen dobj} with the indefinite article, {er dobj},
 *   {ihn dobj}, {ihm dobj} give the pronoun, {du}, {dich}, {dir} the actor,
 *   and verbs such as {ist} or {kannst/kann/können} agree with their
 *   subject.  The past tense isn't supported by these messages.
 */

#include "adv3.h"
#include "de_de.h"

/* ------------------------------------------------------------------------ */
/*
 *   Build a message parameter string with the given parameter type and
 *   name.
 *
 *   This is useful when we have a name from a variable, and we need to
 *   build the message substitution string for embedding in a larger
 *   string.  We can't just embed the name variable using <<var>>, because
 *   that would process the output piecewise - the output filter needs to
 *   see the whole {typ var} expression in one go.  So, instead of writing
 *   this:
 *
 *.     {Der <<var>>} {ist} ...
 *
 *   write this:
 *
 *.     <<buildParam('Der', var)>> {ist} ...
 */
buildParam(typeString, nm)
{
    return '{' + typeString + ' ' + nm + '}';
}

/*
 *   Synthesize a message parameter, and build it into a parameter string
 *   with the given substitution type.
 *
 *   For example, buildSynthParam('der', obj) returns '{der xxx}', where
 *   'xxx' is a synthesized message parameter name (created using
 *   gSynthMessageParam) for the object obj.
 */
buildSynthParam(typeString, obj)
{
    return '{' + typeString + ' ' + gSynthMessageParam(obj) + '}';
}


/* ------------------------------------------------------------------------ */
/*
 *   Library Messages
 */
libMessages: MessageHelper
    /*
     *   The interrogative pronoun for persons in the accusative, which
     *   the library uses for question words in verbPhrase strings.
     */
    whomPronoun = 'wen'

    /*
     *   Flag: offer an explanation of the "OOPS" command when it first
     *   comes up.  We'll only show this the first time the player enters
     *   an unknown word.  If you never want to offer this message at all,
     *   simply set this flag to nil initially.
     *
     *   See also oopsNote() below.
     */
    offerOopsNote = true

    /*
     *   some standard commands for insertion into <a> tags - these are in
     *   the messages so they can translated along with the command set
     */
    commandLookAround = 'schau'
    commandFullScore = 'alle punkte'

    /* announce a completely remapped action */
    announceRemappedAction(action)
    {
        return '<./p0>\n<.assume>' + action.getParticiplePhrase()
            + '<./assume>\n';
    }

    /*
     *   Get a string to announce an implicit action.  This announces the
     *   current global action.  'ctx' is an ImplicitAnnouncementContext
     *   object describing the context in which the message is being
     *   displayed.
     */
    announceImplicitAction(action, ctx)
    {
        /* build the announcement from the basic verb phrase */
        return ctx.buildImplicitAnnouncement(action.getImplicitPhrase(ctx));
    }

    /*
     *   Announce a silent implied action.  This allows an implied action
     *   to work exactly as normal (including the suppression of a default
     *   response message), but without any announcement of the implied
     *   action.
     */
    silentImplicitAction(action, ctx) { return ''; }

    /*
     *   Get a string to announce that we're implicitly moving an object to
     *   a bag of holding to make room for taking something new.  If
     *   'trying' is true, it means we want to phrase the message as merely
     *   trying the action, not actually performing it.
     */
    announceMoveToBag(action, ctx)
    {
        /* build the announcement, adding an explanation */
        return ctx.buildImplicitAnnouncement(
            action.getImplicitPhrase(ctx) + ', um Platz zu schaffen');
    }

    /* show a library credit (for a CREDITS listing) */
    showCredit(name, byline) { "<<name>> <<byline>>"; }

    /* show a library version number (for a VERSION listing) */
    showVersion(name, version) { "<<name>> Version <<version>>"; }

    /* there's no "about" information in this game */
    noAboutInfo = "<.parser>Zu dieser Geschichte gibt es keine
        Informationen.<./parser> "

    /*
     *   Show a list state name - this is extra state information that we
     *   show for an object in a listing involving the object.  For
     *   example, a light source might add a state like "(leuchtend)".  We
     *   simply show the list state name in parentheses.
     */
    showListState(state) { " (<<state>>)"; }

    /* a set of equivalents are all in a given state */
    allInSameListState(lst, stateName)
        { " (<<lst.length() == 2 ? 'beide' : 'alle'>> <<stateName>>)"; }

    /* generic long description of a Thing from a distance */
    distantThingDesc(obj)
    {
        gMessageParams(obj);
        "{Der obj} {ist} zu weit weg, um Einzelheiten zu erkennen. ";
    }

    /* generic long description of a Thing under obscured conditions */
    obscuredThingDesc(obj, obs)
    {
        gMessageParams(obj, obs);
        "{Du} {kannst/kann/können} durch {den obs} keine Einzelheiten
        erkennen. ";
    }

    /* generic "listen" description of a Thing at a distance */
    distantThingSoundDesc(obj)
        { "{Du} {kannst/kann/können} aus dieser Entfernung keine
          Einzelheiten hören. "; }

    /* generic obscured "listen" description */
    obscuredThingSoundDesc(obj, obs)
    {
        gMessageParams(obj, obs);
        "{Du} {kannst/kann/können} durch {den obs} keine Einzelheiten
        hören. ";
    }

    /* generic "smell" description of a Thing at a distance */
    distantThingSmellDesc(obj)
        { "{Du} {kannst/kann/können} aus dieser Entfernung nicht
          viel riechen. "; }

    /* generic obscured "smell" description */
    obscuredThingSmellDesc(obj, obs)
    {
        gMessageParams(obj, obs);
        "{Du} {kannst/kann/können} durch {den obs} nicht viel riechen. ";
    }

    /* generic "taste" description of a Thing */
    thingTasteDesc(obj)
    {
        gMessageParams(obj);
        "{Er obj} {schmeckst/schmeckt/schmecken} ungefähr so, wie
        {du} es erwartet {hast}. ";
    }

    /* generic "feel" description of a Thing */
    thingFeelDesc(obj)
        { "{Du} {fühlst/fühlt/fühlen} nichts Ungewöhnliches. "; }

    /* obscured "read" description */
    obscuredReadDesc(obj)
    {
        gMessageParams(obj);
        "{Du} {kannst/kann/können} {den obj} nicht gut genug sehen, um
        {ihn obj} zu lesen. ";
    }

    /* dim light "read" description */
    dimReadDesc(obj)
    {
        gMessageParams(obj);
        "Es ist nicht hell genug, um {den obj} zu lesen. ";
    }

    /* lit/unlit match description */
    litMatchDesc(obj) { "\^<<obj.nameIs>> angezündet. "; }
    unlitMatchDesc(obj) { "\^<<obj.nameIs>> ein gewöhnliches Streichholz. "; }

    /* lit candle description */
    litCandleDesc(obj) { "\^<<obj.nameIs>> angezündet. "; }

    /*
     *   Prepositional phrases for putting objects into different types of
     *   objects.
     */
    putDestContainer(obj) { return obj.prepAkkName('in'); }
    putDestSurface(obj) { return obj.prepAkkName('auf'); }
    putDestUnder(obj) { return obj.prepAkkName('unter'); }
    putDestBehind(obj) { return obj.prepAkkName('hinter'); }
    putDestFloor(obj) { return obj.prepAkkName('auf'); }
    putDestRoom(obj) { return obj.prepAkkName('in'); }

    /* the list separator character in the middle of a list */
    listSepMiddle = ", "

    /* the list separator character for a two-element list */
    listSepTwo = " und "

    /* the list separator for the end of a list of at least three elements */
    listSepEnd = " und "

    /*
     *   the list separator for the middle of a long list (a list with
     *   embedded lists not otherwise set off, such as by parentheses)
     */
    longListSepMiddle = "; "

    /* the list separator for a two-element list of sublists */
    longListSepTwo = "; und "

    /* the list separator for the end of a long list */
    longListSepEnd = "; und "

    /* show the basic score message */
    showScoreMessage(points, maxPoints, turns)
    {
        "In <<turns>> Z<<turns == 1 ? 'ug' : 'ügen'>> hast du
        <<points>> von <<maxPoints>> möglichen Punkt<<
          maxPoints == 1 ? '' : 'en'>> erreicht. ";
    }

    /* show the basic score message with no maximum */
    showScoreNoMaxMessage(points, turns)
    {
        "In <<turns>> Z<<turns == 1 ? 'ug' : 'ügen'>> hast du
        <<points>> Punkt<<points == 1 ? '' : 'e'>> erreicht. ";
    }

    /* show the full message for a given score rank string */
    showScoreRankMessage(msg) { "Damit bist du <<msg>>. "; }

    /*
     *   show the list prefix for the full score listing; this is shown on
     *   a line by itself before the list of full score items, shown
     *   indented and one item per line
     */
    showFullScorePrefix = "Deine Punkte setzen sich zusammen aus:"

    /*
     *   show the item prefix, with the number of points, for a full score
     *   item - immediately after this is displayed, we'll display the
     *   description message for the achievement
     */
    fullScoreItemPoints(points)
    {
        "<<points>> Punkt<<points == 1 ? '' : 'e'>> für ";
    }

    /* score change - first notification */
    firstScoreChange(delta)
    {
        scoreChange(delta);
        scoreChangeTip.showTip();
    }

    /* score change - notification other than the first time */
    scoreChange(delta)
    {
        "<.commandsep><.notification><<
        basicScoreChange(delta)>><./notification> ";
    }

    /*
     *   basic score change notification message - this is an internal
     *   service routine for scoreChange and firstScoreChange
     */
    basicScoreChange(delta)
    {
        "Dein <<aHref(commandFullScore, 'Punktestand', 'Alle Punkte zeigen')>>
        hat sich gerade um <<spellInt(delta > 0 ? delta : -delta)>>
        Punkt<<delta is in (1, -1) ? '' : 'e'>>
        <<delta > 0 ? 'erhöht' : 'verringert'>>.";
    }

    /* acknowledge turning tips on or off */
    acknowledgeTipStatus(stat)
    {
        "<.parser>Tipps sind jetzt <<stat ? 'ein' :
            'aus'>>geschaltet.<./parser> ";
    }

    /* describe the tip mode setting */
    tipStatusShort(stat)
    {
        "TIPPS <<stat ? 'EIN' : 'AUS'>>";
    }

    /* get the string to display for a footnote reference */
    footnoteRef(num)
    {
        /* set up a hyperlink for the note that enters the "note n" command */
        return '<sup>[<<aHref('fußnote ' + num, toString(num))>>]</sup>';
    }

    /* first footnote notification */
    firstFootnote()
    {
        footnotesTip.showTip();
    }

    /* there is no such footnote as the given number */
    noSuchFootnote(num)
    {
        "<.parser>Die Geschichte hat nie auf eine solche Fußnote
        verwiesen.<./parser> ";
    }

    /* show the current footnote status */
    showFootnoteStatus(stat)
    {
        "Die aktuelle Einstellung ist FUSSNOTEN ";
        switch(stat)
        {
        case FootnotesOff:
            "AUS, womit alle Verweise auf Fußnoten verborgen sind.
            Gib <<aHref('fußnoten mittel', 'FUSSNOTEN MITTEL',
                        'Fußnoten auf Mittel setzen')>> ein, um Verweise
            auf Fußnoten zu zeigen, die du noch nicht gelesen hast, oder
            <<aHref('fußnoten alle', 'FUSSNOTEN ALLE',
                    'Fußnoten auf Alle setzen')>>, um alle Verweise zu
            zeigen. ";
            break;

        case FootnotesMedium:
            "MITTEL, womit Verweise auf ungelesene Fußnoten gezeigt und
            Verweise auf schon gelesene verborgen werden.  Gib
            <<aHref('fußnoten aus', 'FUSSNOTEN AUS',
                    'Fußnoten ausschalten')>> ein, um alle Verweise zu
            verbergen, oder <<aHref('fußnoten alle', 'FUSSNOTEN ALLE',
                                    'Fußnoten auf Alle setzen')>>, um jeden
            Verweis zu zeigen, auch auf schon gelesene Fußnoten. ";
            break;

        case FootnotesFull:
            "ALLE, womit jeder Verweis auf eine Fußnote gezeigt wird, auch
            auf schon gelesene.  Gib <<aHref('fußnoten mittel',
            'FUSSNOTEN MITTEL', 'Fußnoten auf Mittel setzen')>> ein, um nur
            Verweise auf ungelesene Fußnoten zu zeigen, oder <<
              aHref('fußnoten aus', 'FUSSNOTEN AUS', 'Fußnoten ausschalten')>>,
            um alle Verweise zu verbergen. ";
            break;
        }
    }

    /* acknowledge a change in the footnote status */
    acknowledgeFootnoteStatus(stat)
    {
        "<.parser>Die Einstellung ist jetzt
        <<shortFootnoteStatus(stat)>>.<./parser> ";
    }

    /* show the footnote status, in short form */
    shortFootnoteStatus(stat)
    {
        "FUSSNOTEN <<
          stat == FootnotesOff ? 'AUS'
          : stat == FootnotesMedium ? 'MITTEL'
          : 'ALLE' >>";
    }

    /*
     *   Show the main command prompt.
     *   
     *   'which' is one of the rmcXxx phase codes indicating what kind of
     *   command we're reading.  This default implementation shows the
     *   same prompt for every type of input, but games can use the
     *   'which' value to show different prompts for different types of
     *   queries, if desired.  
     */
    mainCommandPrompt(which) { "\b&gt;"; }

    /*
     *   Show a pre-resolved error message string.  This simply displays
     *   the given string.  
     */
    parserErrorString(actor, msg) { say(msg); }

    /* show the response to an empty command line */
    emptyCommandResponse = "<.parser>Wie bitte?<./parser> "

    /* invalid token (i.e., punctuation) in command line */
    invalidCommandToken(ch)
    {
        "<.parser>Die Geschichte weiß nicht, was sie mit dem Zeichen
        &sbquo;<<ch>>&lsquo; in einem Befehl anfangen soll.<./parser> ";
    }

    /*
     *   Command group prefix - this is displayed after a command line and
     *   before the first command results shown after the command line.
     *   
     *   By default, we'll show the "zero-space paragraph" marker, which
     *   acts like a paragraph break in that it swallows up immediately
     *   following paragraph breaks, but doesn't actually add any space.
     *   This will ensure that we don't add any space between the command
     *   input line and the next text.  
     */
    commandResultsPrefix = '<.p0>'

    /*
     *   Command "interruption" group prefix.  This is displayed after an
     *   interrupted command line - a command line editing session that
     *   was interrupted by a timeout event - just before the text that
     *   interrupted the command line.
     *   
     *   By default, we'll show a paragraph break here, to set off the
     *   interrupting text from the command line under construction.  
     */
    commandInterruptionPrefix = '<.p>'

    /*
     *   Command separator - this is displayed after the results from a
     *   command when another command is about to be executed without any
     *   more user input.  That is, when a command line contains more than
     *   one command, this message is displayed between each successive
     *   command, to separate the results visually.
     *   
     *   This is not shown before the first command results after a
     *   command input line, and is not shown after the last results
     *   before a new input line.  Furthermore, this is shown only between
     *   adjacent commands for which output actually occurs; if a series
     *   of commands executes without any output, we won't show any
     *   separators between the silent commands.
     *   
     *   By default, we'll just start a new paragraph.  
     */
    commandResultsSeparator = '<.p>'

    /*
     *   "Complex" result separator - this is displayed between a group of
     *   messages for a "complex" result set and adjoining messages.  A
     *   command result list is "complex" when it's built up out of
     *   several generated items, such as object identification prefixes
     *   or implied command prefixes.  We use additional visual separation
     *   to set off these groups of messages from adjoining messages,
     *   which is especially important for commands on multiple objects,
     *   where we would otherwise have several results shown together.  By
     *   default, we use a paragraph break.  
     */
    complexResultsSeparator = '<.p>'

    /*
     *   Internal results separator - this is displayed to visually
     *   separate the results of an implied command from the results for
     *   the initiating command, which are shown after the results from
     *   the implied command.  By default, we show a paragraph break.
     */
    internalResultsSeparator = '<.p>'

    /*
     *   Command results suffix - this is displayed just before a new
     *   command line is about to be read if any command results have been
     *   shown since the last command line.
     *   
     *   By default, we'll show nothing extra.  
     */
    commandResultsSuffix = ''

    /*
     *   Empty command results - this is shown when we read a command line
     *   and then go back and read another without having displaying
     *   anything.
     *   
     *   By default, we'll return a message indicating that nothing
     *   happened.  
     */
    commandResultsEmpty = 'Nichts Offensichtliches geschieht.<.p>'

    /*
     *   Intra-command report separator.  This is used to separate report
     *   messages within a single command's results.  By default, we show
     *   a paragraph break.  
     */
    intraCommandSeparator = '<.p>'

    /*
     *   separator for "smell" results - we ordinarily show each item's
     *   odor description as a separate paragraph 
     */
    smellDescSeparator()
    {
        "<.p>";
    }

    /*
     *   separator for "listen" results 
     */
    soundDescSeparator()
    {
        "<.p>";
    }

    /* a command was issued to a non-actor */
    cannotTalkTo(targetActor, issuingActor)
    {
        "Mit <<targetActor.demName>> <<issuingActor.verbForm(
            ['kannst', 'kann', 'können'])>> <<issuingActor.erName>>
        nicht reden. ";
    }

    /* greeting actor while actor is already talking to us */
    alreadyTalkingTo(actor, greeter)
    {
        "\^<<greeter.derName>> <<greeter.verbForm(['redest', 'redet',
            'reden'])>> schon mit <<actor.demName>>. ";
    }

    /* no topics to suggest when we're not talking to anyone */
    noTopicsNotTalking = "<.parser>{Du} {redest/redet/reden} gerade mit
                          niemandem.<./parser> "

    /*
     *   Show a note about the OOPS command.  This is, by default, added
     *   to the "I don't know that word" error the first time that error
     *   occurs.  
     */
    oopsNote()
    {
        oopsTip.showTip();
    }

    /* can't use OOPS right now */
    oopsOutOfContext = "<.parser>Mit OOPS kannst du einen Tippfehler nur
        direkt verbessern, nachdem die Geschichte auf ein Wort hingewiesen
        hat, das sie nicht kennt.<./parser> "

    /* OOPS in context, but without the word to correct */
    oopsMissingWord = "<.parser>Um mit OOPS einen Tippfehler zu
        verbessern, schreib das richtige Wort hinter OOPS, zum Beispiel
        OOPS BUCH.<./parser> "

    /* acknowledge setting VERBOSE mode (true) or TERSE mode (nil) */
    acknowledgeVerboseMode(verbose)
    {
        if (verbose)
            "<.parser>Der ausführliche Modus (AUSFÜHRLICH) ist jetzt
            eingeschaltet.<./parser> ";
        else
            "<.parser>Der knappe Modus (KNAPP) ist jetzt
            eingeschaltet.<./parser> ";
    }

    /* show the current VERBOSE setting, in short form */
    shortVerboseStatus(stat) { "Modus <<stat ? 'AUSFÜHRLICH' : 'KNAPP'>>"; }

    /* show the current score notify status */
    showNotifyStatus(stat)
    {
        "<.parser>Hinweise auf den Punktestand sind
        zurzeit <<stat ? 'ein' : 'aus'>>geschaltet.<./parser> ";
    }

    /* show the current score notify status, in short form */
    shortNotifyStatus(stat) { "HINWEISE <<stat ? 'EIN' : 'AUS'>>"; }

    /* acknowledge a change in the score notification status */
    acknowledgeNotifyStatus(stat)
    {
        "<.parser>Hinweise auf den Punktestand sind jetzt
        <<stat ? 'ein' : 'aus'>>geschaltet.<./parser> ";
    }

    /*
     *   Announce the current object of a set of multiple objects on which
     *   we're performing an action.  This is used to tell the player
     *   which object we're acting upon when we're iterating through a set
     *   of objects specified in a command targeting multiple objects.  
     */
    announceMultiActionObject(obj, whichObj, action)
    {
        /* 
         *   get the display name - we only need to differentiate this
         *   object from the other objects in the iteration 
         */
        local nm = obj.getAnnouncementDistinguisher(
            action.getResolvedObjList(whichObj)).name(obj);

        /* build the announcement */
        return '<./p0>\n<.announceObj>' + nm + ':<./announceObj> <.p0>';
    }

    /*
     *   Announce a singleton object that we selected from a set of
     *   ambiguous objects.  This is used when we disambiguate a command
     *   and choose an object over other objects that are also logical but
     *   are less likely.  In such cases, it's courteous to tell the
     *   player what we chose, because it's possible that the user meant
     *   one of the other logical objects - announcing this type of choice
     *   helps reduce confusion by making it immediately plain to the
     *   player when we make a choice other than what they were thinking.  
     */
    announceAmbigActionObject(obj, whichObj, action)
    {
        /* 
         *   get the display name - distinguish the object from everything
         *   else in scope, since we chose from a set of ambiguous options 
         */
        local nm = obj.getAnnouncementDistinguisher(gActor.scopeList())
            .theName(obj);

        /* announce the object in "assume" style, ending with a newline */
        return '<.assume>' + nm + '<./assume>\n';
    }

    /*
     *   Announce a singleton object we selected as a default for a
     *   missing noun phrase.
     *   
     *   'resolvedAllObjects' indicates where we are in the command
     *   processing: this is true if we've already resolved all of the
     *   other objects in the command, nil if not.  We use this
     *   information to get the phrasing right according to the situation.
     */
    announceDefaultObject(obj, whichObj, action, resolvedAllObjects)
    {
        /*
         *   put the action's default-object message in "assume" style,
         *   and start a new line after it 
         */
        return '<.assume>'
            + action.announceDefaultObject(obj, whichObj, resolvedAllObjects)
            + '<./assume>\n';
    }

    /* 'again' used with no prior command */
    noCommandForAgain()
    {
        "<.parser>Es gibt nichts zu wiederholen.<./parser> ";
    }

    /* 'again' cannot be directed to a different actor */
    againCannotChangeActor()
    {
        "<.parser>Um einen Befehl wie <q>Schildkröte, geh nach Norden</q>
        zu wiederholen, sag einfach <q>nochmal</q>, nicht
        <q>Schildkröte, nochmal</q>.<./parser> ";
    }

    /* 'again': can no longer talk to target actor */
    againCannotTalkToTarget(issuer, target)
    {
        "\^<<issuer.derName>> <<issuer.verbForm(['kannst', 'kann', 'können'])
        >> diesen Befehl nicht wiederholen. ";
    }

    /* the last command cannot be repeated in the present context */
    againNotPossible(issuer)
    {
        "Dieser Befehl lässt sich jetzt nicht wiederholen. ";
    }

    /* system actions cannot be directed to non-player characters */
    systemActionToNPC()
    {
        "<.parser>Dieser Befehl kann nicht an eine andere Figur der
        Geschichte gerichtet werden.<./parser> ";
    }

    /* confirm that we really want to quit */
    confirmQuit()
    {
        "Willst du wirklich aufhören?\ (<<aHref('j', 'J', 'Beenden
        bestätigen')>> heißt ja) >\ ";
    }

    /*
     *   QUIT message.  We display this to acknowledge an explicit player
     *   command to quit the game.  This is the last message the game
     *   displays on the way out; there is no need to offer any options at
     *   this point, because the player has decided to exit the game.
     *   
     *   By default, we show nothing; games can override this to display an
     *   acknowledgment if desired.  Note that this isn't a general
     *   end-of-game 'goodbye' message; the library only shows this to
     *   acknowledge an explicit QUIT command from the player.  
     */
    okayQuitting() { }

    /*
     *   "not terminating" confirmation - this is displayed when the
     *   player doesn't acknowledge a 'quit' command with an affirmative
     *   response to our confirmation question 
     */
    notTerminating()
    {
        "<.parser>Die Geschichte geht weiter.<./parser> ";
    }

    /* confirm that they really want to restart */
    confirmRestart()
    {
        "Willst du wirklich von vorn anfangen?\ (<<aHref('J', 'J',
        'Neustart bestätigen')>> heißt ja) >\ ";
    }

    /* "not restarting" confirmation */
    notRestarting() { "<.parser>Die Geschichte geht weiter.<./parser> "; }

    /*
     *   Show a game-finishing message - we use the conventional "*** You
     *   have won! ***" format that text games have been using since the
     *   dawn of time. 
     */
    showFinishMsg(msg) { "<.p>*** <<msg>>\ ***<.p>"; }

    /* standard game-ending messages for the common outcomes */
    finishDeathMsg = 'DU BIST GESTORBEN'
    finishVictoryMsg = 'DU HAST GEWONNEN'
    finishFailureMsg = 'DU HAST VERLOREN'
    finishGameOverMsg = 'SPIEL VORBEI'

    /*
     *   Get the save-game file prompt.  Note that this must return a
     *   single-quoted string value, not display a value itself, because
     *   this prompt is passed to inputFile(). 
     */
    getSavePrompt = 'Spielstand in Datei speichern'

    /* get the restore-game prompt */
    getRestorePrompt = 'Spielstand aus Datei laden'

    /* successfully saved */
    saveOkay() { "<.parser>Gespeichert.<./parser> "; }

    /* save canceled */
    saveCanceled() { "<.parser>Abgebrochen.<./parser> "; }

    /* saved failed due to a file write or similar error */
    saveFailed(exc)
    {
        "<.parser>Fehlgeschlagen; vielleicht ist auf deinem Computer
        nicht genug Platz, oder du darfst diese Datei nicht
        schreiben.<./parser> ";
    }

    /* save failed due to storage server request error */
    saveFailedOnServer(exc)
    {
        "<.parser>Fehlgeschlagen, weil es ein Problem mit dem
        Speicherserver gab:
        <<makeSentence(exc.errMsg)>><./parser>";
    }

    /* 
     *   make an error message into a sentence, by capitalizing the first
     *   letter and adding a period at the end if it doesn't already have
     *   one 
     */
    makeSentence(msg)
    {
        return rexReplace(
            ['^<space>*[a-z]', '(?<=[^.?! ])<space>*$'], msg,
            [{m: m.toUpper()}, '.']);
    }

    /* note that we're restoring at startup via a saved-position launch */
    noteMainRestore() { "<.parser>Lade den Spielstand...<./parser>\n"; }

    /* successfully restored */
    restoreOkay() { "<.parser>Geladen.<./parser> "; }

    /* restore canceled */
    restoreCanceled() { "<.parser>Abgebrochen.<./parser> "; }

    /* restore failed due to storage server request error */
    restoreFailedOnServer(exc)
    {
        "<.parser>Fehlgeschlagen, weil es ein Problem mit dem
        Speicherserver gab:
        <<makeSentence(exc.errMsg)>><./parser>";
    }

    /* restore failed because the file was not a valid saved game file */
    restoreInvalidFile()
    {
        "<.parser>Fehlgeschlagen: Das ist keine gültige
        Spielstanddatei.<./parser> ";
    }

    /* restore failed because the file was corrupted */
    restoreCorruptedFile()
    {
        "<.parser>Fehlgeschlagen: Diese Spielstanddatei scheint beschädigt
        zu sein.  Das kann passieren, wenn ein anderes Programm die Datei
        verändert hat, wenn sie nicht binär zwischen Computern kopiert
        wurde oder wenn der Datenträger beschädigt ist.<./parser> ";
    }

    /* restore failed because the file was for the wrong game or version */
    restoreInvalidMatch()
    {
        "<.parser>Fehlgeschlagen: Die Datei wurde nicht von dieser
        Geschichte gespeichert (oder von einer Version, die nicht zu
        dieser passt).<./parser> ";
    }

    /* restore failed for some reason other than those distinguished above */
    restoreFailed(exc)
    {
        "<.parser>Fehlgeschlagen: Der Spielstand konnte nicht geladen
        werden.<./parser> ";
    }

    /* error showing the input file dialog (or character-mode equivalent) */
    filePromptFailed()
    {
        "<.parser>Beim Abfragen des Dateinamens ist ein Systemfehler
        aufgetreten.  Vielleicht ist der Speicher deines Computers knapp,
        oder es gibt ein Problem mit seiner Einrichtung.<./parser> ";
    }

    /* error showing the input file dialog, with a system error message */
    filePromptFailedMsg(msg)
    {
        "<.parser>Fehlgeschlagen: <<makeSentence(msg)>><./parser> ";
    }

    /* Web UI inputFile error: uploaded file is too large */
    webUploadTooBig = 'Die gewählte Datei ist zu groß zum Hochladen.'

    /* PAUSE prompt */
    pausePrompt()
    {
        "<.parser>Die Geschichte ist angehalten.  Drück die Leertaste,
        wenn du weiterspielen willst, oder die Taste &sbquo;S&lsquo;, um
        den Spielstand zu speichern.<./parser><.p>";
    }

    /* saving from within a pause */
    pauseSaving()
    {
        "<.parser>Speichere die Geschichte...<./parser><.p>";
    }

    /* PAUSE ended */
    pauseEnded()
    {
        "<.parser>Die Geschichte geht weiter.<./parser> ";
    }

    /* acknowledge starting an input script */
    inputScriptOkay(fname)
    {
        "<.parser>Lese Befehle aus <q><<
          File.getRootName(fname).htmlify()>></q>...<./parser>\n ";
    }

    /* error opening input script */
    inputScriptFailed = "<.parser>Fehlgeschlagen; die Befehlsdatei
        konnte nicht geöffnet werden.<./parser> "
        
    /* exception opening input script */
    inputScriptFailedException(exc)
    {
        "<.parser>Fehlgeschlagen; <<exc.displayException>><./parser> ";
    }

    /* get the scripting inputFile prompt message */
    getScriptingPrompt = 'Bitte wähle einen Namen für die neue Mitschrift'

    /* acknowledge scripting on */
    scriptingOkay()
    {
        "<.parser>Die Mitschrift wird in der Datei gespeichert.
        Gib <<aHref('mitschrift aus', 'MITSCHRIFT AUS',
                    'Mitschrift beenden')>> ein, um sie zu beenden.
        <./parser> ";
    }

    scriptingOkayWebTemp()
    {
        "<.parser>Die Mitschrift wird gespeichert.  Gib
        <<aHref('mitschrift aus', 'MITSCHRIFT AUS', 'Mitschrift beenden')>>
        ein, um sie zu beenden und die gespeicherte Mitschrift
        herunterzuladen.<./parser> ";
    }

    /* scripting failed */
    scriptingFailed = "<.parser>Fehlgeschlagen; beim Öffnen der Datei für
        die Mitschrift ist ein Fehler aufgetreten.<./parser> "

    /* scripting failed with an exception */
    scriptingFailedException(exc)
    {
        "<.parser>Fehlgeschlagen; <<exc.displayException>><./parser>";
    }

    /* acknowledge cancellation of script file dialog */
    scriptingCanceled = "<.parser>Abgebrochen.<./parser> "

    /* acknowledge scripting off */
    scriptOffOkay = "<.parser>Mitschrift beendet.<./parser> "

    /* SCRIPT OFF ignored because we're not in a script file */
    scriptOffIgnored = "<.parser>Zurzeit läuft keine
                        Mitschrift.<./parser> "

    /* get the RECORD prompt */
    getRecordingPrompt = 'Bitte wähle einen Namen für die neue Befehlsdatei'

    /* acknowledge recording on */
    recordingOkay = "<.parser>Die Befehle werden jetzt aufgezeichnet.  Gib
                     <<aHref('aufzeichnung aus', 'AUFZEICHNUNG AUS',
                             'Aufzeichnung beenden')>>
                     ein, um die Aufzeichnung zu beenden.<./parser> "

    /* recording failed */
    recordingFailed = "<.parser>Fehlgeschlagen; beim Öffnen der
        Befehlsdatei ist ein Fehler aufgetreten.<./parser> "

    /* recording failed with exception */
    recordingFailedException(exc)
    {
        "<.parser>Fehlgeschlagen; <<exc.displayException()>><./parser> ";
    }

    /* acknowledge cancellation */
    recordingCanceled = "<.parser>Abgebrochen.<./parser> "

    /* recording turned off */
    recordOffOkay = "<.parser>Aufzeichnung der Befehle beendet.<./parser> "

    /* RECORD OFF ignored because we're not recording commands */
    recordOffIgnored = "<.parser>Zurzeit werden keine Befehle
                        aufgezeichnet.<./parser> "

    /* REPLAY prompt */
    getReplayPrompt = 'Bitte wähle die Befehlsdatei, die abgespielt
                       werden soll'

    /* REPLAY file selection canceled */
    replayCanceled = "<.parser>Abgebrochen.<./parser> "

    /* undo command succeeded */
    undoOkay(actor, cmd)
    {
        "<.parser>Ein Zug wird zurückgenommen: <q>";

        /* show the target actor prefix, if an actor was specified */
        if (actor != nil)
            "<<actor>>, ";

        /* show the command */
        "<<cmd>></q>.<./parser><.p>";
    }

    /* undo command failed */
    undoFailed()
    {
        "<.parser>Es lässt sich nichts mehr
        zurücknehmen.<./parser> ";
    }

    /* comment accepted, with or without transcript recording in effect */
    noteWithScript = "<.parser>Kommentar festgehalten.<./parser> "
    noteWithoutScript = "<.parser>Kommentar <b>nicht</b>
        festgehalten.<./parser> "

    /* on the first comment without transcript recording, warn about it */
    noteWithoutScriptWarning = "<.parser>Kommentar <b>nicht</b>
        festgehalten.  Gib <<aHref('mitschrift', 'MITSCHRIFT',
                                   'Mitschrift beginnen')
          >> ein, wenn du eine Mitschrift beginnen willst.<./parser> "

    /* invalid finishGame response */
    invalidFinishOption(resp)
    {
        "\bDas ist keine der Möglichkeiten. ";
    }

    /* acknowledge new "exits on/off" status */
    exitsOnOffOkay(stat, look)
    {
        if (stat && look)
            "<.parser>Die Ausgänge werden jetzt in der Statuszeile und in
            jeder Raumbeschreibung gezeigt.<./parser> ";
        else if (!stat && !look)
            "<.parser>Die Ausgänge werden weder in der Statuszeile noch in
            der Raumbeschreibung gezeigt.<./parser> ";
        else
            "<.parser>Die Ausgänge werden <<stat ? '' : 'nicht '>>in der
            Statuszeile gezeigt und <<look ? '' : 'nicht '>>in den
            Raumbeschreibungen.<./parser> ";
    }

    /* explain how to turn exit display on and off */
    explainExitsOnOff()
    {
        exitsTip.showTip();
    }

    /* describe the current EXITS settings */
    currentExitsSettings(statusLine, roomDesc)
    {
        "AUSGÄNGE ";
        if (statusLine && roomDesc)
            "EIN";
        else if (statusLine)
            "STATUSZEILE";
        else if (roomDesc)
            "SCHAU";
        else
            "AUS";
    }

    /* acknowledge HINTS OFF */
    hintsDisabled = '<.parser>Die Hilfen sind jetzt abgeschaltet.<./parser> '

    /* rebuff a request for hints when they've been previously disabled */
    sorryHintsDisabled = '<.parser>Die Hilfen sind auf deinen Wunsch für
        diese Sitzung abgeschaltet.  Wenn du es dir anders überlegt hast,
        musst du den Spielstand speichern, den TADS-Interpreter beenden und
        neu starten.<./parser> '

    /* this game has no hints */
    hintsNotPresent = '<.parser>Diese Geschichte hat leider keine
                       eingebauten Hilfen.<./parser> '

    /* there are currently no hints available (but there might be later) */
    currentlyNoHints = '<.parser>Zurzeit gibt es leider keine Hilfen.
                        Versuch es später noch einmal.<./parser> '

    /* show the hint system warning */
    showHintWarning =
       "<.notification>Achtung: Manche mögen keine eingebauten Hilfen, weil
       die Versuchung, zu früh nachzusehen, groß ist, wenn die Hilfe so nah
       ist.  Wenn du deiner Willenskraft nicht traust, kannst du die Hilfen
       für den Rest dieser Sitzung mit <<aHref('hilfe aus', 'HILFE AUS')
       >> abschalten.  Wenn du die Hilfen jetzt sehen willst, gib
       <<aHref('hilfe', 'HILFE')>> ein.<./notification> "

    /* done with hints */
    hintsDone = '<.parser>Erledigt.<./parser> '

    /* optional command is not supported in this game */
    commandNotPresent = "<.parser>Diesen Befehl braucht man in dieser
                         Geschichte nicht.<./parser> "

    /* this game doesn't use scoring */
    scoreNotPresent = "<.parser>Diese Geschichte vergibt keine
                       Punkte.<./parser> "

    /* mention the FULL SCORE command */
    mentionFullScore()
    {
        fullScoreTip.showTip();
    }

    /* SAVE DEFAULTS successful */
    savedDefaults()
    {
        "<.parser>Deine Einstellungen sind als Voreinstellungen für neue
        Spiele gespeichert.  Die gespeicherten Einstellungen sind: ";

        /* show all of the settings */
        settingsUI.showAll();

        ".  Die meisten neueren Spiele übernehmen diese Einstellungen bei
        jedem Start (oder NEUSTART) von selbst, ältere Spiele aber
        nicht.<./parser> ";
    }

    /* RESTORE DEFAULTS successful */
    restoredDefaults()
    {
        "<.parser>Die gespeicherten Voreinstellungen gelten jetzt.  Die
        neuen Einstellungen sind: ";

        /* show all of the settings */
        settingsUI.showAll();

        ".<./parser> ";
    }

    /* show a separator for the settingsUI.showAll() list */
    settingsItemSeparator = "; "

    /* SAVE/RESTORE DEFAULTS not supported (old interpreter version) */
    defaultsFileNotSupported = "<.parser>Deine Version des
        TADS-Interpreters kann leider keine Voreinstellungen speichern oder
        laden.  Dafür brauchst du eine neuere Version.<./parser> "

    /* RESTORE DEFAULTS file open/read error */
    defaultsFileReadError(exc)
    {
        "<.parser>Beim Lesen der Datei mit den Voreinstellungen ist ein
        Fehler aufgetreten.  Die Voreinstellungen können nicht geladen
        werden.<./parser> ";
    }

    /* SAVE DEFAULTS file creation error */
    defaultsFileWriteError = "<.parser>Beim Schreiben der Datei mit den
        Voreinstellungen ist ein Fehler aufgetreten.  Die Voreinstellungen
        sind nicht gespeichert.  Vielleicht ist nicht genug Platz frei,
        oder du darfst die Datei nicht schreiben.<./parser> "

    /*
     *   Command key list for the menu system.  This uses the format
     *   defined for MenuItem.keyList in the menu system.  Keys must be
     *   given as lower-case in order to match input, since the menu
     *   system converts input keys to lower case before matching keys to
     *   this list.  
     *   
     *   Note that the first item in each list is what will be given in
     *   the navigation menu, which is why the fifth list contains 'ENTER'
     *   as its first item, even though this will never match a key press.
     */
    menuKeyList = [
                   ['q', 'b'],
                   ['z', 'p', '[left]', '[bksp]', '[esc]'],
                   ['o', '[up]'],
                   ['u', '[down]'],
                   ['ENTER', '\n', '[right]', ' ']
                  ]

    /* link title for 'previous menu' navigation link */
    prevMenuLink = '<font size=-1>Zurück</font>'

    /* link title for 'next topic' navigation link in topic lists */
    nextMenuTopicLink = '<font size=-1>Weiter</font>'

    /*
     *   main prompt text for text-mode menus - this is displayed each
     *   time we ask for a keystroke to navigate a menu in text-only mode 
     */
    textMenuMainPrompt(keylist)
    {
        "\bWähle die Nummer eines Themas, oder drück &sbquo;<<
        keylist[M_PREV][1]>>&lsquo; für das vorige Menü oder
        &sbquo;<<keylist[M_QUIT][1]>>&lsquo; zum Beenden:\ ";
    }

    /* prompt text for topic lists in text-mode menus */
    textMenuTopicPrompt()
    {
        "\bDrück die Leertaste für die nächste Zeile,
        &sbquo;<b>Z</b>&lsquo; für das vorige Menü oder
        &sbquo;<b>Q</b>&lsquo; zum Beenden.\b";
    }

    /*
     *   Position indicator for topic list items - this is displayed after
     *   a topic list item to show the current item number and the total
     *   number of items in the list, to give the user an idea of where
     *   they are in the overall list.  
     */
    menuTopicProgress(cur, tot) { " [<<cur>>/<<tot>>]"; }

    /*
     *   Message to display at the end of a topic list.  We'll display
     *   this after we've displayed all available items from a
     *   MenuTopicItem's list of items, to let the user know that there
     *   are no more items available.  
     */
    menuTopicListEnd = '[Ende]'

    /*
     *   Message to display at the end of a "long topic" in the menu
     *   system.  We'll display this at the end of the long topic's
     *   contents.  
     */
    menuLongTopicEnd = '[Ende]'

    /*
     *   instructions text for banner-mode menus - this is displayed in
     *   the instructions bar at the top of the screen, above the menu
     *   banner area 
     */
    menuInstructions(keylist, prevLink)
    {
        "<tab align=right ><b>\^<<keylist[M_QUIT][1]>></b>=Beenden <b>\^<<
        keylist[M_PREV][1]>></b>=Voriges Menü<br>
        <<prevLink != nil ? aHrefAlt('previous', prevLink, '') : ''>>
        <tab align=right ><b>\^<<keylist[M_UP][1]>></b>=Hoch <b>\^<<
        keylist[M_DOWN][1]>></b>=Runter <b>\^<<
        keylist[M_SEL][1]>></b>=Auswählen<br>";
    }

    /* show a 'next chapter' link */
    menuNextChapter(keylist, title, hrefNext, hrefUp)
    {
        "Weiter: <<aHref(hrefNext, title)>>;
        <b>\^<<keylist[M_PREV][1]>></b>=<<aHref(hrefUp, 'Menü')>>";
    }

    /*
     *   cannot reach (i.e., touch) an object that is to be manipulated in
     *   a command - this is a generic message used when we cannot
     *   identify the specific reason that the object is in scope but
     *   cannot be touched 
     */
    cannotReachObject(obj)
    {
        "{Du} {kannst/kann/können} <<obj.denName>> nicht erreichen. ";
    }

    /*
     *   cannot reach an object, because the object is inside the given
     *   container 
     */
    cannotReachContents(obj, loc)
    {
        gMessageParams(obj, loc);
        return '{Du} {kannst/kann/können} {den obj} nicht durch '
               + '{den loc} hindurch erreichen. ';
    }

    /* cannot reach an object because it's outisde the given container */
    cannotReachOutside(obj, loc)
    {
        gMessageParams(obj, loc);
        return '{Du} {kannst/kann/können} {den obj} nicht durch '
               + '{den loc} hindurch erreichen. ';
    }

    /* sound is coming from inside/outside a container */
    soundIsFromWithin(obj, loc)
    {
        "\^<<obj.derName>> <<obj.verbForm(['scheinst', 'scheint',
        'scheinen'])>> aus <<loc.demName>> zu kommen. ";
    }
    soundIsFromWithout(obj, loc)
    {
        "\^<<obj.derName>> <<obj.verbForm(['scheinst', 'scheint',
        'scheinen'])>> von außerhalb <<loc.desName>> zu kommen. ";
    }

    /* odor is coming from inside/outside a container */
    smellIsFromWithin(obj, loc)
    {
        "\^<<obj.derName>> <<obj.verbForm(['scheinst', 'scheint',
        'scheinen'])>> aus <<loc.demName>> zu kommen. ";
    }
    smellIsFromWithout(obj, loc)
    {
        "\^<<obj.derName>> <<obj.verbForm(['scheinst', 'scheint',
        'scheinen'])>> von außerhalb <<loc.desName>> zu kommen. ";
    }

    /* default description of the player character */
    pcDesc(actor)
    {
        "\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
        'sehen'])>> aus wie immer. ";
    }

    /*
     *   Show a status line addendum for the actor posture, without
     *   mentioning the actor's location.  We won't mention standing, since
     *   this is the default posture.  
     */
    roomActorStatus(actor)
    {
        /* mention any posture other than standing */
        if (actor.posture != standing)
            " (<<actor.posture.participle>>)";
    }

    /* show a status line addendum: standing in/on something */
    actorInRoomStatus(actor, room)
        { " (<<actor.posture.participle>> <<room.actorInName>>)"; }

    /* generic short description of a dark room */
    roomDarkName = 'Im Dunkeln'

    /* generic long description of a dark room */
    roomDarkDesc = "Es ist stockdunkel. "

    /*
     *   mention that an actor is here, without mentioning the enclosing
     *   room, as part of a room description 
     */
    roomActorHereDesc(actor)
    {
        "\^<<actor.derName>> <<actor.verbForm(actor.posture.verbForms)>>
        hier. ";
    }

    /*
     *   mention that an actor is visible at a distance or remotely,
     *   without mentioning the enclosing room, as part of a room
     *   description 
     */
    roomActorThereDesc(actor)
    {
        "\^<<actor.derName>> <<actor.verbForm(actor.posture.verbForms)>>
        in der Nähe. ";
    }

    /*
     *   Mention that an actor is in a given local room, as part of a room
     *   description.  This is used as a default "special description" for
     *   an actor.  
     */
    actorInRoom(actor, cont)
    {
        "\^<<actor.derName>> <<actor.verbForm(actor.posture.verbForms)>>
        <<cont.actorInName>>. ";
    }

    /*
     *   Describe an actor as standing/sitting/lying on something, as part
     *   of the actor's EXAMINE description.  This is additional
     *   information added to the actor's description, so we refer to the
     *   actor with a pronoun ("He's standing here").  
     */
    actorInRoomPosture(actor, room)
    {
        "\^<<actor.erName>> <<actor.verbForm(actor.posture.verbForms)>>
        <<room.actorInName>>. ";
    }

    /*
     *   Describe an actor's posture, as part of an actor's "examine"
     *   description.  If the actor is standing, don't bother mentioning
     *   anything, as standing is the trivial default condition.  
     */
    roomActorPostureDesc(actor)
    {
        if (actor.posture != standing)
            "\^<<actor.erName>> <<actor.verbForm(actor.posture.verbForms)>>
            da. ";
    }

    /*
     *   mention that the given actor is visible, at a distance or
     *   remotely, in the given location; this is used in room
     *   descriptions when an NPC is visible in a remote or distant
     *   location 
     */
    actorInRemoteRoom(actor, room, pov)
    {
        /* say that the actor is in the room, using its remote in-name */
        "\^<<actor.derName>> <<actor.verbForm(actor.posture.verbForms)>>
        <<room.inRoomName(pov)>>. ";
    }

    /*
     *   mention that the given actor is visible, at a distance or
     *   remotely, in the given nested room within the given outer
     *   location; this is used in room descriptions 
     */
    actorInRemoteNestedRoom(actor, inner, outer, pov)
    {
        /*
         *   say that the actor is in the nested room, in the current
         *   posture, and add then add that we're in the outer room as
         *   well 
         */
        "\^<<actor.nameIs>> <<outer.inRoomName(pov)>> und
        <<actor.verbForm(actor.posture.verbForms)>>
        <<inner.actorInName>>. ";
    }

    /*
     *   Prefix/suffix messages for listing actors in a room description,
     *   for cases when the actors are in the local room in a nominal
     *   container that we want to mention: "Bob and Bill are sitting on
     *   the couch."  
     */
    actorInGroupPrefix(posture, cont, lst) { "\^"; }
    actorInGroupSuffix(posture, cont, lst)
    {
        " <<posture.verbForms[lst.length() == 1 ? 2 : 3]>>
        <<cont.actorInName>>. ";
    }

    /*
     *   Prefix/suffix messages for listing actors in a room description,
     *   for cases when the actors are inside a nested room that's inside
     *   a remote location: "Bob and Bill are in the courtyard, sitting on
     *   the bench." 
     */
    actorInRemoteGroupPrefix(pov, posture, cont, remote, lst) { "\^"; }
    actorInRemoteGroupSuffix(pov, posture, cont, remote, lst)
    {
        " <<lst.length() == 1 ? 'ist' : 'sind'>>
        <<remote.inRoomName(pov)>> und
        <<posture.verbForms[lst.length() == 1 ? 2 : 3]>>
        <<cont.actorInName>>. ";
    }

    /*
     *   Prefix/suffix messages for listing actors in a room description,
     *   for cases when the actors' nominal container cannot be seen or is
     *   not to be stated: "Bob and Bill are standing here."
     *   
     *   Note that we don't always want to state the nominal container,
     *   even when it's visible.  For example, when actors are standing on
     *   the floor, we don't bother saying that they're on the floor, as
     *   that's stating the obvious.  The container will decide whether or
     *   not it wants to be included in the message; containers that don't
     *   want to be mentioned will use this form of the message.  
     */
    actorHereGroupPrefix(posture, lst) { "\^"; }
    actorHereGroupSuffix(posture, lst)
    {
        " <<posture.verbForms[lst.length() == 1 ? 2 : 3]>> hier. ";
    }

    /*
     *   Prefix/suffix messages for listing actors in a room description,
     *   for cases when the actors' immediate container cannot be seen or
     *   is not to be stated, and the actors are in a remote location:
     *   "Bob and Bill are in the courtyard."  
     */
    actorThereGroupPrefix(pov, posture, remote, lst) { "\^"; }
    actorThereGroupSuffix(pov, posture, remote, lst)
    {
        " <<posture.verbForms[lst.length() == 1 ? 2 : 3]>>
        <<remote.inRoomName(pov)>>. ";
    }

    /* a traveler is arriving, but not from a compass direction */
    sayArriving(traveler)
    {
        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>> herein. ";
    }

    /* a traveler is departing, but not in a compass direction */
    sayDeparting(traveler)
    {
        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>> fort. ";
    }

    /*
     *   a traveler is arriving locally (staying within view throughout the
     *   travel, and coming closer to the PC) 
     */
    sayArrivingLocally(traveler, dest)
    {
        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>> in <<traveler.travelerLocName>>
        an. ";
    }

    /*
     *   a traveler is departing locally (staying within view throughout
     *   the travel, and moving further away from the PC) 
     */
    sayDepartingLocally(traveler, dest)
    {
        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>> aus <<traveler.travelerLocName>>
        fort. ";
    }

    /*
     *   a traveler is traveling remotely (staying within view through the
     *   travel, and moving from one remote top-level location to another) 
     */
    sayTravelingRemotely(traveler, dest)
    {
        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>> zu <<traveler.travelerLocName>>. ";
    }

    /* a traveler is arriving from a compass direction */
    sayArrivingDir(traveler, dirName)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>> von <<dirName>><<
          nm != '' ? ' in ' + nm : ''>> herein. ";
    }

    /* a traveler is leaving in a given compass direction */
    sayDepartingDir(traveler, dirName)
    {
        local nm = traveler.travelerRemoteLocName;
        
        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>><<nm != '' ? ' aus ' + nm : ''>>
        nach <<dirName>> fort. ";
    }
    
    /* a traveler is arriving from a shipboard direction */
    sayArrivingShipDir(traveler, dirName)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>> <<dirName>><<
          nm != '' ? ' in ' + nm : ''>> herein. ";
    }

    /* a traveler is leaving in a given shipboard direction */
    sayDepartingShipDir(traveler, dirName)
    {
        local nm = traveler.travelerRemoteLocName;
        
        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>><<nm != '' ? ' aus ' + nm : ''>>
        <<dirName>> fort. ";
    }

    /* a traveler is going aft */
    sayDepartingAft(traveler)
    {
        local nm = traveler.travelerRemoteLocName;
        
        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>><<nm != '' ? ' aus ' + nm : ''>>
        nach achtern. ";
    }

    /* a traveler is going fore */
    sayDepartingFore(traveler)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>><<nm != '' ? ' aus ' + nm : ''>>
        nach vorn. ";
    }

    /* a shipboard direction was attempted while not onboard a ship */
    notOnboardShip = "Diese Richtung ergibt hier keinen Sinn. "

    /* a traveler is leaving via a passage */
    sayDepartingThroughPassage(traveler, passage)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>><<nm != '' ? ' aus ' + nm : ''>>
        durch <<passage.denName>> fort. ";
    }

    /* a traveler is arriving via a passage */
    sayArrivingThroughPassage(traveler, passage)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>> durch <<passage.denName>><<
          nm != '' ? ' in ' + nm : ''>> herein. ";
    }

    /* a traveler is leaving via a path */
    sayDepartingViaPath(traveler, passage)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>><<nm != '' ? ' aus ' + nm : ''>>
        über <<passage.denName>> fort. ";
    }

    /* a traveler is arriving via a path */
    sayArrivingViaPath(traveler, passage)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>> über <<passage.denName>><<
          nm != '' ? ' in ' + nm : ''>> herein. ";
    }

    /* a traveler is leaving up a stairway */
    sayDepartingUpStairs(traveler, stairs)
    {
        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>> <<stairs.denName>> hinauf. ";
    }

    /* a traveler is leaving down a stairway */
    sayDepartingDownStairs(traveler, stairs)
    {
        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['gehst', 'geht', 'gehen'])>> <<stairs.denName>> hinunter. ";
    }

    /* a traveler is arriving by coming up a stairway */
    sayArrivingUpStairs(traveler, stairs)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>><<nm != '' ? ' in ' + nm : ''>>
        <<stairs.denName>> herauf. ";
    }

    /* a traveler is arriving by coming down a stairway */
    sayArrivingDownStairs(traveler, stairs)
    {
        local nm = traveler.travelerRemoteLocName;

        "\^<<traveler.travelerName(true)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>><<nm != '' ? ' in ' + nm : ''>>
        <<stairs.denName>> herunter. ";
    }

    /* acompanying another actor on travel */
    sayDepartingWith(traveler, lead)
    {
        "\^<<traveler.travelerName(nil)>> <<traveler.verbForm(
            ['kommst', 'kommt', 'kommen'])>> mit <<lead.demName>>. ";
    }

    /*
     *   Accompanying a tour guide.  Note the seemingly reversed roles:
     *   the lead actor is the one initiating the travel, and the tour
     *   guide is the accompanying actor.  So, the lead actor is
     *   effectively following the accompanying actor.  It seems
     *   backwards, but really it's not: the tour guide merely shows the
     *   lead actor where to go, but it's up to the lead actor to actually
     *   initiate the travel.  
     */
    sayDepartingWithGuide(guide, lead)
    {
        "\^<<lead.derName>> <<lead.verbForm(['lässt', 'lässt', 'lassen'])>>
        <<guide.denName>> vorangehen. ";
    }

    /* note that a door is being opened/closed remotely */
    sayOpenDoorRemotely(door, stat)
    {
        "Jemand <<stat ? 'öffnet' : 'schließt'>> <<door.denName>> von der
        anderen Seite. ";
    }

    /*
     *   open/closed status - these are simply adjectives that can be used
     *   to describe the status of an openable object 
     */
    openMsg(obj) { return 'offen'; }
    closedMsg(obj) { return 'geschlossen'; }

    /* object is currently open/closed */
    currentlyOpen = '{Er dobj} {ist} gerade offen. '
    currentlyClosed = '{Er dobj} {ist} gerade geschlossen. '

    /* stand-alone independent clause describing current open status */
    openStatusMsg(obj)
        { return obj.erName + ' ' + obj.verbToBe + ' ' + obj.openDesc; }

    /* locked/unlocked status - adjectives describing lock states */
    lockedMsg(obj) { return 'abgeschlossen'; }
    unlockedMsg(obj) { return 'aufgeschlossen'; }

    /* object is currently locked/unlocked */
    currentlyLocked = '{Er dobj} {ist} gerade abgeschlossen. '
    currentlyUnlocked = '{Er dobj} {ist} gerade aufgeschlossen. '

    /*
     *   on/off status - these are simply adjectives that can be used to
     *   describe the status of a switchable object 
     */
    onMsg(obj) { return 'an'; }
    offMsg(obj) { return 'aus'; }

    /* daemon report for burning out a match */
    matchBurnedOut(obj)
    {
        gMessageParams(obj);
        "{Der obj} {brennst/brennt/brennen} herunter und
        {zerfällst/zerfällt/zerfallen} zu Asche. ";
    }

    /* daemon report for burning out a candle */
    candleBurnedOut(obj)
    {
        gMessageParams(obj);
        "{Der obj} {ist} zu weit heruntergebrannt und
        {gehst/geht/gehen} aus. ";
    }

    /* daemon report for burning out a generic fueled light source */
    objBurnedOut(obj)
    {
        gMessageParams(obj);
        "{Der obj} {gehst/geht/gehen} aus. ";
    }

    /* 
     *   Standard dialog titles, for the Web UI.  These are shown in the
     *   title bar area of the Web UI dialog used for inputDialog() calls.
     *   These correspond to the InDlgIconXxx icons.  The conventional
     *   interpreters use built-in titles when titles are needed at all,
     *   but in the Web UI we have to generate these ourselves. 
     */
    dlgTitleNone = 'Hinweis'
    dlgTitleWarning = 'Warnung'
    dlgTitleInfo = 'Hinweis'
    dlgTitleQuestion = 'Frage'
    dlgTitleError = 'Fehler'

    /*
     *   Standard dialog button labels, for the Web UI.  These are built in
     *   to the conventional interpreters, but in the Web UI we have to
     *   generate these ourselves.  
     */
    dlgButtonOk = 'OK'
    dlgButtonCancel = 'Abbrechen'
    dlgButtonYes = 'Ja'
    dlgButtonNo = 'Nein'

    /* web UI alert when a new user has joined a multi-user session */
    webNewUser(name) { "\b[<<name>> ist der Sitzung beigetreten.]\n"; }

    /*
     *   Warning prompt for inputFile() warnings generated when reading a
     *   script file, for the Web UI.  The interpreter normally displays
     *   these warnings directly, but in Web UI mode, the program is
     *   responsible, so we need localized messages.  
     */
    inputFileScriptWarning(warning, filename)
    {
        /* remove the two-letter error code at the start of the string */
        warning = warning.substr(3);

        /* build the message */
        return warning + ' Willst du fortfahren?';
    }
    inputFileScriptWarningButtons = [
        '&Ja, diese Datei verwenden', '&Andere Datei wählen',
        'Skript &beenden']
;

/* ------------------------------------------------------------------------ */
/*
 *   Player Character messages.  These messages are generated when the
 *   player issues a regular command to the player character (i.e.,
 *   without specifying a target actor).  
 */
playerMessages: libMessages
    /* invalid command syntax */
    commandNotUnderstood(actor)
    {
        "<.parser>Die Geschichte versteht diesen Befehl
        nicht.<./parser> ";
    }

    /* a special topic can't be used right now, because it's inactive */
    specialTopicInactive(actor)
    {
        "<.parser>Dieser Befehl geht gerade nicht.<./parser> ";
    }

    /* no match for a noun phrase */
    noMatch(actor, action, txt) { action.noMatch(self, actor, txt); }

    /*
     *   No match message - we can't see a match for the noun phrase.  This
     *   is the default for most verbs. 
     */
    noMatchCannotSee(actor, txt)
        { "{Du} {siehst/sieht/sehen} hier nichts, das auf
          <q><<txt>></q> passt. "; }

    /*
     *   No match message - we're not aware of a match for the noun phrase.
     *   Some sensory actions, such as LISTEN TO and SMELL, use this
     *   variation instead of the normal version; the things these commands
     *   refer to tend to be intangible, so "you can't see that" tends to
     *   be nonsensical. 
     */
    noMatchNotAware(actor, txt)
        { "{Du} {weißt/weiß/wissen} hier von nichts, das auf
          <q><<txt>></q> passt. "; }

    /* 'all' is not allowed with the attempted action */
    allNotAllowed(actor)
    {
        "<.parser><q>Alles</q> geht mit diesem Verb nicht.<./parser> ";
    }

    /* no match for 'all' */
    noMatchForAll(actor)
    {
        "<.parser>{Du} {siehst/sieht/sehen} hier nichts
        Passendes.<./parser> ";
    }

    /* nothing left for 'all' after removing 'except' items */
    noMatchForAllBut(actor)
    {
        "<.parser>{Du} {siehst/sieht/sehen} hier sonst
        nichts.<./parser> ";
    }

    /* nothing left in a plural phrase after removing 'except' items */
    noMatchForListBut(actor) { noMatchForAllBut(actor); }

    /* no match for a pronoun */
    noMatchForPronoun(actor, typ, pronounWord)
    {
        /* show the message */
        "<.parser>Das Wort <q><<pronounWord>></q> bezieht sich gerade auf
        nichts.<./parser> ";
    }

    /*
     *   Ask for a missing object - this is called when a command is
     *   completely missing a noun phrase for one of its objects.  
     */
    askMissingObject(actor, action, which)
    {
        reportQuestion('<.parser>\^' + action.whatObj(which)
                       + (actor.referralPerson == ThirdPerson
                          ? ' soll ' + actor.derName : ' willst du')
                       + ' ' + action.getQuestionInf(which)
                       + '?<./parser> ');
    }

    /*
     *   An object was missing - this is called under essentially the same
     *   circumstances as askMissingObject, but in cases where interactive
     *   resolution is impossible and we simply wish to report the problem
     *   and do not wish to ask for help.
     */
    missingObject(actor, action, which)
    {
        "<.parser>Du musst genauer sagen, <<action.whatObj(which)>>
        <<actor.referralPerson == ThirdPerson ? actor.derName : 'du'>>
        <<action.getQuestionInf(which)>> <<
          actor.referralPerson == ThirdPerson ? 'soll' : 'willst'>>.
        <./parser> ";
    }

    /*
     *   Ask for a missing literal phrase. 
     */
    askMissingLiteral(actor, action, which)
    {
        /* use the standard missing-object message */
        askMissingObject(actor, action, which);
    }

    /*
     *   Show the message for a missing literal phrase.
     */
    missingLiteral(actor, action, which)
    {
        "<.parser>Sag bitte genauer, <<action.whatObj(which)>> du
        <<action.getQuestionInf(which)>> willst, zum Beispiel
        <q>etwas</q>.<./parser> ";
    }

    /* reflexive pronoun not allowed */
    reflexiveNotAllowed(actor, typ, pronounWord)
    {
        "<.parser>Die Geschichte weiß nicht, wie sie das Wort
        <q><<pronounWord>></q> so verstehen soll.<./parser> ";
    }

    /*
     *   a reflexive pronoun disagrees in gender, number, or something
     *   else with its referent 
     */
    wrongReflexive(actor, typ, pronounWord)
    {
        "<.parser>Die Geschichte weiß nicht, worauf sich das Wort
        <q><<pronounWord>></q> bezieht.<./parser> ";
    }

    /* no match for a possessive phrase */
    noMatchForPossessive(actor, owner, txt)
    {
        "<.parser>\^<<owner.derName>> <<owner.verbForm(['scheinst',
        'scheint', 'scheinen'])>> so etwas nicht zu haben.<./parser> ";
    }

    /* no match for a plural possessive phrase */
    noMatchForPluralPossessive(actor, txt)
    {
        "<.parser>Sie scheinen so etwas nicht zu haben.<./parser> ";
    }

    /* no match for a containment phrase */
    noMatchForLocation(actor, loc, txt)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
        'sehen'])>> <<loc.childInName('nichts')>>, das auf <q><<txt>></q>
        passt.<./parser> ";
    }

    /* nothing in a container whose contents are specifically requested */
    nothingInLocation(actor, loc)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
        'sehen'])>> <<loc.childInName('nichts Ungewöhnliches')>>.<./parser> ";
    }

    /* no match for the response to a disambiguation question */
    noMatchDisambig(actor, origPhrase, disambigResponse)
    {
        /*
         *   show the message, leaving the <.parser> tag mode open - we
         *   always show another disambiguation prompt after this message,
         *   so we'll let the prompt close the <.parser> mode 
         */
        "<.parser>Das war keine der Möglichkeiten. ";
    }

    /* empty noun phrase ('take the') */
    emptyNounPhrase(actor)
    {
        "<.parser>Da scheinen ein paar Wörter zu fehlen.<./parser> ";
    }

    /* 'take zero books' */
    zeroQuantity(actor, txt)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['kannst', 'kann',
        'können'])>> das nicht mit null Dingen tun.<./parser> ";
    }

    /* insufficient quantity to meet a command request ('take five books') */
    insufficientQuantity(actor, txt, matchList, requiredNum)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
        'sehen'])>> hier nicht so viele <q><<txt>></q>.<./parser> ";
    }

    /* a unique object is required, but multiple objects were specified */
    uniqueObjectRequired(actor, txt, matchList)
    {
        "<.parser>Hier kannst du nicht mehrere Dinge angeben.<./parser> ";
    }

    /* a single noun phrase is required, but a noun list was used */
    singleObjectRequired(actor, txt)
    {
        "<.parser>Mit diesem Befehl kannst du nicht mehrere Dinge
        angeben.<./parser> ";
    }

    /*
     *   The answer to a disambiguation question specifies an invalid
     *   ordinal ("the fourth one" when only three choices were offered).
     *   
     *   'ordinalWord' is the ordinal word entered ('fourth' or the like).
     *   'originalText' is the text of the noun phrase that caused the
     *   disambiguation question to be asked in the first place.  
     */
    disambigOrdinalOutOfRange(actor, ordinalWord, originalText)
    {
        /* leave the <.parser> tag open, for the re-prompt that will follow */
        "<.parser>So viele Möglichkeiten gab es nicht. ";
    }

    /*
     *   Ask the canonical disambiguation question: "Which x do you
     *   mean...?".  'matchList' is the list of ambiguous objects with any
     *   redundant equivalents removed; and 'fullMatchList' is the full
     *   list, including redundant equivalents that were removed from
     *   'matchList'.
     *   
     *   If askingAgain is true, it means that we're asking the question
     *   again because we got an invalid response to the previous attempt
     *   at the same prompt.  We will have explained the problem, and now
     *   we're going to give the user another crack at the same response.
     *   
     *   To prevent interactive disambiguation, do this:
     *   
     *   throw new ParseFailureException(&ambiguousNounPhrase,
     *.  originalText, matchList, fullMatchList); 
     */
    askDisambig(actor, originalText, matchList, fullMatchList,
                requiredNum, askingAgain, dist)
    {
        /* mark this as a question report with a dummy report */
        reportQuestion('');
        
        /*
         *   Open the "<.parser>" tag, if we're not "asking again."  If we
         *   are asking again, we will already have shown a message
         *   explaining why we're asking again, and that message will have
         *   left us in <.parser> tag mode, so we don't need to open the
         *   tag again. 
         */
        if (!askingAgain)
            "<.parser>";
        
        /*
         *   the question varies depending on whether we want just one
         *   object or several objects in the final result 
         */
        if (requiredNum == 1)
        {
            /*
             *   One object needed - use the original text in the query.
             *   
             *   Note that if we're "asking again," we will have shown an
             *   additional message first explaining *why* we're asking
             *   again, and that message will have left us in <.parser>
             *   tag mode; so we need to close the <.parser> tag in this
             *   case, but we don't need to show a new one. 
             */
            if (askingAgain)
                "Was hast du gemeint:
                <<askDisambigList(matchList, fullMatchList, nil, dist)>>?";
            else
                "Was ist gemeint:
                <<askDisambigList(matchList, fullMatchList, nil, dist)>>?";
        }
        else
        {
            /*
             *   Multiple objects required - ask by number, since we can't
             *   easily guess what the plural might be given the original
             *   text.
             *   
             *   As above, we only need to *close* the <.parser> tag if
             *   we're asking again, because we will already have shown a
             *   prompt that opened the tag in this case.  
             */
            if (askingAgain)
                "Welche <<spellInt(requiredNum)>> hast du gemeint?  Zur
                Auswahl stehen <<askDisambigList(matchList, fullMatchList,
                                                 true, dist)>>.";
            else
                "Welche <<spellInt(requiredNum)>> sind gemeint?  Zur
                Auswahl stehen <<askDisambigList(matchList, fullMatchList,
                                                 true, dist)>>.";
        }

        /* close the <.parser> tag */
        "<./parser> ";
    }

    /*
     *   we found an ambiguous noun phrase, but we were unable to perform
     *   interactive disambiguation 
     */
    ambiguousNounPhrase(actor, originalText, matchList, fullMatchList)
    {
        "<.parser>Die Geschichte weiß nicht, was mit
        <q><<originalText>></q> gemeint ist.<./parser> ";
    }

    /* the actor is missing in a command */
    missingActor(actor)
    {
        "<.parser>Du musst genauer sagen, <<whomPronoun>> du ansprechen
        willst.<./parser> ";
    }

    /* only a single actor can be addressed at a time */
    singleActorRequired(actor)
    {
        "<.parser>Du kannst nur eine Person auf einmal
        ansprechen.<./parser> ";
    }

    /* cannot change actor mid-command */
    cannotChangeActor()
    {
        "<.parser>In dieser Geschichte kannst du in einer Befehlszeile nur
        eine Figur ansprechen.<./parser> ";
    }

    /*
     *   tell the user they entered a word we don't know, offering the
     *   chance to correct it with "oops" 
     */
    askUnknownWord(actor, txt)
    {
        /* start the message */
        "<.parser>Das Wort <q><<txt>></q> braucht man in dieser Geschichte
        nicht.<./parser> ";

        /* mention the OOPS command, if appropriate */
        oopsNote();
    }

    /*
     *   tell the user they entered a word we don't know, but don't offer
     *   an interactive way to fix it (i.e., we can't use OOPS at this
     *   point) 
     */
    wordIsUnknown(actor, txt)
    {
        "<.parser>Die Geschichte versteht diesen Befehl
        nicht.<./parser> ";
    }

    /* the actor refuses the command because it's busy with something else */
    refuseCommandBusy(targetActor, issuingActor)
    {
        "\^<<targetActor.nameIs>> beschäftigt. ";
    }

    /* cannot speak to multiple actors */
    cannotAddressMultiple(actor)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['kannst', 'kann',
        'können'])>> nicht mehrere Leute auf einmal ansprechen.<./parser> ";
    }

    /* 
     *   Remaining actions on the command line were aborted due to the
     *   failure of the current action.  This is just a hook for the game's
     *   use, if it wants to provide an explanation; by default, we do
     *   nothing.  Note that games that override this will probably want to
     *   use a flag property so that they only show this message once -
     *   it's really only desirable to explain the the mechanism, not to
     *   flag it every time it's used.  
     */
    explainCancelCommandLine()
    {
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Non-Player Character (NPC) messages - parser-mediated format.  These
 *   versions of the NPC messages report errors through the
 *   parser/narrator.
 *   
 *   Note that a separate set of messages can be selected to report
 *   messages in the voice of the NPC - see npcMessagesDirect below.  
 */

/*
 *   Standard Non-Player Character (NPC) messages.  These messages are
 *   generated when the player issues a command to a specific non-player
 *   character. 
 */
npcMessages: playerMessages
    /* the target cannot hear a command we gave */
    commandNotHeard(actor)
    {
        "\^<<actor.derName>> <<actor.verbForm(['antwortest', 'antwortet',
        'antworten'])>> nicht. ";
    }

    /* no match for a noun phrase */
    noMatchCannotSee(actor, txt)
        { "\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
          'sehen'])>> nichts, das auf <q><<txt>></q> passt. "; }
    noMatchNotAware(actor, txt)
        { "\^<<actor.derName>> <<actor.verbForm(['weißt', 'weiß',
          'wissen'])>> von nichts, das auf <q><<txt>></q> passt. "; }

    /* no match for 'all' */
    noMatchForAll(actor)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
        'sehen'])>> nichts Passendes.<./parser> ";
    }

    /* nothing left for 'all' after removing 'except' items */
    noMatchForAllBut(actor)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
        'sehen'])>> sonst nichts.<./parser> ";
    }

    /* insufficient quantity to meet a command request ('take five books') */
    insufficientQuantity(actor, txt, matchList, requiredNum)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['siehst', 'sieht',
        'sehen'])>> nicht so viele <q><<txt>></q>.<./parser> ";
    }

    /*
     *   we found an ambiguous noun phrase, but we were unable to perform
     *   interactive disambiguation 
     */
    ambiguousNounPhrase(actor, originalText, matchList, fullMatchList)
    {
        "<.parser>\^<<actor.derName>> <<actor.verbForm(['weißt', 'weiß',
        'wissen'])>> nicht, was mit <q><<originalText>></q> gemeint
        ist.<./parser> ";
    }

    /*
     *   Missing object query and error message templates 
     */
    askMissingObject(actor, action, which)
    {
        reportQuestion('<.parser>\^' + action.whatObj(which)
                       + ' soll ' + actor.derName + ' '
                       + action.getQuestionInf(which) + '?<./parser> ');
    }
    missingObject(actor, action, which)
    {
        "<.parser>Du musst genauer sagen, <<action.whatObj(which)>>
        <<actor.derName>> <<action.getQuestionInf(which)>> soll.<./parser> ";
    }

    /* missing literal phrase query and error message templates */
    missingLiteral(actor, action, which)
    {
        "<.parser>Du musst genauer sagen, <<action.whatObj(which)>>
        <<actor.derName>> <<action.getQuestionInf(which)>> soll, zum
        Beispiel <q>etwas</q>.<./parser> ";
    }
;

/*
 *   Deferred NPC messages.  We use this to report deferred messages from
 *   an NPC to the player.  A message is deferred when a parsing error
 *   occurs, but the NPC can't talk to the player because there's no sense
 *   path to the player.  When this happens, the NPC queues the message
 *   for eventual delivery; when a sense path appears later that lets the
 *   NPC talk to the player, we deliver the message through this object.
 *   Since these messages describe conditions that occurred in the past,
 *   we use the past tense to phrase the messages.
 *   
 *   This default implementation simply doesn't report deferred errors at
 *   all.  The default message voice is the parser/narrator character, and
 *   there is simply no good way for the parser/narrator to say that a
 *   command failed in the past for a given character: "Bob looks like he
 *   didn't know which box you meant" just doesn't work.  So, we'll simply
 *   not report these errors at all.
 *   
 *   To report messages in the NPC's voice directly, modify the NPC's
 *   Actor object, or the Actor base class, to return
 *   npcDeferredMessagesDirect rather than this object from
 *   getParserMessageObj().  
 */
npcDeferredMessages: object
;

/* ------------------------------------------------------------------------ */
/*
 *   NPC messages, reported directly in the voice of the NPC.  These
 *   messages are not selected by default, but a game can use them instead
 *   of the parser-mediated versions by modifying the actor object's
 *   getParserMessageObj() to return these objects.  
 */

/*
 *   Standard Non-Player Character (NPC) messages.  These messages are
 *   generated when the player issues a command to a specific non-player
 *   character. 
 */
npcMessagesDirect: npcMessages
    /* no match for a noun phrase */
    noMatchCannotSee(actor, txt)
    {
        "\^<<actor.derName>> <<actor.verbForm(['schaust', 'schaut',
        'schauen'])>> sich um. <q>Ich sehe nichts, das auf
        <q><<txt>></q> passt.</q> ";
    }
    noMatchNotAware(actor, txt)
    {
        "<q>Ich weiß von nichts, das auf <q><<txt>></q> passt</q>,
        <<actor.nameSaysInv>>. ";
    }

    /* no match for 'all' */
    noMatchForAll(actor)
    {
        "\^<<actor.nameSays>>: <q>Ich sehe nichts Passendes.</q> ";
    }

    /* nothing left for 'all' after removing 'except' items */
    noMatchForAllBut(actor)
    {
        "\^<<actor.nameSays>>: <q>Ich sehe hier sonst nichts.</q> ";
    }

    /* 'take zero books' */
    zeroQuantity(actor, txt)
    {
        "\^<<actor.nameSays>>:
        <q>Das kann ich nicht mit null Dingen tun.</q> ";
    }

    /* insufficient quantity to meet a command request ('take five books') */
    insufficientQuantity(actor, txt, matchList, requiredNum)
    {
        "\^<<actor.nameSays>>:
        <q>So viele <q><<txt>></q> sehe ich hier nicht.</q> ";
    }

    /* a unique object is required, but multiple objects were specified */
    uniqueObjectRequired(actor, txt, matchList)
    {
        "\^<<actor.nameSays>>:
        <q>Mehrere Dinge auf einmal gehen dabei nicht.</q> ";
    }

    /* a single noun phrase is required, but a noun list was used */
    singleObjectRequired(actor, txt)
    {
        "\^<<actor.nameSays>>:
        <q>Mehrere Dinge auf einmal gehen dabei nicht.</q> ";
    }

    /* no match for the response to a disambiguation question */
    noMatchDisambig(actor, origPhrase, disambigResponse)
    {
        /* leave the quote open for the re-prompt */
        "\^<<actor.nameSays>>:
        <q>Das war keine der Möglichkeiten.</q> ";
    }

    /*
     *   The answer to a disambiguation question specifies an invalid
     *   ordinal ("the fourth one" when only three choices were offered).
     *   
     *   'ordinalWord' is the ordinal word entered ('fourth' or the like).
     *   'originalText' is the text of the noun phrase that caused the
     *   disambiguation question to be asked in the first place.  
     */
    disambigOrdinalOutOfRange(actor, ordinalWord, originalText)
    {
        /* leave the quote open for the re-prompt */
        "\^<<actor.nameSays>>:
        <q>So viele Möglichkeiten gab es nicht.</q> ";
    }

    /*
     *   Ask the canonical disambiguation question: "Which x do you
     *   mean...?".  'matchList' is the list of ambiguous objects with any
     *   redundant equivalents removed, and 'fullMatchList' is the full
     *   list, including redundant equivalents that were removed from
     *   'matchList'.  
     *   
     *   To prevent interactive disambiguation, do this:
     *   
     *   throw new ParseFailureException(&ambiguousNounPhrase,
     *.  originalText, matchList, fullMatchList); 
     */
    askDisambig(actor, originalText, matchList, fullMatchList,
                requiredNum, askingAgain, dist)
    {
        /* mark this as a question report */
        reportQuestion('');

        /* the question depends on the number needed */
        if (requiredNum == 1)
        {
            /* one required - ask with the original text */
            if (!askingAgain)
                "\^<<actor.derName>> <<actor.verbForm(['fragst', 'fragt',
                'fragen'])>>: <q>";
            
            "Was meinst du: <<
            askDisambigList(matchList, fullMatchList, nil, dist)>>?</q> ";
        }
        else
        {
            /*
             *   more than one required - we can't guess at the plural
             *   given the original text, so just use the number 
             */
            if (!askingAgain)
                "\^<<actor.derName>> <<actor.verbForm(['fragst', 'fragt',
                'fragen'])>>: <q>";
            
            "Welche <<spellInt(requiredNum)>> meinst du?  Da sind <<
            askDisambigList(matchList, fullMatchList, true, dist)>>.</q> ";
        }
    }

    /*
     *   we found an ambiguous noun phrase, but we were unable to perform
     *   interactive disambiguation 
     */
    ambiguousNounPhrase(actor, originalText, matchList, fullMatchList)
    {
        "\^<<actor.nameSays>>:
        <q>Ich weiß nicht, was du mit <q><<originalText>></q>
        meinst.</q> ";
    }

    /*
     *   Missing object query and error message templates 
     */
    askMissingObject(actor, action, which)
    {
        reportQuestion('\^' + actor.nameSays
                       + ': <q>\^' + action.whatObj(which)
                       + ' soll ich '
                       + action.getQuestionInf(which) + '?</q> ');
    }
    missingObject(actor, action, which)
    {
        "\^<<actor.nameSays>>:
        <q>Ich weiß nicht, <<action.whatObj(which)>> ich
        <<action.getQuestionInf(which)>> soll.</q> ";
    }
    missingLiteral(actor, action, which)
    {
        /* use the same message we use for a missing ordinary object */
        missingObject(actor, action, which);
    }

    /* tell the user they entered a word we don't know */
    askUnknownWord(actor, txt)
    {
        "\^<<actor.nameSays>>:
        <q>Das Wort <q><<txt>></q> kenne ich nicht.</q> ";
    }

    /* tell the user they entered a word we don't know */
    wordIsUnknown(actor, txt)
    {
        "\^<<actor.nameSays>>:
        <q>Du hast ein Wort benutzt, das ich nicht kenne.</q> ";
    }
;

/*
 *   Deferred NPC messages.  We use this to report deferred messages from
 *   an NPC to the player.  A message is deferred when a parsing error
 *   occurs, but the NPC can't talk to the player because there's no sense
 *   path to the player.  When this happens, the NPC queues the message
 *   for eventual delivery; when a sense path appears later that lets the
 *   NPC talk to the player, we deliver the message through this object.
 *   Since these messages describe conditions that occurred in the past,
 *   we use the past tense to phrase the messages.
 *   
 *   Some messages will never be deferred:
 *   
 *   commandNotHeard - if a command is not heard, it will never enter an
 *   actor's command queue; the error is given immediately in response to
 *   the command entry.
 *   
 *   refuseCommandBusy - same as commandNotHeard
 *   
 *   noMatchDisambig - interactive disambiguation will not happen in a
 *   deferred response situation, so it is impossible to have an
 *   interactive disambiguation failure.  
 *   
 *   disambigOrdinalOutOfRange - for the same reason noMatchDisambig can't
 *   be deferred.
 *   
 *   askDisambig - if we couldn't display a message, we definitely
 *   couldn't perform interactive disambiguation.
 *   
 *   askMissingObject - for the same reason that askDisambig can't be
 *   deferred
 *   
 *   askUnknownWord - for the same reason that askDisambig can't be
 *   deferred.  
 */
npcDeferredMessagesDirect: npcDeferredMessages
    commandNotUnderstood(actor)
    {
        "\^<<actor.nameSays>>:
        <q>Ich habe nicht verstanden, was du meinst.</q> ";
    }

    /* no match for a noun phrase */
    noMatchCannotSee(actor, txt)
    {
        "\^<<actor.nameSays>>: <q>Ich habe nichts gesehen, das auf
            <q><<txt>></q>
        passt.</q> ";
    }
    noMatchNotAware(actor, txt)
    {
        "\^<<actor.nameSays>>: <q>Ich wusste von nichts, das auf <q><<txt>></q>
        passt.</q> ";
    }

    /* no match for 'all' */
    noMatchForAll(actor)
    {
        "\^<<actor.nameSays>>: <q>Ich habe nichts Passendes gesehen.</q> ";
    }

    /* nothing left for 'all' after removing 'except' items */
    noMatchForAllBut(actor)
    {
        "\^<<actor.nameSays>>:
        <q>Ich habe nicht gesehen, was du meinst.</q> ";
    }

    /* empty noun phrase ('take the') */
    emptyNounPhrase(actor)
    {
        "\^<<actor.nameSays>>:
        <q>Da fehlen ein paar Wörter.</q> ";
    }

    /* 'take zero books' */
    zeroQuantity(actor, txt)
    {
        "\^<<actor.nameSays>>:
        <q>Ich habe nicht verstanden, was du meinst.</q> ";
    }

    /* insufficient quantity to meet a command request ('take five books') */
    insufficientQuantity(actor, txt, matchList, requiredNum)
    {
        "\^<<actor.nameSays>>:
        <q>So viele <q><<txt>></q> habe ich nicht gesehen.</q> ";
    }

    /* a unique object is required, but multiple objects were specified */
    uniqueObjectRequired(actor, txt, matchList)
    {
        "\^<<actor.nameSays>>:
        <q>Ich habe nicht verstanden, was du meinst.</q> ";
    }

    /* a unique object is required, but multiple objects were specified */
    singleObjectRequired(actor, txt)
    {
        "\^<<actor.nameSays>>:
        <q>Ich habe nicht verstanden, was du meinst.</q> ";
    }

    /*
     *   we found an ambiguous noun phrase, but we were unable to perform
     *   interactive disambiguation 
     */
    ambiguousNounPhrase(actor, originalText, matchList, fullMatchList)
    {
        "\^<<actor.nameSays>>:
        <q>Ich wusste nicht, was du mit <q><<originalText>></q>
        meinst.</q> ";
    }

    /* an object phrase was missing */
    askMissingObject(actor, action, which)
    {
        reportQuestion('\^' + actor.nameSays
                       + ': <q>Ich wusste nicht, '
                       + action.whatObj(which) + ' ich '
                       + action.getQuestionInf(which) + ' sollte.</q> ');
    }

    /* tell the user they entered a word we don't know */
    wordIsUnknown(actor, txt)
    {
        "\^<<actor.nameSays>>:
        <q>Du hast ein Wort benutzt, das ich nicht kenne.</q> ";
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Verb messages for standard library verb implementations for actions
 *   performed by the player character.  These return strings suitable for
 *   use in VerifyResult objects as well as for action reports
 *   (defaultReport, mainReport, and so on).
 *   
 *   Most of these messages are generic enough to be used for player and
 *   non-player character alike.  However, some of the messages either are
 *   too terse (such as the default reports) or are phrased awkwardly for
 *   NPC use, so the NPC verb messages override those.  
 */
playerActionMessages: MessageHelper
    /*
     *   generic "can't do that" message - this is used when verification
     *   fails because an object doesn't define the action ("doXxx")
     *   method for the verb 
     */
    cannotDoThatMsg = '{Du} {kann} das nicht tun. '

    /* must be holding something before a command */
    mustBeHoldingMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {den obj} dafür in der Hand halten. ';
    }

    /* it's too dark to do that */
    tooDarkMsg = 'Dafür ist es zu dunkel. '

    /* object must be visible */
    mustBeVisibleMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} nicht sehen. ';
    }

    /* object can be heard but not seen */
    heardButNotSeenMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {einen obj} hören, aber {du}
                {kann} {ihn obj} nicht sehen. ';
    }

    /* object can be smelled but not seen */
    smelledButNotSeenMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {einen obj} riechen, aber {du}
                {kann} {ihn obj} nicht sehen. ';
    }

    /* cannot hear object */
    cannotHearMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} nicht hören. ';
    }

    /* cannot smell object */
    cannotSmellMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} nicht riechen. ';
    }

    /* cannot taste object */
    cannotTasteMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} nicht schmecken. ';
    }

    /* must remove an article of clothing before a command */
    cannotBeWearingMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {den obj} erst ausziehen. ';
    }

    /* all contents must be removed from object before doing that */
    mustBeEmptyMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} erst alles {aus_dem obj} herausnehmen. ';
    }

    /* object must be opened before doing that */
    mustBeOpenMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {den obj} erst öffnen. ';
    }

    /* object must be closed before doing that */
    mustBeClosedMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {den obj} erst schließen. ';
    }

    /* object must be unlocked before doing that */
    mustBeUnlockedMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {den obj} erst aufschließen. ';
    }

    /* no key is needed to lock or unlock this object */
    noKeyNeededMsg = '{Der dobj} {scheint} keinen Schlüssel zu brauchen. '

    /* actor must be standing before doing that */
    mustBeStandingMsg = '{Du} {muss} dafür erst aufstehen. '

    /* must be sitting on/in chair */
    mustSitOnMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {dich} erst {ins obj} setzen. ';
    }

    /* must be lying on/in object */
    mustLieOnMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {dich} erst {ins obj} legen. ';
    }

    /* must get on/in object */
    mustGetOnMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} erst {ins obj} steigen. ';
    }

    /* object must be in loc before doing that */
    mustBeInMsg(obj, loc)
    {
        gMessageParams(obj, loc);
        return '{Der obj} {muss} dafür erst {im loc} sein. ';
    }

    /* actor must be holding the object before we can do that */
    mustBeCarryingMsg(obj, actor)
    {
        gMessageParams(obj, actor);
        return '{Der actor} {muss} {den obj} dafür in der Hand
            halten. ';
    }

    /* generic "that's not important" message for decorations */
    decorationNotImportantMsg(obj)
    {
        gMessageParams(obj);
        return '{Der obj} {ist} nicht wichtig. ';
    }

    /* generic "you don't see that" message for "unthings" */
    unthingNotHereMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {sieht} {den obj} hier nicht. ';
    }

    /* generic "that's too far away" message for Distant items */
    tooDistantMsg(obj)
    {
        gMessageParams(obj);
        return '{Der obj} {ist} zu weit weg. ';
    }

    /* generic "no can do" message for intangibles */
    notWithIntangibleMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} das nicht mit {einem obj} tun. ';
    }

    /* generic failure message for varporous objects */
    notWithVaporousMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} das nicht mit {einem obj} tun. ';
    }

    /* look in/look under/look through/look behind/search vaporous */
    lookInVaporousMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {sieht} nur {den obj}. ';
    }

    /*
     *   cannot reach (i.e., touch) an object that is to be manipulated in
     *   a command - this is a generic message used when we cannot
     *   identify the specific reason that the object is in scope but
     *   cannot be touched 
     */
    cannotReachObjectMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} nicht erreichen. ';
    }

    /* cannot reach an object through an obstructor */
    cannotReachThroughMsg(obj, loc)
    {
        gMessageParams(obj, loc);
        return '{Du} {kannst/kann/können} {den obj} nicht durch '
               + '{den loc} hindurch erreichen. ';
    }

    /* generic long description of a Thing */
    thingDescMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {sieht} nichts Besonderes an '
               + '{dem obj}. ';
    }

    /* generic LISTEN TO description of a Thing */
    thingSoundDescMsg(obj)
        { return '{Du} {hörst/hört/hören} nichts Ungewöhnliches. '; }

    /* generic "smell" description of a Thing */
    thingSmellDescMsg(obj)
        { return '{Du} {riechst/riecht/riechen} nichts Ungewöhnliches. '; }

    /* default description of a non-player character */
    npcDescMsg(npc)
    {
        gMessageParams(npc);
        return '{Du} {sieht} nichts Besonderes an '
               + '{dem npc}. ';
    }

    /* generic messages for looking prepositionally */
    nothingInsideMsg =
        '{In_dem dobj} ist nichts Besonderes. '
    nothingUnderMsg =
        '{Du} {sieht} {unter_dem dobj} nichts Besonderes. '
    nothingBehindMsg =
        '{Du} {sieht} {hinter_dem dobj} nichts Besonderes. '
    nothingThroughMsg =
        '{Du} {kann} durch {den dobj} nichts sehen. '

    /* this is an object we can't look behind/through */
    cannotLookBehindMsg = '{Du} {kann} nicht {hinter_den dobj} schauen. '
    cannotLookUnderMsg = '{Du} {kann} nicht {unter_den dobj} schauen. '
    cannotLookThroughMsg = '{Du} {kann} nicht durch {den dobj} sehen. '

    /* looking through an open passage */
    nothingThroughPassageMsg = '{Du} {kann} von hier aus nicht viel durch
        {den dobj} sehen. '

    /* there's nothing on the other side of a door we just opened */
    nothingBeyondDoorMsg = '{Hinter_dem dobj} zeigt sich nichts
        Besonderes. '

    /* there's nothing here with a specific odor */
    nothingToSmellMsg =
        '{Du} {riechst/riecht/riechen} nichts Ungewöhnliches. '

    /* there's nothing here with a specific noise */
    nothingToHearMsg = '{Du} {hörst/hört/hören} nichts Ungewöhnliches. '

    /* a sound appears to be coming from a source */
    noiseSourceMsg(src)
    {
        return '{Der dobj} {scheint} von ' + src.demName
            + ' zu kommen. ';
    }

    /* an odor appears to be coming from a source */
    odorSourceMsg(src)
    {
        return '{Der dobj} {scheint} von ' + src.demName
            + ' zu kommen. ';
    }

    /* an item is not wearable */
    notWearableMsg =
        '{Den dobj} {kann actor} {du} nicht anziehen. '

    /* doffing something that isn't wearable */
    notDoffableMsg =
        '{Den dobj} {kann actor} {du} nicht ausziehen. '

    /* already wearing item */
    alreadyWearingMsg = '{Du} {trägt} {den dobj} schon. '

    /* not wearing (item being doffed) */
    notWearingMsg = '{Du} {trägt} {den dobj} nicht. '

    /* default response to 'wear obj' */
    okayWearMsg = 'In Ordnung, {du} {trägt} jetzt {den dobj}. '

    /* default response to 'doff obj' */
    okayDoffMsg = 'In Ordnung, {du} {trägt} {den dobj} nicht mehr. '

    /* default response to open/close */
    okayOpenMsg = shortTMsg(
        'Geöffnet. ', '{Du} {öffnet} {den dobj}. ')
    okayCloseMsg = shortTMsg(
        'Geschlossen. ', '{Du} {schließt} {den dobj}. ')

    /* default response to lock/unlock */
    okayLockMsg = shortTMsg(
        'Abgeschlossen. ', '{Du} {schließt} {den dobj} ab. ')
    okayUnlockMsg = shortTMsg(
        'Aufgeschlossen. ', '{Du} {schließt} {den dobj} auf. ')

    /* cannot dig here */
    cannotDigMsg = '{Du} {hat} keinen Grund, {in_dem dobj} zu graben. '

    /* not a digging implement */
    cannotDigWithMsg =
        '{Du} {kann} {den iobj} nicht als Schaufel benutzen. '

    /* taking something already being held */
    alreadyHoldingMsg = '{Du} {hat} {den dobj} schon. '

    /* actor taking self ("take me") */
    takingSelfMsg = '{Du} {kann} {dich} nicht nehmen. '

    /* dropping an object not being carried */
    notCarryingMsg = '{Du} {hat} {den dobj} nicht. '

    /* actor dropping self */
    droppingSelfMsg = '{Du} {kann} {dich} nicht fallen lassen. '

    /* actor putting self in something */
    puttingSelfMsg = '{Du} {kann} das nicht mit {dir} tun. '

    /* actor throwing self */
    throwingSelfMsg = '{Du} {kann} {dich} nicht werfen. '

    /* we can't put the dobj in the iobj because it's already there */
    alreadyPutInMsg = '{Der dobj} {ist} schon {im iobj}. '

    /* we can't put the dobj on the iobj because it's already there */
    alreadyPutOnMsg = '{Der dobj} {ist} schon {im iobj}. '

    /* we can't put the dobj under the iobj because it's already there */
    alreadyPutUnderMsg = '{Der dobj} {ist} schon {unter_dem iobj}. '

    /* we can't put the dobj behind the iobj because it's already there */
    alreadyPutBehindMsg = '{Der dobj} {ist} schon {hinter_dem iobj}. '

    /*
     *   trying to move a Fixture to a new container by some means (take,
     *   drop, put in, put on, etc) 
     */
    cannotMoveFixtureMsg = '{Der dobj} {lässt} sich nicht bewegen. '

    /* trying to take a Fixture */
    cannotTakeFixtureMsg = '{Du} {kann} {den dobj} nicht nehmen. '

    /* trying to put a Fixture in something */
    cannotPutFixtureMsg = '{Du} {kann} {den dobj} nirgendwohin legen. '

    /* trying to take/move/put an Immovable object */
    cannotTakeImmovableMsg = '{Du} {kann} {den dobj} nicht nehmen. '
    cannotMoveImmovableMsg = '{Der dobj} {lässt} sich nicht bewegen. '
    cannotPutImmovableMsg = '{Du} {kann} {den dobj} nirgendwohin legen. '

    /* trying to take/move/put a Heavy object */
    cannotTakeHeavyMsg = '{Der dobj} {ist} zu schwer. '
    cannotMoveHeavyMsg = '{Der dobj} {ist} zu schwer. '
    cannotPutHeavyMsg = '{Der dobj} {ist} zu schwer. '

    /* trying to move a component object */
    cannotMoveComponentMsg(loc)
    {
        return '{Der dobj} {ist} ein Teil ' + loc.desName + '. ';
    }

    /* trying to take a component object */
    cannotTakeComponentMsg(loc)
    {
        return '{Du} {kann} {den dobj} nicht haben; '
            + '{er dobj} {ist} ein Teil ' + loc.desName + '. ';
    }

    /* trying to put a component in something */
    cannotPutComponentMsg(loc)
    {
        return '{Du} {kann} {den dobj} nirgendwohin legen; '
            + '{er dobj} {ist} ein Teil ' + loc.desName + '. ';
    }

    /* specialized Immovable messages for TravelPushables */
    cannotTakePushableMsg = '{Du} {kann} {den dobj} nicht nehmen, aber
        vielleicht {kann actor} {du} {ihn dobj} irgendwohin schieben. '
    cannotMovePushableMsg = 'Es bringt nichts, {den dobj} ziellos
        herumzuschieben, aber vielleicht {kann actor} {du} {ihn dobj} in
        eine bestimmte Richtung schieben. '
    cannotPutPushableMsg = '{Du} {kann} {den dobj} nirgendwohin legen,
        aber vielleicht {kann actor} {du} {ihn dobj} irgendwohin
        schieben. '

    /* can't take something while occupying it */
    cannotTakeLocationMsg = '{Du} {kann} {den dobj} nicht nehmen,
        solange {du} {dich} darin {befindest/befindet/befinden}. '

    /* can't REMOVE something that's being held */
    cannotRemoveHeldMsg = 'Es gibt nichts, woraus {du} {den dobj}
        nehmen {kann actor}. '

    /* default 'take' response */
    okayTakeMsg = shortTMsg(
        'Genommen. ', '{Du} {nimmt} {den dobj}. ')

    /* default 'drop' response */
    okayDropMsg = shortTMsg(
        'Fallen gelassen. ', '{Du} {lässt} {den dobj} fallen. ')

    /* dropping an object */
    droppingObjMsg(dropobj)
    {
        gMessageParams(dropobj);
        return '{Du} {lässt} {den dropobj} fallen. ';
    }

    /* default receiveDrop suffix for floorless rooms */
    floorlessDropMsg(dropobj)
    {
        gMessageParams(dropobj);
        return '{Er dropobj} {fällt} in die Tiefe und {ist} nicht mehr
            zu sehen. ';
    }

    /* default successful 'put in' response */
    okayPutInMsg = shortTIMsg(
        'Erledigt. ', '{Du} {steckt} {den dobj} {in_den iobj}. ')

    /* default successful 'put on' response */
    okayPutOnMsg = shortTIMsg(
        'Erledigt. ', '{Du} {legt} {den dobj} {auf_den iobj}. ')

    /* default successful 'put under' response */
    okayPutUnderMsg = shortTIMsg(
        'Erledigt. ', '{Du} {legt} {den dobj} {unter_den iobj}. ')

    /* default successful 'put behind' response */
    okayPutBehindMsg = shortTIMsg(
        'Erledigt. ', '{Du} {legt} {den dobj} {hinter_den iobj}. ')

    /* try to take/move/put/taste an untakeable actor */
    cannotTakeActorMsg = '{Der dobj} {lässt} {dich} das nicht tun. '
    cannotMoveActorMsg = '{Der dobj} {lässt} {dich} das nicht tun. '
    cannotPutActorMsg = '{Der dobj} {lässt} {dich} das nicht tun. '
    cannotTasteActorMsg = '{Der dobj} {lässt} {dich} das nicht tun. '

    /* trying to take/move/put/taste a person */
    cannotTakePersonMsg =
        'Das würde {dem dobj} wohl nicht gefallen. '
    cannotMovePersonMsg =
        'Das würde {dem dobj} wohl nicht gefallen. '
    cannotPutPersonMsg =
        'Das würde {dem dobj} wohl nicht gefallen. '
    cannotTastePersonMsg =
        'Das würde {dem dobj} wohl nicht gefallen. '

    /* cannot move obj through obstructor */
    cannotMoveThroughMsg(obj, obs)
    {
        gMessageParams(obj, obs);
        return '{Du} {kann} {den obj} nicht durch '
               + '{den obs} bewegen. ';
    }

    /* cannot move obj in our out of container cont */
    cannotMoveThroughContainerMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} {den obj} nicht durch '
               + '{den cont} bewegen. ';
    }

    /* cannot move obj because cont is closed */
    cannotMoveThroughClosedMsg(obj, cont)
    {
        gMessageParams(cont);
        return '{Du} {kann} das nicht tun, weil {der cont} '
               + 'geschlossen {ist}. ';
    }

    /* cannot fit obj into cont through cont's opening */
    cannotFitIntoOpeningMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {der obj} zu groß
                für {den cont} {ist}. ';
    }

    /* cannot fit obj out of cont through cont's opening */
    cannotFitOutOfOpeningMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {der obj} zu groß
                {ist}, um {ihn obj} {aus_dem cont} zu nehmen. ';
    }

    /* actor 'obj' cannot reach in our out of container 'cont' */
    cannotTouchThroughContainerMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Der obj} {kann} durch {den cont} hindurch '
               + 'nichts erreichen. ';
    }

    /* actor 'obj' cannot reach through cont because cont is closed */
    cannotTouchThroughClosedMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Der obj} {kann} das nicht tun, weil
               {der cont} geschlossen {ist}. ';
    }

    /* actor cannot fit hand into cont through cont's opening */
    cannotReachIntoOpeningMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Der obj} {passt} mit der Hand nicht in '
               + '{den cont}. ';
    }

    /* actor cannot fit hand into cont through cont's opening */
    cannotReachOutOfOpeningMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Der obj} {passt} mit der Hand nicht durch
               {den cont}. ';
    }

    /* the object is too large for the actor to hold */
    tooLargeForActorMsg(obj)
    {
        gMessageParams(obj);
        return '{Der obj} {ist} zu groß, als dass {du} {ihn obj} halten
            {kann actor}. ';
    }

    /* the actor doesn't have room to hold the object */
    handsTooFullForMsg(obj)
    {
        return '{Du} {hat} die Hände zu voll, um '
               + obj.denName + ' auch noch zu halten. ';
    }

    /* the object is becoming too large for the actor to hold */
    becomingTooLargeForActorMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} das nicht tun, weil {der obj} dann zu groß
                zum Halten wäre. ';
    }

    /* the object is becoming large enough that the actor's hands are full */
    handsBecomingTooFullForMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} das nicht tun, weil {du} dann die Hände zu
            voll {hat actor}, um {den obj} zu halten. ';
    }

    /* the object is too heavy (all by itself) for the actor to hold */
    tooHeavyForActorMsg(obj)
    {
        gMessageParams(obj);
        return '{Der obj} {ist} zu schwer, als dass {du} {ihn obj}
            hochheben {kann actor}. ';
    }

    /*
     *   the object is too heavy (in combination with everything else
     *   being carried) for the actor to pick up 
     */
    totalTooHeavyForMsg(obj)
    {
        gMessageParams(obj);
        return '{Der obj} {ist} zu schwer; {du} {muss} erst etwas
            anderes ablegen. ';
    }

    /* object is too large for container */
    tooLargeForContainerMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Der obj} {ist} zu groß für {den cont}. ';
    }

    /* object is too large to fit under object */
    tooLargeForUndersideMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Der obj} {ist} zu groß, um {unter_dem cont} Platz zu
            finden. ';
    }

    /* object is too large to fit behind object */
    tooLargeForRearMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Der obj} {ist} zu groß, um {hinter_dem cont} Platz zu
            finden. ';
    }

    /* container doesn't have room for object */
    containerTooFullMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{In_dem cont} ist kein Platz mehr für {den obj}. ';
    }

    /* surface doesn't have room for object */
    surfaceTooFullMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Auf_dem cont} ist kein Platz mehr für '
               + '{den obj}. ';
    }

    /* underside doesn't have room for object */
    undersideTooFullMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Unter_dem cont} ist kein Platz mehr für '
               + '{den obj}. ';
    }

    /* rear surface/space doesn't have room for object */
    rearTooFullMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Hinter_dem cont} ist kein Platz mehr für '
               + '{den obj}. ';
    }

    /* the current action would make obj too large for its container */
    becomingTooLargeForContainerMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {der obj} dann zu groß
            für {den cont} wäre. ';
    }

    /*
     *   the current action would increase obj's bulk so that container is
     *   too full 
     */
    containerBecomingTooFullMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {der obj} dann nicht
            mehr {in_den cont} passen würde. ';
    }

    /* trying to put an object in a non-container */
    notAContainerMsg = '{Du} {kann} nichts {in_den iobj} stecken. '

    /* trying to put an object on a non-surface */
    notASurfaceMsg = '{Auf_dem iobj} ist keine geeignete Fläche. '

    /* can't put anything under iobj */
    cannotPutUnderMsg =
        '{Du} {kann} nichts {unter_den iobj} legen. '

    /* nothing can be put behind the given object */
    cannotPutBehindMsg = '{Du} {kann} nichts {hinter_den iobj}
        legen. '

    /* trying to put something in itself */
    cannotPutInSelfMsg = '{Du} {kann} {den dobj} nicht in sich selbst
        stecken. '

    /* trying to put something on itself */
    cannotPutOnSelfMsg = '{Du} {kann} {den dobj} nicht auf sich selbst
        legen. '

    /* trying to put something under itself */
    cannotPutUnderSelfMsg = '{Du} {kann} {den dobj} nicht unter sich
        selbst legen. '

    /* trying to put something behind itself */
    cannotPutBehindSelfMsg = '{Du} {kann} {den dobj} nicht hinter sich
        selbst legen. '

    /* can't put something in/on/etc a restricted container/surface/etc */
    cannotPutInRestrictedMsg =
        '{Du} {kann} {den dobj} nicht {in_den iobj} stecken. '
    cannotPutOnRestrictedMsg =
        '{Du} {kann} {den dobj} nicht {auf_den iobj} legen. '
    cannotPutUnderRestrictedMsg =
        '{Du} {kann} {den dobj} nicht {unter_den iobj} legen. '
    cannotPutBehindRestrictedMsg =
        '{Du} {kann} {den dobj} nicht {hinter_den iobj} legen. '

    /* trying to return something to a remove-only dispenser */
    cannotReturnToDispenserMsg =
        '{Du} {kann} {einen dobj} nicht {in_den iobj} zurücklegen. '

    /* wrong item type for dispenser */
    cannotPutInDispenserMsg =
        '{Du} {kann} {einen dobj} nicht {in_den iobj} stecken. '

    /* the dobj doesn't fit on this keyring */
    objNotForKeyringMsg = '{Der dobj} {passt} nicht {an_den iobj}. '

    /* the dobj isn't on the keyring */
    keyNotOnKeyringMsg = '{Der dobj} {hängt/hängt/hängen} nicht
        {an_dem iobj}. '

    /* can't detach key (with no iobj specified) because it's not on a ring */
    keyNotDetachableMsg = '{Der dobj} {hängt/hängt/hängen} nirgends
        dran. '

    /* we took a key and attached it to a keyring */
    takenAndMovedToKeyringMsg(keyring)
    {
        gMessageParams(keyring);
        return '{Du} {hebt} {den dobj} auf und
            {hängt/hängt/hängen actor} {ihn dobj} {an_den keyring}. ';
    }

    /* we attached a key to a keyring automatically */
    movedKeyToKeyringMsg(keyring)
    {
        gMessageParams(keyring);
        return '{Du} {hängst/hängt/hängen} {den dobj} {an_den keyring}. ';
    }

    /* we moved several keys to a keyring automatically */
    movedKeysToKeyringMsg(keyring, keys)
    {
        gMessageParams(keyring);
        return '{Du} {hängst/hängt/hängen} '
            + (keys.length() > 1 ? 'die losen Schlüssel'
                                 : 'den losen Schlüssel')
            + ' {an_den keyring}. ';
    }

    /* putting y in x when x is already in y */
    circularlyInMsg(x, y)
    {
        gMessageParams(x, y);
        return '{Du} {kann} das nicht tun, solange {der x} {in_dem y} {ist}. ';
    }

    /* putting y in x when x is already on y */
    circularlyOnMsg(x, y)
    {
        gMessageParams(x, y);
        return '{Du} {kann} das nicht tun, solange {der x} {auf_dem y}
            {ist}. ';
    }

    /* putting y in x when x is already under y */
    circularlyUnderMsg(x, y)
    {
        gMessageParams(x, y);
        return '{Du} {kann} das nicht tun, solange {der x} {unter_dem y}
            {ist}. ';
    }

    /* putting y in x when x is already behind y */
    circularlyBehindMsg(x, y)
    {
        gMessageParams(x, y);
        return '{Du} {kann} das nicht tun, solange {der x} {hinter_dem y}
            {ist}. ';
    }

    /* taking dobj from iobj, but dobj isn't in iobj */
    takeFromNotInMsg = '{Der dobj} {ist} nicht {in_dem iobj}. '

    /* taking dobj from surface, but dobj isn't on iobj */
    takeFromNotOnMsg = '{Der dobj} {ist} nicht {auf_dem iobj}. '

    /* taking dobj from under something, but dobj isn't under iobj */
    takeFromNotUnderMsg = '{Der dobj} {ist} nicht
        {unter_dem iobj}. '

    /* taking dobj from behind something, but dobj isn't behind iobj */
    takeFromNotBehindMsg = '{Der dobj} {ist} nicht
        {hinter_dem iobj}. '

    /* taking dobj from an actor, but actor doesn't have iobj */
    takeFromNotInActorMsg = '{Der iobj} {hat} {den dobj}
        nicht. '

    /* actor won't let go of a possession */
    willNotLetGoMsg(holder, obj)
    {
        gMessageParams(holder, obj);
        return '{Der holder} {will} {dir} {den obj} nicht geben. ';
    }

    /* must say which way to go */
    whereToGoMsg = 'Du musst sagen, in welche Richtung du gehen willst. '

    /* travel attempted in a direction with no exit */
    cannotGoThatWayMsg = 'In diese Richtung {kann actor} {du} nicht
        gehen. '

    /* travel attempted in the dark in a direction with no exit */
    cannotGoThatWayInDarkMsg = 'Es ist zu dunkel; {du} {sieht} nicht,
        wohin {du} {gehst/geht/gehen actor}. '

    /* we don't know the way back for a GO BACK */
    cannotGoBackMsg = '{Du} {weiß} nicht, wie {du} von hier
        zurückkommen {kann actor}. '

    /* cannot carry out a command from this location */
    cannotDoFromHereMsg = 'Von hier aus {kann actor} {du} das nicht tun. '

    /* can't travel through a close door */
    cannotGoThroughClosedDoorMsg(door)
    {
        gMessageParams(door);
        return '{Du} {kann} das nicht tun, weil {der door} '
               + 'geschlossen {ist}. ';
    }

    /* cannot carry out travel while 'dest' is within 'cont' */
    invalidStagingContainerMsg(cont, dest)
    {
        gMessageParams(cont, dest);
        return '{Du} {kann} das nicht tun, solange {der dest}
                {im cont} {ist}. ';
    }

    /* cannot carry out travel while 'cont' (an actor) is holding 'dest' */
    invalidStagingContainerActorMsg(cont, dest)
    {
        gMessageParams(cont, dest);
        return '{Du} {kann} das nicht tun, solange {der cont}
            {den dest} {hält/hält/halten}. ';
    }
    
    /* can't carry out travel because 'dest' isn't a valid staging location */
    invalidStagingLocationMsg(dest)
    {
        gMessageParams(dest);
        return '{Du} {kann} nicht {ins dest} steigen. ';
    }

    /* destination is too high to enter from here */
    nestedRoomTooHighMsg(obj)
    {
        gMessageParams(obj);
        return '{Der obj} {ist} zu hoch, um {ihn obj} von hier aus zu
            erreichen. ';
    }

    /* enclosing room is too high to reach by GETTING OUT OF here */
    nestedRoomTooHighToExitMsg(obj)
    {
        return 'Von hier aus geht es dafür zu tief hinunter. ';
    }

    /* cannot carry out a command from a nested room */
    cannotDoFromMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} das nicht {von_dem obj} aus tun. ';
    }

    /* cannot carry out a command from within a vehicle in a nested room */
    vehicleCannotDoFromMsg(obj)
    {
        local loc = obj.location;
        gMessageParams(obj, loc);
        return '{Du} {kann} das nicht tun, solange {der obj} {im loc}
            {ist}. ';
    }

    /* cannot go that way in a vehicle */
    cannotGoThatWayInVehicleMsg(traveler)
    {
        gMessageParams(traveler);
        return '{Du} {kann} das nicht {im traveler} tun. ';
    }

    /* cannot push an object that way */
    cannotPushObjectThatWayMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} nicht in diese Richtung schieben. ';
    }

    /* cannot push an object to a nested room */
    cannotPushObjectNestedMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} nicht dorthin schieben. ';
    }

    /* cannot enter an exit-only passage */
    cannotEnterExitOnlyMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} {den obj} von hier aus nicht betreten. ';
    }

    /* must open door before going that way */
    mustOpenDoorMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {den obj} erst öffnen. ';
    }

    /* door closes behind actor during travel through door */
    doorClosesBehindMsg(obj)
    {
        gMessageParams(obj);
        return '<.p>Nachdem {du} durch {den obj} {gehst/geht/gehen actor},
                {schließt obj} {er obj} sich hinter {dir}. ';
    }

    /* the stairway does not go up/down */
    stairwayNotUpMsg = '{Der dobj} {führt/führt/führen} von hier aus nur
        nach unten. '
    stairwayNotDownMsg = '{Der dobj} {führt/führt/führen} von hier aus nur
        nach oben. '

    /* "wait" */
    timePassesMsg = 'Die Zeit vergeht... '

    /* "hello" with no target actor */
    sayHelloMsg = (addressingNoOneMsg)

    /* "goodbye" with no target actor */
    sayGoodbyeMsg = (addressingNoOneMsg)

    /* "yes"/"no" with no target actor */
    sayYesMsg = (addressingNoOneMsg)
    sayNoMsg = (addressingNoOneMsg)

    /* an internal common handler for sayHelloMsg, sayGoodbyeMsg, etc */
    addressingNoOneMsg
    {
        return '{Du} {muss} genauer sagen, mit wem {du} reden '
            + '{will actor}. ';
    }

    /* "yell" */
    okayYellMsg = '{Du} {schreist/schreit/schreien} so laut {du}
        {kann actor}. '

    /* "jump" */
    okayJumpMsg = '{Du} {springst/springt/springen} ein wenig hoch und
        {landest/landet/landen actor} wieder auf der Stelle. '

    /* cannot jump over object */
    cannotJumpOverMsg = '{Du} {kann} nicht über {den dobj} springen. '

    /* cannot jump off object */
    cannotJumpOffMsg = '{Du} {kann} nicht {von_dem dobj} springen. '

    /* cannot jump off (with no direct object) from here */
    cannotJumpOffHereMsg = 'Von hier aus kann man nirgendwohin
        springen. '

    /* failed to find a topic in a consultable object */
    cannotFindTopicMsg =
        '{Du} {scheint} das {in_dem dobj} nicht zu finden. '

    /* an actor doesn't accept a command from another actor */
    refuseCommand(targetActor, issuingActor)
    {
        gMessageParams(targetActor, issuingActor);
        return '{Der targetActor} {lehnst/lehnt/lehnen} die Bitte ab. ';
    }

    /* cannot talk to an object (because it makes no sense to do so) */
    notAddressableMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {kann} nicht mit {dem obj} reden. ';
    }

    /* actor won't respond to a request or other communicative gesture */
    noResponseFromMsg(other)
    {
        gMessageParams(other);
        return '{Der other} {antwortet} nicht. ';
    }

    /* trying to give something to someone who already has the object */
    giveAlreadyHasMsg = '{Der iobj} {hat} {den dobj} schon. '

    /* can't talk to yourself */
    cannotTalkToSelfMsg = 'Selbstgespräche bringen nichts. '

    /* can't ask yourself about anything */
    cannotAskSelfMsg = 'Selbstgespräche bringen nichts. '

    /* can't ask yourself for anything */
    cannotAskSelfForMsg = 'Selbstgespräche bringen nichts. '

    /* can't tell yourself about anything */
    cannotTellSelfMsg = 'Selbstgespräche bringen nichts. '

    /* can't give yourself something */
    cannotGiveToSelfMsg = 'Es bringt nichts, {dir} selbst {den dobj}
        zu geben. '
    
    /* can't give something to itself */
    cannotGiveToItselfMsg = 'Es bringt nichts, {den dobj} sich selbst
        zu geben. '

    /* can't show yourself something */
    cannotShowToSelfMsg = 'Es bringt nichts, {dir} selbst {den dobj}
        zu zeigen. '

    /* can't show something to itself */
    cannotShowToItselfMsg = 'Es bringt nichts, {den dobj} sich selbst
        zu zeigen. '

    /* can't give/show something to a non-actor */
    cannotGiveToMsg = '{Du} {kann} {einem iobj} nichts geben. '
    cannotShowToMsg = '{Du} {kann} {einem iobj} nichts zeigen. '

    /* actor isn't interested in something being given/shown */
    notInterestedMsg(actor)
    {
        return '\^' + actor.derName + ' '
            + actor.verbForm(['scheinst', 'scheint', 'scheinen'])
            + ' nicht interessiert zu sein. ';
    }

    /* vague ASK/TELL (for ASK/TELL <actor> <topic> syntax errors) */
    askVagueMsg = '<.parser>Die Geschichte versteht diesen Befehl nicht.
        Schreib FRAG PERSON NACH THEMA (oder kurz F THEMA).<./parser> '
    tellVagueMsg = '<.parser>Die Geschichte versteht diesen Befehl nicht.
        Schreib ERZÄHL PERSON VON THEMA (oder kurz E THEMA).<./parser> '

    /* object cannot hear actor */
    objCannotHearActorMsg(obj)
    {
        return '\^' + obj.derName + ' '
            + obj.verbForm(['scheinst', 'scheint', 'scheinen'])
            + ' {dich} nicht zu hören. ';
    }

    /* actor cannot see object being shown to actor */
    actorCannotSeeMsg(actor, obj)
    {
        return '\^' + actor.derName + ' '
            + actor.verbForm(['scheinst', 'scheint', 'scheinen'])
            + ' ' + obj.denName + ' nicht sehen zu können. ';
    }

    /* not a followable object */
    notFollowableMsg = '{Du} {kann} {dem dobj} nicht folgen. '

    /* cannot follow yourself */
    cannotFollowSelfMsg = '{Du} {kann} {dir} nicht selbst folgen. '

    /* following an object that's in the same location as the actor */
    followAlreadyHereMsg = '{Der dobj} {ist} doch hier. '

    /*
     *   following an object that we *think* is in our same location (in
     *   other words, we're already in the location where we thought we
     *   last saw the object go), but it's too dark to see if that's
     *   really true 
     */
    followAlreadyHereInDarkMsg = '{Der dobj} müsste hier sein, aber {du}
        {kann actor} {ihn dobj} nicht sehen. '

    /* trying to follow an object, but don't know where it went from here */
    followUnknownMsg = '{Du} {weiß} nicht genau, wohin {der dobj} von
        hier gegangen {ist}. '

    /*
     *   we're trying to follow an actor, but we last saw the actor in the
     *   given other location, so we have to go there to follow 
     */
    cannotFollowFromHereMsg(srcLoc)
    {
        return 'Zuletzt {hat actor} {du} {den dobj} bei '
            + srcLoc.getDestName(gActor, gActor.location) + ' gesehen. ';
    }

    /* acknowledge a 'follow' for a target that was in sight */
    okayFollowInSightMsg(loc)
    {
        return '{Du} {folgst/folgt/folgen} {dem dobj} '
            + loc.actorIntoName + '. ';
    }

    /* obj is not a weapon */
    notAWeaponMsg = '{Du} {kann} mit {dem iobj} nichts angreifen. '

    /* no effect attacking obj */
    uselessToAttackMsg = '{Du} {kann} {den dobj} nicht angreifen. '

    /* pushing object has no effect */
    pushNoEffectMsg = 'Das Drücken {des dobj} bewirkt nichts. '

    /* default 'push button' acknowledgment */
    okayPushButtonMsg = '<q>Klick.</q> '

    /* lever is already in pushed state */
    alreadyPushedMsg =
        '{Der dobj} {ist} schon bis zum Anschlag gedrückt. '

    /* default acknowledgment to pushing a lever */
    okayPushLeverMsg = '{Du} {drückst/drückt/drücken} {den dobj} bis
                     zum Anschlag. '

    /* pulling object has no effect */
    pullNoEffectMsg = 'Das Ziehen {an_dem dobj} bewirkt nichts. '

    /* lever is already in pulled state */
    alreadyPulledMsg =
        '{Der dobj} {ist} schon bis zum Anschlag gezogen. '

    /* default acknowledgment to pulling a lever */
    okayPullLeverMsg = '{Du} {ziehst/zieht/ziehen} {den dobj} bis
                     zum Anschlag. '

    /* default acknowledgment to pulling a spring-loaded lever */
    okayPullSpringLeverMsg = '{Du} {ziehst/zieht/ziehen} {den dobj}, aber
        {er dobj} {schnellst/schnellt/schnellen} in die Ausgangslage
        zurück, sobald {du} {ihn dobj} {loslässt/loslässt/loslassen actor}. '

    /* moving object has no effect */
    moveNoEffectMsg = 'Das Bewegen {des dobj} bewirkt nichts. '

    /* cannot move object to other object */
    moveToNoEffectMsg = 'Das würde nichts bringen. '

    /* cannot push an object through travel */
    cannotPushTravelMsg = 'Das würde nichts bringen. '

    /* acknowledge pushing an object through travel */
    okayPushTravelMsg(obj)
    {
        return '<.p>{Du} {schiebst/schiebt/schieben} ' + obj.denName
            + ' hierher. ';
    }

    /* cannot use object as an implement to move something */
    cannotMoveWithMsg =
        '{Du} {kann} mit {dem iobj} nichts bewegen. '

    /* cannot set object to setting */
    cannotSetToMsg = '{Du} {kann} {den dobj} auf nichts einstellen. '

    /* invalid setting for generic Settable */
    setToInvalidMsg = 'So {lässt dobj} sich {der dobj} nicht einstellen. '

    /* default 'set to' acknowledgment */
    okaySetToMsg(val)
        { return 'In Ordnung, {der dobj} {steht} jetzt auf ' + val + '. '; }

    /* cannot turn object */
    cannotTurnMsg = '{Du} {kann} {den dobj} nicht drehen. '

    /* must specify setting to turn object to */
    mustSpecifyTurnToMsg = '{Du} {muss} sagen, auf welche Stellung {du}
                         {ihn dobj} drehen {will actor}. '

    /* cannot turn anything with object */
    cannotTurnWithMsg =
        '{Du} {kann} mit {dem iobj} nichts drehen. '

    /* invalid setting for dial */
    turnToInvalidMsg = 'So {lässt dobj} sich {der dobj} nicht einstellen. '

    /* default 'turn to' acknowledgment */
    okayTurnToMsg(val)
        { return 'In Ordnung, {der dobj} {steht} jetzt auf ' + val + '. '; }

    /* switch is already on/off */
    alreadySwitchedOnMsg = '{Der dobj} {ist} schon an. '
    alreadySwitchedOffMsg = '{Der dobj} {ist} schon aus. '

    /* default acknowledgment for switching on/off */
    okayTurnOnMsg = 'In Ordnung, {der dobj} {ist} jetzt an. '
    okayTurnOffMsg = 'In Ordnung, {der dobj} {ist} jetzt aus. '

    /* flashlight is on but doesn't light up */
    flashlightOnButDarkMsg = '{Du} {schaltest/schaltet/schalten} {den dobj}
        an, aber nichts scheint zu geschehen. '

    /* default acknowledgment for eating something */
    okayEatMsg = '{Du} {isst/isst/essen} {den dobj}. '

    /* object must be burning before doing that */
    mustBeBurningMsg(obj)
    {
        return '{Du} {muss} erst ' + obj.denName
            + ' anzünden. ';
    }

    /* match not lit */
    matchNotLitMsg = '{Der dobj} {brennst/brennt/brennen} nicht. '

    /* lighting a match */
    okayBurnMatchMsg =
        '{Du} {reißt/reißt/reißen} {den dobj} an; eine kleine Flamme
        flackert auf. '

    /* extinguishing a match */
    okayExtinguishMatchMsg = '{Du} {löschst/löscht/löschen} {den dobj},
        und {er dobj} {zerfällst/zerfällt/zerfallen} zu Asche. '

    /* trying to light a candle with no fuel */
    candleOutOfFuelMsg =
        '{Der dobj} {ist} zu weit heruntergebrannt; {er dobj} {lässt}
        sich nicht mehr anzünden. '

    /* lighting a candle */
    okayBurnCandleMsg = '{Du} {zündest/zündet/zünden} {den dobj} an. '

    /* extinguishing a candle that isn't lit */
    candleNotLitMsg = '{Der dobj} {brennst/brennt/brennen} nicht. '

    /* extinguishing a candle */
    okayExtinguishCandleMsg = 'Erledigt. '

    /* cannot consult object */
    cannotConsultMsg =
        '{In_dem dobj} {kann actor} {du} nichts nachschlagen. '

    /* cannot type anything on object */
    cannotTypeOnMsg = '{Du} {kann} {auf_dem dobj} nichts tippen. '

    /* cannot enter anything on object */
    cannotEnterOnMsg = '{Du} {kann} {auf_dem dobj} nichts eingeben. '

    /* cannot switch object */
    cannotSwitchMsg = '{Du} {kann} {den dobj} nicht umschalten. '

    /* cannot flip object */
    cannotFlipMsg = '{Du} {kann} {den dobj} nicht umlegen. '

    /* cannot turn object on/off */
    cannotTurnOnMsg =
        '{Den dobj} {kann actor} {du} nicht einschalten. '
    cannotTurnOffMsg =
        '{Den dobj} {kann actor} {du} nicht ausschalten. '

    /* cannot light */
    cannotLightMsg = '{Du} {kann} {den dobj} nicht anzünden. '

    /* cannot burn */
    cannotBurnMsg = '{Den dobj} {kann actor} {du} nicht verbrennen. '
    cannotBurnWithMsg =
        '{Du} {kann} mit {dem iobj} nichts anzünden. '

    /* cannot burn this specific direct object with this specific iobj */
    cannotBurnDobjWithMsg = '{Du} {kann} {den dobj} nicht mit
                          {dem iobj} anzünden. '

    /* object is already burning */
    alreadyBurningMsg = '{Der dobj} {brennst/brennt/brennen} schon. '

    /* cannot extinguish */
    cannotExtinguishMsg = '{Du} {kann} {den dobj} nicht löschen. '

    /* cannot pour/pour in/pour on */
    cannotPourMsg = '{Den dobj} {kann actor} {du} nicht ausgießen. '
    cannotPourIntoMsg =
        '{Du} {kann} nichts {in_den iobj} gießen. '
    cannotPourOntoMsg =
        '{Du} {kann} nichts {auf_den iobj} gießen. '

    /* cannot attach object to object */
    cannotAttachMsg =
        '{Du} {kann} {den dobj} nirgends befestigen. '
    cannotAttachToMsg =
        '{Du} {kann} nichts {an_dem iobj} befestigen. '

    /* cannot attach to self */
    cannotAttachToSelfMsg =
        '{Du} {kann} {den dobj} nicht an sich selbst befestigen. '

    /* cannot attach because we're already attached to the given object */
    alreadyAttachedMsg =
        '{Der dobj} {ist} schon {an_dem iobj} befestigt. '

    /*
     *   dobj and/or iobj can be attached to certain things, but not to
     *   each other 
     */
    wrongAttachmentMsg =
        '{Du} {kann} {den dobj} nicht {an_dem iobj} befestigen. '

    /* dobj and iobj are attached, but they can't be taken apart */
    wrongDetachmentMsg =
        '{Du} {kann} {den dobj} nicht {von_dem iobj} lösen. '

    /* must detach the object before proceeding */
    mustDetachMsg(obj)
    {
        gMessageParams(obj);
        return '{Du} {muss} {den obj} erst lösen. ';
    }

    /* default message for successful Attachable attachment */
    okayAttachToMsg = 'Erledigt. '

    /* default message for successful Attachable detachment */
    okayDetachFromMsg = 'Erledigt. '

    /* cannot detach object from object */
    cannotDetachMsg = '{Du} {kann} {den dobj} nicht lösen. '
    cannotDetachFromMsg =
        '{Du} {kann} nichts {von_dem iobj} lösen. '

    /* no obvious way to detach a permanent attachment */
    cannotDetachPermanentMsg =
        'Es gibt keine erkennbare Möglichkeit, {den dobj} zu lösen. '

    /* dobj isn't attached to iobj */
    notAttachedToMsg = '{Der dobj} {ist} nicht {an_dem iobj}
        befestigt. '

    /* breaking object would serve no purpose */
    shouldNotBreakMsg =
        'Es hätte keinen Sinn, {den dobj} kaputtzumachen. '

    /* cannot cut that */
    cutNoEffectMsg = 'Mit {dem iobj} {kann actor} {du} {den dobj} nicht
        schneiden. '

    /* can't use iobj to cut anything */
    cannotCutWithMsg = '{Du} {kann} mit {dem iobj} nichts schneiden. '

    /* cannot climb object */
    cannotClimbMsg =
        '{Auf_den dobj} {kann actor} {du} nicht klettern. '

    /* object is not openable/closable */
    cannotOpenMsg = '{Den dobj} {kann actor} {du} nicht öffnen. '
    cannotCloseMsg =
        '{Den dobj} {kann actor} {du} nicht schließen. '

    /* already open/closed */
    alreadyOpenMsg = '{Der dobj} {ist} schon offen. '
    alreadyClosedMsg = '{Der dobj} {ist} schon geschlossen. '

    /* already locked/unlocked */
    alreadyLockedMsg = '{Der dobj} {ist} schon abgeschlossen. '
    alreadyUnlockedMsg = '{Der dobj} {ist} schon aufgeschlossen. '

    /* cannot look in container because it's closed */
    cannotLookInClosedMsg = '{Der dobj} {ist} geschlossen. '

    /* object is not lockable/unlockable */
    cannotLockMsg =
        '{Den dobj} {kann actor} {du} nicht abschließen. '
    cannotUnlockMsg =
        '{Den dobj} {kann actor} {du} nicht aufschließen. '

    /* attempting to open a locked object */
    cannotOpenLockedMsg = '{Der dobj} {scheint} abgeschlossen zu sein. '

    /* object requires a key to unlock */
    unlockRequiresKeyMsg =
        '{Du} {scheint} einen Schlüssel zu brauchen, um {den dobj}
        aufzuschließen. '

    /* object is not a key */
    cannotLockWithMsg =
        '{Der iobj} {scheint} zum Abschließen nicht geeignet zu sein. '
    cannotUnlockWithMsg =
        '{Der iobj} {scheint} zum Aufschließen nicht geeignet zu sein. '

    /* we don't know how to lock/unlock this */
    unknownHowToLockMsg =
        'Es ist nicht klar, wie man {den dobj} abschließt. '
    unknownHowToUnlockMsg =
        'Es ist nicht klar, wie man {den dobj} aufschließt. '

    /* the key (iobj) does not fit the lock (dobj) */
    keyDoesNotFitLockMsg = '{Der iobj} {passt} nicht ins Schloss. '

    /* found key on keyring */
    foundKeyOnKeyringMsg(ring, key)
    {
        gMessageParams(ring, key);
        return '{Du} {probierst/probiert/probieren} jeden
            Schlüssel {an_dem ring} aus und {findet actor} heraus, dass
            {der key} ins Schloss {passt}. ';
    }

    /* failed to find a key on keyring */
    foundNoKeyOnKeyringMsg(ring)
    {
        gMessageParams(ring);
        return '{Du} {probierst/probiert/probieren} jeden
            Schlüssel {an_dem ring} aus, aber keiner passt ins Schloss. ';
    }

    /* not edible/drinkable */
    cannotEatMsg = '{Der dobj} {scheint} nicht essbar zu sein. '
    cannotDrinkMsg = '{Den dobj} {kann actor} {du} wohl nicht
        trinken. '

    /* cannot clean object */
    cannotCleanMsg =
        '{Du} {weiß} nicht, wie {du} {den dobj} sauber machen
        {sollst/soll/sollen actor}. '
    cannotCleanWithMsg =
        '{Du} {kann} mit {dem iobj} nichts sauber machen. '

    /* cannot attach key (dobj) to (iobj) */
    cannotAttachKeyToMsg =
        '{Du} {kann} {den dobj} nicht {an_den iobj} hängen. '

    /* actor cannot sleep */
    cannotSleepMsg = '{Du} {bist/ist/sind} gerade nicht müde. '

    /* cannot sit/lie/stand/get on/get out of */
    cannotSitOnMsg =
        '{Auf_den dobj} {kann actor} {du} {dich} nicht setzen. '
    cannotLieOnMsg =
        '{Auf_den dobj} {kann actor} {du} {dich} nicht legen. '
    cannotStandOnMsg = '{Du} {kann} nicht {auf_dem dobj} stehen. '
    cannotBoardMsg = '{Du} {kann} nicht {in_den dobj} steigen. '
    cannotUnboardMsg = '{Du} {kann} nicht {aus_dem dobj} steigen. '
    cannotGetOffOfMsg = '{Du} {kann} nicht {von_dem dobj} steigen. '

    /* standing on a PathPassage */
    cannotStandOnPathMsg = 'Wenn {du} {dem dobj} folgen {will actor},
        sag es einfach. '

    /* cannot sit/lie/stand on something being held */
    cannotEnterHeldMsg =
        '{Du} {kann} das nicht tun, solange {du} {den dobj}
        {hältst/hält/halten actor}. '

    /* cannot get out (of current location) */
    cannotGetOutMsg = '{Du} {ist} in nichts, woraus {du} aussteigen
        {kann actor}. '

    /* actor is already in a location */
    alreadyInLocMsg = '{Du} {ist} schon {im dobj}. '

    /* actor is already standing/sitting on/lying on */
    alreadyStandingMsg = '{Du} {steht} schon. '
    alreadyStandingOnMsg = '{Du} {steht} schon {im dobj}. '
    alreadySittingMsg = '{Du} {sitzt} schon. '
    alreadySittingOnMsg = '{Du} {sitzt} schon {im dobj}. '
    alreadyLyingMsg = '{Du} {liegt} schon. '
    alreadyLyingOnMsg = '{Du} {liegt} schon {im dobj}. '

    /* getting off something you're not on */
    notOnPlatformMsg = '{Du} {ist} nicht {im dobj}. '

    /* no room to stand/sit/lie on dobj */
    noRoomToStandMsg =
        '{Im dobj} ist kein Platz, um zu stehen. '
    noRoomToSitMsg =
        '{Im dobj} ist kein Platz, um zu sitzen. '
    noRoomToLieMsg =
        '{Im dobj} ist kein Platz, um zu liegen. '

    /* default report for standing up/sitting down/lying down */
    okayPostureChangeMsg(posture)
    {
        return 'In Ordnung, {du} {' + posture.verbForms.join('/')
            + '} jetzt. ';
    }

    /* default report for standing/sitting/lying in/on something */
    roomOkayPostureChangeMsg(posture, obj)
    {
        gMessageParams(obj);
        return 'In Ordnung, {du} {' + posture.verbForms.join('/')
            + '} jetzt {im obj}. ';
    }

    /* default report for getting off of a platform */
    okayNotStandingOnMsg = 'In Ordnung, {du} {ist} nicht mehr {im dobj}. '

    /* cannot fasten/unfasten */
    cannotFastenMsg = '{Du} {kann} {den dobj} nicht festmachen. '
    cannotFastenToMsg =
        '{Du} {kann} nichts {an_dem iobj} festmachen. '
    cannotUnfastenMsg = '{Du} {kann} {den dobj} nicht losmachen. '
    cannotUnfastenFromMsg =
        '{Du} {kann} nichts {von_dem iobj} losmachen. '

    /* cannot plug/unplug */
    cannotPlugInMsg = '{Du} {sieht} keine Möglichkeit, {den dobj}
        einzustecken. '
    cannotPlugInToMsg =
        '{Du} {sieht} keine Möglichkeit, etwas {in_den iobj} zu stecken. '
    cannotUnplugMsg = '{Du} {sieht} keine Möglichkeit, {den dobj}
        auszustecken. '
    cannotUnplugFromMsg =
        '{Du} {sieht} keine Möglichkeit, etwas {aus_dem iobj} zu ziehen. '

    /* cannot screw/unscrew */
    cannotScrewMsg = '{Du} {sieht} keine Möglichkeit, {den dobj}
        festzuschrauben. '
    cannotScrewWithMsg =
        '{Du} {kann} mit {dem iobj} nichts schrauben. '
    cannotUnscrewMsg = '{Du} {sieht} keine Möglichkeit, {den dobj}
        abzuschrauben. '
    cannotUnscrewWithMsg =
        '{Du} {kann} mit {dem iobj} nichts abschrauben. '

    /* cannot enter/go through */
    cannotEnterMsg =
        '{Den dobj} {kann actor} {du} nicht betreten. '
    cannotGoThroughMsg =
        'Durch {den dobj} {kann actor} {du} nicht gehen. '
        
    /* can't throw something at itself */
    cannotThrowAtSelfMsg =
        '{Du} {kann} {den dobj} nicht nach sich selbst werfen. '

    /* can't throw something at an object inside itself */
    cannotThrowAtContentsMsg = '{Du} {muss} erst {den iobj}
        {aus_dem dobj} nehmen. '

    /* can't throw through a sense connector */
    cannotThrowThroughMsg(target, loc)
    {
        gMessageParams(target, loc);
        return '{Du} {kann} nichts durch {den loc} werfen. ';
    }

    /* shouldn't throw something at the floor */
    shouldNotThrowAtFloorMsg =
        '{Du} {sollst/sollte/sollten} {ihn dobj} lieber einfach hinlegen. '

    /* THROW <obj> <direction> isn't supported; use THROW AT instead */
    dontThrowDirMsg =
        ('<.parser>Du musst genauer sagen, wonach '
         + (gActor.referralPerson == ThirdPerson
            ? '{der actor} {den dobj} werfen soll'
            : 'du {den dobj} werfen willst')
         + '.<./parser> ')

    /* thrown object bounces off target (short report) */
    throwHitMsg(projectile, target)
    {
        gMessageParams(projectile, target);
        return '{Der projectile} {triffst/trifft/treffen} {den target}, ohne
            erkennbare Wirkung. ';
    }

    /* thrown object lands on target */
    throwFallMsg(projectile, target)
    {
        gMessageParams(projectile, target);
        return '{Der projectile} {landest/landet/landen} {auf_dem target}. ';
    }

    /* thrown object bounces off target and falls to destination */
    throwHitFallMsg(projectile, target, dest)
    {
        gMessageParams(projectile, target);
        return '{Der projectile} {triffst/trifft/treffen} {den target}
            ohne erkennbare Wirkung und {fällt projectile} '
            + dest.putInName + '. ';
    }

    /* thrown object falls short of distant target (sentence prefix only) */
    throwShortMsg(projectile, target)
    {
        gMessageParams(projectile, target);
        return '{Der projectile} {fällt} weit vor {dem target} '
               + 'zu Boden. ';
    }
        
    /* thrown object falls short of distant target */
    throwFallShortMsg(projectile, target, dest)
    {
        gMessageParams(projectile, target);
        return '{Der projectile} {fällt} weit vor {dem target} '
            + dest.putInName + '. ';
    }

    /* target catches object */
    throwCatchMsg(obj, target)
    {
        return '\^' + target.derName + ' '
            + target.verbForm(['fängst', 'fängt', 'fangen'])
            + ' ' + obj.denName + '. ';
    }

    /* we're not a suitable target for THROW TO (because we're not an NPC) */
    cannotThrowToMsg = '{Du} {kann} {einem iobj} nichts zuwerfen. '

    /* target does not want to catch anything */
    willNotCatchMsg(catcher)
    {
        return '\^' + catcher.derName + ' '
            + catcher.verbForm(['siehst', 'sieht', 'sehen'])
            + ' nicht so aus, als ' + catcher.verbForm(['willst', 'will',
            'wollen']) + ' ' + catcher.erName + ' etwas fangen. ';
    }

    /* cannot kiss something */
    cannotKissMsg = '{Den dobj} zu küssen bewirkt nichts. '

    /* person uninterested in being kissed */
    cannotKissActorMsg
        = 'Das würde {dem dobj} wohl nicht gefallen. '

    /* cannot kiss yourself */
    cannotKissSelfMsg = '{Du} {kann} {dich} nicht selbst küssen. '

    /* it is now dark at actor's location */
    newlyDarkMsg = 'Jetzt ist es stockdunkel. '
;

/*
 *   Non-player character verb messages.  By default, we inherit all of
 *   the messages defined for the player character, but we override some
 *   that must be rephrased slightly to make sense for NPC's.
 */
npcActionMessages: playerActionMessages
    /* "wait" */
    timePassesMsg = '{Du} {wartest/wartet/warten}... '

    /* trying to move a Fixture/Immovable */
    cannotMoveFixtureMsg = '{Du} {kann} {den dobj} nicht bewegen. '
    cannotMoveImmovableMsg = '{Du} {kann} {den dobj} nicht bewegen. '

    /* trying to take/move/put a Heavy object */
    cannotTakeHeavyMsg =
        '{Der dobj} {ist} zu schwer, als dass {der actor} {ihn dobj}
        nehmen {kann actor}. '
    cannotMoveHeavyMsg =
        '{Der dobj} {ist} zu schwer, als dass {der actor} {ihn dobj}
        bewegen {kann actor}. '
    cannotPutHeavyMsg =
        '{Der dobj} {ist} zu schwer, als dass {der actor} {ihn dobj}
        bewegen {kann actor}. '

    /* trying to move a component object */
    cannotMoveComponentMsg(loc)
    {
        return '{Du} {kann} das nicht tun, weil {der dobj} ein Teil '
            + loc.desName + ' {ist}. ';
    }

    /* default successful 'take' response */
    okayTakeMsg = '{Du} {nimmt} {den dobj}. '

    /* default successful 'drop' response */
    okayDropMsg = '{Du} {legt} {den dobj} ab. '

    /* default successful 'put in' response */
    okayPutInMsg = '{Du} {steckt} {den dobj} {in_den iobj}. '

    /* default successful 'put on' response */
    okayPutOnMsg = '{Du} {legt} {den dobj} {auf_den iobj}. '

    /* default successful 'put under' response */
    okayPutUnderMsg =
        '{Du} {legt} {den dobj} {unter_den iobj}. '

    /* default successful 'put behind' response */
    okayPutBehindMsg =
        '{Du} {legt} {den dobj} {hinter_den iobj}. '

    /* default succesful response to 'wear obj' */
    okayWearMsg =
        '{Du} {ziehst/zieht/ziehen} {den dobj} an. '

    /* default successful response to 'doff obj' */
    okayDoffMsg = '{Du} {ziehst/zieht/ziehen} {den dobj} aus. '

    /* default successful responses to open/close */
    okayOpenMsg = '{Du} {öffnet} {den dobj}. '
    okayCloseMsg = '{Du} {schließt} {den dobj}. '

    /* default successful responses to lock/unlock */
    okayLockMsg = '{Du} {schließt} {den dobj} ab. '
    okayUnlockMsg = '{Du} {schließt} {den dobj} auf. '

    /* push/pull/move with no effect */
    pushNoEffectMsg = '{Du} {drückst/drückt/drücken} {den dobj}, ohne '
                      + 'erkennbare Wirkung. '
    pullNoEffectMsg = '{Du} {ziehst/zieht/ziehen} {an_dem dobj}, ohne '
                      + 'erkennbare Wirkung. '
    moveNoEffectMsg = '{Du} {versuchst/versucht/versuchen}, {den dobj} zu '
                      + 'bewegen, ohne erkennbare Wirkung. '
    moveToNoEffectMsg = '{Du} {lässt} {den dobj}, wo {er dobj} {ist}. '

    whereToGoMsg =
        'Du musst sagen, in welche Richtung {der actor} gehen soll. '

    /* object is too large for container */
    tooLargeForContainerMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {der obj} zu groß
            für {den cont} {ist}. ';
    }

    /* object is too large for underside */
    tooLargeForUndersideMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {der obj} nicht
            {unter_den cont} {passt}. ';
    }

    /* object is too large to fit behind something */
    tooLargeForRearMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {der obj} nicht
            {hinter_den cont} {passt}. ';
    }

    /* container doesn't have room for object */
    containerTooFullMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {in_dem cont} kein Platz
            mehr für {den obj} ist. ';
    }

    /* surface doesn't have room for object */
    surfaceTooFullMsg(obj, cont)
    {
        gMessageParams(obj, cont);
        return '{Du} {kann} das nicht tun, weil {auf_dem cont} kein Platz
            mehr für {den obj} ist. ';
    }

    /* the dobj doesn't fit on this keyring */
    objNotForKeyringMsg = '{Du} {kann} das nicht tun, weil {der dobj}
        nicht {an_den iobj} {passt}. '

    /* taking dobj from iobj, but dobj isn't in iobj */
    takeFromNotInMsg = '{Du} {kann} das nicht tun, weil
        {der dobj} nicht {in_dem iobj} {ist}. '

    /* taking dobj from surface, but dobj isn't on iobj */
    takeFromNotOnMsg = '{Du} {kann} das nicht tun, weil
        {der dobj} nicht {auf_dem iobj} {ist}. '

    /* taking dobj under something, but dobj isn't under iobj */
    takeFromNotUnderMsg = '{Du} {kann} das nicht tun, weil
        {der dobj} nicht {unter_dem iobj} {ist}. '

    /* taking dobj from behind something, but dobj isn't behind iobj */
    takeFromNotBehindMsg = '{Du} {kann} das nicht tun, weil
        {der dobj} nicht {hinter_dem iobj} {ist}. '

    /* cannot jump off (with no direct object) from here */
    cannotJumpOffHereMsg = 'Hier kann {der actor} nirgendwohin
        springen. '

    /* should not break object */
    shouldNotBreakMsg = '{Du} {will} {den dobj} nicht
        kaputtmachen. '

    /* report for standing up/sitting down/lying down */
    okayPostureChangeMsg(posture)
        { return '{Du} ' + posture.msgVerbI + '. '; }

    /* report for standing/sitting/lying in/on something */
    roomOkayPostureChangeMsg(posture, obj)
    {
        gMessageParams(obj);
        return '{Du} ' + posture.msgVerbT + ' {ins obj}. ';
    }

    /* report for getting off a platform */
    okayNotStandingOnMsg = '{Du} {steigst/steigt/steigen} {aus dobj}. '

    /* default 'turn to' acknowledgment */
    okayTurnToMsg(val)
    {
        return '{Du} {drehst/dreht/drehen} {den dobj} auf '
            + val + '. ';
    }

    /* default 'push button' acknowledgment */
    okayPushButtonMsg = '{Du} {drückst/drückt/drücken} {den dobj}. '

    /* default acknowledgment for switching on/off */
    okayTurnOnMsg = '{Du} {schaltest/schaltet/schalten} {den dobj} ein. '
    okayTurnOffMsg = '{Du} {schaltest/schaltet/schalten} {den dobj} aus. '

    /* the key (iobj) does not fit the lock (dobj) */
    keyDoesNotFitLockMsg = '{Du} {probierst/probiert/probieren} {den iobj}
                         aus, aber {er iobj} {passt} nicht ins Schloss. '

    /* acknowledge entering "follow" mode */
    okayFollowModeMsg = '<q>In Ordnung, ich folge {dem dobj}.</q> '

    /* note that we're already in "follow" mode */
    alreadyFollowModeMsg = '<q>Ich folge {dem dobj} doch schon.</q> '

    /* extinguishing a candle */
    okayExtinguishCandleMsg = '{Du} {löschst/löscht/löschen} {den dobj}. '

    /* acknowledge attachment */
    okayAttachToMsg =
        '{Du} {befestigst/befestigt/befestigen} {den dobj} {an_dem iobj}. '

    /* acknowledge detachment */
    okayDetachFromMsg =
        '{Du} {löst/löst/lösen} {den dobj} {von_dem iobj}. '

    /*
     *   the PC's responses to conversational actions applied to oneself
     *   need some reworking for NPC's 
     */
    cannotTalkToSelfMsg = 'Selbstgespräche bringen {dem actor}
        nichts. '
    cannotAskSelfMsg = 'Selbstgespräche bringen {dem actor}
        nichts. '
    cannotAskSelfForMsg = 'Selbstgespräche bringen {dem actor}
        nichts. '
    cannotTellSelfMsg = 'Selbstgespräche bringen {dem actor}
        nichts. '
    cannotGiveToSelfMsg = 'Es bringt {dem actor} nichts, sich selbst
        {den dobj} zu geben. '
    cannotShowToSelfMsg = 'Es bringt {dem actor} nichts, sich selbst
        {den dobj} zu zeigen. '
;

/* ------------------------------------------------------------------------ */
/*
 *   Standard tips
 */

scoreChangeTip: Tip
    "Wenn du künftig keine Hinweise auf Änderungen des Punktestands
    bekommen willst, gib <<aHref('hinweise aus', 'HINWEISE AUS',
    'Hinweise auf den Punktestand abschalten')>> ein."
;

footnotesTip: Tip
    "Eine Zahl in [eckigen Klammern] wie die obige verweist auf eine
    Fußnote, die du mit FUSSNOTE und der Nummer lesen kannst, zum Beispiel
    <<aHref('fußnote 1', 'FUSSNOTE 1', 'Fußnote [1] zeigen')>>.  Fußnoten
    enthalten meist Hintergründe, die interessant, aber für die Geschichte
    nicht nötig sind.  Wenn du gar keine Fußnoten sehen willst, kannst du
    das mit <<aHref('fußnoten', 'FUSSNOTEN', 'Anzeige der Fußnoten
    einstellen')>> einstellen."
;

oopsTip: Tip
    "Falls das ein Tippfehler war, kannst du ihn jetzt mit OOPS und dem
    richtigen Wort verbessern.  Immer wenn die Geschichte auf ein
    unbekanntes Wort hinweist, kannst du es mit OOPS als nächstem Befehl
    verbessern."
;

fullScoreTip: Tip
    "Um deine Punkte im Einzelnen zu sehen, gib
    <<aHref('alle punkte', 'ALLE PUNKTE')>> ein."
;

exitsTip: Tip
    "Mit dem Befehl AUSGÄNGE stellst du ein, wo die Ausgänge gezeigt werden.
    <<aHref('ausgänge status', 'AUSGÄNGE STATUS',
            'Ausgänge in der Statuszeile zeigen')>>
    zeigt sie in der Statuszeile,
    <<aHref('ausgänge schau', 'AUSGÄNGE SCHAU',
            'Ausgänge in den Raumbeschreibungen zeigen')>>
    in jeder Raumbeschreibung,
    <<aHref('ausgänge ein', 'AUSGÄNGE EIN', 'Alle Ausgangslisten zeigen')>>
    an beiden Stellen, und
    <<aHref('ausgänge aus', 'AUSGÄNGE AUS', 'Alle Ausgangslisten
            abschalten')>>
    schaltet beide ab."
;

undoTip: Tip
    "Falls das nicht ganz so gelaufen ist wie erwartet: Du kannst einen
    Zug jederzeit mit <<aHref('rückgängig', 'RÜCKGÄNGIG',
        'Den letzten Befehl zurücknehmen')>> zurücknehmen, auch mehrmals
    hintereinander. "
;


/* ------------------------------------------------------------------------ */
/*
 *   Listers
 */

/*
 *   The basic "room lister" object - this is the object that we use by
 *   default with showList() to construct the listing of the portable
 *   items in a room when displaying the room's description.  
 */
roomLister: Lister
    listCase = AccCase
    showListPrefixWide(itemCount, pov, parent) { "{Du} {sieht} "; }
    showListSuffixWide(itemCount, pov, parent) { " hier. "; }

    /* show the tall prefix */
    showListPrefixTall(itemCount, pov, parent) { "{Du} {sieht}:"; }
;

/*
 *   The basic room lister for dark rooms 
 */
darkRoomLister: Lister
    listCase = AccCase
    showListPrefixWide(itemCount, pov, parent)
        { "Im Dunkeln {kann actor} {du} "; }

    showListSuffixWide(itemCount, pov, parent) { " erkennen. "; }

    showListPrefixTall(itemCount, pov, parent)
        { "Im Dunkeln {sieht actor} {du}:"; }
;

/*
 *   A "remote room lister".  This is used to describe the contents of an
 *   adjoining room.  For example, if an actor is standing in one room,
 *   and can see into a second top-level room through a window, we'll use
 *   this lister to describe the objects the actor can see through the
 *   window. 
 */
class RemoteRoomLister: Lister
    construct(room) { remoteRoom = room; }
    listCase = AccCase
    
    showListPrefixWide(itemCount, pov, parent)
        { "\^<<remoteRoom.inRoomName(pov)>> {sieht actor} {du} "; }
    showListSuffixWide(itemCount, pov, parent)
        { ". "; }

    showListPrefixTall(itemCount, pov, parent)
        { "\^<<remoteRoom.inRoomName(pov)>> {sieht actor} {du}:"; }

    /* the remote room we're viewing */
    remoteRoom = nil
;

/*
 *   A simple customizable room lister.  This can be used to create custom
 *   listers for things like remote room contents listings.  We act just
 *   like any ordinary room lister, but we use custom prefix and suffix
 *   strings provided during construction.  
 */
class CustomRoomLister: Lister
    construct(prefix, suffix)
    {
        prefixStr = prefix;
        suffixStr = suffix;
    }

    showListPrefixWide(itemCount, pov, parent) { "<<prefixStr>> "; }
    showListSuffixWide(itemCount, pov, parent) { "<<suffixStr>> "; }
    showListPrefixTall(itemCount, pov, parent) { "<<prefixStr>>:"; }

    /* our prefix and suffix strings */
    prefixStr = nil
    suffixStr = nil
;

/*
 *   Single-list inventory lister.  This shows the inventory listing as a
 *   single list, with worn items mixed in among the other inventory items
 *   and labeled "(being worn)".  
 */
actorSingleInventoryLister: InventoryLister
    listCase = AccCase
    showListPrefixWide(itemCount, pov, parent)
        { "<<buildSynthParam('Der', parent)>> {hat} "; }
    showListSuffixWide(itemCount, pov, parent)
        { " dabei. "; }

    showListPrefixTall(itemCount, pov, parent)
        { "<<buildSynthParam('Der', parent)>> {hat} dabei:"; }
    showListContentsPrefixTall(itemCount, pov, parent)
    {
        "<<buildSynthParam('Ein', parent)>>, <<parent.derNom>> Folgendes
        dabei {hat}:";
    }

    showListEmpty(pov, parent)
        { "<<buildSynthParam('Der', parent)>> {hat} nichts dabei. "; }
;

/*
 *   Standard inventory lister for actors - this will work for the player
 *   character and NPC's as well.  This lister uses a "divided" format,
 *   which segregates the listing into items being carried and items being
 *   worn.  We'll combine the two lists into a single sentence if the
 *   overall list is short, otherwise we'll show two separate sentences for
 *   readability.  
 */
actorInventoryLister: DividedInventoryLister
    listCase = AccCase
    /*
     *   Show the combined inventory listing, putting together the raw
     *   lists of the items being carried and the items being worn. 
     */
    showCombinedInventoryList(parent, carrying, wearing)
    {
        /* if one or the other sentence is empty, the format is simple */
        if (carrying == '' && wearing == '')
        {
            /* the parent is completely empty-handed */
            showInventoryEmpty(parent);
        }
        else if (carrying == '')
        {
            /* the whole list is being worn */
            showInventoryWearingOnly(parent, wearing);
        }
        else if (wearing == '')
        {
            /* the whole list is being carried */
            showInventoryCarryingOnly(parent, carrying);
        }
        else
        {
            /*
             *   Both listings are populated.  Count the number of
             *   comma-separated or semicolon-separated phrases in each
             *   list.  This will give us an estimate of the grammatical
             *   complexity of each list.  If we have very short lists, a
             *   single sentence will be easier to read; if the lists are
             *   long, we'll show the lists in separate sentences.  
             */
            if (countPhrases(carrying) + countPhrases(wearing)
                <= singleSentenceMaxNouns)
            {
                /* short enough: use a single-sentence format */
                showInventoryShortLists(parent, carrying, wearing);
            }
            else
            {
                /* long: use a two-sentence format */
                showInventoryLongLists(parent, carrying, wearing);
            }
        }
    }

    /*
     *   Count the noun phrases in a string.  We'll count the number of
     *   elements in the list as indicated by commas and semicolons.  This
     *   might not be a perfect count of the actual number of noun phrases,
     *   since we could have commas setting off some other kind of clauses,
     *   but it nonetheless will give us a good estimate of the overall
     *   complexity of the text, which is what we're really after.  The
     *   point is that we want to break up the listings if they're long,
     *   but combine them into a single sentence if they're short.  
     */
    countPhrases(txt)
    {
        local cnt;
        
        /* if the string is empty, there are no phrases at all */
        if (txt == '')
            return 0;

        /* a non-empty string has at least one phrase */
        cnt = 1;

        /* scan for commas and semicolons */
        for (local startIdx = 1 ;;)
        {
            local idx;
            
            /* find the next phrase separator */
            idx = rexSearch(phraseSepPat, txt, startIdx);

            /* if we didn't find it, we're done */
            if (idx == nil)
                break;

            /* count it */
            ++cnt;

            /* continue scanning after the separator */
            startIdx = idx[1] + idx[2];
        }

        /* return the count */
        return cnt;
    }

    phraseSepPat = static new RexPattern(',(?! und )|;| und |<rparen>')

    /*
     *   Once we've made up our mind about the format, we'll call one of
     *   these methods to show the final sentence.  These are all separate
     *   methods so that the individual formats can be easily tweaked
     *   without overriding the whole combined-inventory-listing method. 
     */
    showInventoryEmpty(parent)
    {
        "<<buildSynthParam('Der', parent)>> {hat} nichts dabei. ";
    }
    showInventoryWearingOnly(parent, wearing)
    {
        "<<buildSynthParam('Der', parent)>> {hat} nichts dabei
        und {trägt} <<wearing>>. ";
    }
    showInventoryCarryingOnly(parent, carrying)
    {
        "<<buildSynthParam('Der', parent)>> {hat} <<carrying>> dabei. ";
    }
    showInventoryShortLists(parent, carrying, wearing)
    {
        local nm = gSynthMessageParam(parent);
        
        /* short lists - combine carried and worn in a single sentence */
        "<<buildParam('Der', nm)>> {hat} <<carrying>> dabei
        und {trägt} <<wearing>>. ";
    }
    showInventoryLongLists(parent, carrying, wearing)
    {
        local nm = gSynthMessageParam(parent);

        /* long lists - show carried and worn in separate sentences */
        "<<buildParam('Der', nm)>> {hat} <<carrying>> dabei.
        <<buildParam('Er', nm)>> {trägt} <<wearing>>. ";
    }

    /*
     *   For 'tall' listings, we'll use the standard listing style, so we
     *   need to provide the framing messages for the tall-mode listing.  
     */
    showListPrefixTall(itemCount, pov, parent)
        { "<<buildSynthParam('Der', parent)>> {hat} dabei:"; }
    showListContentsPrefixTall(itemCount, pov, parent)
    {
        "<<buildSynthParam('Ein', parent)>>, <<parent.derNom>> Folgendes
        dabei {hat}:";
    }
    showListEmpty(pov, parent)
        { "<<buildSynthParam('Der', parent)>> {hat} nichts dabei. "; }
;

/*
 *   Special inventory lister for non-player character descriptions - long
 *   form lister.  This is used to display the inventory of an NPC as part
 *   of the full description of the NPC.
 *   
 *   This long form lister is meant for actors with lengthy descriptions.
 *   We start the inventory listing on a new line, and use the actor's
 *   full name in the list preface.  
 */
actorHoldingDescInventoryListerLong: actorInventoryLister
    showInventoryEmpty(parent)
    {
        /* empty inventory - saying nothing in an actor description */
    }
    showInventoryWearingOnly(parent, wearing)
    {
        "<.p><<buildSynthParam('Der', parent)>> {trägt}
        <<wearing>>. ";
    }
    showInventoryCarryingOnly(parent, carrying)
    {
        "<.p><<buildSynthParam('Der', parent)>> {hat}
        <<carrying>> dabei. ";
    }
    showInventoryShortLists(parent, carrying, wearing)
    {
        local nm = gSynthMessageParam(parent);

        /* short lists - combine carried and worn in a single sentence */
        "<.p><<buildParam('Der', nm)>> {hat} <<carrying>> dabei
        und {trägt} <<wearing>>. ";
    }
    showInventoryLongLists(parent, carrying, wearing)
    {
        local nm = gSynthMessageParam(parent);

        /* long lists - show carried and worn in separate sentences */
        "<.p><<buildParam('Der', nm)>> {hat} <<carrying>> dabei.
        <<buildParam('Er', nm)>> {trägt} <<wearing>>. ";
    }
;

/* short form of non-player character description inventory lister */
actorHoldingDescInventoryListerShort: actorInventoryLister
    showInventoryEmpty(parent)
    {
        /* empty inventory - saying nothing in an actor description */
    }
    showInventoryWearingOnly(parent, wearing)
    {
        "<<buildSynthParam('Er', parent)>> {trägt} <<wearing>>. ";
    }
    showInventoryCarryingOnly(parent, carrying)
    {
        "<<buildSynthParam('Er', parent)>> {hat} <<carrying>> dabei. ";
    }
    showInventoryShortLists(parent, carrying, wearing)
    {
        local nm = gSynthMessageParam(parent);

        /* short lists - combine carried and worn in a single sentence */
        "<<buildParam('Er', nm)>> {hat} <<carrying>> dabei und
        {trägt} <<wearing>>. ";
    }
    showInventoryLongLists(parent, carrying, wearing)
    {
        local nm = gSynthMessageParam(parent);

        /* long lists - show carried and worn in separate sentences */
        "<<buildParam('Er', nm)>> {hat} <<carrying>> dabei.
        <<buildParam('Er', nm)>> {trägt} <<wearing>>. ";
    }
;

/*
 *   Base contents lister for things.  This is used to display the contents
 *   of things shown in room and inventory listings; we subclass this for
 *   various purposes 
 */
class BaseThingContentsLister: Lister
    listCase = AccCase
    showListPrefixWide(itemCount, pov, parent)
    {
        "\^<<parent.derName>> <<parent.verbForm(['enthältst', 'enthält',
        'enthalten'])>> ";
    }
    showListSuffixWide(itemCount, pov, parent)
        { ". "; }
    showListPrefixTall(itemCount, pov, parent)
    {
        "\^<<parent.derName>> <<parent.verbForm(['enthältst', 'enthält',
        'enthalten'])>>:";
    }
    showListContentsPrefixTall(itemCount, pov, parent)
    {
        "<<parent.einName>>, <<parent.derNom>> Folgendes <<
        parent.verbForm(['enthältst', 'enthält', 'enthalten'])>>:";
    }
;

/*
 *   Contents lister for things.  This is used to display the second-level
 *   contents lists for things listed in the top-level list for a room
 *   description, inventory listing, or object description.  
 */
thingContentsLister: ContentsLister, BaseThingContentsLister
;

/*
 *   Contents lister for descriptions of things - this is used to display
 *   the contents of a thing as part of the long description of the thing
 *   (in response to an "examine" command); it differs from a regular
 *   thing contents lister in that we use a pronoun to refer to the thing,
 *   rather than its full name, since the full name was probably just used
 *   in the basic long description.  
 */
thingDescContentsLister: DescContentsLister, BaseThingContentsLister
    showListPrefixWide(itemCount, pov, parent)
    {
        "\^<<parent.erName>> <<parent.verbForm(['enthältst', 'enthält',
        'enthalten'])>> ";
    }
;

/*
 *   Contents lister for openable things.
 */
openableDescContentsLister: thingDescContentsLister
    showListEmpty(pov, parent)
    {
        "\^<<parent.openStatus>>. ";
    }
    showListPrefixWide(itemCount, pov, parent)
    {
        "\^<<parent.openStatus>> und <<parent.verbForm(['enthältst',
        'enthält', 'enthalten'])>> ";
    }
;

/*
 *   Base contents lister for "LOOK <PREP>" commands (LOOK IN, LOOK UNDER,
 *   LOOK BEHIND, etc).  This can be subclasses for the appropriate LOOK
 *   <PREP> command matching the container type - LOOK UNDER for
 *   undersides, LOOK BEHIND for rear containers, etc.  To use this class,
 *   combine it via multiple inheritance with the appropriate
 *   Base<Prep>ContentsLister for the preposition type.  
 */
class LookWhereContentsLister: DescContentsLister
    showListEmpty(pov, parent)
    {
        /* show a default message indicating the surface is empty */
        gMessageParams(parent);
        defaultDescReport('{Du} {sieht} nichts '
                          + parent.prepDatName(parent.objInPrep) + '. ');
    }
;

/*
 *   Contents lister for descriptions of things whose contents are
 *   explicitly inspected ("look in").  This differs from a regular
 *   contents lister in that we explicitly say that the object is empty if
 *   it's empty.
 */
thingLookInLister: LookWhereContentsLister, BaseThingContentsLister
    showListEmpty(pov, parent)
    {
        /*
         *   Indicate that the list is empty, but make this a default
         *   descriptive report.  This way, if we report any special
         *   descriptions for items contained within the object, we'll
         *   suppress this default description that there's nothing to
         *   describe, which is clearly wrong if there are
         *   specially-described contents. 
         */
        gMessageParams(parent);
        defaultDescReport('{Du} {sieht} nichts Besonderes
            {in_dem parent}. ');
    }
;

/*
 *   Default contents lister for newly-revealed objects after opening a
 *   container.  
 */
openableOpeningLister: BaseThingContentsLister
    listCase = NomCase
    showListEmpty(pov, parent) { }
    showListPrefixWide(itemCount, pov, parent)
    {
        gMessageParams(pov, parent);
        if (pov.isPlayerChar())
            "Beim Öffnen {des parent} <<itemCount == 1 ? 'kommt' : 'kommen'
            >> ";
        else
            "{Der pov} {öffnet} {den parent}.  Darin <<itemCount == 1
            ? 'ist' : 'sind'>> ";
    }
    showListSuffixWide(itemCount, pov, parent)
    {
        if (pov.isPlayerChar())
            " zum Vorschein. ";
        else
            ". ";
    }
;

/*
 *   Base contents lister.  This class handles contents listings for most
 *   kinds of specialized containers - Surfaces, RearConainers,
 *   RearSurfaces, and Undersides.  The main variation in the contents
 *   listings for these various types of containers is simply the
 *   preposition that's used to describe the relationship between the
 *   container and the contents, and for this we can look to the objInPrep
 *   property of the container.  
 */
class BaseContentsLister: Lister
    listCase = NomCase
    showListPrefixWide(itemCount, pov, parent)
    {
        "\^<<parent.prepDatName(parent.objInPrep)>>
        <<itemCount == 1 ? 'ist' : 'sind'>> ";
    }
    showListSuffixWide(itemCount, pov, parent)
    {
        ". ";
    }
    showListPrefixTall(itemCount, pov, parent)
    {
        "\^<<parent.prepDatName(parent.objInPrep)>>
        <<itemCount == 1 ? 'ist' : 'sind'>>:";
    }
    showListContentsPrefixTall(itemCount, pov, parent)
    {
        "<<parent.einName>>, <<parent.objInPrep>> <<parent.derDat>>
        Folgendes ist:";
    }
;


/*
 *   Base class for contents listers for a surface 
 */
class BaseSurfaceContentsLister: BaseContentsLister
;

/*
 *   Contents lister for a surface 
 */
surfaceContentsLister: ContentsLister, BaseSurfaceContentsLister
;

/*
 *   Contents lister for explicitly looking in a surface 
 */
surfaceLookInLister: LookWhereContentsLister, BaseSurfaceContentsLister
;

/*
 *   Contents lister for a surface, used in a long description. 
 */
surfaceDescContentsLister: DescContentsLister, BaseSurfaceContentsLister
;

/*
 *   Contents lister for room parts
 */
roomPartContentsLister: surfaceContentsLister
    isListed(obj)
    {
        /* list the object if it's listed in the room part */
        return obj.isListedInRoomPart(part_);
    }

    /* the part I'm listing */
    part_ = nil
;

/*
 *   contents lister for room parts, used in a long description 
 */
roomPartDescContentsLister: surfaceDescContentsLister
    isListed(obj)
    {
        /* list the object if it's listed in the room part */
        return obj.isListedInRoomPart(part_);
    }

    part_ = nil
;

/*
 *   Look-in lister for room parts.  Most room parts act like surfaces
 *   rather than containers, so base this lister on the surface lister.  
 */
roomPartLookInLister: surfaceLookInLister
    isListed(obj)
    {
        /* list the object if it's listed in the room part */
        return obj.isListedInRoomPart(part_);
    }

    part_ = nil
;
                         
/*
 *   Base class for contents listers for an Underside.  
 */
class BaseUndersideContentsLister: BaseContentsLister
;

/* basic contents lister for an Underside */
undersideContentsLister: ContentsLister, BaseUndersideContentsLister
;

/* contents lister for explicitly looking under an Underside */
undersideLookUnderLister: LookWhereContentsLister, BaseUndersideContentsLister
;

/* contents lister for moving an Underside and abandoning its contents */
undersideAbandonContentsLister: undersideLookUnderLister
    showListEmpty(pov, parent) { }
    showListPrefixWide(itemCount, pov, parent)
    {
        "Als {du} <<parent.denName>> {bewegst/bewegt/bewegen actor},
        <<itemCount == 1 ? 'kommt' : 'kommen'>> ";
    }
    showListSuffixWide(itemCount, pov, parent)
        { " darunter zum Vorschein. "; }
    showListPrefixTall(itemCount, pov, parent)
    {
        "Als {du} <<parent.denName>> {bewegst/bewegt/bewegen actor},
        kommt Folgendes zum Vorschein:";
    }
;
 
/* contents lister for an Underside, used in a long description */
undersideDescContentsLister: DescContentsLister, BaseUndersideContentsLister
    showListPrefixWide(itemCount, pov, parent)
    {
        "Unter <<parent.demName>>
        <<itemCount == 1 ? 'ist' : 'sind'>> ";
    }
;

/*
 *   Base class for contents listers for an RearContainer or RearSurface 
 */
class BaseRearContentsLister: BaseContentsLister
;

/* basic contents lister for a RearContainer or RearSurface */
rearContentsLister: ContentsLister, BaseRearContentsLister
;

/* contents lister for explicitly looking behind a RearContainer/Surface */
rearLookBehindLister: LookWhereContentsLister, BaseRearContentsLister
;
 
/* lister for moving a RearContainer/Surface and abandoning its contents */
rearAbandonContentsLister: undersideLookUnderLister
    showListEmpty(pov, parent) { }
    showListPrefixWide(itemCount, pov, parent)
    {
        "Als {du} <<parent.denName>> {bewegst/bewegt/bewegen actor},
        <<itemCount == 1 ? 'kommt' : 'kommen'>> ";
    }
    showListSuffixWide(itemCount, pov, parent)
        { " dahinter zum Vorschein. "; }
    showListPrefixTall(itemCount, pov, parent)
    {
        "Als {du} <<parent.denName>> {bewegst/bewegt/bewegen actor},
        kommt Folgendes zum Vorschein:";
    }
;
 
/* long-description contents lister for a RearContainer/Surface */
rearDescContentsLister: DescContentsLister, BaseRearContentsLister
    showListPrefixWide(itemCount, pov, parent)
    {
        "Hinter <<parent.demName>>
        <<itemCount == 1 ? 'ist' : 'sind'>> ";
    }
;


/*
 *   Base class for specialized in-line contents listers.  This shows the
 *   list in the form "(<prep> which is...)", with the preposition obtained
 *   from the container's objInPrep property.  
 */
class BaseInlineContentsLister: ContentsLister
    listCase = NomCase
    showListEmpty(pov, parent) { }
    showListPrefixWide(cnt, pov, parent)
    {
        " (<<deGrammar.daWord(parent.objInPrep)>> <<
          cnt == 1 ? 'ist' : 'sind'>> ";
    }
    showListSuffixWide(itemCount, pov, parent)
        { ")"; }
;

/*
 *   Contents lister for a generic in-line list entry.  We customize the
 *   wording slightly here: rather than saying "(in which...)" as the base
 *   class would, we use the slightly more readable "(which contains...)".
 */
inlineListingContentsLister: BaseInlineContentsLister
    showListPrefixWide(cnt, pov, parent)
        { " (darin <<cnt == 1 ? 'ist' : 'sind'>> "; }
;

/* in-line contents lister for a surface */
surfaceInlineContentsLister: BaseInlineContentsLister
;

/* in-line contents lister for an Underside */
undersideInlineContentsLister: BaseInlineContentsLister
;

/* in-line contents lister for a RearContainer/Surface */
rearInlineContentsLister: BaseInlineContentsLister
;

/*
 *   Contents lister for keyring list entry.  This is used to display a
 *   keyring's contents in-line with the name of the keyring,
 *   parenthetically. 
 */
keyringInlineContentsLister: inlineListingContentsLister
    showListPrefixWide(cnt, pov, parent)
        { " (daran <<cnt == 1 ? 'hängt' : 'hängen'>> "; }
    showListSuffixWide(cnt, pov, parent)
        { ")"; }
;


/*
 *   Contents lister for "examine <keyring>" 
 */
keyringExamineContentsLister: DescContentsLister
    showListEmpty(pov, parent)
    {
        "\^<<parent.nameIs>> leer. ";
    }
    listCase = NomCase
    showListPrefixWide(cnt, pov, parent)
    {
        "An <<parent.demName>>
        <<cnt == 1 ? 'hängt' : 'hängen'>> ";
    }
    showListSuffixWide(itemCount, pov, parent)
    {
        ". ";
    }
;

/*
 *   Lister for actors aboard a traveler.  This is used to list the actors
 *   on board a vehicle when the vehicle arrives or departs a location.  
 */
aboardVehicleLister: Lister
    listCase = DatCase
    showListPrefixWide(itemCount, pov, parent)
        { " (mit "; }
    showListSuffixWide(itemCount, pov, parent)
        { ")"; }

    /* list anything whose isListedAboardVehicle returns true */
    isListed(obj) { return obj.isListedAboardVehicle; }
;

/*
 *   A simple lister to show the objects to which a given Attachable
 *   object is attached.  This shows the objects which have symmetrical
 *   attachment relationships to the given parent object, or which are
 *   "major" items to which the parent is attached.  
 */
class SimpleAttachmentLister: Lister
    construct(parent) { parent_ = parent; }
    
    showListEmpty(pov, parent)
        { /* say nothing when there are no attachments */ }
    
    showListPrefixWide(cnt, pov, parent)
        { "<.p>\^<<parent.nameIs>> an "; }
    showListSuffixWide(cnt, pov, parent)
        { " befestigt. "; }
    listCase = DatCase

    /* ask the parent if we should list each item */
    isListed(obj) { return parent_.isListedAsAttachedTo(obj); }

    /*
     *   the parent object - this is the object whose attachments are being
     *   listed 
     */
    parent_ = nil
;

/*
 *   The "major" attachment lister.  This lists the objects which are
 *   attached to a given parent Attachable, and for which the parent is
 *   the "major" item in the relationship.  The items in the list are
 *   described as being attached to the parent.  
 */
class MajorAttachmentLister: SimpleAttachmentLister
    showListPrefixWide(cnt, pov, parent) { "<.p>\^"; }
    showListSuffixWide(cnt, pov, parent)
    {
        " <<cnt == 1 ? 'ist' : 'sind'>>
        an <<parent.demName>> befestigt. ";
    }
    listCase = NomCase

    /* ask the parent if we should list each item */
    isListed(obj) { return parent_.isListedAsMajorFor(obj); }
;

/*
 *   Finish Options lister.  This lister is used to offer the player
 *   options in finishGame(). 
 */
finishOptionsLister: Lister
    showListPrefixWide(cnt, pov, parent)
    {
        "<.p>Möchtest du ";
    }
    showListSuffixWide(cnt, pov, parent)
    {
        /* end the question, add a blank line, and show the ">" prompt */
        "?\b&gt;";
    }
    
    isListed(obj) { return obj.isListed; }
    listCardinality(obj) { return 1; }
    
    showListItem(obj, options, pov, infoTab)
    {
        /* obj is a FinishOption object; show its description */
        obj.desc;
    }
    
    showListSeparator(options, curItemNum, totalItems)
    {
        /*
         *   for the last separator, show "or" rather than "and"; for
         *   others, inherit the default handling 
         */
        if (curItemNum + 1 == totalItems)
        {
            " oder ";
        }
        else
            inherited(options, curItemNum, totalItems);
    }
;

/*
 *   Equivalent list state lister.  This shows a list of state names for a
 *   set of otherwise indistinguishable items.  We show the state names in
 *   parentheses, separated by commas only (i.e., no "and" separating the
 *   last two items); we use this less verbose format so that we blend
 *   into the larger enclosing list more naturally.
 *   
 *   The items to be listed are EquivalentStateInfo objects.  
 */
equivalentStateLister: Lister
    showListPrefixWide(cnt, pov, parent) { " ("; }
    showListSuffixWide(cnt, pov, parent) { ")"; }
    isListed(obj) { return true; }
    listCardinality(obj) { return 1; }
    showListItem(obj, options, pov, infoTab)
    {
        "<<spellIntBelow(obj.getEquivCount(), 100)>> <<obj.getName()>>";
    }
    showListSeparator(options, curItemNum, totalItems)
    {
        if (curItemNum < totalItems)
            ", ";
    }
;

/* in case the exits module isn't included in the build */
property destName_, destIsBack_, others_, enableHyperlinks;

/*
 *   Basic room exit lister.  This shows a list of the apparent exits from
 *   a location.
 *   
 *   The items to be listed are DestInfo objects.  
 */
class ExitLister: Lister
    showListPrefixWide(cnt, pov, parent)
    {
        if (cnt == 1)
            "Der einzige sichtbare Ausgang führt ";
        else
            "Sichtbare Ausgänge führen ";
    }
    showListSuffixWide(cnt, pov, parent) { ". "; }

    isListed(obj) { return true; }
    listCardinality(obj) { return 1; }

    showListItem(obj, options, pov, infoTab)
    {
        /*
         *   Show the back-to-direction prefix, if we don't know the
         *   destination name but this is the back-to direction: "back to
         *   the north" and so on. 
         */
        if (obj.destIsBack_ && obj.destName_ == nil)
            say(obj.dir_.backToPrefix + ' ');

        showListItemDirPhrase(obj);

        if (obj.destName_ != nil)
        {
            otherExitLister.showListAll(obj.others_, 0, 0);

            if ((options & hasBackNameFlag) != 0)
                ",";

            if (obj.destIsBack_)
                " zurück";

            " <<zuPhrase(obj.destName_)>>";
        }
    }

    /*
     *   Show the phrase for going in a direction ("nach Norden",
     *   "hinauf"), linked to the command for the direction if hyperlinks
     *   are enabled.
     */
    showListItemDirPhrase(obj)
    {
        local phrase = obj.dir_.travelPhrase;

        if (libGlobal.exitListerObj.enableHyperlinks)
            say(aHref(obj.dir_.name.toLower(), phrase));
        else
            say(phrase);
    }

    /*
     *   Build "zu" with a destination name in the dative, with the usual
     *   contractions: "dem Flur" gives "zum Flur", "der Halle" gives "zur
     *   Halle".
     */
    zuPhrase(dest)
    {
        if (dest.startsWith('dem '))
            return 'zum ' + dest.substr(5);
        if (dest.startsWith('der '))
            return 'zur ' + dest.substr(5);
        return 'zu ' + dest;
    }
    showListSeparator(options, curItemNum, totalItems)
    {
        /*
         *   if we have a "back to" name, use the "long" notation - this is
         *   important because we'll use commas in the directions with
         *   known destination names 
         */
        if ((options & hasBackNameFlag) != 0)
            options |= ListLong;

        /*
         *   for a two-item list, if either item has a destination name,
         *   show a comma or semicolon (depending on 'long' vs 'short' list
         *   mode) before the "and"; for anything else, use the default
         *   handling 
         */
        if (curItemNum == 1
            && totalItems == 2
            && (options & hasDestNameFlag) != 0)
        {
            if ((options & ListLong) != 0)
                "; und ";
            else
                " und ";
        }
        else
            inherited(options, curItemNum, totalItems);
    }

    /* show a direction name, hyperlinking it if appropriate */
    showListItemDirName(obj, initCap)
    {
        local dirname;
        
        /* get the name */
        dirname = obj.dir_.name;

        /* capitalize the first letter, if desired */
        if (initCap)
            dirname = dirname.substr(1,1).toUpper() + dirname.substr(2);

        /* show the name with a hyperlink or not, as configured */
        if (libGlobal.exitListerObj.enableHyperlinks)
            say(aHref(obj.dir_.name.toLower(), dirname));
        else
            say(dirname);
    }

    /* this lister shows destination names */
    listerShowsDest = true

    /*
     *   My special options flag: at least one object in the list has a
     *   destination name.  The caller should set this flag in our options
     *   if applicable. 
     */
    hasDestNameFlag = ListerCustomFlag(1)
    hasBackNameFlag = ListerCustomFlag(2)
    nextCustomFlag = ListerCustomFlag(3)
;

/*
 *   Show a list of other exits to a given destination.  We'll show the
 *   list parenthetically, if there's a list to show.  The objects to be
 *   listed are Direction objects.  
 */
otherExitLister: Lister
    showListPrefixWide(cnt, pov, parent) { " (oder "; }
    showListSuffixWide(cnt, pov, parent) { ")"; }

    isListed(obj) { return true; }
    listCardinality(obj) { return 1; }

    showListItem(obj, options, pov, infoTab)
    {
        if (libGlobal.exitListerObj.enableHyperlinks)
            say(aHref(obj.name.toLower(), obj.travelPhrase));
        else
            say(obj.travelPhrase);
    }
    showListSeparator(options, curItemNum, totalItems)
    {
        if (curItemNum != totalItems)
            " oder ";
    }
;

/*
 *   Show room exits as part of a room description, using the "verbose"
 *   sentence-style notation.  
 */
lookAroundExitLister: ExitLister
    showListPrefixWide(cnt, pov, parent)
    {
        /* add a paragraph break before the exit listing */
        "<.roompara>";

        /* inherit default handling */
        inherited(cnt, pov, parent);
    }    
;

/*
 *   Show room exits as part of a room description, using the "terse"
 *   notation. 
 */
lookAroundTerseExitLister: ExitLister
    showListPrefixWide(cnt, pov, parent)
    {
        "<.roompara><.parser>Sichtbare Ausgänge: ";
    }
    showListItem(obj, options, pov, infoTab)
    {
        /* show the direction name */
        showListItemDirName(obj, true);
    }
    showListSuffixWide(cnt, pov, parent)
    {
        "<./parser> ";
    }
    showListSeparator(options, curItemNum, totalItems)
    {
        /* just show a comma between items */
        if (curItemNum != totalItems)
            ", ";
    }

    /* this lister does not show destination names */
    listerShowsDest = nil
;

/*
 *   Show room exits in response to an explicit request (such as an EXITS
 *   command).  
 */
explicitExitLister: ExitLister
    showListEmpty(pov, parent)
    {
        "Es gibt keine sichtbaren Ausgänge. ";
    }
;

/*
 *   Show room exits in the status line (used in HTML mode only)
 */
statuslineExitLister: ExitLister
    showListEmpty(pov, parent)
    {
        "<<statusHTML(3)>><b>Ausgänge:</b> <i>keine</i><<statusHTML(4)>>";
    }
    showListPrefixWide(cnt, pov, parent)
    {
        "<<statusHTML(3)>><b>Ausgänge:</b> ";
    }
    showListSuffixWide(cnt, pov, parent)
    {
        "<<statusHTML(4)>>";
    }
    showListItem(obj, options, pov, infoTab)
    {
        "<<aHref(obj.dir_.name.toLower(), obj.dir_.name,
                 'Geh ' + obj.dir_.travelPhrase, AHREF_Plain)>>";
    }
    showListSeparator(options, curItemNum, totalItems)
    {
        /* just show a space between items */
        if (curItemNum != totalItems)
            " &nbsp; ";
    }

    /* this lister does not show destination names */
    listerShowsDest = nil
;

/*
 *   Implied action announcement grouper.  This takes a list of
 *   ImplicitActionAnnouncement reports and returns a single message string
 *   describing the entire list of actions.  
 */
implicitAnnouncementGrouper: object
    /*
     *   Configuration option: keep all failures in a list of implied
     *   announcements.  If this is true, then we'll write things like
     *   "trying to unlock the door and then open it"; if nil, we'll
     *   instead write simply "trying to unlock the door".
     *   
     *   By default, we keep only the first of a group of failures.  A
     *   group of failures is always recursively related, so the first
     *   announcement refers to the command that actually failed; the rest
     *   of the announcements are for the enclosing actions that triggered
     *   the first action.  All of the enclosing actions failed as well,
     *   but only because the first action failed.
     *   
     *   Announcing all of the actions is too verbose for most tastes,
     *   which is why we set the default here to nil.  The fact that the
     *   first action in the group failed means that we necessarily won't
     *   carry out any of the enclosing actions, so the enclosing
     *   announcements don't tell us much.  All they really tell us is why
     *   we're running the action that actually failed, but that's almost
     *   always obvious, so suppressing them is usually fine.  
     */
    keepAllFailures = nil

    /* build the composite message */
    compositeMessage(lst)
    {
        local txt;
        local ctx = new ListImpCtx();

        /* add the text for each item in the list */
        for (txt = '', local i = 1, local len = lst.length() ; i <= len ; ++i)
        {
            local curTxt;

            /* get this item */
            local cur = lst[i];

            /* we're not in a 'try' or 'ask' sublist yet */
            ctx.isInSublist = nil;

            /* set the underlying context according to this item */
            ctx.setBaseCtx(cur);

            /*
             *   Generate the announcement for this element.  Generate the
             *   announcement from the message property for this item using
             *   our running list context.  
             */
            curTxt = cur.getMessageText(
                cur.getAction().getOriginalAction(), ctx);

            /*
             *   If this one is an attempt only, and it's followed by one
             *   or more other attempts, the attempts must all be
             *   recursively related (in other words, the first attempt was
             *   an implied action required by the second attempt, which
             *   was required by the third, and so on).  They have to be
             *   recursively related, because otherwise we wouldn't have
             *   kept trying things after the first failed attempt.
             *   
             *   To make the series of failed attempts sound more natural,
             *   group them into a single "trying to", and keep only the
             *   first failure: rather than "trying to unlock the door,
             *   then trying to open the door", write "trying to unlock the
             *   door and then open it".
             *   
             *   An optional configuration setting makes us keep only the
             *   first failed operation, so we'd instead write simply
             *   "trying to unlock the door".
             *   
             *   Do the same grouping for attempts interrupted for an
             *   interactive question.  
             */
            while ((cur.justTrying && i < len && lst[i+1].justTrying)
                   || (cur.justAsking && i < len && lst[i+1].justAsking))
            {
                local addTxt;
                
                /*
                 *   move on to the next item - we're processing it here,
                 *   so we don't need to handle it again in the main loop 
                 */
                ++i;
                cur = lst[i];

                /* remember that we're in a try/ask sublist */
                ctx.isInSublist = true;

                /* add the list entry for this action, if desired */
                if (keepAllFailures)
                {
                    /* get the added text */
                    addTxt = cur.getMessageText(
                        cur.getAction().getOriginalAction(), ctx);

                    /*
                     *   if both the text so far and the added text are
                     *   non-empty, string them together with 'and then';
                     *   if one or the other is empty, use the non-nil one 
                     */
                    if (addTxt != '' && curTxt != '')
                        curTxt += ' und dann ' + addTxt;
                    else if (addTxt != '')
                        curTxt = addTxt;
                }
            }

            /* add a separator before this item if it isn't the first */
            if (txt != '' && curTxt != '')
                txt += ', dann ';

            /* add the current item's text */
            txt += curTxt;
        }

        /* if we ended up with no text, the announcement is silent */
        if (txt == '')
            return '';

        /* wrap the whole list in the usual full standard phrasing */
        return standardImpCtx.buildImplicitAnnouncement(txt);
    }
;

/*
 *   Suggested topic lister. 
 */
class SuggestedTopicLister: Lister
    construct(asker, askee, explicit)
    {
        /* remember the actors */
        askingActor = asker;
        targetActor = askee;

        /* remember whether this is explicit or implicit */
        isExplicit = explicit;

        /* cache the actor's scope list */
        scopeList = asker.scopeList();
    }
    
    showListPrefixWide(cnt, pov, parent)
    {
        /* add the asking and target actors as global message parameters */
        gMessageParams(askingActor, targetActor);

        /* show the prefix; include a paren if not in explicit mode */
        "<<isExplicit ? '' : '('>>{Du askingActor}
        {könntest/könnte/könnten} ";
    }
    showListSuffixWide(cnt, pov, parent)
    {
        /* end the sentence; include a paren if not in explicit mode */
        ".<<isExplicit? '' : ')'>> ";
    }
    showListEmpty(pov, parent)
    {
        /*
         *   say that the list is empty if it was explicitly requested;
         *   say nothing if the list is being added by the library 
         */
        if (isExplicit)
        {
            gMessageParams(askingActor, targetActor);
            "<<isExplicit ? '' : '('>>{Du askingActor} {hat} gerade
            nichts Bestimmtes, worüber {du askingActor} mit
            {dem targetActor} reden {könntest/könnte/könnten
            askingActor}.<<isExplicit ? '' : ')'>> ";
        }
    }

    showListSeparator(options, curItemNum, totalItems)
    {
        /* use "or" as the conjunction */
        if (curItemNum + 1 == totalItems)
            " oder ";
        else
            inherited(options, curItemNum, totalItems);
    }

    isListed(obj) { return obj.isSuggestionActive(askingActor, scopeList); }

    /* each item counts as one item grammatically */
    listCardinality(obj) { return 1; }

    /* suggestions have no contents */
    contentsListed(obj) { return nil; }

    /* get the list group */
    listWith(obj) { return obj.suggestionGroup; }

    /* mark as seen - nothing to do for suggestions */
    markAsSeen(obj, pov) { }

    /* show the item - show the suggestion's theName */
    showListItem(obj, options, pov, infoTab)
    {
        /* note that we're showing the suggestion */
        obj.noteSuggestion();

        /* show the name */
        say(obj.fullName);
    }

    /* don't use semicolons, even in long lists */
    longListSepTwo { listSepTwo; }
    longListSepMiddle { listSepMiddle; }
    longListSepEnd { listSepEnd; }

    /* flag: this is an explicit listing (i.e., a TOPICS command) */
    isExplicit = nil

    /* the actor who's asking for the topic list (usually the PC) */
    askingActor = nil

    /* the actor we're talking to */
    targetActor = nil

    /* our cached scope list for the actor */
    scopeList = nil
;

/* ASK/TELL suggestion list group base class */
class SuggestionListGroup: ListGroupPrefixSuffix
    showGroupItem(sublister, obj, options, pov, infoTab)
    {
        /*
         *   show the short name of the item - the group prefix will have
         *   shown the appropriate long name 
         */
        say(obj.name);
    }
;

/* ASK ABOUT suggestion list group */
suggestionAskGroup: SuggestionListGroup
    groupPrefix = "{den targetActor} nach "
    groupSuffix = " fragen"
;

suggestionTellGroup: SuggestionListGroup
    groupPrefix = "{dem targetActor} von "
    groupSuffix = " erzählen"
;

suggestionAskForGroup: SuggestionListGroup
    groupPrefix = "{den targetActor} um "
    groupSuffix = " bitten"
;

suggestionGiveGroup: SuggestionListGroup
    groupPrefix = "{dem targetActor} "
    groupSuffix = " geben"
;

suggestionShowGroup: SuggestionListGroup
    groupPrefix = "{dem targetActor} "
    groupSuffix = " zeigen"
;

/* YES/NO suggestion group */
suggestionYesNoGroup: SuggestionListGroup
    showGroupList(pov, lister, lst, options, indent, infoTab)
    {
        /*
         *   if we have one each of YES and NO responses, make the entire
         *   list "say yes or no"; otherwise, use the default behavior 
         */
        if (lst.length() == 2
            && lst.indexWhich({x: x.ofKind(SuggestedYesTopic)}) != nil
            && lst.indexWhich({x: x.ofKind(SuggestedNoTopic)}) != nil)
        {
            /* we have a [yes, no] group - use the simple message */
            "ja oder nein sagen";
        }
        else
        {
            /* inherit the default behavior */
            inherited(pov, lister, lst, options, indent, infoTab);
        }
    }
    groupPrefix = ""
    groupSuffix = " sagen"
;
