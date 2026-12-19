#charset "utf-8"

/*
 *   Copyright 2000, 2006 Michael J. Roberts.  All Rights Reserved.
 *.  Past-tense extensions written by Michel Nizette, and incorporated by
 *   permission.
 *   
 *   TADS 3 Library - English (United States variant) implementation
 *   
 *   This defines the parts of the TADS 3 library that are specific to the
 *   English language as spoken (and written) in the United States.
 *   
 *   We have attempted to isolate here the parts of the library that are
 *   language-specific, so that translations to other languages or dialects
 *   can be created by replacing this module, without changing the rest of
 *   the library.
 *   
 *   In addition to this module, a separate set of US English messages are
 *   defined in the various msg_xxx.t modules.  Those modules define
 *   messages in English for different stylistic variations.  For a given
 *   game, the author must select one of the message modules - but only
 *   one, since they all define variations of the same messages.  To
 *   translate the library, a translator must create at least one module
 *   defining those messages as well; only one message module is required
 *   per language.
 *   
 *   The past-tense system was contributed by Michel Nizette.
 *   
 *.                                  -----
 *   
 *   "Watch an immigrant struggling with a second language or a stroke
 *   patient with a first one, or deconstruct a snatch of baby talk, or try
 *   to program a computer to understand English, and ordinary speech
 *   begins to look different."
 *   
 *.         Stephen Pinker, "The Language Instinct"
 */

#include "tads.h"
#include "tok.h"
#include "adv3.h"
#include "de_de.h"
#include <vector.h>
#include <dict.h>
#include <gramprod.h>
#include <strcomp.h>


/* ------------------------------------------------------------------------ */
/*
 *   Fill in the default language for the GameInfo metadata class.
 */
modify GameInfoModuleID
    languageCode = 'de-DE'
;

/* ------------------------------------------------------------------------ */
/*
 *   Simple yes/no confirmation.  The caller must display a prompt; we'll
 *   read a command line response, then return true if it's an affirmative
 *   response, nil if not.
 */
yesOrNo()
{
    /* switch to no-command mode for the interactive input */
    "<.commandnone>";

    /*
     *   Read a line of input.  Do not allow real-time event processing;
     *   this type of prompt is used in the middle of a command, so we
     *   don't want any interruptions.  Note that the caller must display
     *   any desired prompt, and since we don't allow interruptions, we
     *   won't need to redisplay the prompt, so we pass nil for the prompt
     *   callback.
     */
    local str = inputManager.getInputLine(nil, nil);

    /* switch back to mid-command mode */
    "<.commandmid>";

    /*
     *   If they answered with something starting with 'J' (for "ja"),
     *   it's affirmative, otherwise it's negative.  We also accept 'Y', for
     *   players used to English games.  In reading the response, ignore
     *   any leading whitespace.
     */
    return rexMatch('<space>*[jJyY]', str) != nil;
}

/* ------------------------------------------------------------------------ */
/*
 *   During start-up, install a case-insensitive truncating comparator in
 *   the main dictionary.  The comparator lets the player type "ae", "oe",
 *   "ue" and "ss" for "ä", "ö", "ü" and "ß".
 */
PreinitObject
    execute()
    {
        /* set up the main dictionary's comparator */
        languageGlobals.setStringComparator(
            new StringComparator(gameMain.parserTruncLength, nil,
                                 languageGlobals.umlautMappings));

        /* fill in the message builder's verb table */
        langMessageBuilder.initVerbTable();
    }

    /*
     *   Make sure we run BEFORE the main library preinitializer, so that
     *   we install the comparator in the dictionary before we add the
     *   vocabulary words to the dictionary.  This doesn't make any
     *   difference in terms of the correctness of the dictionary, since
     *   the dictionary will automatically rebuild itself whenever we
     *   install a new comparator, but it makes the preinitialization run
     *   a tiny bit faster by avoiding that rebuild step.
     */
    execAfterMe = [adv3LibPreinit]
;

/* ------------------------------------------------------------------------ */
/*
 *   Language-specific globals
 */
languageGlobals: object
    /*
     *   Set the StringComparator object for the parser.  This sets the
     *   comparator that's used in the main command parser dictionary. 
     */
    setStringComparator(sc)
    {
        /* remember it globally, and set it in the main dictionary */
        dictComparator = sc;
        cmdDict.setComparator(sc);
    }

    /*
     *   The character to use to separate groups of digits in large
     *   numbers.  US English uses commas; most Europeans use periods.
     *
     *   Note that this setting does not affect system-level BigNumber
     *   formatting, but this information can be passed when calling
     *   BigNumber formatting routines.
     */
    digitGroupSeparator = '.'

    /*
     *   The decimal point to display in floating-point numbers.  US
     *   English uses a period; most Europeans use a comma.
     *
     *   Note that this setting doesn't affect system-level BigNumber
     *   formatting, but this information can be passed when calling
     *   BigNumber formatting routines.
     */
    decimalPointCharacter = ','

    /* the main dictionary's string comparator */
    dictComparator = nil

    /*
     *   The equivalence mappings for the dictionary's comparator: a
     *   dictionary word with an umlaut or "ß" also matches input with the
     *   usual replacement ("Tür" matches "tuer", "Schloß" "schloss").
     *   Each entry is [dictionary character, input string, upper-case
     *   result flags, lower-case result flags].
     */
    umlautMappings = [
        ['ä', 'ae', 0, 0], ['ö', 'oe', 0, 0],
        ['ü', 'ue', 0, 0], ['ß', 'ss', 0, 0],
        ['Ä', 'Ae', 0, 0], ['Ö', 'Oe', 0, 0],
        ['Ü', 'Ue', 0, 0]
    ]

    /*
     *   The case in which list items are shown.  Lists of objects are
     *   built from the objects' listName and countName, which use this
     *   case: the nominative for "Hier ist eine Lampe", the accusative for
     *   "Du siehst eine Lampe".  Use withListCase() to show a list in
     *   another case.
     */
    listCase = NomCase
;

/*
 *   Call a function with list items shown in the given case (NomCase,
 *   AccCase, DatCase, GenCase), and return its result.  Example:
 *
 *.     withListCase(AccCase, {: lister.showList(...) });
 */
withListCase(kase, func)
{
    local old = languageGlobals.listCase;
    languageGlobals.listCase = kase;
    try
    {
        return func();
    }
    finally
    {
        languageGlobals.listCase = old;
    }
}


/* ------------------------------------------------------------------------ */
/*
 *   Language-specific extension of the default gameMain object
 *   implementation.
 */
modify GameMainDef
    /*
     *   Option setting: the parser's truncation length for player input.
     *   As a convenience to the player, we can allow the player to
     *   truncate long words, entering only the first, say, 6 characters.
     *   For example, rather than typing "x flashlight", we could allow the
     *   player to simply type "x flashl" - truncating "flashlight" to six
     *   letters.
     *   
     *   We use a default truncation length of 6, but games can change this
     *   by overriding this property in gameMain.  We use a default of 6
     *   mostly because that's what the old Infocom games did - many
     *   long-time IF players are accustomed to six-letter truncation from
     *   those games.  Shorter lengths are superficially more convenient
     *   for the player, obviously, but there's a trade-off, which is that
     *   shorter truncation lengths create more potential for ambiguity.
     *   For some games, a longer length might actually be better for the
     *   player, because it would reduce spurious ambiguity due to the
     *   parser matching short input against long vocabulary words.
     *   
     *   If you don't want to allow the player to truncate long words at
     *   all, set this to nil.  This will require the player to type every
     *   word in its entirety.
     *   
     *   Note that changing this property dynamicaly will have no effect.
     *   The library only looks at it once, during library initialization
     *   at the very start of the game.  If you want to change the
     *   truncation length dynamically, you must instead create a new
     *   StringComparator object with the new truncation setting, and call
     *   languageGlobals.setStringComparator() to select the new object.  
     */
    parserTruncLength = 6

    /*
     *   Option: are we currently using a past tense narrative?  By
     *   default, we aren't.
     *
     *   This property can be reset at any time during the game in order to
     *   switch between the past and present tenses.  The macro
     *   setPastTense can be used for this purpose: it just provides a
     *   shorthand for setting gameMain.usePastTense directly.
     *
     *   Authors who want their game to start in the past tense can achieve
     *   this by overriding this property on their gameMain object and
     *   giving it a value of true.
     */
    usePastTense = nil
;


/* ------------------------------------------------------------------------ */
/*
 *   Language-specific modifications for ThingState.
 */
modify ThingState
    /*
     *   Our state-specific tokens.  This is a list of vocabulary words
     *   that are state-specific: that is, if a word is in this list, the
     *   word can ONLY refer to this object if the object is in a state
     *   with that word in its list.
     *   
     *   The idea is that you set up the object's "static" vocabulary with
     *   the *complete* list of words for all of its possible states.  For
     *   example:
     *   
     *.     + Matchstick 'lit unlit match';
     *   
     *   Then, you define the states: in the "lit" state, the word 'lit' is
     *   in the stateTokens list; in the "unlit" state, the word 'unlit' is
     *   in the list.  By putting the words in the state lists, you
     *   "reserve" the words to their respective states.  When the player
     *   enters a command, the parser will limit object matches so that the
     *   reserved state-specific words can only refer to objects in the
     *   corresponding states.  Hence, if the player refers to a "lit
     *   match", the word 'lit' will only match an object in the "lit"
     *   state, because 'lit' is a reserved state-specific word associated
     *   with the "lit" state.
     *   
     *   You can re-use a word in multiple states.  For example, you could
     *   have a "red painted" state and a "blue painted" state, along with
     *   an "unpainted" state.
     */
    stateTokens = []

    /*
     *   Match the name of an object in this state.  We'll check the token
     *   list for any words that apply only to *other* states the object
     *   can assume; if we find any, we'll reject the match, since the
     *   phrase must be referring to an object in a different state.
     */
    matchName(obj, origTokens, adjustedTokens, states)
    {
        /* scan each word in our adjusted token list */
        for (local i = 1, local len = adjustedTokens.length() ;
             i <= len ; i += 2)
        {
            /* get the current token */
            local cur = adjustedTokens[i];

            /*
             *   If this token is in our own state-specific token list,
             *   it's acceptable as a match to this object.  (It doesn't
             *   matter whether or not it's in any other state's token list
             *   if it's in our own, because its presence in our own makes
             *   it an acceptable matching word when we're in this state.) 
             */
            if (stateTokens.indexWhich({t: t == cur}) != nil)
                continue;

            /*
             *   It's not in our own state-specific token list.  Check to
             *   see if the word appears in ANOTHER state's token list: if
             *   it does, then this word CAN'T match an object in this
             *   state, because the token is special to that other state
             *   and thus can't refer to an object in a state without the
             *   token. 
             */
            if (states.indexWhich(
                {s: s.stateTokens.indexOf(cur) != nil}) != nil)
                return nil;
        }

        /* we didn't find any objection, so we can match this phrase */
        return obj;
    }

    /*
     *   Check a token list for any tokens matching any of our
     *   state-specific words.  Returns true if we find any such words,
     *   nil if not.
     *
     *   'toks' is the *adjusted* token list used in matchName().
     */
    findStateToken(toks)
    {
        /*
         *   Scan the token list for a match to any of our state-specific
         *   words.  Since we're using the adjusted token list, every
         *   other entry is a part of speech, so work through the list in
         *   pairs.
         */
        for (local i = 1, local len = toks.length() ; i <= len ; i += 2)
        {
            /*
             *   if this token matches any of our state tokens, indicate
             *   that we found a match
             */
            if (stateTokens.indexWhich({x: x == toks[i]}) != nil)
                return true;
        }

        /* we didn't find a match */
        return nil;
    }

    /* get our name */
    listName(lst) { return listName_; }

    /*
     *   our list name setting - we define this so that we can be easily
     *   initialized with a template (we can't initialize listName()
     *   directly in this manner because it's a method, but we define the
     *   listName() method to simply return this property value, which we
     *   can initialize with a template)
     */
    listName_ = nil
;

/* ------------------------------------------------------------------------ */
/*
 *   Language-specific modifications for VocabObject.
 */
modify VocabObject
    /*
     *   The vocabulary initializer string for the object - this string
     *   can be initialized (most conveniently via a template) to a string
     *   of this format:
     *
     *   'adj adj adj noun/noun/noun*plural plural plural'
     *
     *   The noun part of the string can be a hyphen, '-', in which case
     *   it means that the string doesn't specify a noun or plural at all.
     *   This can be useful when nouns and plurals are all inherited from
     *   base classes, and only adjectives are to be specified.  (In fact,
     *   any word that consists of a single hyphen will be ignored, but
     *   this is generally only useful for the adjective-only case.)
     *
     *   During preinitialization, we'll parse this string and generate
     *   dictionary entries and individual vocabulary properties for the
     *   parts of speech we find.
     *
     *   Note that the format described above is specific to the English
     *   version of the library.  Non-English versions will probably want
     *   to use different formats to conveniently encode appropriate
     *   language-specific information in the initializer string.  See the
     *   comments for initializeVocabWith() for more details.
     *
     *   You can use the special wildcard # to match any numeric
     *   adjective.  This only works as a wildcard when it stands alone,
     *   so a string like "7#" is matched as that literal string, not as a
     *   wildcard.  If you want to use a pound sign as a literal
     *   adjective, just put it in double quotes.
     *
     *   You can use the special wildcard "\u0001" (include the double
     *   quotes within the string) to match any literal adjective.  This
     *   is the literal adjective equivalent of the pound sign.  We use
     *   this funny character value because it is unlikely ever to be
     *   interesting in user input.
     *
     *   If you want to match any string for a noun and/or adjective, you
     *   can't do it with this property.  Instead, just add the property
     *   value noun='*' to the object.
     */
    vocabWords = ''

    /*
     *   On dynamic construction, initialize our vocabulary words and add
     *   them to the dictionary.
     */
    construct()
    {
        /* initialize our vocabulary words from vocabWords */
        initializeVocab();

        /* add our vocabulary words to the dictionary */
        addToDictionary(&noun);
        addToDictionary(&adjective);
        addToDictionary(&plural);
        addToDictionary(&adjApostS);
        addToDictionary(&literalAdjective);
    }

    /* add the words from a dictionary property to the global dictionary */
    addToDictionary(prop)
    {
        /* if we have any words defined, add them to the dictionary */
        if (self.(prop) != nil)
            cmdDict.addWord(self, self.(prop), prop);
    }

    /* initialize the vocabulary from vocabWords */
    initializeVocab()
    {
        /* inherit vocabulary from this class and its superclasses */
        inheritVocab(self, new Vector(10));
    }

    /*
     *   Inherit vocabulary from this class and its superclasses, adding
     *   the words to the given target object.  'target' is the object to
     *   which we add our vocabulary words, and 'done' is a vector of
     *   classes that have been visited so far.
     *
     *   Since a class can be inherited more than once in an inheritance
     *   tree (for example, a class can have multiple superclasses, each
     *   of which have a common base class), we keep a vector of all of
     *   the classes we've visited.  If we're already in the vector, we'll
     *   skip adding vocabulary for this class or its superclasses, since
     *   we must have already traversed this branch of the tree from
     *   another subclass.
     */
    inheritVocab(target, done)
    {
        /*
         *   if we're in the list of classes handled already, don't bother
         *   visiting me again
         */
        if (done.indexOf(self) != nil)
            return;

        /* add myself to the list of classes handled already */
        done.append(self);

        /* 
         *   add words from our own vocabWords to the target object (but
         *   only if it's our own - not if it's only inherited, as we'll
         *   pick up the inherited ones explicitly in a bit) 
         */
        if (propDefined(&vocabWords, PropDefDirectly))
            target.initializeVocabWith(vocabWords);

        /* add vocabulary from each of our superclasses */
        foreach (local sc in getSuperclassList())
            sc.inheritVocab(target, done);
    }

    /*
     *   Initialize our vocabulary from the given string.  This parses the
     *   given vocabulary initializer string and adds the words defined in
     *   the string to the dictionary.
     *
     *   Note that this parsing is intentionally located in the
     *   English-specific part of the library, because it is expected that
     *   other languages will want to define their own vocabulary
     *   initialization string formats.  For example, a language with
     *   gendered nouns might want to use gendered articles in the
     *   initializer string as an author-friendly way of defining noun
     *   gender; languages with inflected (declined) nouns and/or
     *   adjectives might want to encode inflected forms in the
     *   initializer.  Non-English language implementations are free to
     *   completely redefine the format - there's no need to follow the
     *   conventions of the English format in other languages where
     *   different formats would be more convenient.
     */
    initializeVocabWith(str)
    {
        local sectPart;
        local modList = [];

        /* start off in the adjective section */
        sectPart = &adjective;

        /* scan the string until we run out of text */
        while (str != '')
        {
            local len;
            local cur;

            /*
             *   if it starts with a quote, find the close quote;
             *   otherwise, find the end of the current token by seeking
             *   the next delimiter
             */
            if (str.startsWith('"'))
            {
                /* find the close quote */
                len = str.find('"', 2);
            }
            else
            {
                /* no quotes - find the next delimiter */
                len = rexMatch('<^space|star|/>*', str);
            }

            /* if there's no match, use the whole rest of the string */
            if (len == nil)
                len = str.length();

            /* if there's anything before the delimiter, extract it */
            if (len != 0)
            {
                /* extract the part up to but not including the delimiter */
                cur = str.substr(1, len);

                /*
                 *   if we're in the adjectives, and either this is the
                 *   last token or the next delimiter is not a space, this
                 *   is implicitly a noun
                 */
                if (sectPart == &adjective
                    && (len == str.length()
                        || str.substr(len + 1, 1) != ' '))
                {
                    /* move to the noun section */
                    sectPart = &noun;
                }

                /*
                 *   if the word isn't a single hyphen (in which case it's
                 *   a null word placeholder, not an actual vocabulary
                 *   word), add it to our own appropriate part-of-speech
                 *   property and to the dictionary
                 */
                if (cur != '-')
                {
                    /*
                     *   by default, use the part of speech of the current
                     *   string section as the part of speech for this
                     *   word
                     */
                    local wordPart = sectPart;

                    /*
                     *   Check for parentheses, which indicate that the
                     *   token is "weak."  This doesn't affect anything
                     *   about the token or its part of speech except that
                     *   we must include the token in our list of weak
                     *   tokens.
                     */
                    if (cur.startsWith('(') && cur.endsWith(')'))
                    {
                        /* it's a weak token - remove the parens */
                        cur = cur.substr(2, cur.length() - 2);

                        /*
                         *   if we don't have a weak token list yet,
                         *   create the list
                         */
                        if (weakTokens == nil)
                            weakTokens = [];

                        /* add the token to the weak list */
                        weakTokens += cur;
                    }

                    /*
                     *   Check for special formats: quoted strings,
                     *   apostrophe-S words.  These formats are mutually
                     *   exclusive.
                     */
                    if (cur.startsWith('"'))
                    {
                        /*
                         *   It's a quoted string, so it's a literal
                         *   adjective.
                         */

                        /* remove the quote(s) */
                        if (cur.endsWith('"'))
                            cur = cur.substr(2, cur.length() - 2);
                        else
                            cur = cur.substr(2);

                        /* change the part of speech to 'literal adjective' */
                        wordPart = &literalAdjective;
                    }
                    else if (cur.endsWith('\'s'))
                    {
                        /*
                         *   It's an apostrophe-s word.  Remove the "'s"
                         *   suffix and add the root word using adjApostS
                         *   as the part of speech.  The grammar rules are
                         *   defined to allow this part of speech to be
                         *   used exclusively with "'s" suffixes in input.
                         *   Since the tokenizer always pulls the "'s"
                         *   suffix off of a word in the input, we have to
                         *   store any vocabulary words with "'s" suffixes
                         *   the same way, with the "'s" suffixes removed.
                         */

                        /* change the part of speech to adjApostS */
                        wordPart = &adjApostS;

                        /* remove the "'s" suffix from the string */
                        cur = cur.substr(1, cur.length() - 2);
                    }

                    /* add the word to our own list for this part of speech */
                    if (self.(wordPart) == nil)
                        self.(wordPart) = [cur];
                    else
                        self.(wordPart) += cur;

                    /* add it to the dictionary */
                    cmdDict.addWord(self, cur, wordPart);

                    /*
                     *   Add the inflected forms of adjectives and nouns,
                     *   so that the player can type them as they're used
                     *   in a sentence ("nimm den roten Ball").
                     */
                    foreach (local f in deGrammar.vocabForms(cur, wordPart))
                    {
                        self.(wordPart) += f;
                        cmdDict.addWord(self, f, wordPart);
                    }

                    if (cur.endsWith('.'))
                    {
                        local abbr;

                        /*
                         *   It ends with a period, so this is an
                         *   abbreviated word.  Enter the abbreviation
                         *   both with and without the period.  The normal
                         *   handling will enter it with the period, so we
                         *   only need to enter it specifically without.
                         */
                        abbr = cur.substr(1, cur.length() - 1);
                        self.(wordPart) += abbr;
                        cmdDict.addWord(self, abbr, wordPart);
                    }

                    /* note that we added to this list */
                    if (modList.indexOf(wordPart) == nil)
                        modList += wordPart;
                }
            }

            /* if we have a delimiter, see what we have */
            if (len + 1 < str.length())
            {
                /* check the delimiter */
                switch(str.substr(len + 1, 1))
                {
                case ' ':
                    /* stick with the current part */
                    break;

                case '*':
                    /* start plurals */
                    sectPart = &plural;
                    break;

                case '/':
                    /* start alternative nouns */
                    sectPart = &noun;
                    break;
                }

                /* remove the part up to and including the delimiter */
                str = str.substr(len + 2);

                /* skip any additional spaces following the delimiter */
                if ((len = rexMatch('<space>+', str)) != nil)
                    str = str.substr(len + 1);
            }
            else
            {
                /* we've exhausted the string - we're done */
                break;
            }
        }

        /* uniquify each word list we updated */
        foreach (local p in modList)
            self.(p) = self.(p).getUnique();
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Language-specific modifications for Thing.  This class contains the
 *   methods and properties of Thing that need to be replaced when the
 *   library is translated to another language.
 *   
 *   The properties and methods defined here should generally never be used
 *   by language-independent library code, because everything defined here
 *   is specific to English.  Translators are thus free to change the
 *   entire scheme defined here.  For example, the notions of number and
 *   gender are confined to the English part of the library; other language
 *   implementations can completely replace these attributes, so they're
 *   not constrained to emulate their own number and gender systems with
 *   the English system.  
 */
modify Thing
    /*
     *   Flag that this object's name is rendered as a plural (this applies
     *   both to a noun that only exists in the plural, such as "Leute" or
     *   "Ferien", and to an object that represents a collection of
     *   real-world objects, such as "Büsche").
     */
    isPlural = nil

    /*
     *   Flag that this object's name is a "mass noun" - a noun for a
     *   substance or material, such as "Wasser" or "Sand".  Mass nouns
     *   take no indefinite article: "Hier ist Wasser."
     */
    isMassNoun = nil

    /*
     *   The grammatical gender of the name.  German nouns have a gender
     *   whether or not they refer to a person: "der Tisch" is masculine,
     *   "die Lampe" feminine, "das Buch" neuter.  Set isHim for a
     *   masculine name and isHer for a feminine one; a name with neither
     *   is neuter.  The gender selects the articles, the adjective endings
     *   and the pronouns (er/sie/es), and it decides which pronouns the
     *   player can use for the object.
     *
     *   The two flags aren't mutually exclusive, so a collective object
     *   can match both "ihn" and "sie".  The name is then declined as
     *   masculine.
     */
    isHim = nil
    isHer = nil

    /*
     *   Flag indicating that the object can be referred to with a neuter
     *   pronoun ("es").  By default, this is true if the object has
     *   neither masculine nor feminine gender.
     */
    isIt
    {
        /* by default, we're an 'es' if we're not an 'er' or a 'sie' */
        return !(isHim || isHer);
    }

    /*
     *   Test to see if we can match the pronouns "ihn", "sie", "es" and
     *   plural "sie".  By default, these simply test the corresponding
     *   isXxx flags (except 'canMatchThem', which tests 'isPlural').
     */
    canMatchHim = (isHim)
    canMatchHer = (isHer)
    canMatchIt = (isIt)
    canMatchThem = (isPlural)

    /* can we match the given PronounXxx pronoun type specifier? */
    canMatchPronounType(typ)
    {
        /* check the type, and return the appropriate indicator property */
        switch (typ)
        {
        case PronounHim:
            return canMatchHim;

        case PronounHer:
            return canMatchHer;

        case PronounIt:
            return canMatchIt;

        case PronounThem:
            return canMatchThem;

        default:
            return nil;
        }
    }

    /*
     *   The grammatical cardinality of this item when it appears in a
     *   list.  German, like English, only distinguishes singular and
     *   plural, so we're 2 if we're plural and 1 otherwise.
     */
    listCardinality(lister) { return isPlural ? 2 : 1; }

    /*
     *   Proper name flag.  This indicates that the 'name' property is the
     *   name of a person or place ("Bob", "Berlin").  Proper names take no
     *   article, and their genitive adds an -s ("Bobs").
     */
    isProperName = nil

    /*
     *   Qualified name flag.  This indicates that the name, as given by
     *   the 'name' property, needs no article.  By default, a name is
     *   qualified if it's a proper name.
     */
    isQualifiedName = (isProperName)

    /*
     *   The name of the object, without an article.  Write it the way it
     *   follows the indefinite article in the nominative: "roter Ball"
     *   (masculine, as in "ein roter Ball"), "alte Lampe" (feminine),
     *   "rotes Buch" (neuter).  For a plural object write the plural
     *   without article: "alte Münzen".
     *
     *   We derive every case and article form from this string: the
     *   lower-case words before the noun are taken as adjectives and get
     *   the ending the case and article call for ("der rote Ball", "dem
     *   roten Ball"); the first capitalized word is the noun.  Words after
     *   the noun ("Ball von Bob") are kept as they are.  An adjective that
     *   doesn't end in the nominative ending ("lila") isn't inflected.
     */
    name = ''

    /*
     *   The plural of the name, in the same form as 'name' (without
     *   article, as in "zwei rote Bälle": "rote Bälle").  German plurals
     *   can't be derived from the singular, so give this for any object
     *   that can appear in a counted group (equivalent objects).  By
     *   default, we use the name itself.
     */
    pluralName = (name)

    /*
     *   Forms of the head noun that don't follow the regular rules, as a
     *   list of the nominative, accusative, dative and genitive singular
     *   forms: ['Herz', 'Herz', 'Herzen', 'Herzens'].  Leave it nil to use
     *   the regular rules: the genitive of a masculine or neuter noun adds
     *   -s or -es, and the dative plural adds -n.
     */
    nounForms = nil

    /*
     *   Weak masculine noun flag ("n-Deklination"): the noun adds -en or
     *   -n in every case but the nominative singular, as in "der Bär, den
     *   Bären" or "der Junge, des Jungen".
     */
    isWeakNoun = nil

    /*
     *   The gender/number index used to look up articles, adjective
     *   endings and pronouns: 1 = masculine, 2 = feminine, 3 = neuter, 4 =
     *   plural.
     */
    genderIdx = (isPlural ? 4 : isHim ? 1 : isHer ? 2 : 3)

    /*
     *   Get the name in the given case (NomCase, AccCase, DatCase,
     *   GenCase) with the given kind of article (ArtDef "der", ArtIndef
     *   "ein", ArtNeg "kein", ArtNone).  Every other name property is built
     *   on this method, so an object with a name the regular rules can't
     *   handle only needs to override this one.
     */
    declName(kase, art) { return declNameFrom(name, kase, art); }

    /* get the plural name in the given case with the given article */
    declPluralName(kase, art)
        { return deGrammar.declPhrase(pluralName, 4, kase, art, self); }

    /*
     *   Decline the given name string, in the form of our 'name' property,
     *   in the given case with the given article.
     */
    declNameFrom(str, kase, art)
    {
        /* a qualified name takes no article */
        if (isQualifiedName)
            return deGrammar.declProperName(str, kase);

        /* plurals and mass nouns have no indefinite article */
        if (art == ArtIndef && (isPlural || isMassNoun))
            art = ArtNone;

        /* decline the phrase */
        return deGrammar.declPhrase(str, genderIdx, kase, art, self);
    }

    /*
     *   The name with the definite article in the four cases ("der rote
     *   Ball", "den roten Ball", "dem roten Ball", "des roten Balls").
     */
    derName = (declName(NomCase, ArtDef))
    denName = (declName(AccCase, ArtDef))
    demName = (declName(DatCase, ArtDef))
    desName = (declName(GenCase, ArtDef))

    /* the name with the indefinite article ("ein roter Ball", ...) */
    einName = (declName(NomCase, ArtIndef))
    einenName = (declName(AccCase, ArtIndef))
    einemName = (declName(DatCase, ArtIndef))
    einesName = (declName(GenCase, ArtIndef))

    /* the name with the negative article ("kein roter Ball", ...) */
    keinName = (declName(NomCase, ArtNeg))
    keinenName = (declName(AccCase, ArtNeg))
    keinemName = (declName(DatCase, ArtNeg))
    keinesName = (declName(GenCase, ArtNeg))

    /*
     *   The names the language-independent library uses.  theName and
     *   aName are nominative; theNameObj and aNameObj are accusative.
     */
    theName = (derName)
    theNameObj = (denName)
    aName = (einName)
    aNameObj = (einenName)

    /*
     *   The name of the object, for the purposes of disambiguation
     *   prompts.  This should almost always be the object's ordinary name,
     *   so we return self.name by default.  If two objects that aren't
     *   equivalents have the same name, override this for one of them to
     *   tell them apart.  The disambiguation names are declined like the
     *   ordinary name.
     */
    disambigName = (name)

    /*
     *   The "equivalence key" is the value we use to group equivalent
     *   objects.  We use the basic disambiguation name.
     */
    equivalenceKey = (disambigName)

    /* get the disambiguation name in the given case with an article */
    declDisambigName(kase, art)
    {
        return (name == disambigName
                ? declName(kase, art) : declNameFrom(disambigName, kase, art));
    }

    /* the disambiguation name with the definite article, nominative */
    theDisambigName = (declDisambigName(NomCase, ArtDef))

    /* the disambiguation name with the indefinite article, nominative */
    aDisambigName = (declDisambigName(NomCase, ArtIndef))

    /* the counted disambiguation name */
    countDisambigName(cnt)
    {
        return (name == disambigName && pluralName == pluralDisambigName
                ? countName(cnt)
                : countNameFrom(cnt, disambigName, pluralDisambigName));
    }

    /* the plural disambiguation name */
    pluralDisambigName = (name == disambigName ? pluralName : disambigName)

    /*
     *   The name used in disambiguation prompts among equivalent objects
     *   ("Welche Münze meinst du?").  This is the bare name.
     */
    disambigEquivName = (disambigName)

    /*
     *   Single-item listing description.  This is used to display the item
     *   when it appears as a single (non-grouped) item in a list: the name
     *   with the indefinite article, in the case the current list is
     *   being shown in (languageGlobals.listCase; see withListCase()).
     */
    listName = (declName(languageGlobals.listCase, ArtIndef))

    /*
     *   Return the "counted name" of the object: a phrase describing the
     *   given number of the object ("drei rote Bälle").  The phrase is in
     *   the current list case.
     */
    countName(count) { return countNameFrom(count, name, pluralName); }

    /*
     *   Return a phrase giving a count applied to the name string.  The
     *   name must be given in both singular and plural forms.
     */
    countNameFrom(count, singularStr, pluralStr)
    {
        local kase = languageGlobals.listCase;

        /* for one, use the indefinite article ("ein roter Ball") */
        if (count == 1)
            return declNameFrom(singularStr, kase, ArtIndef);

        /*
         *   Spell out numbers below 100, use numerals for larger numbers,
         *   and add the plural name without an article.
         */
        return spellIntBelowExt(count, 100, 0, DigitFormatGroupSep)
            + ' ' + deGrammar.declPhrase(pluralStr, 4, kase, ArtNone, self);
    }

    /*
     *   Pronouns for the object: nominative ("er"), accusative ("ihn"),
     *   dative ("ihm"), and the stem of the possessive determiner ("sein",
     *   to which the endings are added: "seine", "seinen").
     */
    erName { return ['er', 'sie', 'es', 'sie'][genderIdx]; }
    ihnName { return ['ihn', 'sie', 'es', 'sie'][genderIdx]; }
    ihmName { return ['ihm', 'ihr', 'ihm', 'ihnen'][genderIdx]; }
    seinStem { return ['sein', 'ihr', 'sein', 'ihr'][genderIdx]; }

    /* reflexive pronouns, accusative and dative ("sich") */
    sichAkk = 'sich'
    sichDat = 'sich'

    /*
     *   Demonstrative pronouns ("der", "die", "das"), as in "Der ist zu
     *   schwer."
     */
    derNom { return ['der', 'die', 'das', 'die'][genderIdx]; }
    derAkk { return ['den', 'die', 'das', 'die'][genderIdx]; }
    derDat { return ['dem', 'der', 'dem', 'denen'][genderIdx]; }

    /* the English pronoun properties the library uses */
    itNom = (erName)
    itObj = (ihnName)
    itPossAdj = (seinStem)
    itPossNoun = (seinStem)
    itReflexive = (sichAkk)
    thatNom = (derNom)
    thatObj = (derAkk)

    /*
     *   Choose a verb form agreeing with this object as the subject.
     *   'forms' is the list of forms [second person singular, third
     *   person singular, plural, first person singular], as in ['kannst',
     *   'kann', 'können', 'kann'].  Ordinary objects are in the third
     *   person, so we use the third person singular or the plural form.
     *   A missing plural form falls back on the singular.
     */
    verbForm(forms)
    {
        if (isPlural && forms.length() >= 3)
            return forms[3];
        return forms[2];
    }

    /* "ist" or "sind", agreeing with this object as the subject */
    verbToBe { return verbForm(['bist', 'ist', 'sind', 'bin']); }

    /* "hat" or "haben", agreeing with this object as the subject */
    verbToHave { return verbForm(['hast', 'hat', 'haben', 'habe']); }

    /*
     *   Get the name in the given case with our nominal owner stated, if
     *   we have one: "dein Rucksack", "Bobs Rucksack".  Without a nominal
     *   owner, this is the name with the definite article.
     */
    declNameWithOwner(kase)
    {
        local owner;

        if ((owner = getNominalOwner()) != nil)
            return owner.possessiveFor(self, kase);
        else
            return declName(kase, ArtDef);
    }

    /*
     *   Get the name of the given object, in the given case, with this
     *   object as its possessor: "deine Lampe", "seine Lampe", "Bobs
     *   Lampe".  A third-person proper name uses the genitive ("Bobs"),
     *   anything else the possessive determiner.
     */
    possessiveFor(obj, kase)
    {
        if (isProperName)
            return deGrammar.declProperName(name, GenCase) + ' '
                + obj.declNameFrom(obj.name, kase, ArtNone);
        else
            return obj.declNameFrom(obj.name, kase, seinStem);
    }

    /* the name with the nominal owner, nominative ("deine Lampe") */
    theNameWithOwner = (declNameWithOwner(NomCase))

    /*
     *   The possessive form of the name, for use before another name: the
     *   genitive of a proper name ("Bobs"), otherwise the genitive with the
     *   definite article, which then follows the possessed object in
     *   German ("die Lampe des Mannes").
     */
    theNamePossAdj = (isProperName ? deGrammar.declProperName(name, GenCase)
                      : desName)
    theNamePossNoun = (theNamePossAdj)

    /*
     *   Default preposition to use when an object is in/on this object.
     *   By default, we use "in"; subclasses override this ("auf" for a
     *   surface).  The preposition takes the dative for a location ("in
     *   dem Karton", contracted to "im Karton") and the accusative for a
     *   direction ("in den Karton").
     */
    objInPrep = 'in'

    /*
     *   Prepositions for an actor in, out of, and into this object.  These
     *   are the same as objInPrep except for the way out: "aus" (or "von"
     *   for a surface).
     */
    actorInPrep = (objInPrep)
    actorOutOfPrep = 'aus'
    actorIntoPrep = (actorInPrep)

    /*
     *   Build a prepositional phrase with a preposition taking the dative
     *   ("im Karton", "auf dem Tisch", "aus dem Karton") or the accusative
     *   ("in den Karton", "ins Haus").
     */
    prepDatName(prep) { return deGrammar.prepPhrase(prep, self, DatCase); }
    prepAkkName(prep) { return deGrammar.prepPhrase(prep, self, AccCase); }

    /*
     *   Prepositional phrases with common prepositions, for the message
     *   parameters {in_dem obj}, {in_den obj} and so on: "im Karton", "in
     *   den Karton", "vom Tisch".
     */
    inDemName = (prepDatName('in'))
    inDenName = (prepAkkName('in'))
    aufDemName = (prepDatName('auf'))
    aufDenName = (prepAkkName('auf'))
    unterDemName = (prepDatName('unter'))
    unterDenName = (prepAkkName('unter'))
    hinterDemName = (prepDatName('hinter'))
    hinterDenName = (prepAkkName('hinter'))
    anDemName = (prepDatName('an'))
    anDenName = (prepAkkName('an'))
    vonDemName = (prepDatName('von'))
    zuDemName = (prepDatName('zu'))
    ausDemName = (prepDatName('aus'))
    beiDemName = (prepDatName('bei'))

    /*
     *   Names for an actor in, out of and into this object, with the
     *   preposition: "im Karton", "aus dem Karton", "in den Karton".
     */
    actorInName = (prepDatName(actorInPrep))
    actorInAName = (actorInPrep + ' ' + declName(DatCase, ArtIndef))
    actorOutOfName = (prepDatName(actorOutOfPrep))
    actorIntoName = (prepAkkName(actorIntoPrep))

    /*
     *   A prepositional phrase describing an object as being in a given
     *   room ("im Wohnzimmer").  By default, this is the same as
     *   actorInName.
     */
    inRoomName(pov) { return actorInName; }

    /*
     *   Provide the prepositional phrase for an object being put into me.
     *   For a container, this is "in den Karton"; for a surface, it's "auf
     *   den Tisch"; and so on.
     */
    putInName() { return gLibMessages.(putDestMessage)(self); }

    /*
     *   Get a description of an object within this object, describing the
     *   object's location as this object: "die Lampe im Karton".  The
     *   child's name is given as a complete phrase, in whatever case the
     *   caller needs.
     */
    childInName(childName)
        { return childInNameGen(childName, prepDatName(objInPrep)); }

    /* the same, with our nominal owner: "die Lampe in deinem Rucksack" */
    childInNameWithOwner(childName)
    {
        local owner;

        if ((owner = getNominalOwner()) != nil)
            return childInNameGen(childName, objInPrep + ' '
                                  + owner.possessiveFor(self, DatCase));
        else
            return childInName(childName);
    }

    /* the same, for an object in a remote location */
    childInRemoteName(childName, pov)
        { return childInNameGen(childName, inRoomName(pov)); }

    /*
     *   Base routine for generating childInName and related names.
     *   'myPhrase' is the complete prepositional phrase for the location
     *   ("im Karton").
     */
    childInNameGen(childName, myPhrase) { return childName + ' ' + myPhrase; }

    /*
     *   Get my name (in the nominative, with the indefinite article)
     *   qualified by my owner or location, for disambiguation: "deine
     *   Lampe", "eine Lampe im Karton".
     */
    aNameOwnerLoc(ownerPriority)
    {
        local owner;

        if ((owner = getNominalOwner()) != nil
            && (ownerPriority || isDirectlyIn(owner)))
            return owner.possessiveFor(self, NomCase);
        else
            return location.childInNameWithOwner(aName);
    }

    /* the same with the definite article: "die Lampe im Karton" */
    theNameOwnerLoc(ownerPriority)
    {
        local owner;

        if ((owner = getNominalOwner()) != nil
            && (ownerPriority || isDirectlyIn(owner)))
            return owner.possessiveFor(self, NomCase);
        else
            return location.childInNameWithOwner(theName);
    }

    /* the same with a count: "die drei Münzen im Karton" */
    countNameOwnerLoc(cnt, ownerPriority)
    {
        local owner;

        if ((owner = getNominalOwner()) != nil
            && (ownerPriority || isDirectlyIn(owner)))
            return owner.theNamePossAdj + ' ' + countName(cnt);
        else
            return location.childInNameWithOwner(
                (isPlural ? '' : 'die ') + countName(cnt));
    }

    /*
     *   Note that we're being used in a prompt question with our
     *   ownership or location as the distinguishing feature.
     */
    notePromptByOwnerLoc(ownerPriority)
    {
        local owner;

        if ((owner = getNominalOwner()) != nil
            && (ownerPriority || isDirectlyIn(owner)))
            owner.notePromptByPossAdj();
    }

    /*
     *   Note that we're being used in a prompt question with our
     *   possessive adjective: "sein Buch" makes this object the antecedent
     *   of "ihn" in the answer.
     */
    notePromptByPossAdj()
    {
        if (isHim)
            gPlayerChar.setHim(self);
        if (isHer)
            gPlayerChar.setHer(self);
    }

    /* the name with "ist"/"sind": "der Ball ist" */
    nameIs { return theName + ' ' + verbToBe; }

    /* the name with "ist nicht"/"sind nicht" */
    nameIsnt { return nameIs + ' nicht'; }

    /* "Bob sagt", and with inverted word order "sagt Bob" */
    nameSays { return derName + ' ' + verbForm(['sagst', 'sagt', 'sagen']); }
    nameSaysInv
        { return verbForm(['sagst', 'sagt', 'sagen']) + ' ' + derName; }

    /*
     *   Dummy name - this is used for the invisible subject marker
     *   {subj}, which produces no output.
     */
    dummyName = ''

    /*
     *   Invoke a property (with an optional argument list) on this object
     *   while temporarily switching to the present tense, and return the
     *   result.
     */
    propWithPresent(prop, [args])
    {
        return withPresent({: self.(prop)(args...)});
    }

    /*
     *   Method for internal use by the message builder: the fixed-tense
     *   form of a parameter ending in an exclamation mark.
     */
    propWithPresentMessageBuilder_
    {
        return propWithPresent(langMessageBuilder.fixedTenseProp_);
    }

    /*
     *   Method for internal use by the message builder: the verb form
     *   agreeing with this object, for a verb parameter such as
     *   "{kannst/kann/können}".
     */
    verbFormMessageBuilder_ { return verbForm(langMessageBuilder.verbForms_); }

    /*
     *   For the most part, "schlagen" in the sense of STRIKE has the same
     *   meaning as ATTACK.
     */
    dobjFor(Strike) asDobjFor(Attack)
;

/* ------------------------------------------------------------------------ */
/*
 *   German grammar helpers: articles, adjective endings, noun inflection
 *   and prepositional phrases.  These are used by Thing's name methods;
 *   games can call them to decline their own phrases.
 */
deGrammar: object
    /*
     *   Articles, indexed [kind][gender][case].  The kinds are ArtDef,
     *   ArtIndef and ArtNeg; gender 1-4 is masculine, feminine, neuter,
     *   plural; case 1-4 is nominative, accusative, dative, genitive.
     */
    articles = static [
        /* ArtDef */
        [['der', 'den', 'dem', 'des'], ['die', 'die', 'der', 'der'],
         ['das', 'das', 'dem', 'des'], ['die', 'die', 'den', 'der']],
        /* ArtIndef */
        [['ein', 'einen', 'einem', 'eines'], ['eine', 'eine', 'einer',
            'einer'],
         ['ein', 'ein', 'einem', 'eines'], ['', '', '', '']],
        /* ArtNeg */
        [['kein', 'keinen', 'keinem', 'keines'],
         ['keine', 'keine', 'keiner', 'keiner'],
         ['kein', 'kein', 'keinem', 'keines'],
         ['keine', 'keine', 'keinen', 'keiner']]
    ]

    /*
     *   Endings of the possessive determiners ("mein", "dein", "sein",
     *   "ihr", "unser", "euer"), indexed [gender][case].
     */
    possEndings = static [
        ['', 'en', 'em', 'es'], ['e', 'e', 'er', 'er'],
        ['', '', 'em', 'es'], ['e', 'e', 'en', 'er']
    ]

    /*
     *   Adjective endings, indexed [declension][gender][case].  The weak
     *   declension follows the definite article, the mixed one follows
     *   "ein", "kein" and the possessive determiners, and the strong one
     *   is used without an article.
     */
    adjEndings = static [
        /* weak */
        [['e', 'en', 'en', 'en'], ['e', 'e', 'en', 'en'],
         ['e', 'e', 'en', 'en'], ['en', 'en', 'en', 'en']],
        /* mixed */
        [['er', 'en', 'en', 'en'], ['e', 'e', 'en', 'en'],
         ['es', 'es', 'en', 'en'], ['en', 'en', 'en', 'en']],
        /* strong */
        [['er', 'en', 'em', 'en'], ['e', 'e', 'er', 'er'],
         ['es', 'es', 'em', 'en'], ['e', 'e', 'en', 'er']]
    ]

    /*
     *   The nominative ending an adjective has in a name string, by gender:
     *   the name is written as after "ein" ("roter Ball", "alte Lampe",
     *   "rotes Buch"; for plurals without article: "alte Lampen").
     */
    nameEndings = static ['er', 'e', 'es', 'e']

    /*
     *   Decline a noun phrase, given in the form of a Thing's 'name'
     *   property, for the given gender index, case and article.  'art' is
     *   ArtDef, ArtIndef, ArtNeg or ArtNone, or a string giving the stem
     *   of a possessive determiner ("dein", "sein").  'obj' is the object
     *   the phrase names, for its nounForms and isWeakNoun settings; it
     *   can be nil.
     */
    declPhrase(str, g, kase, art, obj)
    {
        local words = str.split(' ');
        local head = nil;
        local artStr = '';
        local decl;

        /* find the head noun: the first capitalized word */
        for (local i = 1 ; i <= words.length() ; ++i)
        {
            if (rexMatch(patUpperInitial, words[i]) != nil)
            {
                head = i;
                break;
            }
        }

        /* if there's no capitalized word, take the last word */
        if (head == nil)
            head = words.length();

        /* figure the article and the adjective declension */
        if (dataType(art) == TypeSString)
        {
            /* a possessive determiner: its own endings, mixed adjectives */
            artStr = art + possEndings[g][kase];
            decl = 2;
        }
        else if (art == ArtNone || (art == ArtIndef && g == 4))
        {
            /* no article: strong declension */
            decl = 3;
        }
        else
        {
            /* get the article */
            artStr = articles[art == ArtDef ? 1 : art == ArtIndef ? 2 : 3]
                [g][kase];

            /* the definite article takes weak adjectives, the others mixed */
            decl = (art == ArtDef ? 1 : 2);
        }

        /* inflect the adjectives before the noun */
        for (local i = 1 ; i < head ; ++i)
            words[i] = inflectAdj(words[i], g, kase, decl);

        /* inflect the noun */
        if (head <= words.length())
            words[head] = inflectNoun(words[head], g, kase, obj);

        /* put the phrase back together, with the article */
        local ret = words.join(' ');
        return (artStr == '' ? ret : artStr + ' ' + ret);
    }

    /*
     *   Inflect an adjective written with its name-string ending (see
     *   nameEndings) for the given gender, case and declension (1 weak, 2
     *   mixed, 3 strong).  Words without that ending are returned
     *   unchanged.
     */
    inflectAdj(word, g, kase, decl)
    {
        local ending = nameEndings[g];

        /* if the word doesn't have the name-string ending, leave it alone */
        if (!word.endsWith(ending) || word.length() <= ending.length())
            return word;

        /* replace the ending */
        return word.substr(1, word.length() - ending.length())
            + adjEndings[decl][g][kase];
    }

    /*
     *   Inflect a noun for the given gender, case and object settings.
     */
    inflectNoun(word, g, kase, obj)
    {
        /* the object's own singular noun forms take precedence */
        if (obj != nil && g != 4 && obj.nounForms != nil
            && word == obj.nounForms[1])
            return obj.nounForms[kase];

        /* plurals: the dative adds -n unless the word ends in -n or -s */
        if (g == 4)
        {
            if (kase == DatCase && rexMatch(patPluralDatN, word) == nil)
                return word + 'n';
            return word;
        }

        /* weak masculine nouns add -n or -en outside the nominative */
        if (obj != nil && obj.isWeakNoun && kase != NomCase)
            return word + (word.endsWith('e') ? 'n' : 'en');

        /* the genitive of masculine and neuter nouns adds -s or -es */
        if (kase == GenCase && g != 2)
            return word + (rexMatch(patGenEs, word) != nil ? 'es' : 's');

        return word;
    }

    /*
     *   Decline a proper name: only the genitive changes ("Bobs", or
     *   "Hans'" after an s sound).
     */
    declProperName(str, kase)
    {
        if (kase != GenCase)
            return str;
        if (rexMatch(patGenApostrophe, str) != nil)
            return str + '&rsquo;';
        return str + 's';
    }

    /*
     *   The pronominal adverb ("da-Wort") for a preposition: "darin" for
     *   "in", "darauf" for "auf", "dahinter" for "hinter".  We use these to
     *   refer back to a container: "eine Kiste (darin ist ein Schlüssel)".
     */
    daWord(prep)
    {
        if (prep == nil || prep == '')
            return 'darin';
        if (rexMatch('[aeiouäöü]', prep) != nil)
            return 'dar' + prep;
        return 'da' + prep;
    }

    /*
     *   Build a prepositional phrase: the preposition, followed by the
     *   object's name with the definite article in the given case.  The
     *   usual contractions are applied: "in dem" becomes "im", "in das"
     *   "ins", "an dem" "am", "von dem" "vom", "zu dem" "zum", "zu der"
     *   "zur", "bei dem" "beim".
     */
    prepPhrase(prep, obj, kase)
    {
        local phrase = obj.declName(kase, ArtDef);
        local c;

        /* look for a contraction of the preposition and the article */
        if ((c = contractions.indexOf(prep + ' ' + phrase.split(' ', 2)[1]))
            != nil && c % 2 == 1)
            return contractions[c + 1] + phrase.substr(phrase.find(' '));

        return prep + ' ' + phrase;
    }

    /*
     *   The contractions of prepositions with the definite article, as
     *   pairs of the full form and the contraction.
     */
    contractions = static [
        'in dem', 'im', 'in das', 'ins', 'an dem', 'am', 'an das', 'ans',
        'von dem', 'vom', 'zu dem', 'zum', 'zu der', 'zur', 'bei dem', 'beim']

    /*
     *   Get the inflected forms of a vocabulary word, for adding them to
     *   the dictionary along with the word.  'part' is the word's part of
     *   speech (&adjective, &noun, ...).
     *
     *   An adjective, given as its stem ("rot", "alt") or with an ending
     *   ("rote"), gets every ending: "rote", "roten", "rotem", "roter",
     *   "rotes".  Adjectives ending in -el and -er also get the forms that
     *   drop the e ("dunkel": "dunkle"; "teuer": "teure").
     *
     *   A noun gets the genitive and dative endings -s, -es, -n and -en
     *   ("Balls", "Ballen" is harmless), which also covers most plurals.
     *   Other plurals belong in the vocabulary's plural section.
     */
    vocabForms(word, part)
    {
        local ret = [];

        /* words with special characters (literals, #) aren't inflected */
        if (rexMatch(patInflectable, word) == nil)
            return ret;

        if (part == &adjective)
        {
            /* get the stem, without a final -e */
            local stem = (word.endsWith('e') && word.length() > 2
                          ? word.substr(1, word.length() - 1) : word);

            /* add every ending */
            foreach (local e in ['e', 'en', 'em', 'er', 'es'])
                ret += stem + e;

            /* for -el and -er stems, add the forms without the e */
            if (stem.length() >= 5 && rexMatch(patElEr, stem) != nil)
            {
                local short = stem.substr(1, stem.length() - 2)
                    + stem.substr(stem.length(), 1);
                foreach (local e in ['e', 'en', 'em', 'er', 'es'])
                    ret += short + e;
            }

            /* the stem itself, if the word was given with an ending */
            if (stem != word)
                ret += stem;
        }
        else if (part == &noun)
        {
            /* add the case endings */
            foreach (local e in (word.endsWith('e') ? ['n', 's']
                                 : ['s', 'es', 'n', 'en']))
                ret += word + e;
        }

        /* don't repeat the word itself */
        return ret - word;
    }

    /* words we inflect: letters only */
    patInflectable = static new RexPattern('<alpha>+$')

    /* adjective stems ending in -el or -er */
    patElEr = static new RexPattern('.*e[lr]$')

    /* a word starting with a capital letter */
    patUpperInitial = static new RexPattern('<upper>')

    /* plural words that don't add -n in the dative */
    patPluralDatN = static new RexPattern('.*[ns]$')

    /* singular nouns with the genitive -es */
    patGenEs = static new RexPattern('.*(s|ß|x|z|sch)$')

    /* proper names with the genitive apostrophe */
    patGenApostrophe = static new RexPattern('.*(s|ß|x|z|tz)$')
;

/* ------------------------------------------------------------------------ */
/*
 *   An object that uses the same name as another object.  This maps all of
 *   the properties involved in supplying the object's name, number, and
 *   other usage information from this object to a given target object, so
 *   that all messages involving this object use the same name as the
 *   target object.  This is a mix-in class that can be used with any other
 *   class.
 *   
 *   Note that we map only the *reported* name for the object.  We do NOT
 *   give this object any vocabulary from the other object; in other words,
 *   we don't enter this object into the dictionary with the other object's
 *   vocabulary words.  
 */
class NameAsOther: object
    /* the target object - we'll use its name instead of our own */
    targetObj = nil

    /*
     *   Map our naming and usage properties to the target object.  Every
     *   case and article form is built on declName(), so forwarding it
     *   (with the gender, number and pronouns) covers all of them.
     */
    isPlural = (targetObj.isPlural)
    isMassNoun = (targetObj.isMassNoun)
    isHim = (targetObj.isHim)
    isHer = (targetObj.isHer)
    isIt = (targetObj.isIt)
    isProperName = (targetObj.isProperName)
    isQualifiedName = (targetObj.isQualifiedName)
    name = (targetObj.name)
    pluralName = (targetObj.pluralName)
    nounForms = (targetObj.nounForms)
    isWeakNoun = (targetObj.isWeakNoun)
    genderIdx = (targetObj.genderIdx)
    declName(kase, art) { return targetObj.declName(kase, art); }
    declNameFrom(str, kase, art)
        { return targetObj.declNameFrom(str, kase, art); }
    declPluralName(kase, art) { return targetObj.declPluralName(kase, art); }

    /* map the disambiguation and list names */
    disambigName = (targetObj.disambigName)
    declDisambigName(kase, art)
        { return targetObj.declDisambigName(kase, art); }
    theDisambigName = (targetObj.theDisambigName)
    aDisambigName = (targetObj.aDisambigName)
    countDisambigName(cnt) { return targetObj.countDisambigName(cnt); }
    disambigEquivName = (targetObj.disambigEquivName)
    listName = (targetObj.listName)
    countName(cnt) { return targetObj.countName(cnt); }

    /* map the pronouns and verb agreement */
    erName = (targetObj.erName)
    ihnName = (targetObj.ihnName)
    ihmName = (targetObj.ihmName)
    seinStem = (targetObj.seinStem)
    sichAkk = (targetObj.sichAkk)
    sichDat = (targetObj.sichDat)
    derNom = (targetObj.derNom)
    derAkk = (targetObj.derAkk)
    derDat = (targetObj.derDat)
    verbForm(forms) { return targetObj.verbForm(forms); }

    /* map the possessive and owner/location names */
    possessiveFor(obj, kase) { return targetObj.possessiveFor(obj, kase); }
    declNameWithOwner(kase) { return targetObj.declNameWithOwner(kase); }
    theNameWithOwner = (targetObj.theNameWithOwner)
    theNamePossAdj = (targetObj.theNamePossAdj)
    theNamePossNoun = (targetObj.theNamePossNoun)
    aNameOwnerLoc(ownerPri)
        { return targetObj.aNameOwnerLoc(ownerPri); }
    theNameOwnerLoc(ownerPri)
        { return targetObj.theNameOwnerLoc(ownerPri); }
    countNameOwnerLoc(cnt, ownerPri)
        { return targetObj.countNameOwnerLoc(cnt, ownerPri); }
    notePromptByOwnerLoc(ownerPri)
        { targetObj.notePromptByOwnerLoc(ownerPri); }
    notePromptByPossAdj()
        { targetObj.notePromptByPossAdj(); }
;

/*
 *   Name as Parent - this is a special case of NameAsOther that uses the
 *   lexical parent of a nested object as the target object.  (The lexical
 *   parent is the enclosing object in a nested object definition; in other
 *   words, it's the object in which the nested object is embedded.)  
 */
class NameAsParent: NameAsOther
    targetObj = (lexicalParent)
;

/*
 *   ChildNameAsOther is a mix-in class that can be used with NameAsOther
 *   to add the various childInXxx naming to the mapped properties.  The
 *   childInXxx names are the names generated when another object is
 *   described as located within this object; by mapping these properties
 *   to our target object, we ensure that we use exactly the same phrasing
 *   as we would if the contained object were actually contained by our
 *   target rather than by us.
 *   
 *   Note that this should always be used in combination with NameAsOther:
 *   
 *   myObj: NameAsOther, ChildNameAsOther, Thing ...
 *   
 *   You can also use it the same way in combination with a subclass of
 *   NameAsOther, such as NameAsParent.  
 */
class ChildNameAsOther: object
    objInPrep = (targetObj.objInPrep)
    actorInPrep = (targetObj.actorInPrep)
    actorOutOfPrep = (targetObj.actorOutOfPrep)
    actorIntoPrep = (targetObj.actorIntoPrep)
    childInName(childName) { return targetObj.childInName(childName); }
    childInNameWithOwner(childName)
        { return targetObj.childInNameWithOwner(childName); }
    childInNameGen(childName, myName)
        { return targetObj.childInNameGen(childName, myName); }
    actorInName = (targetObj.actorInName)
    actorOutOfName = (targetObj.actorOutOfName)
    actorIntoName = (targetObj.actorIntoName)
    actorInAName = (targetObj.actorInAName)
;


/* ------------------------------------------------------------------------ */
/*
 *   Language modifications for the specialized container types
 */
modify Surface
    /*
     *   objects contained in a Surface are described as being on the
     *   Surface
     */
    objInPrep = 'auf'
    actorInPrep = 'auf'
    actorOutOfPrep = 'von'
;

modify Underside
    objInPrep = 'unter'
    actorInPrep = 'unter'
    actorOutOfPrep = 'unter'
;

modify RearContainer
    objInPrep = 'hinter'
    actorInPrep = 'hinter'
    actorOutOfPrep = 'hinter'
;

/* ------------------------------------------------------------------------ */
/*
 *   Language modifications for Actor.
 *   
 *   An Actor has a "referral person" setting, which determines how we
 *   refer to the actor; this is almost exclusively for the use of the
 *   player character.  The typical convention is that we refer to the
 *   player character in the second person, but a game can override this on
 *   an actor-by-actor basis.  
 */
modify Actor
    /* by default, use my pronoun for my name */
    name = (erName)

    /*
     *   Pronoun selector.  This returns an index for selecting pronouns
     *   or other words based on number and gender, taking into account
     *   person, number, and gender.  The value returned is the sum of the
     *   following components:
     *
     *   number/gender:
     *.  - singular neuter = 1
     *.  - singular masculine = 2
     *.  - singular feminine = 3
     *.  - plural = 4
     *
     *   person:
     *.  - first person = 0
     *.  - second person = 4
     *.  - third person = 8
     */
    pronounSelector
    {
        return ((referralPerson - FirstPerson)*4
                + (isPlural ? 4 : isHim ? 2 : isHer ? 3 : 1));
    }

    /*
     *   get the verb form selector index for the person and number:
     *
     *   [1/s, 2/s, 3/s, 1/p, 2/p, 3/p]
     */
    conjugationSelector
    {
        return (referralPerson + (isPlural ? 3 : 0));
    }

    /*
     *   Pronouns in the first and second person; in the third person, we
     *   use the inherited gendered pronouns.
     */
    erName
    {
        return referralPerson == ThirdPerson ? inherited
            : ['ich', 'du', '', 'wir', 'ihr', ''][conjugationSelector];
    }
    ihnName
    {
        return referralPerson == ThirdPerson ? inherited
            : ['mich', 'dich', '', 'uns', 'euch', ''][conjugationSelector];
    }
    ihmName
    {
        return referralPerson == ThirdPerson ? inherited
            : ['mir', 'dir', '', 'uns', 'euch', ''][conjugationSelector];
    }
    seinStem
    {
        return referralPerson == ThirdPerson ? inherited
            : ['mein', 'dein', '', 'unser', 'euer', ''][conjugationSelector];
    }

    /* reflexive pronouns: "mich", "dich", "sich", ... */
    sichAkk
        { return ['mich', 'dich', 'sich', 'uns', 'euch', 'sich']
                 [conjugationSelector]; }
    sichDat
        { return ['mir', 'dir', 'sich', 'uns', 'euch', 'sich']
                 [conjugationSelector]; }

    /*
     *   Decline the name.  If the narrator refers to us in the first or
     *   second person, we use the personal pronoun ("du", "dich", "dir")
     *   rather than the name.
     */
    declName(kase, art)
    {
        if (referralPerson == ThirdPerson)
            return inherited(kase, art);

        switch (kase)
        {
        case NomCase:
            return erName;
        case AccCase:
            return ihnName;
        case DatCase:
            return ihmName;
        default:
            return ['meiner', 'deiner', '', 'unser', 'euer', '']
                [conjugationSelector];
        }
    }

    /*
     *   Choose a verb form agreeing with us as the subject.  'forms' is
     *   the list [second person singular, third person singular, plural,
     *   first person singular, second person plural].  A missing first
     *   person singular is derived from the plural ("nehmen" -> "nehme"),
     *   a missing second person plural is taken as the third person
     *   singular ("nimmt" - wrong for some irregular verbs, so give it for
     *   those).
     */
    verbForm(forms)
    {
        switch (conjugationSelector)
        {
        case 1:
            if (forms.length() >= 4)
                return forms[4];
            if (forms.length() >= 3 && forms[3].endsWith('n'))
                return forms[3].substr(1, forms[3].length() - 1);
            return forms[2];
        case 2:
            return forms[1];
        case 3:
            return forms[2];
        case 5:
            return forms.length() >= 5 ? forms[5] : forms[2];
        default:
            return forms.length() >= 3 ? forms[3] : forms[2];
        }
    }

    /*
     *   Get the name of an object, in the given case, with us as its
     *   possessor.  In the first and second person, we use the possessive
     *   determiner ("deine Lampe").
     */
    possessiveFor(obj, kase)
    {
        if (referralPerson == ThirdPerson)
            return inherited(obj, kase);
        return obj.declNameFrom(obj.name, kase, seinStem);
    }

    /* the possessive form of our name ("Bobs", or "deiner") */
    theNamePossAdj
    {
        return referralPerson == ThirdPerson ? inherited
            : declName(GenCase, ArtDef);
    }

    /*
     *   Show my name for an arrival/departure message.  If we've been seen
     *   before by the player character, we'll show our definite name,
     *   otherwise our indefinite name.
     */
    travelerName(arriving)
        { say(gPlayerChar.hasSeen(self) ? theName : aName); }

    /*
     *   Test to see if we can match the third-person pronouns.  We'll
     *   match these if our inherited test says we match them AND we can
     *   be referred to in the third person.
     */
    canMatchHim = (inherited && canMatch3rdPerson)
    canMatchHer = (inherited && canMatch3rdPerson)
    canMatchIt = (inherited && canMatch3rdPerson)
    canMatchThem = (inherited && canMatch3rdPerson)

    /*
     *   Test to see if we can match a third-person pronoun ('it', 'him',
     *   'her', 'them').  We can unless we're the player character and the
     *   player character is referred to in the first or second person.
     */
    canMatch3rdPerson = (!isPlayerChar || referralPerson == ThirdPerson)

    /*
     *   Set a pronoun antecedent to the given list of ResolveInfo objects.
     *   Pronoun handling is language-specific, so this implementation is
     *   part of the English library, not the generic library.
     *
     *   If only one object is present, we'll set the object to be the
     *   antecedent of 'it', 'him', or 'her', according to the object's
     *   gender.  We'll also set the object as the single antecedent for
     *   'them'.
     *
     *   If we have multiple objects present, we'll set the list to be the
     *   antecedent of 'them', and we'll forget about any antecedent for
     *   'it'.
     *
     *   Note that the input is a list of ResolveInfo objects, so we must
     *   pull out the underlying game objects when setting the antecedents.
     */
    setPronoun(lst)
    {
        /* if the list is empty, ignore it */
        if (lst == [])
            return;

        /*
         *   if we have multiple objects, the entire list is the antecedent
         *   for 'them'; otherwise, it's a singular antecedent which
         *   depends on its gender
         */
        if (lst.length() > 1)
        {
            local objs = lst.mapAll({x: x.obj_});

            /* it's 'them' */
            setThem(objs);

            /* forget any 'it' */
            setIt(nil);

            /* 
             *   "sie" is both 'her' and 'them', so forget any 'her' too;
             *   otherwise an older 'her' would compete with the list 
             */
            setHer(nil);
        }
        else if (lst.length() == 1)
        {
            /*
             *   We have only one object, so set it as an antecedent
             *   according to its gender.
             */
            setPronounObj(lst[1].obj_);
        }
    }

    /*
     *   Set a pronoun to refer to multiple potential antecedents.  This is
     *   used when the verb has multiple noun slots - UNLOCK DOOR WITH KEY.
     *   For verbs like this, we have no way of knowing in advance whether
     *   a future pronoun will refer back to the direct object or the
     *   indirect object (etc) - we could just assume that 'it' will refer
     *   to the direct object, but this won't always be what the player
     *   intended.  In natural English, pronoun antecedents must often be
     *   inferred from context at the time of use - so we use the same
     *   approach.
     *
     *   Pass an argument list consisting of ResolveInfo lists - that is,
     *   pass one argument per noun slot in the verb, and make each
     *   argument a list of ResolveInfo objects.  In other words, you call
     *   this just as you would setPronoun(), except you can pass more than
     *   one list argument.
     *
     *   We'll store the multiple objects as antecedents.  When we need to
     *   resolve a future singular pronoun, we'll figure out which of the
     *   multiple antecedents is the most logical choice in the context of
     *   the pronoun's usage.
     */
    setPronounMulti([args])
    {
        local lst, subLst;
        local gotThem;

        /*
         *   If there's a plural list, it's 'them'.  Arbitrarily use only
         *   the first plural list if there's more than one.
         */
        if ((lst = args.valWhich({x: x.length() > 1})) != nil)
        {
            /* set 'them' to the plural list */
            setPronoun(lst);

            /* note that we had a clear 'them' */
            gotThem = true;
        }

        /* from now on, consider only the sublists with exactly one item */
        args = args.subset({x: x.length() == 1});

        /* get a list of the singular items from the lists */
        lst = args.mapAll({x: x[1].obj_});

        /*
         *   Set 'it' to all of the items that can match 'it'; do likewise
         *   with 'him' and 'her'.  If there are no objects that can match
         *   a given pronoun, leave that pronoun unchanged.  
         */
        if ((subLst = lst.subset({x: x.canMatchIt})).length() > 0)
            setIt(subLst);
        if ((subLst = lst.subset({x: x.canMatchHim})).length() > 0)
            setHim(subLst);
        local gotHer = nil;
        if ((subLst = lst.subset({x: x.canMatchHer})).length() > 0)
        {
            setHer(subLst);
            gotHer = true;
        }

        /*
         *   set 'them' to the potential 'them' matches, if we didn't
         *   already find a clear plural list
         */
        if (!gotThem
            && (subLst = lst.subset({x: x.canMatchThem})).length() > 0)
        {
            setThem(subLst);
            gotThem = true;
        }

        /* 
         *   "sie" is both 'her' and 'them'.  If we set only one of the
         *   two, forget the other, so that "sie" refers to the objects of
         *   this command rather than to older ones. 
         */
        if (gotHer && !gotThem)
            setThem(nil);
        else if (gotThem && !gotHer)
            setHer(nil);
    }

    /*
     *   Set a pronoun antecedent to the given ResolveInfo list, for the
     *   specified type of pronoun.  We don't have to worry about setting
     *   other types of pronouns to this antecedent - we specifically want
     *   to set the given pronoun type.  This is language-dependent
     *   because we still have to figure out the number (i.e. singular or
     *   plural) of the pronoun type.
     */
    setPronounByType(typ, lst)
    {
        /* check for singular or plural pronouns */
        if (typ == PronounThem)
        {
            /* it's plural - set a list antecedent */
            setPronounAntecedent(typ, lst.mapAll({x: x.obj_}));
        }
        else
        {
            /* it's singular - set an individual antecedent */
            setPronounAntecedent(typ, lst[1].obj_);
        }
    }

    /*
     *   Set a pronoun antecedent to the given simulation object (usually
     *   an object descended from Thing).
     */
    setPronounObj(obj)
    {
        /*
         *   Actually use the object's "identity object" as the antecedent
         *   rather than the object itself.  In some cases, we use multiple
         *   program objects to represent what appears to be a single
         *   object in the game; in these cases, the internal program
         *   objects all point to the "real" object as their identity
         *   object.  Whenever we're manipulating one of these internal
         *   program objects, we want to make sure that its the
         *   player-visible object - the identity object - that appears as
         *   the antecedent for subsequent references.
         */
        obj = obj.getIdentityObject();

        /*
         *   Set the appropriate pronoun antecedent, depending on the
         *   object's gender.
         *
         *   Note that we'll set an object to be the antecedent for both
         *   'him' and 'her' if the object has both masculine and feminine
         *   usage.
         */

        /* check for masculine usage */
        if (obj.canMatchHim)
            setHim(obj);

        /* check for feminine usage */
        if (obj.canMatchHer)
            setHer(obj);

        /* check for neuter usage */
        if (obj.canMatchIt)
            setIt(obj);

        /* check for third-person plural usage */
        if (obj.canMatchThem)
            setThem([obj]);

        /* 
         *   "sie" is both 'her' and 'them'.  If we set only one of the
         *   two, forget the other, so that "sie" refers to this object
         *   rather than to an older one ("nimm alles. nimm die Kiste.
         *   öffne sie" opens the box). 
         */
        if (obj.canMatchHer && !obj.canMatchThem)
            setThem(nil);
        else if (obj.canMatchThem && !obj.canMatchHer)
            setHer(nil);
    }

    /* set a possessive anaphor */
    setPossAnaphorObj(obj)
    {
        /* check for each type of usage */
        if (obj.canMatchHim)
            possAnaphorTable[PronounHim] = obj;
        if (obj.canMatchHer)
            possAnaphorTable[PronounHer] = obj;
        if (obj.canMatchIt)
            possAnaphorTable[PronounIt] = obj;
        if (obj.canMatchThem)
            possAnaphorTable[PronounThem] = [obj];
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Give the postures some additional attributes
 */

modify Posture

    /*
     *   Intransitive and transitive forms of the verb, for use in library
     *   messages.  Each of these methods simply calls one of the two
     *   corresponding fixed-tense properties, depending on the current
     *   tense.
     */
    msgVerbI = (tSel(msgVerbIPresent, msgVerbIPast))
    msgVerbT = (tSel(msgVerbTPresent, msgVerbTPast))

    /*
     *   Fixed-tense versions of the above properties, to be defined
     *   individually by each instance of the Posture class.
     */

    /* our present-tense intransitive form ("he stands up") */
    // msgVerbIPresent = 'stand{s} up'

    /* our past-tense intransitive form ("he stood up") */
    // msgVerbIPast = 'stood up'

    /* our present-tense transitive form ("he stands on the chair") */
    // msgVerbTPresent = 'stand{s}'

    /* our past-tense transitive form ("he stood on the chair") */
    // msgVerbTPast = 'stood'

    /* our participle form ("sitzend") */
    // participle = 'stehend'

    /*
     *   The forms of the verb for being in this posture, for messages such
     *   as "Bob sitzt auf dem Stuhl": the second person singular, third
     *   person singular and plural, as for Thing.verbForm().
     */
    verbForms = ['bist', 'ist', 'sind']
;

modify standing
    msgVerbIPresent = '{stehst/steht/stehen} auf'
    msgVerbIPast = (msgVerbIPresent)
    msgVerbTPresent = '{stellst/stellt/stellen} {dich}'
    msgVerbTPast = (msgVerbTPresent)
    participle = 'stehend'
    verbForms = ['stehst', 'steht', 'stehen']
;

modify sitting
    msgVerbIPresent = '{setzt/setzt/setzen} {dich}'
    msgVerbIPast = (msgVerbIPresent)
    msgVerbTPresent = '{setzt/setzt/setzen} {dich}'
    msgVerbTPast = (msgVerbTPresent)
    participle = 'sitzend'
    verbForms = ['sitzt', 'sitzt', 'sitzen']
;

modify lying
    msgVerbIPresent = '{legst/legt/legen} {dich} hin'
    msgVerbIPast = (msgVerbIPresent)
    msgVerbTPresent = '{legst/legt/legen} {dich}'
    msgVerbTPast = (msgVerbTPresent)
    participle = 'liegend'
    verbForms = ['liegst', 'liegt', 'liegen']
;

/* ------------------------------------------------------------------------ */
/*
 *   For our various topic suggestion types, we can infer the full name
 *   from the short name fairly easily.
 */
/*
 *   The suggested topics are listed as infinitive phrases after "Du
 *   könntest": "Du könntest Bob nach dem Schlüssel fragen".  The name of a
 *   suggested topic follows the preposition of its phrase, so it must be
 *   in the case the preposition takes: the dative for ASK ("nach dem
 *   Schlüssel") and TELL ("von dem Schatz"), the accusative for ASK FOR
 *   ("um den Schlüssel") and GIVE and SHOW ("das Buch").
 */
modify SuggestedAskTopic
    fullName = ('{den targetActor} nach ' + name + ' fragen')
;

modify SuggestedTellTopic
    fullName = ('{dem targetActor} von ' + name + ' erzählen')
;

modify SuggestedAskForTopic
    fullName = ('{den targetActor} um ' + name + ' bitten')
;

modify SuggestedGiveTopic
    fullName = ('{dem targetActor} ' + name + ' geben')
;

modify SuggestedShowTopic
    fullName = ('{dem targetActor} ' + name + ' zeigen')
;

modify SuggestedYesTopic
    name = 'ja'
    fullName = 'ja sagen'
;

modify SuggestedNoTopic
    name = 'nein'
    fullName = 'nein sagen'
;

/* ------------------------------------------------------------------------ */
/*
 *   Provide custom processing of the player input for matching
 *   SpecialTopic patterns.  When we're trying to match a player's command
 *   to a set of active special topics, we'll run the input through this
 *   processing to produce the string that we actually match against the
 *   special topics.
 *
 *   First, we'll remove any punctuation marks.  This ensures that we'll
 *   still match a special topic, for example, if the player puts a period
 *   or a question mark at the end of the command.
 *
 *   Second, if the user's input starts with "A" or "T" (the super-short
 *   forms of the ASK ABOUT and TELL ABOUT commands), remove the "A" or "T"
 *   and keep the rest of the input.  Some users might think that special
 *   topic suggestions are meant as ask/tell topics, so they might
 *   instinctively try these as A/T commands.
 *
 *   Users *probably* won't be tempted to do the same thing with the full
 *   forms of the commands (e.g., ASK BOB ABOUT APOLOGIZE, TELL BOB ABOUT
 *   EXPLAIN).  It's more a matter of habit of using A or T for interaction
 *   that would tempt a user to phrase a special topic this way; once
 *   you're typing out the full form of the command, it generally won't be
 *   grammatical, as special topics generally contain the sense of a verb
 *   in their phrasing.
 */
modify specialTopicPreParser
    processInputStr(str)
    {
        /*
         *   remove most punctuation from the string - we generally want to
         *   ignore these, as we mostly just want to match keywords
         */
        str = rexReplace(punctPat, str, '', ReplaceAll);

        /* if it starts with "F" or "E", strip off the leading verb */
        if (rexMatch(aOrTPat, str) != nil)
            str = rexGroup(1)[3];

        /* return the processed result */
        return str;
    }

    /* pattern for a string starting with the verbs "F" or "E" */
    aOrTPat = static new RexPattern(
        '<nocase><space>*[fe]<space>+(<^space>.*)$')

    /* pattern to eliminate punctuation marks from the string */
    punctPat = static new RexPattern('[.?!,;:]');
;

/*
 *   For SpecialTopic matches, treat some strings as "weak": if the user's
 *   input consists of just one of these weak strings and nothing else,
 *   don't match the topic.
 */
modify SpecialTopic
    matchPreParse(str, procStr)
    {
        /* if it's one of our 'weak' strings, don't match */
        if (rexMatch(weakPat, str) != nil)
            return nil;

        /* it's not a weak string, so match as usual */
        return inherited(str, procStr);
    }

    /*
     *   Our "weak" strings - 'i', 'l', 'look': these are weak because a
     *   user typing one of these strings by itself is probably actually
     *   trying to enter the command of the same name, rather than entering
     *   a special topic.  These come up in cases where the special topic
     *   is something like "say I don't know" or "tell him you'll look into
     *   it".
     */
    weakPat = static new RexPattern(
        '<nocase><space>*(i|l|schau|inventar)<space>*$')
;

/* ------------------------------------------------------------------------ */
/*
 *   English-specific Traveler changes
 */
modify Traveler
    /*
     *   Get my location's name, from the PC's perspective, for describing
     *   my arrival to or departure from my current location.  We'll
     *   simply return our location's destName, or "the area" if it
     *   doesn't have one.
     */
    travelerLocName()
    {
        /* get our location's name from the PC's perspective */
        local nm = location.getDestName(gPlayerChar, gPlayerChar.location);

        /* if there's a name, return it; otherwise, use "the area" */
        return (nm != nil ? nm : 'der Gegend');
    }

    /*
     *   Get my "remote" location name, from the PC's perspective.  This
     *   returns my location name, but only if my location is remote from
     *   the PC's perspective - that is, my location has to be outside of
     *   the PC's top-level room.  If we're within the PC's top-level
     *   room, we'll simply return an empty string.
     */
    travelerRemoteLocName()
    {
        /*
         *   if my location is outside of the PC's outermost room, we're
         *   remote, so return my location name; otherwise, we're local,
         *   so we don't need a remote name at all
         */
        if (isIn(gPlayerChar.getOutermostRoom()))
            return '';
        else
            return travelerLocName;
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   English-specific Vehicle changes
 */
modify Vehicle
    /*
     *   Display the name of the traveler, for use in an arrival or
     *   departure message.
     */
    travelerName(arriving)
    {
        /*
         *   By default, start with the indefinite name if we're arriving,
         *   or the definite name if we're leaving.
         *
         *   If we're leaving, presumably they've seen us before, since we
         *   were already in the room to start with.  Since we've been
         *   seen before, the definite is appropriate.
         *
         *   If we're arriving, even if we're not being seen for the first
         *   time, we haven't been seen yet in this place around this
         *   time, so the indefinite is appropriate.
         */
        say(arriving ? aName : theName);

        /* show the list of actors aboard */
        aboardVehicleListerObj.showList(
            libGlobal.playerChar, nil, allContents(), 0, 0,
            libGlobal.playerChar.visibleInfoTable(), nil);
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   English-specific PushTraveler changes
 */
modify PushTraveler
    /*
     *   When an actor is pushing an object from one room to another, show
     *   its name with an additional clause indicating the object being
     *   moved along with us.
     */
    travelerName(arriving)
    {
        "<<gPlayerChar.hasSeen(self) ? theName : aName>>,
        <<derNom>> <<obj_.denName>> <<verbForm(['schiebst', 'schiebt',
        'schieben'])>>,";
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   English-specific travel connector changes
 */

modify PathPassage
    /* treat "take path" the same as "enter path" or "go through path" */
    dobjFor(Take) maybeRemapTo(
        gAction.getEnteredVerbPhrase() is in
            ('nimm (dobj)', 'nehme (dobj)', 'nehmen (dobj)'),
        TravelVia, self)

    dobjFor(Enter)
    {
        verify() { logicalRank(50, 'enter path'); }
    }
    dobjFor(GoThrough)
    {
        verify() { logicalRank(50, 'enter path'); }
    }
;

modify AskConnector
    /*
     *   This is the noun phrase we'll use when asking disambiguation
     *   questions for this travel connector: "Which *one* do you want to
     *   enter..."
     */
    travelObjsPhrase = 'davon'
;

/* ------------------------------------------------------------------------ */
/*
 *   English-specific changes for various nested room types.
 */
modify BasicChair
    /* by default, one sits *on* a chair */
    objInPrep = 'auf'
    actorInPrep = 'auf'
    actorOutOfPrep = 'von'
;

modify BasicPlatform
    /* by default, one stands *on* a platform */
    objInPrep = 'auf'
    actorInPrep = 'auf'
    actorOutOfPrep = 'von'
;

modify Booth
    /* by default, one is *in* a booth */
    objInPrep = 'in'
    actorInPrep = 'in'
    actorOutOfPrep = 'aus'
;

/* ------------------------------------------------------------------------ */
/*
 *   Language modifications for Matchstick
 */
modify Matchstick
    /* "strike match" means "light match" */
    dobjFor(Strike) asDobjFor(Burn)

    /* "light match" means "burn match" */
    dobjFor(Light) asDobjFor(Burn)
;

/*
 *   Match state objects.  We show "lit" as the state for a lit match,
 *   nothing for an unlit match.
 */
matchStateLit: ThingState 'brennend'
    stateTokens = ['brennend', 'brennende', 'brennenden', 'brennendem',
        'brennender', 'brennendes',
        'angezündet', 'angezündete', 'angezündeten', 'angezündetem',
            'angezündeter', 'angezündetes']
;
matchStateUnlit: ThingState
    stateTokens = ['erloschen', 'erloschene', 'erloschenen', 'erloschenem',
        'erloschener', 'erloschenes',
        'unbenutzt', 'unbenutzte', 'unbenutzten', 'unbenutztem',
            'unbenutzter', 'unbenutztes']
;


/* ------------------------------------------------------------------------ */
/*
 *   English-specific modifications for Room.
 */
modify Room
    /*
     *   The ordinary 'name' property is used the same way it's used for
     *   any other object, to refer to the room when it shows up in
     *   library messages and the like: "Du kannst den Flur nicht nehmen."
     *
     *   By default, we use the roomName.  Room names are titles, so many
     *   rooms will need a custom name (and gender) for use in messages:
     *   "Westlich der Statue" makes a poor name; better to make the
     *   ordinary name something like "Platz" (with isHim = true).
     */
    name = (roomName)

    /*
     *   The "destination name" of the room.  This is primarily intended
     *   for use in showing exit listings, to describe the destination of
     *   a travel connector leading away from our current location, if the
     *   destination is known to the player character.  We also use this
     *   as the default source of the name in similar contexts, such as
     *   when we can see this room from another room connected by a sense
     *   connector.
     *
     *   The destination name usually mirrors the room name, with its
     *   article.  We use it in exit listings, after a preposition taking
     *   the dative ("Osten, zum Flur"), so it's the dative name with the
     *   definite article, unless the name is proper.  A custom destName
     *   should be in the dative too: "dem Flur vor dem Operationssaal".
     */
    destName = (demName)

    /*
     *   For top-level rooms, describe an object as being in the room by
     *   describing it as being in the room's nominal drop destination,
     *   since that's the nominal location for the objects directly in the
     *   room.  (In most cases, the nominal drop destination for a room is
     *   its floor.)
     *
     *   If the player character isn't in the same outermost room as this
     *   container, use our remote name instead of the nominal drop
     *   destination.  The nominal drop destination is usually something
     *   like the floor or the ground, so it's only suitable when we're in
     *   the same location as what we're describing.
     */
    childInName(childName)
    {
        /* if the PC isn't inside us, we're viewing this remotely */
        if (!gPlayerChar.isIn(self))
            return childInRemoteName(childName, gPlayerChar);
        else
            return getNominalDropDestination().childInName(childName);
    }
    childInNameWithOwner(chiName)
    {
        /* if the PC isn't inside us, we're viewing this remotely */
        if (!gPlayerChar.isIn(self))
            return inherited(chiName);
        else
            return getNominalDropDestination().childInNameWithOwner(chiName);
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   English-specific modifications for the default room parts.
 */

modify Floor
    objInPrep = 'auf'
    actorInPrep = 'auf'
    actorOutOfPrep = 'von'
;

modify defaultFloor
    noun = 'Boden' 'Fußboden'
    name = 'Boden'
    isHim = true
;

modify defaultGround
    noun = 'Boden' 'Erdboden' 'Erde'
    name = 'Boden'
    isHim = true
;

modify DefaultWall noun='Wand' plural='Wände' name='Wand' isHer=true;
modify defaultCeiling noun='Decke' name='Decke' isHer=true;
modify defaultNorthWall
    adjective = 'n' 'nord' 'nördlich' 'nördliche' 'nördlichen'
    name = 'nördliche Wand'
;
modify defaultSouthWall
    adjective = 's' 'süd' 'südlich' 'südliche' 'südlichen'
    name = 'südliche Wand'
;
modify defaultEastWall
    adjective = 'o' 'ost' 'östlich' 'östliche' 'östlichen'
    name = 'östliche Wand'
;
modify defaultWestWall
    adjective = 'w' 'west' 'westlich' 'westliche' 'westlichen'
    name = 'westliche Wand'
;
modify defaultSky noun='Himmel' name='Himmel' isHim=true;


/* ------------------------------------------------------------------------ */
/*
 *   The English-specific modifications for directions.
 */
modify Direction
    /* describe a traveler arriving from this direction */
    sayArriving(traveler)
    {
        /* show the generic arrival message */
        gLibMessages.sayArriving(traveler);
    }

    /* describe a traveler departing in this direction */
    sayDeparting(traveler)
    {
        /* show the generic departure message */
        gLibMessages.sayDeparting(traveler);
    }
;

/*
 *   The English-specific modifications for compass directions.
 */
modify CompassDirection
    /* describe a traveler arriving from this direction */
    sayArriving(traveler)
    {
        /* show the generic compass direction description */
        gLibMessages.sayArrivingDir(traveler, name);
    }

    /* describe a traveler departing in this direction */
    sayDeparting(traveler)
    {
        /* show the generic compass direction description */
        gLibMessages.sayDepartingDir(traveler, name);
    }
;

/*
 *   The German definitions for the compass direction objects.  In addition
 *   to modifying the direction objects to define the name of the direction
 *   ("Norden"), we add a 'directionName' grammar rule, and the travel
 *   phrase for going in the direction ("nach Norden", "hinauf").
 */
#define DefineLangDir(root, dirNames, nm, phrase) \
grammar directionName(root): dirNames: DirectionProd \
   dir = root##Direction \
; \
\
modify root##Direction \
   name = nm \
   travelPhrase = phrase \
   backToPrefix = 'zurück'

DefineLangDir(north, 'norden' | 'n', 'Norden', 'nach Norden');
DefineLangDir(south, 'süden' | 's', 'Süden', 'nach Süden');
DefineLangDir(east, 'osten' | 'o', 'Osten', 'nach Osten');
DefineLangDir(west, 'westen' | 'w', 'Westen', 'nach Westen');
DefineLangDir(northeast, 'nordosten' | 'no', 'Nordosten', 'nach Nordosten');
DefineLangDir(northwest, 'nordwesten' | 'nw', 'Nordwesten',
              'nach Nordwesten');
DefineLangDir(southeast, 'südosten' | 'so', 'Südosten', 'nach Südosten');
DefineLangDir(southwest, 'südwesten' | 'sw', 'Südwesten', 'nach Südwesten');
DefineLangDir(up, 'hoch' | 'hinauf' | 'rauf' | 'herauf' | 'oben'
              | 'nach' 'oben' | 'h', 'oben', 'nach oben');
DefineLangDir(down, 'runter' | 'hinunter' | 'herunter' | 'hinab' | 'unten'
              | 'nach' 'unten' | 'r', 'unten', 'nach unten');
DefineLangDir(in, 'rein' | 'hinein' | 'herein' | 'drinnen' | 'nach' 'drinnen',
              'drinnen', 'hinein');
DefineLangDir(out, 'raus' | 'hinaus' | 'heraus' | 'draußen'
              | 'nach' 'draußen', 'draußen', 'hinaus');

/*
 *   The German shipboard direction modifications.  The ship directions
 *   don't fit the regular arrival and departure phrasing, so they define
 *   their own.
 */

DefineLangDir(port, 'backbord' | 'bb', 'Backbord', 'nach Backbord')
    sayArriving(trav)
        { gLibMessages.sayArrivingShipDir(trav, 'von Backbord'); }
    sayDeparting(trav)
        { gLibMessages.sayDepartingShipDir(trav, 'nach Backbord'); }
;

DefineLangDir(starboard, 'steuerbord' | 'stb', 'Steuerbord',
              'nach Steuerbord')
    sayArriving(trav)
        { gLibMessages.sayArrivingShipDir(trav, 'von Steuerbord'); }
    sayDeparting(trav)
        { gLibMessages.sayDepartingShipDir(trav, 'nach Steuerbord'); }
;

DefineLangDir(aft, 'achtern' | 'achteraus' | 'ach', 'achtern', 'nach achtern')
    sayArriving(trav) { gLibMessages.sayArrivingShipDir(trav, 'von achtern'); }
    sayDeparting(trav) { gLibMessages.sayDepartingAft(trav); }
;

DefineLangDir(fore, 'vorn' | 'vorne' | 'voraus' | 'bug', 'vorn', 'nach vorn')
    sayArriving(trav) { gLibMessages.sayArrivingShipDir(trav, 'von vorn'); }
    sayDeparting(trav) { gLibMessages.sayDepartingFore(trav); }
;

/* ------------------------------------------------------------------------ */
/*
 *   The case of the items in a list.  The German listers name their items
 *   in the case the sentence around the list needs: "Du siehst eine alte
 *   Lampe" (accusative), but "Auf dem Tisch ist ein roter Ball"
 *   (nominative).  A lister with a listCase shows its items in that case;
 *   a lister without one (nil) uses the case of the list it's part of.
 */
modify Lister
    listCase = nil

    showList(pov, parent, lst, options, indent, infoTab, parentGroup)
    {
        local oldCase = languageGlobals.listCase;

        if (listCase != nil)
            languageGlobals.listCase = listCase;
        try
        {
            inherited(pov, parent, lst, options, indent, infoTab,
                      parentGroup);
        }
        finally
        {
            languageGlobals.listCase = oldCase;
        }
    }
;

/* the inventory sublisters list what the actor has and wears: accusative */
modify InventorySublister listCase = AccCase;
modify WearingSublister listCase = AccCase;

/* ------------------------------------------------------------------------ */
/*
 *   Some helper routines for the library messages.
 */
class MessageHelper: object
    /*
     *   Show a list of objects for a disambiguation query.  If
     *   'showIndefCounts' is true, we'll show the number of equivalent
     *   items for each equivalent item; otherwise, we'll just show an
     *   indefinite noun phrase for each equivalent item.
     */
    askDisambigList(matchList, fullMatchList, showIndefCounts, dist)
    {
        /* show each item */
        for (local i = 1, local len = matchList.length() ; i <= len ; ++i)
        {
            local equivCnt;
            local obj;

            /* get the current object */
            obj = matchList[i].obj_;

            /*
             *   if this isn't the first, add a comma; if this is the
             *   last, add "oder" instead (with no comma in German)
              */
            if (i == len && len > 1)
                " oder ";
            else if (i != 1)
                ", ";

            /*
             *   Check to see if more than one equivalent of this item
             *   appears in the full list.
             */
            for (equivCnt = 0, local j = 1,
                 local fullLen = fullMatchList.length() ; j <= fullLen ; ++j)
            {
                /*
                 *   if this item is equivalent for the purposes of the
                 *   current distinguisher, count it
                 */
                if (!dist.canDistinguish(obj, fullMatchList[j].obj_))
                {
                    /* it's equivalent - count it */
                    ++equivCnt;
                }
            }

            /* show this item with the appropriate article */
            if (equivCnt > 1)
            {
                /*
                 *   we have multiple equivalents - show either with an
                 *   indefinite article or with a count, depending on the
                 *   flags the caller provided
                 */
                if (showIndefCounts)
                {
                    /* a count is desired for each equivalent group */
                    say(dist.countName(obj, equivCnt));
                }
                else
                {
                    /* no counts desired - show with an indefinite article */
                    say(dist.aName(obj));
                }
            }
            else
            {
                /* there's only one - show with a definite article */
                say(dist.theName(obj));
            }
        }
    }

    /*
     *   For a TAction result, select the short-form or long-form message,
     *   according to the disambiguation status of the action.  This is for
     *   the ultra-terse default messages, such as "Taken" or "Dropped",
     *   that sometimes need more descriptive variations.
     *   
     *   If there was no disambiguation involved, we'll use the short
     *   version of the message.
     *   
     *   If there was unclear disambiguation involved (meaning that there
     *   was more than one logical object matching a noun phrase, but the
     *   parser was able to decide based on likelihood rankings), we'll
     *   still use the short version, because we assume that the parser
     *   will have generated a parenthetical announcement to point out its
     *   choice.
     *   
     *   If there was clear disambiguation involved (meaning that more than
     *   one in-scope object matched a noun phrase, but there was only one
     *   choice that passed the logicalness tests), AND the announcement
     *   mode (in gameMain.ambigAnnounceMode) is DescribeClear, we'll
     *   choose the long-form message.  
     */
    shortTMsg(short, long)
    {
        /* check the disambiguation flags and the announcement mode */
        if ((gAction.getDobjFlags() & (ClearDisambig | AlwaysAnnounce))
            == ClearDisambig
            && gAction.getDobjCount() == 1
            && gameMain.ambigAnnounceMode == DescribeClear)
        {
            /* clear disambig and DescribeClear mode - use the long message */
            return long;
        }
        else
        {
            /* in other cases, use the short message */
            return short;
        }
    }

    /*
     *   For a TIAction result, select the short-form or long-form message.
     *   This works just like shortTIMsg(), but takes into account both the
     *   direct and indirect objects. 
     */
    shortTIMsg(short, long)
    {
        /* check the disambiguation flags and the announcement mode */
        if (((gAction.getDobjFlags() & (ClearDisambig | AlwaysAnnounce))
             == ClearDisambig
             || (gAction.getIobjFlags() & (ClearDisambig | AlwaysAnnounce))
             == ClearDisambig)
            && gAction.getDobjCount() == 1
            && gAction.getIobjCount() == 1
            && gameMain.ambigAnnounceMode == DescribeClear)
        {
            /* clear disambig and DescribeClear mode - use the long message */
            return long;
        }
        else
        {
            /* in other cases, use the short message */
            return short;
        }
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Custom base resolver
 */
modify Resolver
    /*
     *   Get the default in-scope object list for a given pronoun.  We'll
     *   look for a unique object in scope that matches the desired
     *   pronoun, and return a ResolveInfo list if we find one.  If there
     *   aren't any objects in scope that match the pronoun, or multiple
     *   objects are in scope, there's no default.
     */
    getPronounDefault(typ, np)
    {
        local map = [PronounHim, &canMatchHim,
                     PronounHer, &canMatchHer,
                     PronounIt, &canMatchIt];
        local idx = map.indexOf(typ);
        local filterProp = (idx != nil ? map[idx + 1] : nil);
        local lst;

        /* if we couldn't find a filter for the pronoun, ignore it */
        if (filterProp == nil)
            return [];

        /*
         *   filter the list of all possible defaults to those that match
         *   the given pronoun
         */
        lst = getAllDefaults.subset({x: x.obj_.(filterProp)});

        /*
         *   if the list contains exactly one element, then there's a
         *   unique default; otherwise, there's either nothing here that
         *   matches the pronoun or the pronoun is ambiguous, so there's
         *   no default
         */
        if (lst.length() == 1)
        {
            /*
             *   we have a unique object, so they must be referring to it;
             *   because this is just a guess, though, mark it as vague
             */
            lst[1].flags_ |= UnclearDisambig;

            /* return the list */
            return lst;
        }
        else
        {
            /*
             *   the pronoun doesn't have a unique in-scope referent, so
             *   we can't guess what they mean
             */
            return [];
        }
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Custom interactive resolver.  This is used for responses to
 *   disambiguation questions and prompts for missing noun phrases.
 */
modify InteractiveResolver
    /*
     *   Resolve a pronoun antecedent.  We'll resolve a third-person
     *   singular pronoun to the target actor if the target actor matches
     *   in gender, and the target actor isn't the PC.  This allows
     *   exchanges like this:
     *
     *.  >bob, examine
     *.  What do you want Bob to look at?
     *.
     *.  >his book
     *
     *   In the above exchange, we'll treat "his" as referring to Bob, the
     *   target actor of the action, because we have referred to Bob in
     *   the partial command (the "BOB, EXAMINE") that triggered the
     *   interactive question.
     */
    resolvePronounAntecedent(typ, np, results, poss)
    {
        local lst;

        /* try resolving with the target actor as the antecedent */
        if ((lst = resolvePronounAsTargetActor(typ)) != nil)
            return lst;

        /* use the inherited result */
        return inherited(typ, np, results, poss);
    }

    /*
     *   Get the reflexive third-person pronoun binding (himself, herself,
     *   itself, themselves).  If the target actor isn't the PC, and the
     *   gender of the pronoun matches, we'll consider this as referring
     *   to the target actor.  This allows exchanges of this form:
     *
     *.  >bob, examine
     *.  What do you want Bob to examine?
     *.
     *.  >himself
     */
    getReflexiveBinding(typ)
    {
        local lst;

        /* try resolving with the target actor as the antecedent */
        if ((lst = resolvePronounAsTargetActor(typ)) != nil)
            return lst;

        /* use the inherited result */
        return inherited(typ);
    }

    /*
     *   Try matching the given pronoun type to the target actor.  If it
     *   matches in gender, and the target actor isn't the PC, we'll
     *   return a resolve list consisting of the target actor.  If we
     *   don't have a match, we'll return nil.
     */
    resolvePronounAsTargetActor(typ)
    {
        /*
         *   if the target actor isn't the player character, and the
         *   target actor can match the given pronoun type, resolve the
         *   pronoun as the target actor
         */
        if (actor_.canMatchPronounType(typ) && !actor_.isPlayerChar())
        {
            /* the match is the target actor */
            return [new ResolveInfo(actor_, 0, nil)];
        }

        /* we didn't match it */
        return nil;
    }
;

/*
 *   Custom disambiguation resolver.
 */
modify DisambigResolver
    /*
     *   Perform special resolution on pronouns used in interactive
     *   responses.  If the pronoun is HIM or HER, then look through the
     *   list of possible matches for a matching gendered object, and use
     *   it as the result if we find one.  If we find more than one, then
     *   use the default handling instead, treating the pronoun as
     *   referring back to the simple antecedent previously set.
     */
    resolvePronounAntecedent(typ, np, results, poss)
    {
        /* if it's a non-possessive HIM or HER, use our special handling */
        if (!poss && typ is in (PronounHim, PronounHer))
        {
            local prop;
            local sub;

            /* get the gender indicator property for the pronoun */
            prop = (typ == PronounHim ? &canMatchHim : &canMatchHer);

            /*
             *   Scan through the match list to find the objects that
             *   match the gender of the pronoun.  Note that if the player
             *   character isn't referred to in the third person, we'll
             *   ignore the player character for the purposes of matching
             *   this pronoun - if we're calling the PC 'you', then we
             *   wouldn't expect the player to refer to the PC as 'him' or
             *   'her'.
             */
            sub = matchList.subset({x: x.obj_.(prop)});

            /* if the list has a single entry, then use it as the match */
            if (sub.length() == 1)
                return sub;

            /*
             *   if it has more than one entry, it's still ambiguous, but
             *   we might have narrowed it down, so throw a
             *   still-ambiguous exception and let the interactive
             *   disambiguation ask for further clarification
             */
            results.ambiguousNounPhrase(nil, ResolveAsker, 'es',
                                        sub, matchList, matchList,
                                        1, self);
            return [];
        }

        /*
         *   if we get this far, it means we didn't use our special
         *   handling, so use the inherited behavior
         */
        return inherited(typ, np, results, poss);
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Distinguisher customizations for English.
 *   
 *   Each distinguisher must provide a method that gets the name of an item
 *   for a disamgiguation query.  Since these are inherently
 *   language-specific, they're defined here.  
 */

/*
 *   The null distinguisher tells objects apart based strictly on the name
 *   string.  When we list objects, we simply show the basic name - since
 *   we can tell apart our objects based on the base name, there's no need
 *   to resort to other names.  
 */
modify nullDistinguisher
    /* we can tell objects apart if they have different base names */
    canDistinguish(a, b) { return a.name != b.name; }

    name(obj) { return obj.name; }
    aName(obj) { return obj.aName; }
    theName(obj) { return obj.theName; }
    countName(obj, cnt) { return obj.countName(cnt); }
;


/*
 *   The basic distinguisher can tell apart objects that are not "basic
 *   equivalents" of one another.  Thus, we need make no distinctions when
 *   listing objects apart from showing their names.  
 */
modify basicDistinguisher
    name(obj) { return obj.disambigName; }
    aName(obj) { return obj.aDisambigName; }
    theName(obj) { return obj.theDisambigName; }
    countName(obj, cnt) { return obj.countDisambigName(cnt); }
;

/*
 *   The ownership distinguisher tells objects apart based on who "owns"
 *   them, so it shows the owner or location name when listing the object. 
 */
modify ownershipDistinguisher
    name(obj) { return obj.theNameOwnerLoc(true); }
    aName(obj) { return obj.aNameOwnerLoc(true); }
    theName(obj) { return obj.theNameOwnerLoc(true); }
    countName(obj, cnt) { return obj.countNameOwnerLoc(cnt, true); }

    /* note that we're prompting based on this distinguisher */
    notePrompt(lst)
    {
        /*
         *   notify each object that we're referring to it by
         *   owner/location in a disambiguation prompt
         */
        foreach (local cur in lst)
            cur.obj_.notePromptByOwnerLoc(true);
    }
;

/*
 *   The location distinguisher tells objects apart based on their
 *   containers, so it shows the location name when listing the object. 
 */
modify locationDistinguisher
    name(obj) { return obj.theNameOwnerLoc(nil); }
    aName(obj) { return obj.aNameOwnerLoc(nil); }
    theName(obj) { return obj.theNameOwnerLoc(nil); }
    countName(obj, cnt) { return obj.countNameOwnerLoc(cnt, nil); }

    /* note that we're prompting based on this distinguisher */
    notePrompt(lst)
    {
        /* notify the objects of their use in a disambiguation prompt */
        foreach (local cur in lst)
            cur.obj_.notePromptByOwnerLoc(nil);
    }
;

/*
 *   The lit/unlit distinguisher tells apart objects based on whether
 *   they're lit or unlit, so we list objects as lit or unlit explicitly.  
 */
modify litUnlitDistinguisher
    name(obj) { return obj.nameLit; }
    aName(obj) { return obj.aNameLit; }
    theName(obj) { return obj.theNameLit; }
    countName(obj, cnt) { return obj.pluralNameLit; }
;

/* ------------------------------------------------------------------------ */
/*
 *   Enligh-specific light source modifications
 */
modify LightSource
    /* provide lit/unlit names for litUnlitDistinguisher */
    nameLit = (litAdj + deGrammar.nameEndings[genderIdx] + ' ' + name)

    /* the adjective for our state, without an ending */
    litAdj = (isLit ? 'brennend' : 'erloschen')
    aNameLit()
    {
        /*
         *   if this is a mass noun or a plural name, just use the name
         *   with lit/unlit; otherwise, add "a"
         */
        return declNameFrom(nameLit, languageGlobals.listCase,
                            isPlural || isMassNoun ? ArtNone : ArtIndef);
    }
    theNameLit = (declNameFrom(nameLit, languageGlobals.listCase, ArtDef))
    pluralNameLit = (litAdj + 'e ' + pluralName)

    /*
     *   Allow 'lit' and 'unlit' as adjectives - but even though we define
     *   these as our adjectives in the dictionary, we'll only accept the
     *   one appropriate for our current state, thanks to our state
     *   objects.
     */
    adjective = 'brennend' 'brennende' 'brennenden' 'brennendem' 'brennender'
        'brennendes'
        'erloschen' 'erloschene' 'erloschenen' 'erloschenem' 'erloschener'
            'erloschenes'
        'leuchtend' 'leuchtende' 'leuchtenden' 'leuchtendem' 'leuchtender'
            'leuchtendes'
        'eingeschaltet' 'eingeschaltete' 'eingeschalteten' 'eingeschaltetem'
            'eingeschalteter' 'eingeschaltetes'
        'ausgeschaltet' 'ausgeschaltete' 'ausgeschalteten' 'ausgeschaltetem'
            'ausgeschalteter' 'ausgeschaltetes'
;

/*
 *   Light source list states.  An illuminated light source shows its
 *   status as "providing light"; an unlit light source shows no extra
 *   status.
 */
lightSourceStateOn: ThingState 'leuchtend'
    stateTokens = ['leuchtend', 'leuchtende', 'leuchtenden', 'leuchtendem',
        'leuchtender', 'leuchtendes',
        'brennend', 'brennende', 'brennenden', 'brennendem', 'brennender',
            'brennendes',
        'eingeschaltet', 'eingeschaltete', 'eingeschalteten',
            'eingeschaltetem', 'eingeschalteter', 'eingeschaltetes']
;
lightSourceStateOff: ThingState
    stateTokens = ['erloschen', 'erloschene', 'erloschenen', 'erloschenem',
        'erloschener', 'erloschenes',
        'ausgeschaltet', 'ausgeschaltete', 'ausgeschalteten',
            'ausgeschaltetem', 'ausgeschalteter', 'ausgeschaltetes']
;

wornState: ThingState 'getragen'
    /*
     *   In listings of worn items, don't bother mentioning our 'worn'
     *   status, as the entire list consists of items being worn - it
     *   would be redundant to point out that the items in a list of items
     *   being worn are being worn.
     */
    wornName(lst) { return nil; }
;

/*
 *   "Unworn" state.  Don't bother mentioning the status of an unworn item,
 *   since this is the default for everything.  
 */
unwornState: ThingState;


/* ------------------------------------------------------------------------ */
/*
 *   Typographical effects output filter.  This filter looks for certain
 *   sequences in the text and converts them to typographical equivalents.
 *   Authors could simply write the HTML for the typographical markups in
 *   the first place, but it's easier to write the typewriter-like
 *   sequences and let this filter convert to HTML.
 *
 *   We perform the following conversions:
 *
 *   '---' -> &zwnbsp;&mdash;
 *.  '--' -> &zwnbsp;&ndash;
 *.  sentence-ending punctuation -> same + &ensp;
 *
 *   Since this routine is called so frequently, we hard-code the
 *   replacement strings, rather than using properties, for slightly faster
 *   performance.  Since this routine is so simple, games that want to
 *   customize the replacement style should simply replace this entire
 *   routine with a new routine that applies the customizations.
 *
 *   Note that we define this filter in the English-specific part of the
 *   library, because it seems almost certain that each language will want
 *   to customize it for local conventions.
 */
typographicalOutputFilter: OutputFilter
    filterText(ostr, val)
    {
        /*
         *   Look for sentence-ending punctuation, and put an 'en' space
         *   after each occurrence.  Recognize ends of sentences even if we
         *   have closing quotes, parentheses, or other grouping characters
         *   following the punctuation.  Do this before the hyphen
         *   substitutions so that we can look for ordinary hyphens rather
         *   than all of the expanded versions.
         */
        val = rexReplace(eosPattern, val, '%1\u2002', ReplaceAll);

        /* undo any abbreviations we mistook for sentence endings */
        val = rexReplace(abbrevPat, val, '%1. ', ReplaceAll);

        /*
         *   Replace dashes with typographical hyphens.  Three hyphens in a
         *   row become an em-dash, and two in a row become an en-dash.
         *   Note that we look for the three-hyphen sequence first, because
         *   if we did it the other way around, we'd incorrectly find the
         *   first two hyphens of each '---' sequence and replace them with
         *   an en-dash, causing us to miss the '---' sequences entirely.
         *   
         *   We put a no-break marker (\uFEFF) just before each hyphen, and
         *   an okay-to-break marker (\u200B) just after, to ensure that we
         *   won't have a line break between the preceding text and the
         *   hyphen, and to indicate that a line break is specifically
         *   allowed if needed to the right of the hyphen.  
         */
        val = val.findReplace(['---', '--'],
                              ['\uFEFF&mdash;\u200B', '\uFEFF&ndash;\u200B']);

        /*
         *   Show <q> tags with German quotation marks: „außen“ and
         *   ‚innen‘.  We do this last, so that the end-of-sentence pattern
         *   above still sees the </q> tags.
         */
        if (val.find('<') != nil)
            val = rexReplace(quotePat, val, {m: quoteMark(m)}, ReplaceAll);

        /* return the result */
        return val;
    }

    /* the quotation mark for a <q> or </q> tag, by nesting depth */
    quoteMark(tag)
    {
        local ret;

        if (tag.find('/') != nil)
        {
            ret = (quoteDepth_ % 2 == 0 ? '&lsquo;' : '&ldquo;');
            if (quoteDepth_ > 0)
                --quoteDepth_;
            return ret;
        }
        ++quoteDepth_;
        return (quoteDepth_ % 2 == 1 ? '&bdquo;' : '&sbquo;');
    }

    /* the current nesting depth of <q> tags */
    quoteDepth_ = 0

    /* a <q> or </q> tag */
    quotePat = static new RexPattern('<nocase><langle>/?q<rangle>')

    /*
     *   The end-of-sentence pattern.  This looks a bit complicated, but
     *   all we're looking for is a period, exclamation point, or question
     *   mark, optionally followed by any number of closing group marks
     *   (right parentheses or square brackets, closing HTML tags, or
     *   double or single quotes in either straight or curly styles), all
     *   followed by an ordinary space.
     *
     *   If a lower-case letter follows the space, though, we won't
     *   consider it a sentence ending.  This applies most commonly after
     *   quoted passages ending with what would normally be sentence-ending
     *   punctuation: "'Who are you?' he asked."  In these cases, the
     *   enclosing sentence isn't ending, so we don't want the extra space.
     *   We can tell the enclosing sentence isn't ending because a
     *   non-capital letter follows.
     *
     *   Note that we specifically look only for ordinary spaces.  Any
     *   sentence-ending punctuation that's followed by a quoted space or
     *   any typographical space overrides this substitution.
     */
    eosPattern = static new RexPattern(
        '<case>'
        + '('
        +   '[.!?]'
        +   '('
        +     '<rparen|rsquare|dquote|squote|\u2019|\u201D>'
        +     '|<langle><^rangle>*<rangle>'
        +   ')*'
        + ')'
        + ' +(?![-a-z])'
        )

    /* pattern for abbreviations that were mistaken for sentence endings */
    abbrevPat = static new RexPattern(
        '<nocase>%<(' + abbreviations + ')<dot>\u2002')

    /* 
     *   Common abbreviations.  These are excluded from being treated as
     *   sentence endings when they appear with a trailing period.
     *   
     *   Note that abbrevPat must be rebuilt manually if you change this on
     *   the fly - abbrevPat is static, so it picks up the initial value of
     *   this property at start-up, and doesn't re-evaluate it while the
     *   game is running.  
     */
    abbreviations = 'mr|mrs|ms|dr|prof'
;

/* ------------------------------------------------------------------------ */
/*
 *   The English-specific message builder.
 */
langMessageBuilder: MessageBuilder

    /*
     *   The German message substitution parameter table.
     *
     *   The parameters name the case and article: {der dobj}, {den dobj},
     *   {dem dobj} and {des dobj} give the name with the definite article
     *   in the nominative, accusative, dative and genitive; {ein dobj},
     *   {einen dobj}, ... with the indefinite article; {kein dobj}, ...
     *   with the negative article.  {er dobj}, {ihn dobj} and {ihm dobj}
     *   give the personal pronoun, {sein dobj} the stem of the possessive
     *   determiner, to which the message adds the ending ("{sein dobj}e
     *   Tasche").  A capital initial ("{Der dobj}") capitalizes the result.
     *
     *   {du}, {dich}, {dir} and {dein} refer to the actor: "du" for the
     *   player character in the second person, the actor's name or "er" for
     *   others.  Verbs are parameters too; see langRewriteParam().
     *
     *   Note that we specify two additional elements for each table entry
     *   beyond the standard language-independent complement:
     *
     *   info[4] = reflexive property - this is the property to invoke
     *   when the parameter is used reflexively (in other words, its
     *   target object is the same as the most recent target object used
     *   in the nominative case): "Du kannst dich nicht nehmen."  If this
     *   is nil, the parameter has no reflexive form.
     *
     *   info[5] = true if this is a nominative usage, nil if not.  We use
     *   this to determine which target objects are used in the nominative
     *   case, so that we can remember those objects for subsequent
     *   reflexive usages.
     */
    paramList_ =
    [
        /* parameters that imply the actor as the target object */
        ['du', &derName, 'actor', nil, true],
        ['du/er', &derName, 'actor', nil, true],
        ['du/sie', &derName, 'actor', nil, true],
        ['dich', &denName, 'actor', &sichAkk, nil],
        ['dir', &demName, 'actor', &sichDat, nil],
        ['dein', &seinStem, 'actor', nil, nil],

        /* names with the definite article */
        ['der', &derName, nil, nil, true],
        ['den', &denName, nil, &sichAkk, nil],
        ['dem', &demName, nil, &sichDat, nil],
        ['des', &desName, nil, nil, nil],

        /* names with the indefinite article */
        ['ein', &einName, nil, nil, true],
        ['einen', &einenName, nil, &sichAkk, nil],
        ['einem', &einemName, nil, &sichDat, nil],
        ['eines', &einesName, nil, nil, nil],

        /* names with the negative article */
        ['kein', &keinName, nil, nil, true],
        ['keinen', &keinenName, nil, nil, nil],
        ['keinem', &keinemName, nil, nil, nil],
        ['keines', &keinesName, nil, nil, nil],

        /* personal pronouns */
        ['er', &erName, nil, nil, true],
        ['ihn', &ihnName, nil, &sichAkk, nil],
        ['ihm', &ihmName, nil, &sichDat, nil],

        /* the stem of the possessive determiner ("sein", "ihr") */
        ['sein', &seinStem, nil, nil, nil],

        /* the reflexive pronoun, accusative ("sich", "dich") */
        ['sich', &sichAkk, nil, nil, nil],

        /* prepositional phrases with common prepositions */
        ['in_dem', &inDemName, nil, nil, nil],
        ['in_den', &inDenName, nil, nil, nil],
        ['auf_dem', &aufDemName, nil, nil, nil],
        ['auf_den', &aufDenName, nil, nil, nil],
        ['unter_dem', &unterDemName, nil, nil, nil],
        ['unter_den', &unterDenName, nil, nil, nil],
        ['hinter_dem', &hinterDemName, nil, nil, nil],
        ['hinter_den', &hinterDenName, nil, nil, nil],
        ['an_dem', &anDemName, nil, nil, nil],
        ['an_den', &anDenName, nil, nil, nil],
        ['von_dem', &vonDemName, nil, nil, nil],
        ['zu_dem', &zuDemName, nil, nil, nil],
        ['aus_dem', &ausDemName, nil, nil, nil],
        ['bei_dem', &beiDemName, nil, nil, nil],

        /* default prepositional phrases for being in/out of/into something */
        ['im', &actorInName, nil, nil, nil],
        ['aus', &actorOutOfName, nil, nil, nil],
        ['ins', &actorIntoName, nil, nil, nil],

        /*
         *   The generic verb parameter.  langRewriteParam() rewrites verb
         *   parameters ({kannst/kann/können dobj}, {ist}) to this one.
         */
        ['verb', &verbFormMessageBuilder_, nil, nil, true],

        /*
         *   The special invisible subject marker - this can be used to
         *   mark the subject in sentences that vary from the usual order,
         *   for the reflexive handling.  It produces no output.
         */
        ['subj', &dummyName, nil, nil, true]
    ]

    /*
     *   Add a hook to the generateMessage method, which we use to
     *   pre-process the source string before expanding the substitution
     *   parameters.
     */
    generateMessage(orig) { return inherited(processOrig(orig)); }

    /*
     *   Pre-process a source string containing substitution parameters,
     *   before generating the expanded message from it.
     *
     *   We use this hook to implement the special tense-switching syntax
     *   {<present>|<past>}.  Although it superficially looks like an
     *   ordinary substitution parameter, we actually can't use the normal
     *   parameter substitution framework for that, because we want to
     *   allow the <present> and <past> substrings themselves to contain
     *   substitution parameters, and the normal framework doesn't allow
     *   for recursive substitution.
     *
     *   We simply replace every sequence of the form {<present>|<past>}
     *   with either <present> or <past>, depending on the current
     *   narrative tense.  We then substitute braces for square brackets in
     *   the resulting string.  This allows treating every bracketed tag
     *   inside the tense-switching sequence as a regular substitution
     *   parameter.
     *
     *   For example, the sequence "{take[s]|took}" appearing in the
     *   message string would be replaced with "take{s}" if the current
     *   narrative tense is present, and would be replaced with "took" if
     *   the current narrative tense is past.  The string "take{s}", if
     *   selected, would in turn be expanded to either "take" or "takes",
     *   depending on the grammatical person of the subject, as per the
     *   regular substitution mechanism.
     */
    processOrig(str)
    {
        local idx = 1;
        local len;
        local match;
        local replStr;

        /*
         *   Keep searching the string until we run out of character
         *   sequences with a special meaning (specifically, we look for
         *   substrings enclosed in braces, and stuttered opening braces).
         */
        for (;;)
        {
            /*
             *   Find the next special sequence.
             */
            match = rexSearch(patSpecial, str, idx);

            /*
             *   If there are no more special sequence, we're done
             *   pre-processing the string.
             */
            if (match == nil) break;

            /*
             *   Remember the starting index and length of the special
             *   sequence.
             */
            idx = match[1];
            len = match[2];

            /*
             *   Check if this special sequence matches our tense-switching
             *   syntax.
             */
            if (rexMatch(patTenseSwitching, str, idx) == nil)
            {
                /*
                 *   It doesn't, so forget about it and continue searching
                 *   from the end of this special sequence.
                 */
                idx += len;
                continue;
            }

            /*
             *   Extract either the first or the second embedded string,
             *   depending on the current narrative tense.
             */
            match = rexGroup(tSel(1, 2));
            replStr = match[3];

            /*
             *   Convert all square brackets to braces in the extracted
             *   string.
             */
            replStr = replStr.findReplace('[', '{', ReplaceAll);
            replStr = replStr.findReplace(']', '}', ReplaceAll);

            /*
             *   In the original string, replace the tense-switching
             *   sequence with the extracted string.
             */
            str = str.substr(1, idx - 1) + replStr + str.substr(idx + len);

            /*
             *   Move the index at the end of the substituted string.
             */
            idx += match[2];
        }

        /*
         *   We're done - return the result.
         */
        return str;
    }

    /*
     *   Pre-compiled regular expression pattern matching any sequence with
     *   a special meaning in a message string.
     *
     *   We match either a stuttered opening brace, or a single opening
     *   brace followed by any sequence of characters that doesn't contain
     *   a closing brace followed by a closing brace.
     */
    patSpecial = static new RexPattern
        ('<lbrace><lbrace>|<lbrace>(?!<lbrace>)((?:<^rbrace>)*)<rbrace>')

    /*
     *   Pre-compiled regular expression pattern matching our special
     *   tense-switching syntax.
     *
     *   We match a single opening brace, followed by any sequence of
     *   characters that doesn't contain a closing brace or a vertical bar,
     *   followed by a vertical bar, followed by any sequence of characters
     *   that doesn't contain a closing brace or a vertical bar, followed
     *   by a closing brace.
     */
    patTenseSwitching = static new RexPattern
    (
        '<lbrace>(?!<lbrace>)((?:<^rbrace|vbar>)*)<vbar>'
                          + '((?:<^rbrace|vbar>)*)<rbrace>'
    )

    /*
     *   The most recent target object used in the nominative case.  We
     *   note this so that we can supply reflexive mappings when the same
     *   object is re-used in the objective case.  This allows us to map
     *   things like "you can't take you" to the better-sounding "you
     *   can't take yourself".
     */
    lastSubject_ = nil

    /* the parameter name of the last subject ('dobj', 'actor', etc) */
    lastSubjectName_ = nil

    /*
     *   Get the target object property mapping.  If the target object is
     *   the same as the most recent subject object (i.e., the last object
     *   used in the nominative case), and this parameter has a reflexive
     *   form property, we'll return the reflexive form property.
     *   Otherwise, we'll return the standard property mapping.
     *
     *   Also, if there was an exclamation mark at the end of any word in
     *   the tag, we'll return a property returning a fixed-tense form of
     *   the property for the tag.
     */
    getTargetProp(targetObj, paramObj, info)
    {
        local ret;

        /*
         *   If this target object matches the last subject, and we have a
         *   reflexive rendering, return the property for the reflexive
         *   rendering.
         *
         *   Only use the reflexive rendering if the parameter name is
         *   different - if the parameter name is the same, then presumably
         *   the message will have been written with a reflexive pronoun or
         *   not, exactly as the author wants it.  When the author knows
         *   going in that these two objects are structurally the same,
         *   they want the exact usage they wrote.
         */
        if (targetObj == lastSubject_
            && paramObj != lastSubjectName_
            && info[4] != nil)
        {
            /* use the reflexive rendering */
            ret = info[4];
        }
        else
        {
            /* no special handling; inherit the default handling */
            ret = inherited(targetObj, paramObj, info);
        }

        /* if this is a nominative usage, note it as the last subject */
        if (info[5])
        {
            lastSubject_ = targetObj;
            lastSubjectName_ = paramObj;
        }

        /*
         *   If there was an exclamation mark at the end of any word in the
         *   parameter string (which we remember via the fixedTenseProp_
         *   property), store the original target property in
         *   fixedTenseProp_ and use &propWithPresentMessageBuilder_ as the
         *   target property instead.  propWithPresentMessageBuilder_ acts
         *   as a wrapper for the original target property, which it
         *   invokes after temporarily switching to the present tense.
         */
        if (fixedTenseProp_)
        {
            fixedTenseProp_ = ret;
            ret = &propWithPresentMessageBuilder_;
        }

        /* return the result */
        return ret;
    }

    /* end-of-sentence match pattern */
    patEndOfSentence = static new RexPattern('[.;:!?]<^alphanum>')

    /*
     *   Process result text.
     */
    processResult(txt)
    {
        /*
         *   If the text contains any sentence-ending punctuation, reset
         *   our internal memory of the subject of the sentence.  We
         *   consider the sentence to end with a period, semicolon, colon,
         *   question mark, or exclamation point followed by anything
         *   other than an alpha-numeric.  (We require the secondary
         *   character so that we don't confuse things like "3:00" or
         *   "7.5" to contain sentence-ending punctuation.)
         */
        if (rexSearch(patEndOfSentence, txt) != nil)
        {
            /*
             *   we have a sentence ending in this run of text, so any
             *   saved subject object will no longer apply after this text
             *   - forget our subject object
             */
            lastSubject_ = nil;
            lastSubjectName_ = nil;
        }

        /* return the inherited processing */
        return inherited(txt);
    }

    /* some pre-compiled search patterns we use a lot */
    patParamWithExclam = static new RexPattern('.*(!)(?:<space>.*|/.*|$)')

    /*
     *   Rewrite a parameter string for a language-specific syntax
     *   extension.
     *
     *   We use this to check for an exclamation mark at the end of any
     *   word in the parameter string (triggering the fixed-tense handling),
     *   and to recognize verb parameters.  A verb parameter agrees with its
     *   target object, which is the object named after it or, without one,
     *   the target of the previous parameter:
     *
     *   {kannst/kann/können dobj} - the forms for the second person
     *   singular, the third person singular, the plural, and optionally
     *   the first person singular and the second person plural, separated
     *   by slashes.
     *
     *   {ist dobj} - the third person singular of one of the verbs in
     *   verbTable, which lists the forms of common verbs.
     *
     *   We rewrite a verb parameter as "verb obj", and remember its forms
     *   in verbForms_ for Thing.verbFormMessageBuilder_.
     */
    langRewriteParam(paramStr)
    {
        /*
         *   Check for an exclamation mark at the end of any word in the
         *   parameter string, and remember the result of the test.
         */
        local exclam = rexMatch(patParamWithExclam, paramStr);
        fixedTenseProp_ = exclam;

        /* remove the exclamation mark, if any */
        if (exclam)
        {
            local exclamInd = rexGroup(1)[1];
            paramStr = paramStr.substr(1, exclamInd - 1)
                       + paramStr.substr(exclamInd + 1);
        }

        /* split off the target object name, if any */
        local parts = paramStr.split(' ', 2);
        local id = parts[1];
        local rest = (parts.length() > 1 ? ' ' + parts[2] : '');

        /* if the identifier is an ordinary parameter, keep it */
        if (paramTable_[id] != nil)
            return paramStr;

        /* check for a verb from the table, or a list of verb forms */
        local forms = verbTable[id];
        if (forms == nil && id.find('/') != nil)
            forms = id.split('/');

        /* if it's a verb, rewrite it as the generic verb parameter */
        if (forms != nil)
        {
            verbForms_ = forms;
            return 'verb' + rest;
        }

        /* return our (possibly modified) result */
        return paramStr;
    }

    /*
     *   The forms of the verb in the last verb parameter, for internal use
     *   by Thing.verbFormMessageBuilder_.
     */
    verbForms_ = nil

    /*
     *   Common verbs for verb parameters, keyed by the third person
     *   singular: the second person singular, third person singular,
     *   plural, first person singular and second person plural.  Messages
     *   can use any of these as {ist}, {kann dobj} and so on; other verbs
     *   are written with their forms, as {nimmst/nimmt/nehmen}.
     */
    verbTable = static new LookupTable(64, 64)

    /* fill in the verb table */
    initVerbTable()
    {
        foreach (local v in [
            ['bist', 'ist', 'sind', 'bin', 'seid'],
            ['hast', 'hat', 'haben', 'habe', 'habt'],
            ['wirst', 'wird', 'werden', 'werde', 'werdet'],
            ['kannst', 'kann', 'können', 'kann', 'könnt'],
            ['musst', 'muss', 'müssen', 'muss', 'müsst'],
            ['willst', 'will', 'wollen', 'will', 'wollt'],
            ['darfst', 'darf', 'dürfen', 'darf', 'dürft'],
            ['sollst', 'soll', 'sollen', 'soll', 'sollt'],
            ['möchtest', 'möchte', 'möchten', 'möchte', 'möchtet'],
            ['weißt', 'weiß', 'wissen', 'weiß', 'wisst'],
            ['tust', 'tut', 'tun', 'tue', 'tut'],
            ['siehst', 'sieht', 'sehen', 'sehe', 'seht'],
            ['nimmst', 'nimmt', 'nehmen', 'nehme', 'nehmt'],
            ['gibst', 'gibt', 'geben', 'gebe', 'gebt'],
            ['gehst', 'geht', 'gehen', 'gehe', 'geht'],
            ['kommst', 'kommt', 'kommen', 'komme', 'kommt'],
            ['lässt', 'lässt', 'lassen', 'lasse', 'lasst'],
            ['trägst', 'trägt', 'tragen', 'trage', 'tragt'],
            ['hältst', 'hält', 'halten', 'halte', 'haltet'],
            ['enthältst', 'enthält', 'enthalten', 'enthalte', 'enthaltet'],
            ['passt', 'passt', 'passen', 'passe', 'passt'],
            ['liegst', 'liegt', 'liegen', 'liege', 'liegt'],
            ['stehst', 'steht', 'stehen', 'stehe', 'steht'],
            ['sitzt', 'sitzt', 'sitzen', 'sitze', 'sitzt'],
            ['scheinst', 'scheint', 'scheinen', 'scheine', 'scheint'],
            ['brauchst', 'braucht', 'brauchen', 'brauche', 'braucht'],
            ['bemerkst', 'bemerkt', 'bemerken', 'bemerke', 'bemerkt'],
            ['findest', 'findet', 'finden', 'finde', 'findet'],
            ['öffnest', 'öffnet', 'öffnen', 'öffne', 'öffnet'],
            ['schließt', 'schließt', 'schließen', 'schließe', 'schließt'],
            ['legst', 'legt', 'legen', 'lege', 'legt'],
            ['stellst', 'stellt', 'stellen', 'stelle', 'stellt'],
            ['steckst', 'steckt', 'stecken', 'stecke', 'steckt'],
            ['hebst', 'hebt', 'heben', 'hebe', 'hebt'],
            ['fällst', 'fällt', 'fallen', 'falle', 'fallt'],
            ['gehörst', 'gehört', 'gehören', 'gehöre', 'gehört'],
            ['reagierst', 'reagiert', 'reagieren', 'reagiere', 'reagiert'],
            ['antwortest', 'antwortet', 'antworten', 'antworte', 'antwortet']
            ])
        {
            verbTable[v[2]] = v;
        }
    }

    /*
     *   This property is used to temporarily store either a boolean value
     *   indicating whether the last encountered parameter string had an
     *   exclamation mark at the end of any word, or a property to be
     *   invoked by Thing.propWithPresentMessageBuilder_.  This field is
     *   for internal use only; authors shouldn't have any reason to access
     *   it directly.
     */
    fixedTenseProp_ = nil
;


/* ------------------------------------------------------------------------ */
/*
 *   Temporarily override the current narrative tense and invoke a callback
 *   function.
 */
withTense(usePastTense, callback)
{
    /*
     *   Remember the old value of the usePastTense flag.
     */
    local oldUsePastTense = gameMain.usePastTense;
    /*
     *   Set the new value.
     */
    gameMain.usePastTense = usePastTense;
    /*
     *   Invoke the callback (remembering the return value) and restore the
     *   usePastTense flag on our way out.
     */
    local ret;
    try { ret = callback(); }
    finally { gameMain.usePastTense = oldUsePastTense; }
    /*
     *   Return the result.
     */
    return ret;
}


/* ------------------------------------------------------------------------ */
/*
 *   Functions for spelling out numbers.  These functions take a numeric
 *   value as input, and return a string with the number spelled out as
 *   words in English.  For example, given the number 52, we'd return a
 *   string like 'fifty-two'.
 *
 *   These functions obviously have language-specific implementations.
 *   Note also that even their interfaces might vary by language.  Some
 *   languages might need additional information in the interface; for
 *   example, some languages might need to know the grammatical context
 *   (such as part of speech, case, or gender) of the result.
 *
 *   Note that some of the spellIntXxx flags might not be meaningful in all
 *   languages, because most of the flags are by their very nature
 *   associated with language-specific idioms.  Translations are free to
 *   ignore flags that indicate variations with no local equivalent, and to
 *   add their own language-specific flags as needed.
 */

/*
 *   Spell out an integer number in words.  Returns a string with the
 *   spelled-out number.
 *
 *   Note that this simple version of the function uses the default
 *   options.  If you want to specify non-default options with the
 *   SpellIntXxx flags, you can call spellIntExt().
 */
/*
 *   Helpers for spelling out German numbers.  Numbers below a million are
 *   written as one word: "dreihundertfünfundzwanzig".  A final 1 is
 *   "eins" ("hunderteins"), but "ein" inside a word ("einundzwanzig",
 *   "einhundert", "eintausend").
 */
deNumbers: object
    units = ['ein', 'zwei', 'drei', 'vier', 'fünf', 'sechs', 'sieben',
             'acht', 'neun']
    teens = ['zehn', 'elf', 'zwölf', 'dreizehn', 'vierzehn', 'fünfzehn',
             'sechzehn', 'siebzehn', 'achtzehn', 'neunzehn']
    tens = ['zwanzig', 'dreißig', 'vierzig', 'fünfzig', 'sechzig',
            'siebzig', 'achtzig', 'neunzig']

    /*
     *   Spell a number from 0 to 99; 0 gives an empty string.  'final' is
     *   true if the number ends the word, so that 1 is "eins".
     */
    below100(n, final)
    {
        if (n == 0)
            return '';
        if (n == 1)
            return final ? 'eins' : 'ein';
        if (n < 10)
            return units[n];
        if (n < 20)
            return teens[n - 9];
        if (n % 10 == 0)
            return tens[n / 10 - 1];
        return units[n % 10] + 'und' + tens[n / 10 - 1];
    }

    /* spell a number from 0 to 999, as for below100() */
    below1000(n, final)
    {
        local s = '';
        if (n >= 100)
            s = units[n / 100] + 'hundert';
        return s + below100(n % 100, final);
    }
;

spellInt(val)
{
    return spellIntExt(val, 0);
}

/*
 *   Spell out an integer number in words, but only if it's below the given
 *   threshold.  It's often awkward in prose to spell out large numbers,
 *   but exactly what constitutes a large number depends on context, so
 *   this routine lets the caller specify the threshold.
 *   
 *   If the absolute value of val is less than (not equal to) the threshold
 *   value, we'll return a string with the number spelled out.  If the
 *   absolute value is greater than or equal to the threshold value, we'll
 *   return a string representing the number in decimal digits.  
 */
spellIntBelow(val, threshold)
{
    return spellIntBelowExt(val, threshold, 0, 0);
}

/*
 *   Spell out an integer number in words if it's below a threshold, using
 *   the spellIntXxx flags given in spellFlags to control the spelled-out
 *   format, and using the DigitFormatXxx flags in digitFlags to control
 *   the digit format.  
 */
spellIntBelowExt(val, threshold, spellFlags, digitFlags)
{
    local absval;

    /* compute the absolute value */
    absval = (val < 0 ? -val : val);

    /* check the value to see whether to spell it or write it as digits */
    if (absval < threshold)
    {
        /* it's below the threshold - spell it out in words */
        return spellIntExt(val, spellFlags);
    }
    else
    {
        /* it's not below the threshold - write it as digits */
        return intToDecimal(val, digitFlags);
    }
}

/*
 *   Format a number as a string of decimal digits.  The DigitFormatXxx
 *   flags specify how the number is to be formatted.`
 */
intToDecimal(val, flags)
{
    local str;
    local sep;

    /* perform the basic conversion */
    str = toString(val);

    /* add group separators as needed */
    if ((flags & DigitFormatGroupComma) != 0)
    {
        /* explicitly use a comma as a separator */
        sep = ',';
    }
    else if ((flags & DigitFormatGroupPeriod) != 0)
    {
        /* explicitly use a period as a separator */
        sep = '.';
    }
    else if ((flags & DigitFormatGroupSep) != 0)
    {
        /* use the current languageGlobals separator */
        sep = languageGlobals.digitGroupSeparator;
    }
    else
    {
        /* no separator */
        sep = nil;
    }

    /* if there's a separator, add it in */
    if (sep != nil)
    {
        local i;
        local len;

        /*
         *   Insert the separator before each group of three digits.
         *   Start at the right end of the string and work left: peel off
         *   the last three digits and insert a comma.  Then, move back
         *   four characters through the string - another three-digit
         *   group, plus the comma we inserted - and repeat.  Keep going
         *   until the amount we'd want to peel off the end is as long or
         *   longer than the entire remaining string.
         */
        for (i = 3, len = str.length() ; len > i ; i += 4)
        {
            /* insert this comma */
            str = str.substr(1, len - i) + sep + str.substr(len - i + 1);

            /* note the new length */
            len = str.length();
        }
    }

    /* return the result */
    return str;
}

/*
 *   Spell out an integer number - "extended" interface with flags.  The
 *   "flags" argument is a (bitwise-OR'd) combination of SpellIntXxx
 *   values, specifying the desired format of the result.
 */
spellIntExt(val, flags)
{
    local str = '';
    local parts = [];

    /* zero is a special case */
    if (val == 0)
        return 'null';

    /* if the number is negative, start with "minus" */
    if (val < 0)
    {
        str = 'minus ';
        val = -val;
    }

    /*
     *   Years and the like: "neunzehnhundertvierundachtzig", if the
     *   caller wants the "teen hundreds" form.
     */
    if ((flags & SpellIntTeenHundreds) != 0
        && val >= 1100 && val < 10000 && (val / 100) % 10 != 0)
    {
        return str + deNumbers.below100(val / 100, nil) + 'hundert'
            + deNumbers.below100(val % 100, true);
    }

    /* the billions and millions are separate words */
    if (val >= 1000000000)
    {
        local n = val / 1000000000;
        parts += (n == 1 ? 'eine Milliarde'
                  : deNumbers.below1000(n, true) + ' Milliarden');
        val %= 1000000000;
    }
    if (val >= 1000000)
    {
        local n = val / 1000000;
        parts += (n == 1 ? 'eine Million'
                  : deNumbers.below1000(n, true) + ' Millionen');
        val %= 1000000;
    }

    /* everything below a million is written as one word */
    if (val != 0)
    {
        local w = '';
        if (val >= 1000)
            w = deNumbers.below1000(val / 1000, nil) + 'tausend';
        parts += w + deNumbers.below1000(val % 1000, true);
    }

    /* combine the parts */
    return str + parts.join(' ');
}

/*
 *   Return a string giving the numeric ordinal representation of a number:
 *   1st, 2nd, 3rd, 4th, etc.  
 */
intOrdinal(n)
{
    /* German writes an ordinal as the number with a period: "3." */
    return toString(n) + '.';
}


/*
 *   Return a string giving a fully spelled-out ordinal form of a number:
 *   first, second, third, etc.
 */
spellIntOrdinal(n)
{
    return spellIntOrdinalExt(n, 0);
}

/*
 *   Return a string giving a fully spelled-out ordinal form of a number:
 *   first, second, third, etc.  This form takes the same flag values as
 *   spellIntExt().
 */
spellIntOrdinalExt(n, flags)
{
    local s = spellIntExt(n, flags);
    local r = n % 100;

    /*
     *   From twenty on, and for round hundreds, thousands and so on, the
     *   ordinal ending is "-ste": "zwanzigste", "hundertste".  Below
     *   twenty it's "-te", with a few irregular forms: "erste", "dritte",
     *   "siebte", "achte".
     */
    if (n != 0 && (r == 0 || r >= 20))
        return s + 'ste';
    if (s.endsWith('eins'))
        return s.substr(1, s.length() - 4) + 'erste';
    if (s.endsWith('drei'))
        return s.substr(1, s.length() - 4) + 'dritte';
    if (s.endsWith('sieben'))
        return s.substr(1, s.length() - 6) + 'siebte';
    if (s.endsWith('acht'))
        return s + 'e';
    return s + 'te';
}

/* ------------------------------------------------------------------------ */
/*
 *   Parse a spelled-out number.  This is essentially the reverse of
 *   spellInt() and related functions: we take a string that contains a
 *   spelled-out number and return the integer value.  This uses the
 *   command parser's spelled-out number rules, so we can parse anything
 *   that would be recognized as a number in a command.
 *
 *   If the string contains numerals, we'll treat it as a number in digit
 *   format: for example, if it contains '789', we'll return 789.
 *
 *   If the string doesn't parse as a number, we return nil.
 */
parseInt(str)
{
    try
    {
        /* tokenize the string */
        local toks = cmdTokenizer.tokenize(str);

        /* parse it */
        return parseIntTokens(toks);
    }
    catch (Exception exc)
    {
        /*
         *   on any exception, just return nil to indicate that we couldn't
         *   parse the string as a number
         */
        return nil;
    }
}

/*
 *   Parse a spelled-out number that's given as a token list (as returned
 *   from Tokenizer.tokenize).  If we can successfully parse the token list
 *   as a number, we'll return the integer value.  If not, we'll return
 *   nil.
 */
parseIntTokens(toks)
{
    try
    {
        /*
         *   if the first token contains digits, treat it as a numeric
         *   string value rather than a spelled-out number
         */
        if (toks.length() != 0
            && rexMatch('<digit>+', getTokOrig(toks[1])) != nil)
            return toInteger(getTokOrig(toks[1]));

        /* parse it using the spelledNumber production */
        local lst = spelledNumber.parseTokens(toks, cmdDict);

        /*
         *   if we got a match, return the integer value; if not, it's not
         *   parseable as a number, so return nil
         */
        return (lst.length() != 0 ? lst[1].getval() : nil);
    }
    catch (Exception exc)
    {
        /*
         *   on any exception, just return nil to indicate that it's not
         *   parseable as a number
         */
        return nil;
    }
}


/* ------------------------------------------------------------------------ */
/*
 *   Additional token types for US English.
 */

/* special "apostrophe-s" token */
enum token tokApostropheS;

/* special apostrophe token for plural possessives ("the smiths' house") */
enum token tokPluralApostrophe;

/* special abbreviation-period token */
enum token tokAbbrPeriod;

/* special "#nnn" numeric token */
enum token tokPoundInt;

/*
 *   Command tokenizer for US English.  Other language modules should
 *   provide their own tokenizers to allow for differences in punctuation
 *   and other lexical elements.
 */
cmdTokenizer: Tokenizer
    rules_ = static
    [
        /* skip whitespace */
        ['whitespace', new RexPattern('<Space>+'), nil, &tokCvtSkip, nil],

        /* certain punctuation marks */
        ['punctuation', new RexPattern('[.,;:?!]'), tokPunct, nil, nil],

        /*
         *   We have a special rule for spelled-out numbers: German writes
         *   them as one word ("einundzwanzig", "zweihundertzwölf").  When
         *   a word consists of two or more number parts, we'll pull out
         *   each part as a separate token.
         */
        ['spelled number',
         new RexPattern('<NoCase>(' + numberParts + ')('
                        + numberParts + ')+(?!<AlphaNum>)'),
         tokWord, &tokCvtSpelledNumber, nil],


        /*
         *   Initials.  We'll look for strings of three or two initials,
         *   set off by periods but without spaces.  We'll look for
         *   three-letter initials first ("G.H.W. Billfold"), then
         *   two-letter initials ("X.Y. Zed"), so that we find the longest
         *   sequence that's actually in the dictionary.  Note that we
         *   don't have a separate rule for individual initials, since
         *   we'll pick that up with the regular abbreviated word rule
         *   below.
         *
         *   Some games could conceivably extend this to allow strings of
         *   initials of four letters or longer, but in practice people
         *   tend to elide the periods in longer sets of initials, so that
         *   the initials become an acronym, and thus would fit the
         *   ordinary word token rule.
         */
        ['three initials',
         new RexPattern('<alpha><period><alpha><period><alpha><period>'),
         tokWord, &tokCvtAbbr, &acceptAbbrTok],

        ['two initials',
         new RexPattern('<alpha><period><alpha><period>'),
         tokWord, &tokCvtAbbr, &acceptAbbrTok],

        /*
         *   Abbbreviated word - this is a word that ends in a period,
         *   such as "Mr.".  This rule comes before the ordinary word rule
         *   because we will only consider the period to be part of the
         *   word (and not a separate token) if the entire string
         *   including the period is in the main vocabulary dictionary.
         */
        ['abbreviation',
         new RexPattern('<Alpha|-><AlphaNum|-|squote>*<period>'),
         tokWord, &tokCvtAbbr, &acceptAbbrTok],

        /*
         *   A word ending in an apostrophe-s.  We parse this as two
         *   separate tokens: one for the word and one for the
         *   apostrophe-s.
         */
        ['apostrophe-s word',
         new RexPattern('<Alpha|-|&><AlphaNum|-|&|squote>*<squote>[sS]'),
         tokWord, &tokCvtApostropheS, nil],

        /*
         *   A plural word ending in an apostrophe.  We parse this as two
         *   separate tokens: one for the word and one for the apostrophe. 
         */
        ['plural possessive word',
         new RexPattern('<Alpha|-|&><AlphaNum|-|&|squote>*<squote>'
                        + '(?!<AlphaNum>)'),
         tokWord, &tokCvtPluralApostrophe, nil],

        /*
         *   Words - note that we convert everything to lower-case.  A word
         *   must start with an alphabetic character, a hyphen, or an
         *   ampersand; after the initial character, a word can contain
         *   alphabetics, digits, hyphens, ampersands, and apostrophes.
         */
        ['word',
         new RexPattern('<Alpha|-|&><AlphaNum|-|&|squote>*'),
         tokWord, nil, nil],

        /* an abbreviation word starting with a number */
        ['abbreviation with initial digit',
         new RexPattern('<Digit>(?=<AlphaNum|-|&|squote>*<Alpha|-|&|squote>)'
                        + '<AlphaNum|-|&|squote>*<period>'),
         tokWord, &tokCvtAbbr, &acceptAbbrTok],

        /*
         *   A word can start with a number, as long as there's something
         *   other than numbers in the string - if it's all numbers, we
         *   want to treat it as a numeric token.
         */
        ['word with initial digit',
         new RexPattern('<Digit>(?=<AlphaNum|-|&|squote>*<Alpha|-|&|squote>)'
                        + '<AlphaNum|-|&|squote>*'), tokWord, nil, nil],

        /* strings with ASCII "straight" quotes */
        ['string ascii-quote',
         new RexPattern('<min>([`\'"])(.*)%1(?!<AlphaNum>)'),
         tokString, nil, nil],

        /* some people like to use single quotes like `this' */
        ['string back-quote',
         new RexPattern('<min>`(.*)\'(?!<AlphaNum>)'), tokString, nil, nil],

        /* strings with Latin-1 curly quotes (single and double) */
        ['string curly single-quote',
         new RexPattern('<min>\u2018(.*)\u2019'), tokString, nil, nil],
        ['string curly double-quote',
         new RexPattern('<min>\u201C(.*)\u201D'), tokString, nil, nil],

        /*
         *   unterminated string - if we didn't just match a terminated
         *   string, but we have what looks like the start of a string,
         *   match to the end of the line
         */
        ['string unterminated',
         new RexPattern('([`\'"\u2018\u201C](.*)'), tokString, nil, nil],

        /* integer numbers */
        ['integer', new RexPattern('[0-9]+'), tokInt, nil, nil],

        /* numbers with a '#' preceding */
        ['integer with #',
         new RexPattern('#[0-9]+'), tokPoundInt, nil, nil]
    ]

    /*
     *   Handle an apostrophe-s word.  We'll return this as two separate
     *   tokens: one for the word preceding the apostrophe-s, and one for
     *   the apostrophe-s itself.
     */
    tokCvtApostropheS(txt, typ, toks)
    {
        local w;
        local s;

        /*
         *   pull out the part up to but not including the apostrophe, and
         *   pull out the apostrophe-s part
         */
        w = txt.substr(1, txt.length() - 2);
        s = txt.substr(-2);

        /* add the part before the apostrophe as the main token type */
        toks.append([w, typ, w]);

        /* add the apostrophe-s as a separate special token */
        toks.append([s, tokApostropheS, s]);
    }

    /*
     *   Handle a plural apostrophe word ("the smiths' house").  We'll
     *   return this as two tokens: one for the plural word, and one for
     *   the apostrophe. 
     */
    tokCvtPluralApostrophe(txt, typ, toks)
    {
        local w;
        local s;

        /*
         *   pull out the part up to but not including the apostrophe, and
         *   separately pull out the apostrophe 
         */
        w = txt.substr(1, txt.length() - 1);
        s = txt.substr(-1);

        /* add the part before the apostrophe as the main token type */
        toks.append([w, typ, w]);

        /* add the apostrophe-s as a separate special token */
        toks.append([s, tokPluralApostrophe, s]);
    }

    /*
     *   The parts of spelled-out numbers, as a regular expression
     *   alternation.  Longer words come first, so that "sechzehn" isn't
     *   taken as "sechs" and the rest.
     */
    numberParts = ('zwanzig|dreißig|dreissig|vierzig|fünfzig|'
                   + 'fuenfzig|sechzig|siebzig|achtzig|neunzig|'
                   + 'dreizehn|vierzehn|fünfzehn|fuenfzehn|sechzehn|'
                   + 'siebzehn|achtzehn|neunzehn|zehn|elf|zwölf|'
                   + 'zwoelf|hundert|tausend|eins|ein|zwei|drei|vier|'
                   + 'fünf|fuenf|sechs|sieben|acht|neun|und')

    /*
     *   Handle a spelled-out number written as one word.  We'll return
     *   each of its parts as a separate token: "einundzwanzig" becomes
     *   "eins", "und", "zwanzig".
     */
    tokCvtSpelledNumber(txt, typ, toks)
    {
        local len;

        /* pull off one part at a time */
        while (txt != '' && (len = rexMatch(patNumberPart, txt)) != nil)
        {
            local part = txt.substr(1, len).toLower();

            /* "ein" in a compound is the digit "eins" */
            if (part == 'ein')
                part = 'eins';

            toks.append([part, typ, part]);
            txt = txt.substr(len + 1);
        }
    }
    patNumberPart = static new RexPattern('<NoCase>' + numberParts)

    /*
     *   Check to see if we want to accept an abbreviated token - this is
     *   a token that ends in a period, which we use for abbreviated words
     *   like "Mr." or "Ave."  We'll accept the token only if it appears
     *   as given - including the period - in the dictionary.  Note that
     *   we ignore truncated matches, since the only way we'll accept a
     *   period in a word token is as the last character; there is thus no
     *   way that a token ending in a period could be a truncation of any
     *   longer valid token.
     */
    acceptAbbrTok(txt)
    {
        /* look up the word, filtering out truncated results */
        return cmdDict.isWordDefined(
            txt, {result: (result & StrCompTrunc) == 0});
    }

    /*
     *   Process an abbreviated token.
     *
     *   When we find an abbreviation, we'll enter it with the abbreviated
     *   word minus the trailing period, plus the period as a separate
     *   token.  We'll mark the period as an "abbreviation period" so that
     *   grammar rules will be able to consider treating it as an
     *   abbreviation -- but since it's also a regular period, grammar
     *   rules that treat periods as regular punctuation will also be able
     *   to try to match the result.  This will ensure that we try it both
     *   ways - as abbreviation and as a word with punctuation - and pick
     *   the one that gives us the best result.
     */
    tokCvtAbbr(txt, typ, toks)
    {
        local w;

        /* add the part before the period as the ordinary token */
        w = txt.substr(1, txt.length() - 1);
        toks.append([w, typ, w]);

        /* add the token for the "abbreviation period" */
        toks.append(['.', tokAbbrPeriod, '.']);
    }

    /*
     *   Given a list of token strings, rebuild the original input string.
     *   We can't recover the exact input string, because the tokenization
     *   process throws away whitespace information, but we can at least
     *   come up with something that will display cleanly and produce the
     *   same results when run through the tokenizer.
     */
    buildOrigText(toks)
    {
        local str;

        /* start with an empty string */
        str = '';

        /* concatenate each token in the list */
        for (local i = 1, local len = toks.length() ; i <= len ; ++i)
        {
            /* add the current token to the string */
            str += getTokOrig(toks[i]);

            /*
             *   if this is a word followed by an apostrophe-s token, put
             *   the two back together
             */
            if (i + 1 <= len
                     && getTokType(toks[i]) == tokWord
                     && getTokType(toks[i+1]) is in
                        (tokApostropheS, tokPluralApostrophe))
            {
                /*
                 *   it's a word followed by an apostrophe-s token - these
                 *   are appended together without any intervening spaces
                 */
                str += getTokOrig(toks[i+1]);

                /* skip the extra token we added */
                ++i;
            }

            /*
             *   If another token follows, and the next token isn't a
             *   punctuation mark, and the previous token wasn't an open
             *   paren, add a space before the next token.
             */
            if (i != len
                && rexMatch(patPunct, getTokVal(toks[i+1])) == nil
                && getTokVal(toks[i]) != '(')
                str += ' ';
        }

        /* return the result string */
        return str;
    }

    /* some pre-compiled regular expressions */
    patPunct = static new RexPattern('[.,;:?!)]')
;


/* ------------------------------------------------------------------------ */
/*
 *   Grammar Rules
 */

/*
 *   Command with explicit target actor.  When a command starts with an
 *   actor's name followed by a comma followed by a verb, we take it as
 *   being directed to the actor.
 */
grammar firstCommandPhrase(withActor):
    singleNounOnly->actor_ ',' commandPhrase->cmd_
    : FirstCommandProdWithActor

    /* "execute" the target actor phrase */
    execActorPhrase(issuingActor)
    {
        /* flag that the actor's being addressed in the second person */
        resolvedActor_.commandReferralPerson = SecondPerson;
    }
;

grammar firstCommandPhrase(askTellActorTo):
    ('sag' | 'sage' | 'befiehl' | 'befehle') singleNounOnly->actor_
    ',' commandPhrase->cmd_
    : FirstCommandProdWithActor

    /* "execute" the target actor phrase */
    execActorPhrase(issuingActor)
    {
        /*
         *   Since our phrasing is SAG <ACTOR>, <COMMAND>, the
         *   actor clearly becomes the antecedent for a subsequent
         *   pronoun.  For example, in SAG BOB, LIES SEIN BUCH, the word
         *   SEIN pretty clearly refers back to BOB.
         */
        if (resolvedActor_ != nil)
        {
            /* set the possessive anaphor object to the actor */
            resolvedActor_.setPossAnaphorObj(resolvedActor_);

            /* flag that the actor's being addressed in the third person */
            resolvedActor_.commandReferralPerson = ThirdPerson;

            /*
             *   in subsequent commands carried out by the issuer, the
             *   target actor is now the pronoun antecedent (for example:
             *   after SAG BOB, GEH NACH NORDEN, the command FOLGE IHM means
             *   to follow Bob)
             */
            issuingActor.setPronounObj(resolvedActor_);
        }
    }
;

/*
 *   An actor-targeted command with a bad command phrase.  This is used as
 *   a fallback if we fail to match anything on the first attempt at
 *   parsing the first command on a line.  The point is to at least detect
 *   the target actor phrase, if that much is valid, so that we better
 *   customize error messages for the rest of the command.  
 */
grammar actorBadCommandPhrase(main):
    singleNounOnly->actor_ ',' miscWordList
    | ('sag' | 'sage' | 'befiehl' | 'befehle') singleNounOnly->actor_
      ',' miscWordList
    : FirstCommandProdWithActor

    /* to resolve nouns, we merely resolve the actor */
    resolveNouns(issuingActor, targetActor, results)
    {
        /* resolve the underlying actor phrase */
        return actor_.resolveNouns(getResolver(issuingActor), results);
    }
;


/*
 *   Command-only conjunctions.  These words and groups of words can
 *   separate commands from one another, and can't be used to separate noun
 *   phrases in a noun list.  
 */
grammar commandOnlyConjunction(sentenceEnding):
    '.'
    | '!'
    : BasicProd

    /* these conjunctions end the sentence */
    isEndOfSentence() { return true; }
;

grammar commandOnlyConjunction(nonSentenceEnding):
    'dann'
    | 'und' 'dann'
    | ',' 'dann'
    | ',' 'und' 'dann'
    | ';'
    : BasicProd

    /* these conjunctions do not end a sentence */
    isEndOfSentence() { return nil; }
;


/*
 *   Command-or-noun conjunctions.  These words and groups of words can be
 *   used to separate commands from one another, and can also be used to
 *   separate noun phrases in a noun list.
 */
grammar commandOrNounConjunction(main):
    ','
    | 'und'
    | ',' 'und'
    : BasicProd

    /* these do not end a sentence */
    isEndOfSentence() { return nil; }
;

/*
 *   Noun conjunctions.  These words and groups of words can be used to
 *   separate noun phrases from one another.  Note that these do not need
 *   to be exclusive to noun phrases - these can occur as command
 *   conjunctions as well; this list is separated from
 *   commandOrNounConjunction in case there are conjunctions that can never
 *   be used as command conjunctions, since such conjunctions, which can
 *   appear here, would not appear in commandOrNounConjunctions.  
 */
grammar nounConjunction(main):
    ','
    | 'und'
    | ',' 'und'
    : BasicProd

    /* these conjunctions do not end a sentence */
    isEndOfSentence() { return nil; }
;

/* ------------------------------------------------------------------------ */
/*
 *   Noun list: one or more noun phrases connected with conjunctions.  This
 *   kind of noun list can end in a terminal noun phrase.
 *   
 *   Note that a single noun phrase is a valid noun list, since a list can
 *   simply be a list of one.  The separate production nounMultiList can be
 *   used when multiple noun phrases are required.  
 */

/*
 *   a noun list can consist of a single terminal noun phrase
 */
grammar nounList(terminal): terminalNounPhrase->np_ : NounListProd
    resolveNouns(resolver, results)
    {
        /* resolve the underlying noun phrase */
        return np_.resolveNouns(resolver, results);
    }
;

/*
 *   a noun list can consist of a list of a single complete (non-terminal)
 *   noun phrase
 */
grammar nounList(nonTerminal): completeNounPhrase->np_ : NounListProd
    resolveNouns(resolver, results)
    {
        /* resolve the underlying noun phrase */
        return np_.resolveNouns(resolver, results);
    }
;

/*
 *   a noun list can consist of a list with two or more entries
 */
grammar nounList(list): nounMultiList->lst_ : NounListProd
    resolveNouns(resolver, results)
    {
        /* resolve the underlying list */
        return lst_.resolveNouns(resolver, results);
    }
;

/*
 *   An empty noun list is one with no words at all.  This is matched when
 *   a command requires a noun list but the player doesn't include one;
 *   this construct has "badness" because we only want to match it when we
 *   have no choice.
 */
grammar nounList(empty): [badness 500] : EmptyNounPhraseProd
    responseProd = nounList
;

/* ------------------------------------------------------------------------ */
/*
 *   Noun Multi List: two or more noun phrases connected by conjunctions.
 *   This is almost the same as the basic nounList production, but this
 *   type of production requires at least two noun phrases, whereas the
 *   basic nounList production more generally defines its list as any
 *   number - including one - of noun phrases.
 */

/*
 *   a multi list can consist of a noun multi- list plus a terminal noun
 *   phrase, separated by a conjunction
 */
grammar nounMultiList(multi):
    nounMultiList->lst_ nounConjunction terminalNounPhrase->np_
    : NounListProd
    resolveNouns(resolver, results)
    {
        /* return a list of all of the objects from both underlying lists */
        return np_.resolveNouns(resolver, results)
            + lst_.resolveNouns(resolver, results);
    }
;

/*
 *   a multi list can consist of a non-terminal multi list
 */
grammar nounMultiList(nonterminal): nonTerminalNounMultiList->lst_
    : NounListProd
    resolveNouns(resolver, results)
    {
        /* resolve the underlying list */
        return lst_.resolveNouns(resolver, results);
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   A non-terminal noun multi list is a noun list made up of at least two
 *   non-terminal noun phrases, connected by conjunctions.
 *
 *   This is almost the same as the regular non-terminal noun list
 *   production, but this production requires two or more underlying noun
 *   phrases, whereas the basic non-terminal noun list matches any number
 *   of underlying phrases, including one.
 */

/*
 *   a non-terminal multi-list can consist of a pair of complete noun
 *   phrases separated by a conjunction
 */
grammar nonTerminalNounMultiList(pair):
    completeNounPhrase->np1_ nounConjunction completeNounPhrase->np2_
    : NounListProd
    resolveNouns(resolver, results)
    {
        /* return the combination of the two underlying noun phrases */
        return np1_.resolveNouns(resolver, results)
            + np2_.resolveNouns(resolver, results);
    }
;

/*
 *   a non-terminal multi-list can consist of another non-terminal
 *   multi-list plus a complete noun phrase, connected by a conjunction
 */
grammar nonTerminalNounMultiList(multi):
    nonTerminalNounMultiList->lst_ nounConjunction completeNounPhrase->np_
    : NounListProd
    resolveNouns(resolver, results)
    {
        /* return the combination of the sublist and the noun phrase */
        return lst_.resolveNouns(resolver, results)
            + np_.resolveNouns(resolver, results);
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   "Except" list.  This is a noun list that can contain anything that's
 *   in a regular noun list plus some things that only make sense as
 *   exceptions, such as possessive nouns (e.g., "mine").
 */

grammar exceptList(single): exceptNounPhrase->np_ : ExceptListProd
    resolveNouns(resolver, results)
    {
        return np_.resolveNouns(resolver, results);
    }
;

grammar exceptList(list):
    exceptNounPhrase->np_ nounConjunction exceptList->lst_
    : ExceptListProd
    resolveNouns(resolver, results)
    {
        /* return a list consisting of all of our objects */
        return np_.resolveNouns(resolver, results)
            + lst_.resolveNouns(resolver, results);
    }
;

/*
 *   An "except" noun phrase is a normal "complete" noun phrase or a
 *   possessive noun phrase that doesn't explicitly qualify another phrase
 *   (for example, "all the coins but bob's" - the "bob's" is just a
 *   possessive noun phrase without another noun phrase attached, since it
 *   implicitly qualifies "the coins").
 */
grammar exceptNounPhrase(singleComplete): completeNounPhraseWithoutAll->np_
    : ExceptListProd
    resolveNouns(resolver, results)
    {
        return np_.resolveNouns(resolver, results);
    }
;

grammar exceptNounPhrase(singlePossessive): possessiveNounPhrase->poss_
    : ButPossessiveProd
;


/* ------------------------------------------------------------------------ */
/*
 *   A single noun is sometimes required where, structurally, a list is not
 *   allowed.  Single nouns should not be used to prohibit lists where
 *   there is no structural reason for the prohibition - these should be
 *   used only where it doesn't make sense to use a list structurally.  
 */
grammar singleNoun(normal): singleNounOnly->np_ : LayeredNounPhraseProd
;

/*
 *   An empty single noun is one with no words at all.  This is matched
 *   when a command requires a noun list but the player doesn't include
 *   one; this construct has "badness" because we only want to match it
 *   when we have no choice.
 */
grammar singleNoun(empty): [badness 500] : EmptyNounPhraseProd
    /* use a nil responseProd, so that we get the phrasing from the action */
    responseProd = nil

    /* the fallback responseProd, if we can't get one from the action */
    fallbackResponseProd = singleNoun
;

/*
 *   A user could attempt to use a noun list with more than one entry (a
 *   "multi list") where a single noun is required.  This is not a
 *   grammatical error, so we accept it grammatically; however, for
 *   disambiguation purposes we score it lower than a singleNoun production
 *   with only one noun phrase, and if we try to resolve it, we'll fail
 *   with an error.  
 */
grammar singleNoun(multiple): nounMultiList->np_ : SingleNounWithListProd
;


/*
 *   A *structural* single noun phrase.  This production is for use where a
 *   single noun phrase (not a list of nouns) is required grammatically.
 */
grammar singleNounOnly(main):
    terminalNounPhrase->np_
    | completeNounPhrase->np_
    : SingleNounProd
;

/* ------------------------------------------------------------------------ */
/*
 *   Prepositionally modified single noun phrases.  These can be used in
 *   indirect object responses, so allow for interactions like this:
 *   
 *   >unlock door
 *.  What do you want to unlock it with?
 *   
 *   >with the key
 *   
 *   The entire notion of prepositionally qualified noun phrases in
 *   interactive indirect object responses is specific to English, so this
 *   is implemented in the English module only.  However, the general
 *   notion of specialized responses to interactive indirect object queries
 *   is handled in the language-independent library in some cases, in such
 *   a way that the language-specific library can customize the behavior -
 *   see TIAction.askIobjResponseProd.  
 */
class PrepSingleNounProd: SingleNounProd
    resolveNouns(resolver, results)
    {
        return np_.resolveNouns(resolver, results);
    }

    /* 
     *   If the response starts with a preposition, it's pretty clearly a
     *   response to the special query rather than a new command. 
     */
    isSpecialResponseMatch()
    {
        return (np_ != nil && np_.firstTokenIndex > 1);
    }
;

/*
 *   Same thing for a Topic phrase
 */
class PrepSingleTopicProd: TopicProd
    resolveNouns(resolver, results)
    {
        return np_.resolveNouns(resolver, results);
    }
;

grammar inSingleNoun(main):
     singleNoun->np_ | ('in' | 'ins' | 'im') singleNoun->np_
    : PrepSingleNounProd
;

grammar forSingleNoun(main):
   singleNoun->np_ | ('für' | 'fuer') singleNoun->np_ : PrepSingleNounProd
;

grammar toSingleNoun(main):
   singleNoun->np_ | ('zu' | 'zum' | 'zur' | 'an' | 'ans') singleNoun->np_
   : PrepSingleNounProd
;

grammar throughSingleNoun(main):
   singleNoun->np_ | ('durch' | 'durchs') singleNoun->np_
   : PrepSingleNounProd
;

grammar fromSingleNoun(main):
   singleNoun->np_ | ('von' | 'vom' | 'aus') singleNoun->np_
   : PrepSingleNounProd
;

grammar onSingleNoun(main):
   singleNoun->np_ | ('auf' | 'aufs') singleNoun->np_
    : PrepSingleNounProd
;

grammar withSingleNoun(main):
   singleNoun->np_ | 'mit' singleNoun->np_ : PrepSingleNounProd
;

grammar atSingleNoun(main):
   singleNoun->np_ | ('an' | 'am' | 'ans' | 'auf' | 'aufs' | 'nach')
   singleNoun->np_ : PrepSingleNounProd
;

grammar outOfSingleNoun(main):
   singleNoun->np_ | 'aus' singleNoun->np_ : PrepSingleNounProd
;

grammar aboutTopicPhrase(main):
   topicPhrase->np_ | ('über' | 'ueber' | 'nach' | 'von') topicPhrase->np_
   : PrepSingleTopicProd
;

/* ------------------------------------------------------------------------ */
/*
 *   Complete noun phrase - this is a fully-qualified noun phrase that
 *   cannot be modified with articles, quantifiers, or anything else.  This
 *   is the highest-level individual noun phrase.  
 */

grammar completeNounPhrase(main):
    completeNounPhraseWithAll->np_ | completeNounPhraseWithoutAll->np_
    : LayeredNounPhraseProd
;

/*
 *   Slightly better than a purely miscellaneous word list is a pair of
 *   otherwise valid noun phrases connected by a preposition that's
 *   commonly used in command phrases.  This will match commands where the
 *   user has assumed a command with a prepositional structure that doesn't
 *   exist among the defined commands.  Since we have badness, we'll be
 *   ignored any time there's a valid command syntax with the same
 *   prepositional structure.
 */
grammar completeNounPhrase(miscPrep):
    [badness 100] completeNounPhrase->np1_
        ('mit' | 'in' | 'ins' | 'im' | 'durch' | 'für' | 'fuer' | 'zu'
         | 'zum' | 'zur' | 'auf' | 'an' | 'am' | 'unter' | 'hinter' | 'von'
         | 'vom' | 'aus' | 'nach' | 'über' | 'ueber')
        completeNounPhrase->np2_
    : NounPhraseProd
    resolveNouns(resolver, results)
    {
        /* note that we have an invalid prepositional phrase structure */
        results.noteBadPrep();

        /* resolve the underlying noun phrases, for scoring purposes */
        np1_.resolveNouns(resolver, results);
        np2_.resolveNouns(resolver, results);

        /* return nothing */
        return [];
    }
;


/*
 *   A qualified noun phrase can, all by itself, be a full noun phrase
 */
grammar completeNounPhraseWithoutAll(qualified): qualifiedNounPhrase->np_
    : LayeredNounPhraseProd
;

/*
 *   Pronoun rules.  A pronoun is a complete noun phrase; it does not allow
 *   further qualification.  German pronouns change with the case: "nimm
 *   ihn" (accusative), "gib ihm" (dative).  "sie" can be feminine or
 *   plural, "ihm" masculine or neuter; the parser tries both readings.
 */
grammar completeNounPhraseWithoutAll(it):   'es' : ItProd;
grammar completeNounPhraseWithoutAll(itDat): 'ihm' : ItProd;
grammar completeNounPhraseWithoutAll(them): 'sie' | 'ihnen' : ThemProd;
grammar completeNounPhraseWithoutAll(him):  'ihn' | 'ihm' : HimProd;
grammar completeNounPhraseWithoutAll(her):  'sie' | 'ihr' : HerProd;

/*
 *   Reflexive second-person pronoun, for things like "bob, schau dich an"
 */
grammar completeNounPhraseWithoutAll(yourself):
    'dich' | 'dir' | 'du' | 'euch' | 'dich' 'selbst' | 'dir' 'selbst'
    : YouProd
;

/*
 *   Reflexive third-person pronoun, "sich".  German has a single
 *   reflexive pronoun for all genders and numbers, so we accept any
 *   binding.  We accept this in places such as the indirect object of a
 *   two-object verb.
 */
grammar completeNounPhraseWithoutAll(themselves):
    'sich' | 'sich' 'selbst' : ThemselvesProd

    /* check agreement of our binding */
    checkAgreement(lst)
    {
        /* "sich" can be singular or plural, of any gender */
        return true;
    }
;

/*
 *   First-person pronoun, for referring to the speaker: "bob, schau mich
 *   an", "bob, gib mir den Ball"
 */
grammar completeNounPhraseWithoutAll(me):
    'mich' | 'mir' | 'ich' | 'mich' 'selbst' | 'mir' 'selbst' : MeProd;

/*
 *   "Alles" and "alles außer".
 *
 *   "Alles" is a "complete" noun phrase, because there's nothing else
 *   needed to make it a noun phrase.  We make this a special kind of
 *   complete noun phrase because "alles" is not acceptable as a complete
 *   noun phrase in some contexts where any of the other complete noun
 *   phrases are acceptable.
 *
 *   "Alles außer" is a "terminal" noun phrase - this is a special kind of
 *   complete noun phrase that cannot be followed by another noun phrase
 *   with "und".  "Alles außer" is terminal because we want any "und"s
 *   that follow it to be part of the exception list, so that we interpret
 *   "nimm alles außer a und b" as excluding a and b, not as excluding a
 *   but then including b as a separate list.
 */
grammar completeNounPhraseWithAll(main):
    'alles' | 'alle'
    : EverythingProd
;

grammar terminalNounPhrase(allBut):
    ('alles' | 'alle') ('außer' | 'ausser' | 'bis' 'auf' | 'ohne')
        exceptList->except_
    : EverythingButProd
;

/*
 *   Plural phrase with an exclusion list.  This is a terminal noun phrase
 *   because it ends in an exclusion list.
 */
grammar terminalNounPhrase(pluralExcept):
    (qualifiedPluralNounPhrase->np_ | detPluralNounPhrase->np_)
    ('außer' | 'ausser' | 'bis' 'auf' | 'ohne' | 'aber' 'nicht')
    exceptList->except_
    : ListButProd
;

/*
 *   Qualified singular with an exception ("irgendeine Münze außer der
 *   goldenen")
 */
grammar terminalNounPhrase(anyBut):
    ('irgendein' | 'irgendeine' | 'irgendeinen' | 'irgendeinem'
     | 'irgendeiner' | 'irgendeines') nounPhrase->np_
    ('außer' | 'ausser' | 'bis' 'auf' | 'aber' 'nicht') exceptList->except_
    : IndefiniteNounButProd
;

/* ------------------------------------------------------------------------ */
/*
 *   A qualified noun phrase is a noun phrase with an optional set of
 *   qualifiers: a definite or indefinite article, a quantifier, words such
 *   as 'any' and 'all', possessives, and locational specifiers ("the box
 *   on the table").
 *
 *   Without qualification, a definite article is implicit, so we read
 *   "take box" as equivalent to "take the box."
 *
 *   Grammar rule instantiations in language-specific modules should set
 *   property np_ to the underlying noun phrase match tree.
 */

/*
 *   A qualified noun phrase can be either singular or plural.  The number
 *   is a feature of the overall phrase; the phrase might consist of
 *   subphrases of different numbers (for example, "bob's coins" is plural
 *   even though it contains a singular subphrase, "bob"; and "one of the
 *   coins" is singular, even though its subphrase "coins" is plural).
 */
grammar qualifiedNounPhrase(main):
    qualifiedSingularNounPhrase->np_
    | qualifiedPluralNounPhrase->np_
    : LayeredNounPhraseProd
;

/* ------------------------------------------------------------------------ */
/*
 *   Grammatical case of noun phrases.  German marks the case on the
 *   article, so it often tells which object is which where the word order
 *   doesn't: in "zeig dem Zauberer die Schriftrolle", "dem" can only be
 *   dative, so the wizard is the one being shown something.  Both orders
 *   of the objects are valid German, so the verb rules accept both, and
 *   the parser would otherwise just take the first rule that matches.
 *
 *   The noun phrase rules with an article store it in deArt_ and mark
 *   themselves with deCaseHead.  For each command in a match tree, we
 *   compare the article of each object with the case its slot takes, as
 *   given by the action's verbPhrase, and count the articles that can't
 *   be in that case.  The command ranking prefers the reading with fewer
 *   such mismatches.  A phrase without an article tells us nothing, so it
 *   never counts as a mismatch.
 */
deCaseCheck: object
    /* the cases each singular article can be in (1-4: nom, akk, dat, gen) */
    singularCases = static ['der' -> [1, 3, 4], 'die' -> [1, 2],
                            'das' -> [1, 2], 'den' -> [2], 'dem' -> [3],
                            'des' -> [4], 'ein' -> [1, 2], 'eine' -> [1, 2],
                            'einen' -> [2], 'einem' -> [3],
                            'einer' -> [3, 4], 'eines' -> [4]]

    /* the cases each plural article can be in */
    pluralCases = static ['die' -> [1, 2], 'den' -> [3], 'der' -> [4]]

    /* count the case mismatches in a match tree */
    countMismatches(prod)
    {
        local cnt = 0;

        /* only grammar match objects have subtrees */
        if (dataType(prod) != TypeObject)
            return 0;

        /* if this is a command, check the case of each of its objects */
        if (prod.ofKind(Action)
            && dataType(prod.verbPhrase) == TypeSString)
        {
            local specs = deVerbPhrase.parse(prod.verbPhrase)[5];

            /* the first object is the direct object */
            if (specs.length() >= 1 && prod.propDefined(&dobjMatch))
                cnt += countSlot(prod.dobjMatch, specs[1][2]);

            /* the second is the indirect object or the topic */
            if (specs.length() >= 2)
            {
                if (prod.propDefined(&iobjMatch) && prod.iobjMatch != nil)
                    cnt += countSlot(prod.iobjMatch, specs[2][2]);
                else if (prod.propDefined(&topicMatch))
                    cnt += countSlot(prod.topicMatch, specs[2][2]);
            }
        }

        /* check any further commands in the subtree */
        local info = prod.grammarInfo();
        if (info != nil)
        {
            for (local i = 2 ; i <= info.length() ; ++i)
                cnt += countMismatches(info[i]);
        }

        /* return the total */
        return cnt;
    }

    /* count the commands in a match tree that use a recipient-first rule */
    countRecipientFirst(prod)
    {
        local cnt = 0;
        if (dataType(prod) != TypeObject)
            return 0;
        if (prod.ofKind(Action) && prod.propDefined(&deRecipientFirst)
            && prod.deRecipientFirst)
            ++cnt;
        local info = prod.grammarInfo();
        if (info != nil)
        {
            for (local i = 2 ; i <= info.length() ; ++i)
                cnt += countRecipientFirst(info[i]);
        }
        return cnt;
    }

    /*
     *   Count the mismatches in one object slot's noun phrase, given the
     *   case it takes.  We stop at the first phrase with an article on each
     *   branch, so that the articles of nested phrases ("in der Kiste",
     *   "von dem Tisch") don't count.
     */
    countSlot(prod, kase)
    {
        local cnt = 0;

        /* only grammar match objects have articles */
        if (dataType(prod) != TypeObject)
            return 0;

        /* if this phrase can have an article, check it and stop */
        if (prod.propDefined(&deCaseHead) && prod.deCaseHead)
        {
            local art = prod.deArt_;
            if (dataType(art) == TypeSString)
            {
                local cases = (prod.propDefined(&deArtPlural)
                               && prod.deArtPlural
                               ? pluralCases : singularCases)[art.toLower()];
                if (cases != nil && cases.indexOf(kase) == nil)
                    ++cnt;
            }
            return cnt;
        }

        /* otherwise, check the phrases it's made of */
        local info = prod.grammarInfo();
        if (info != nil)
        {
            for (local i = 2 ; i <= info.length() ; ++i)
                cnt += countSlot(info[i], kase);
        }

        /* return the total */
        return cnt;
    }
;

/* the ranking criterion that prefers readings whose cases fit */
rankByCaseMismatch: CommandRankingByProblem prop_ = &deCaseMismatchCount;

/*
 *   The last resort for two objects without articles: "zeig Bob Ball" and
 *   "gib Bob Ball" match both the rule with the direct object first and
 *   the one with the recipient first, and nothing tells them apart.  The
 *   usual German order for two nouns is the recipient (dative) before the
 *   thing (accusative), so prefer the rules marked deRecipientFirst.
 */
rankByObjectOrder: CommandRankingCriterion
    comparePass2(a, b)
    {
        return a.deRecipientFirstCount - b.deRecipientFirstCount;
    }
;

modify CommandRanking
    /* the number of articles whose case doesn't fit their object slot */
    deCaseMismatchCount = 0

    /* the number of commands that use a recipient-first rule */
    deRecipientFirstCount = 0

    /* count the case mismatches and the recipient-first rules as well */
    calcRanking(resolveArguments)
    {
        inherited(resolveArguments);
        deCaseMismatchCount = deCaseCheck.countMismatches(match);
        deRecipientFirstCount = deCaseCheck.countRecipientFirst(match);
    }

    /*
     *   Consider the case just before the structural weaknesses (such as
     *   truncated words): a reading that resolves the objects better
     *   still wins, but between readings that resolve equally well, the
     *   one whose articles fit their cases is the one the player meant.
     */
    rankingCriteria = static (inherited().insertAt(
        inherited().indexOf(rankByWeakness), rankByCaseMismatch)
                              .append(rankByObjectOrder))
;

/* ------------------------------------------------------------------------ */
/*
 *   Singular qualified noun phrase.
 */

/*
 *   A singular qualified noun phrase with an implicit or explicit definite
 *   article.  If there is no article, a definite article is implied (we
 *   interpret "take box" as though it were "take the box").
 */
grammar qualifiedSingularNounPhrase(definite):
    ('der'->deArt_ | 'die'->deArt_ | 'das'->deArt_ | 'den'->deArt_
     | 'dem'->deArt_ | 'des'->deArt_ | )
    indetSingularNounPhrase->np_
    : DefiniteNounProd

    /* our article tells our case; see deCaseCheck */
    deCaseHead = true
;

/*
 *   A singular qualified noun phrase with an explicit indefinite article.
 */
grammar qualifiedSingularNounPhrase(indefinite):
    ('ein'->deArt_ | 'eine'->deArt_ | 'einen'->deArt_ | 'einem'->deArt_
     | 'einer'->deArt_ | 'eines'->deArt_)
    indetSingularNounPhrase->np_
    : IndefiniteNounProd

    /* our article tells our case; see deCaseCheck */
    deCaseHead = true
;

/*
 *   A singular qualified noun phrase with an explicit arbitrary
 *   determiner.
 */
grammar qualifiedSingularNounPhrase(arbitrary):
    ('irgendein' | 'irgendeine' | 'irgendeinen' | 'irgendeinem'
     | 'irgendeiner' | 'irgendeines' | '1')
    indetSingularNounPhrase->np_
    : ArbitraryNounProd
;

/*
 *   A singular qualified noun phrase with a possessive adjective.
 */
grammar qualifiedSingularNounPhrase(possessive):
    possessiveAdjPhrase->poss_ indetSingularNounPhrase->np_
    : PossessiveNounProd
;

/*
 *   A singular qualified noun phrase that arbitrarily selects from a
 *   plural set.  This is singular, even though the underlying noun phrase
 *   is plural, because we're explicitly selecting one item.
 */
grammar qualifiedSingularNounPhrase(anyPlural):
    ('ein' | 'eine' | 'einen' | 'einem' | 'einer' | 'eines' | 'eins'
     | 'irgendein' | 'irgendeine' | 'irgendeinen' | 'irgendeinem'
     | 'irgendeiner' | 'irgendeines')
    ('von' | ) explicitDetPluralNounPhrase->np_
    : ArbitraryNounProd
;

/*
 *   A singular object specified only by its containment, with a definite
 *   article.
 */
grammar qualifiedSingularNounPhrase(theOneIn):
    ('der'->deArt_ | 'die'->deArt_ | 'das'->deArt_ | 'den'->deArt_
     | 'dem'->deArt_)
    ('in' | 'im' | 'auf' | 'aus' | 'von' | 'vom' | 'unter' | 'hinter'
     | 'an' | 'am' | 'bei' | 'beim')
    completeNounPhraseWithoutAll->cont_
    : VagueContainerDefiniteNounPhraseProd

    /* our article tells our case; see deCaseCheck */
    deCaseHead = true

    /*
     *   our main phrase is simply 'eins' (so disambiguation prompts will
     *   ask which one is meant)
     */
    mainPhraseText = 'eins'
;

/*
 *   A singular object specified only by its containment, with an
 *   indefinite article.
 */
grammar qualifiedSingularNounPhrase(anyOneIn):
    ('etwas' | 'irgendwas' | 'eins' | 'einen' | 'eine')
    ('in' | 'im' | 'auf' | 'aus' | 'von' | 'vom' | 'unter' | 'hinter'
     | 'an' | 'am' | 'bei' | 'beim')
    completeNounPhraseWithoutAll->cont_
    : VagueContainerIndefiniteNounPhraseProd
;

/* ------------------------------------------------------------------------ */
/*
 *   An "indeterminate" singular noun phrase is a noun phrase without any
 *   determiner.  A determiner is a phrase that specifies the phrase's
 *   number and indicates whether or not it refers to a specific object,
 *   and if so fixes which object it refers to; determiners include
 *   articles ("the", "a") and possessives.
 *
 *   Note that an indeterminate phrase is NOT necessarily an indefinite
 *   phrase.  In fact, in most cases, we assume a definite usage when the
 *   determiner is omitted: we take TAKE BOX as meaning TAKE THE BOX.  This
 *   is more or less the natural way an English speaker would interpret
 *   this ill-formed phrasing, but even more than that, it's the
 *   Adventurese convention, taking into account that most players enter
 *   commands telegraphically and are accustomed to noun phrases being
 *   definite by default.
 */

/* an indetermine noun phrase can be a simple noun phrase */
grammar indetSingularNounPhrase(basic):
    nounPhrase->np_
    : LayeredNounPhraseProd
;

/*
 *   An indetermine noun phrase can specify a location for the object(s).
 *   The location must be a singular noun phrase, but can itself be a fully
 *   qualified noun phrase (so it can have possessives, articles, and
 *   locational qualifiers of its own).
 *   
 *   German puts the location after the noun: "die Lampe auf dem Tisch",
 *   "die Münze im Karton".
 */
grammar indetSingularNounPhrase(locational):
    nounPhrase->np_
    ('in' | 'im' | 'auf' | 'aus' | 'von' | 'vom' | 'unter' | 'hinter'
     | 'an' | 'am' | 'bei' | 'beim')
    completeNounPhraseWithoutAll->cont_
    : ContainerNounPhraseProd
;

/* ------------------------------------------------------------------------ */
/*
 *   Plural qualified noun phrase.
 */

/*
 *   A simple unqualified plural phrase with determiner.  Since this form
 *   of plural phrase doesn't have any additional syntax that makes it an
 *   unambiguous plural, we can only accept an actual plural for the
 *   underlying phrase here - we can't accept an adjective phrase.
 */
grammar qualifiedPluralNounPhrase(determiner):
    ('irgendwelche' | ) detPluralOnlyNounPhrase->np_
    : LayeredNounPhraseProd
;

/*
 *   plural phrase qualified with a number and optional "irgendwelche":
 *   "zwei Münzen", "zwei der Münzen", "zwei von den Münzen"
 */
grammar qualifiedPluralNounPhrase(anyNum):
    ('irgendwelche' | ) numberPhrase->quant_ indetPluralNounPhrase->np_
    | ('irgendwelche' | ) numberPhrase->quant_ ('von' | )
      explicitDetPluralNounPhrase->np_
    : QuantifiedPluralProd
;

/* plural phrase qualified with a number and "alle": "alle drei Münzen" */
grammar qualifiedPluralNounPhrase(allNum):
    'alle' numberPhrase->quant_ indetPluralNounPhrase->np_
    | 'alle' numberPhrase->quant_ ('von' | )
      explicitDetPluralNounPhrase->np_
    : ExactQuantifiedPluralProd
;

/* plural phrase qualified with "beide": "beide Münzen", "die beiden Münzen" */
grammar qualifiedPluralNounPhrase(both):
    ('beide' | 'beiden' | 'die' 'beiden') detPluralNounPhrase->np_
    | ('beide' | 'beiden') ('von' | ) explicitDetPluralNounPhrase->np_
    : BothPluralProd
;

/* plural phrase qualified with "alle": "alle Münzen" */
grammar qualifiedPluralNounPhrase(all):
    ('alle' | 'allen') detPluralNounPhrase->np_
    | ('alle' | 'allen') ('von' | ) explicitDetPluralNounPhrase->np_
    : AllPluralProd
;

/* vague plural phrase with location specified */
grammar qualifiedPluralNounPhrase(theOnesIn):
    ('alles' | 'alle')
    ('in' | 'im' | 'auf' | 'aus' | 'von' | 'vom' | 'unter' | 'hinter'
     | 'an' | 'am' | 'bei' | 'beim')
    completeNounPhraseWithoutAll->cont_
    : AllInContainerNounPhraseProd
;

/* ------------------------------------------------------------------------ */
/*
 *   A plural noun phrase with a determiner.  The determiner can be
 *   explicit (such as an article or possessive) or it can implied (the
 *   implied determiner is the definite article, so "take boxes" is
 *   understood as "take the boxes").
 */
grammar detPluralNounPhrase(main):
    indetPluralNounPhrase->np_ | explicitDetPluralNounPhrase->np_
    : LayeredNounPhraseProd
;

/* ------------------------------------------------------------------------ */
/*
 *   A determiner plural phrase with an explicit underlying plural (i.e.,
 *   excluding adjective phrases with no explicitly plural words).
 */
grammar detPluralOnlyNounPhrase(main):
    implicitDetPluralOnlyNounPhrase->np_
    | explicitDetPluralOnlyNounPhrase->np_
    : LayeredNounPhraseProd
;

/*
 *   An implicit determiner plural phrase is an indeterminate plural phrase
 *   without any extra determiner - i.e., the determiner is implicit.
 *   We'll treat this the same way we do a plural explicitly determined
 *   with a definite article, since this is the most natural interpretation
 *   in English.
 *
 *   (This might seem like a pointless extra layer in the grammar, but it's
 *   necessary for the resolution process to have a layer that explicitly
 *   declares the phrase to be determined, even though the determiner is
 *   implied in the structure.  This extra layer is important because it
 *   explicitly calls results.noteMatches(), which is needed for rankings
 *   and the like.)
 */
grammar implicitDetPluralOnlyNounPhrase(main):
    indetPluralOnlyNounPhrase->np_
    : DefinitePluralProd
;

/* ------------------------------------------------------------------------ */
/*
 *   A plural noun phrase with an explicit determiner.
 */

/* a plural noun phrase with a definite article */
grammar explicitDetPluralNounPhrase(definite):
    ('die'->deArt_ | 'den'->deArt_ | 'der'->deArt_)
    indetPluralNounPhrase->np_
    : DefinitePluralProd

    /* our article tells our case; see deCaseCheck */
    deCaseHead = true
    deArtPlural = true
;

/* a plural noun phrase with a definite article and a number */
grammar explicitDetPluralNounPhrase(definiteNumber):
    ('die'->deArt_ | 'den'->deArt_ | 'der'->deArt_)
    numberPhrase->quant_ indetPluralNounPhrase->np_
    : ExactQuantifiedPluralProd

    /* our article tells our case; see deCaseCheck */
    deCaseHead = true
    deArtPlural = true
;

/* a plural noun phrase with a possessive */
grammar explicitDetPluralNounPhrase(possessive):
    possessiveAdjPhrase->poss_ indetPluralNounPhrase->np_
    : PossessivePluralProd
;

/* a plural noun phrase with a possessive and a number */
grammar explicitDetPluralNounPhrase(possessiveNumber):
    possessiveAdjPhrase->poss_ numberPhrase->quant_
    indetPluralNounPhrase->np_
    : ExactQuantifiedPossessivePluralProd
;

/* ------------------------------------------------------------------------ */
/*
 *   A plural noun phrase with an explicit determiner and only an
 *   explicitly plural underlying phrase.
 */
grammar explicitDetPluralOnlyNounPhrase(definite):
    ('die' | 'den' | 'der') indetPluralOnlyNounPhrase->np_
    : AllPluralProd
;

grammar explicitDetPluralOnlyNounPhrase(definiteNumber):
    ('die' | 'den' | 'der') numberPhrase->quant_ indetPluralNounPhrase->np_
    : ExactQuantifiedPluralProd
;

grammar explicitDetPluralOnlyNounPhrase(possessive):
    possessiveAdjPhrase->poss_ indetPluralOnlyNounPhrase->np_
    : PossessivePluralProd
;

grammar explicitDetPluralOnlyNounPhrase(possessiveNumber):
    possessiveAdjPhrase->poss_ numberPhrase->quant_
    indetPluralNounPhrase->np_
    : ExactQuantifiedPossessivePluralProd
;


/* ------------------------------------------------------------------------ */
/*
 *   An indeterminate plural noun phrase.
 *
 *   For the basic indeterminate plural phrase, allow an adjective phrase
 *   anywhere a plural phrase is allowed; this makes possible the
 *   short-hand of omitting a plural word when the plural number is
 *   unambiguous from context.
 */

/* a simple plural noun phrase */
grammar indetPluralNounPhrase(basic):
    pluralPhrase->np_ | adjPhrase->np_
    : LayeredNounPhraseProd
;

/*
 *   A plural noun phrase with a locational qualifier.  Note that even
 *   though the overall phrase is plural (and so the main underlying noun
 *   phrase is plural), the location phrase itself must always be singular.
 */
grammar indetPluralNounPhrase(locational):
    (pluralPhrase->np_ | adjPhrase->np_)
    ('in' | 'im' | 'auf' | 'aus' | 'von' | 'vom' | 'unter' | 'hinter'
     | 'an' | 'am' | 'bei' | 'beim')
    completeNounPhraseWithoutAll->cont_
    : ContainerNounPhraseProd
;

/*
 *   An indetermine plural noun phrase with only explicit plural phrases.
 */
grammar indetPluralOnlyNounPhrase(basic):
    pluralPhrase->np_
    : LayeredNounPhraseProd
;

grammar indetPluralOnlyNounPhrase(locational):
    pluralPhrase->np_
    ('in' | 'im' | 'auf' | 'aus' | 'von' | 'vom' | 'unter' | 'hinter'
     | 'an' | 'am' | 'bei' | 'beim')
    completeNounPhraseWithoutAll->cont_
    : ContainerNounPhraseProd
;

/* ------------------------------------------------------------------------ */
/*
 *   Noun Phrase.  This is the basic noun phrase, which serves as a
 *   building block for complete noun phrases.  This type of noun phrase
 *   can be qualified with articles, quantifiers, and possessives, and can
 *   be used to construct possessives via the addition of "'s" at the end
 *   of the phrase.
 *   
 *   In most cases, custom noun phrase rules should be added to this
 *   production, as long as qualification (with numbers, articles, and
 *   possessives) is allowed.  For a custom noun phrase rule that cannot be
 *   qualified, a completeNounPhrase rule should be added instead.  
 */
grammar nounPhrase(main): compoundNounPhrase->np_
    : LayeredNounPhraseProd
;

/*
 *   Plural phrase.  This is the basic plural phrase, and corresponds to
 *   the basic nounPhrase for plural forms.
 */
grammar pluralPhrase(main): compoundPluralPhrase->np_
    : LayeredNounPhraseProd
;

/* ------------------------------------------------------------------------ */
/*
 *   Compound noun phrase.  This is one or more noun phrases connected with
 *   "von" or a genitive article, as in "Schlüssel von Bob" or "Buch des
 *   Zauberers".  The part after the "von" is another compound noun
 *   phrase.
 *   
 *   Note that this general rule does not allow the noun phrase after the
 *   'of' to be qualified with an article or number, except that we make an
 *   exception to allow a definite article.  Other cases ("a piece of four
 *   papers") do not generally make sense, so we won't attempt to support
 *   them; instead, games can add as special cases new nounPhrase rules for
 *   specific literal sequences where more complex grammar is necessary.  
 */
grammar compoundNounPhrase(simple): simpleNounPhrase->np_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        return np_.getVocabMatchList(resolver, results, extraFlags);
    }
    getAdjustedTokens()
    {
        return np_.getAdjustedTokens();
    }
;

grammar compoundNounPhrase(of):
    simpleNounPhrase->np1_ ('von'->of_ | 'vom'->of_) compoundNounPhrase->np2_
    | simpleNounPhrase->np1_ 'von'->of_ ('dem'->the_ | 'der'->the_ |
        'den'->the_)
      compoundNounPhrase->np2_
    | simpleNounPhrase->np1_ ('des'->the_ | 'der'->the_)
      compoundNounPhrase->np2_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        local lst1;
        local lst2;

        /* resolve the two underlying lists */
        lst1 = np1_.getVocabMatchList(resolver, results, extraFlags);
        lst2 = np2_.getVocabMatchList(resolver, results, extraFlags);

        /*
         *   the result is the intersection of the two lists, since we
         *   want the list of objects with all of the underlying
         *   vocabulary words
         */
        return intersectNounLists(lst1, lst2);
    }
    getAdjustedTokens()
    {
        local ofLst = [];

        /* generate the 'von dem' list from the original words */
        if (of_ != nil)
            ofLst += [of_, &miscWord];
        if (the_ != nil)
            ofLst += [the_, &miscWord];

        /* return the full list */
        return np1_.getAdjustedTokens() + ofLst + np2_.getAdjustedTokens();
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   Compound plural phrase - same as a compound noun phrase, but involving
 *   a plural part before the 'of'.  
 */

/*
 *   just a single plural phrase
 */
grammar compoundPluralPhrase(simple): simplePluralPhrase->np_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        return np_.getVocabMatchList(resolver, results, extraFlags);
    }
    getAdjustedTokens()
    {
        return np_.getAdjustedTokens();
    }
;

/*
 *   <plural-phrase> of <noun-phrase>
 */
grammar compoundPluralPhrase(of):
    simplePluralPhrase->np1_ ('von'->of_ | 'vom'->of_) compoundNounPhrase->np2_
    | simplePluralPhrase->np1_ 'von'->of_ ('dem'->the_ | 'der'->the_ |
        'den'->the_)
      compoundNounPhrase->np2_
    | simplePluralPhrase->np1_ ('des'->the_ | 'der'->the_)
      compoundNounPhrase->np2_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        local lst1;
        local lst2;

        /* resolve the two underlying lists */
        lst1 = np1_.getVocabMatchList(resolver, results, extraFlags);
        lst2 = np2_.getVocabMatchList(resolver, results, extraFlags);

        /*
         *   the result is the intersection of the two lists, since we
         *   want the list of objects with all of the underlying
         *   vocabulary words
         */
        return intersectNounLists(lst1, lst2);
    }
    getAdjustedTokens()
    {
        local ofLst = [];

        /* generate the 'von dem' list from the original words */
        if (of_ != nil)
            ofLst += [of_, &miscWord];
        if (the_ != nil)
            ofLst += [the_, &miscWord];

        /* return the full list */
        return np1_.getAdjustedTokens() + ofLst + np2_.getAdjustedTokens();
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Simple noun phrase.  This is the most basic noun phrase, which is
 *   simply a noun, optionally preceded by one or more adjectives.
 */

/*
 *   just a noun
 */
grammar simpleNounPhrase(noun): nounWord->noun_ : NounPhraseWithVocab
    /* generate a list of my resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        return noun_.getVocabMatchList(resolver, results, extraFlags);
    }
    getAdjustedTokens()
    {
        return noun_.getAdjustedTokens();
    }
;

/*
 *   <adjective> <simple-noun-phrase> (this allows any number of adjectives
 *   to be applied) 
 */
grammar simpleNounPhrase(adjNP): adjWord->adj_ simpleNounPhrase->np_
    : NounPhraseWithVocab

    /* generate a list of my resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        /*
         *   return the list of objects in scope matching our adjective
         *   plus the list from the underlying noun phrase
         */
        return intersectNounLists(
            adj_.getVocabMatchList(resolver, results, extraFlags),
            np_.getVocabMatchList(resolver, results, extraFlags));
    }
    getAdjustedTokens()
    {
        return adj_.getAdjustedTokens() + np_.getAdjustedTokens();
    }
;

/*
 *   A simple noun phrase can also include a number or a quoted string
 *   before or after a noun.  A number can be spelled out or written with
 *   numerals; we consider both forms equivalent in meaning.
 *   
 *   A number in this type of usage is grammatically equivalent to an
 *   adjective - it's not meant to quantify the rest of the noun phrase,
 *   but rather is simply an adjective-like modifier.  For example, an
 *   elevator's control panel might have a set of numbered buttons which we
 *   want to refer to as "button 1," "button 2," and so on.  It is
 *   frequently the case that numeric adjectives are equally at home before
 *   or after their noun: "push 3 button" or "push button 3".  In addition,
 *   we accept a number by itself as a lone adjective, as in "push 3".  
 */

/*
 *   just a numeric/string adjective (for things like "push 3", "push #3",
 *   'push "G"')
 */
grammar simpleNounPhrase(number): literalAdjPhrase->adj_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /*
         *   note that this counts as an adjective-ending phrase, since we
         *   don't have a noun involved
         */
        results.noteAdjEnding();

        /* pass through to the underlying literal adjective phrase */
        local lst = adj_.getVocabMatchList(resolver, results,
                                           extraFlags | EndsWithAdj);

        /* if in global scope, also try a noun interpretation */
        if (resolver.isGlobalScope)
            lst = adj_.addNounMatchList(lst, resolver, results, extraFlags);

        /* return the result */
        return lst;
    }
    getAdjustedTokens()
    {
        /* pass through to the underlying literal adjective phrase */
        return adj_.getAdjustedTokens();
    }
;

/*
 *   <literal-adjective> <noun> (for things like "board 44 bus" or 'push
 *   "G" button')
 */
grammar simpleNounPhrase(numberAndNoun):
    literalAdjPhrase->adj_ nounWord->noun_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        local nounList;
        local adjList;

        /* get the list of objects matching the rest of the noun phrase */
        nounList = noun_.getVocabMatchList(resolver, results, extraFlags);

        /* get the list of objects matching the literal adjective */
        adjList = adj_.getVocabMatchList(resolver, results, extraFlags);

        /* intersect the two lists and return the results */
        return intersectNounLists(nounList, adjList);
    }
    getAdjustedTokens()
    {
        return adj_.getAdjustedTokens() + noun_.getAdjustedTokens();
    }
;

/*
 *   <noun> <literal-adjective> (for things like "press button 3" or 'put
 *   tab "A" in slot "B"')
 */
grammar simpleNounPhrase(nounAndNumber):
    nounWord->noun_ literalAdjPhrase->adj_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        local nounList;
        local adjList;

        /* get the list of objects matching the rest of the noun phrase */
        nounList = noun_.getVocabMatchList(resolver, results, extraFlags);

        /* get the literal adjective matches */
        adjList = adj_.getVocabMatchList(resolver, results, extraFlags);

        /* intersect the two lists and return the results */
        return intersectNounLists(nounList, adjList);
    }
    getAdjustedTokens()
    {
        return noun_.getAdjustedTokens() + adj_.getAdjustedTokens();
    }
;

/*
 *   A simple noun phrase can also end in an adjective, which allows
 *   players to refer to objects using only their unique adjectives rather
 *   than their full names, which is sometimes more convenient: just "take
 *   gold" rather than "take gold key."
 *   
 *   When a particular phrase can be interpreted as either ending in an
 *   adjective or ending in a noun, we will always take the noun-ending
 *   interpretation - in such cases, the adjective-ending interpretation is
 *   probably a weak binding.  For example, "take pizza" almost certainly
 *   refers to the pizza itself when "pizza" and "pizza box" are both
 *   present, but it can also refer just to the box when no pizza is
 *   present.
 *   
 *   Equivalent to a noun phrase ending in an adjective is a noun phrase
 *   ending with an adjective followed by "one," as in "the red one."  
 */
grammar simpleNounPhrase(adj): adjWord->adj_ : NounPhraseWithVocab
    /* generate a list of my resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* note in the results that we end in an adjective */
        results.noteAdjEnding();

        /* generate a list of objects matching the adjective */
        local lst = adj_.getVocabMatchList(
            resolver, results, extraFlags | EndsWithAdj);

        /* if in global scope, also try a noun interpretation */
        if (resolver.isGlobalScope)
            lst = adj_.addNounMatchList(lst, resolver, results, extraFlags);

        /* return the result */
        return lst;
    }
    getAdjustedTokens()
    {
        /* return the adjusted token list for the adjective */
        return adj_.getAdjustedTokens();
    }
;

grammar simpleNounPhrase(adjAndOne): adjective->adj_ 'eins'
    : NounPhraseWithVocab
    /* generate a list of my resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        /*
         *   This isn't exactly an adjective ending, but consider it as
         *   such anyway, since we're not matching 'one' to a vocabulary
         *   word - we're just using it as a grammatical marker that we're
         *   not providing a real noun.  If there's another match for
         *   which 'one' is a noun, that one is definitely preferred to
         *   this one; the adj-ending marking will ensure that we choose
         *   the other one.
         */
        results.noteAdjEnding();

        /* generate a list of objects matching the adjective */
        return getWordMatches(adj_, &adjective, resolver,
                              extraFlags | EndsWithAdj, VocabTruncated);
    }
    getAdjustedTokens()
    {
        return [adj_, &adjective];
    }
;

/*
 *   In the worst case, a simple noun phrase can be constructed from
 *   arbitrary words that don't appear in our dictionary.
 */
grammar simpleNounPhrase(misc):
    [badness 200] miscWordList->lst_ : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* get the match list from the underlying list */
        local lst = lst_.getVocabMatchList(resolver, results, extraFlags);

        /*
         *   If there are no matches, note in the results that we have an
         *   arbitrary word list.  Note that we do this only if there are
         *   no matches, because we might match non-dictionary words to an
         *   object with a wildcard in its vocabulary words, in which case
         *   this is a valid, matching phrase after all.
         */
        if (lst == nil || lst.length() == 0)
            results.noteMiscWordList(lst_.getOrigText());

        /* return the match list */
        return lst;
    }
    getAdjustedTokens()
    {
        return lst_.getAdjustedTokens();
    }
;

/*
 *   If the command has qualifiers but omits everything else, we can have
 *   an empty simple noun phrase.
 */
grammar simpleNounPhrase(empty): [badness 600] : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* we have an empty noun phrase */
        return results.emptyNounPhrase(resolver);
    }
    getAdjustedTokens()
    {
        return [];
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   An AdjPhraseWithVocab is an English-specific subclass of
 *   NounPhraseWithVocab, specifically for noun phrases that contain
 *   entirely adjectives.  
 */
class AdjPhraseWithVocab: NounPhraseWithVocab
    /* the property for the adjective literal - this is usually adj_ */
    adjVocabProp = &adj_

    /* 
     *   Add the vocabulary matches that we'd get if we were treating our
     *   adjective as a noun.  This combines the noun interpretation with a
     *   list of matches we got for the adjective version.  
     */
    addNounMatchList(lst, resolver, results, extraFlags)
    {
        /* get the word matches with a noun interpretation of our adjective */
        local nLst = getWordMatches(
            self.(adjVocabProp), &noun, resolver, extraFlags, VocabTruncated);

        /* combine the lists and return the result */
        return combineWordMatches(lst, nLst);
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   A "literal adjective" phrase is a number or string used as an
 *   adjective.
 */
grammar literalAdjPhrase(number):
    numberPhrase->num_ | poundNumberPhrase->num_
    : AdjPhraseWithVocab

    adj_ = (num_.getStrVal())
    getVocabMatchList(resolver, results, extraFlags)
    {
        local numList;

        /*
         *   get the list of objects matching the numeral form of the
         *   number as an adjective
         */
        numList = getWordMatches(num_.getStrVal(), &adjective,
                                 resolver, extraFlags, VocabTruncated);

        /* add the list of objects matching the special '#' wildcard */
        numList += getWordMatches('#', &adjective, resolver,
                                  extraFlags, VocabTruncated);

        /* return the combined lists */
        return numList;
    }
    getAdjustedTokens()
    {
        return [num_.getStrVal(), &adjective];
    }
;

grammar literalAdjPhrase(string): quotedStringPhrase->str_
    : AdjPhraseWithVocab

    adj_ = (str_.getStringText().toLower())
    getVocabMatchList(resolver, results, extraFlags)
    {
        local strList;
        local wLst;

        /*
         *   get the list of objects matching the string with the quotes
         *   removed
         */
        strList = getWordMatches(str_.getStringText().toLower(),
                                 &literalAdjective,
                                 resolver, extraFlags, VocabTruncated);

        /* add the list of objects matching the literal-adjective wildcard */
        wLst = getWordMatches('\u0001', &literalAdjective, resolver,
                              extraFlags, VocabTruncated);
        strList = combineWordMatches(strList, wLst);

        /* return the combined lists */
        return strList;
    }
    getAdjustedTokens()
    {
        return [str_.getStringText().toLower(), &adjective];
    }
;

/*
 *   In many cases, we might want to write what is semantically a literal
 *   string qualifier without the quotes.  For example, we might want to
 *   refer to an elevator button that's labeled "G" as simply "button G",
 *   without any quotes around the "G".  To accommodate these cases, we
 *   provide the literalAdjective part-of-speech.  We'll match these parts
 *   of speech the same way we'd match them if they were quoted.
 */
grammar literalAdjPhrase(literalAdj): literalAdjective->adj_
    : AdjPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        local lst;

        /* get a list of objects in scope matching our literal adjective */
        lst = getWordMatches(adj_, &literalAdjective, resolver,
                             extraFlags, VocabTruncated);

        /* if the scope is global, also include ordinary adjective matches */
        if (resolver.isGlobalScope)
        {
            /* get the ordinary adjective bindings */
            local aLst = getWordMatches(adj_, &adjective, resolver,
                                        extraFlags, VocabTruncated);

            /* global scope - combine the lists */
            lst = combineWordMatches(lst, aLst);
        }

        /* return the result */
        return lst;
    }
    getAdjustedTokens()
    {
        return [adj_, &literalAdjective];
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   A noun word.  This can be either a simple 'noun' vocabulary word, or
 *   it can be an abbreviated noun with a trailing abbreviation period.
 */
class NounWordProd: NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        local w;
        local nLst;

        /* get our word text */
        w = getNounText();

        /* get the list of matches as nouns */
        nLst = getWordMatches(w, &noun, resolver, extraFlags, VocabTruncated);

        /*
         *   If the resolver indicates that we're in a "global" scope,
         *   *also* include any additional matches as adjectives.
         *
         *   Normally, when we're operating in limited, local scopes, we
         *   use the structure of the phrasing to determine whether to
         *   match a noun or adjective; if we have a match for a given word
         *   as a noun, we'll treat it only as a noun.  This allows us to
         *   take PIZZA to refer to the pizza (for which 'pizza' is defined
         *   as a noun) rather than to the PIZZA BOX (for which 'pizza' is
         *   a mere adjective) when both are in scope.  It's obvious which
         *   the player means in such cases, so we can be smart about
         *   choosing the stronger match.
         *
         *   In cases of global scope, though, it's much harder to guess
         *   about the player's intentions.  When the player types PIZZA,
         *   they might be thinking of the box even though there's a pizza
         *   somewhere else in the game.  Since the two objects might be in
         *   entirely different locations, both out of view, we can't
         *   assume that one or the other is more likely on the basis of
         *   which is closer to the player's senses.  So, it's better to
         *   allow both to match for now, and decide later, based on the
         *   context of the command, which was actually meant.
         */
        if (resolver.isGlobalScope)
        {
            /* get the list of matching adjectives */
            local aLst = getWordMatches(w, &adjective, resolver,
                                        extraFlags, VocabTruncated);

            /* combine it with the noun list */
            nLst = combineWordMatches(nLst, aLst);
        }

        /* return the match list */
        return nLst;
    }
    getAdjustedTokens()
    {
        /* the noun includes the period as part of the literal text */
        return [getNounText(), &noun];
    }

    /* the actual text of the noun to match to the dictionary */
    getNounText() { return noun_; }
;

grammar nounWord(noun): noun->noun_ : NounWordProd
;

grammar nounWord(nounAbbr): noun->noun_ tokAbbrPeriod->period_
    : NounWordProd

    /*
     *   for dictionary matching purposes, include the text of our noun
     *   with the period attached - the period is part of the dictionary
     *   entry for an abbreviated word
     */
    getNounText() { return noun_ + period_; }
;

/* ------------------------------------------------------------------------ */
/*
 *   An adjective word.  This can be either a simple 'adjective' vocabulary
 *   word, or it can be an 'adjApostS' vocabulary word plus a 's token.  
 */
grammar adjWord(adj): adjective->adj_ : AdjPhraseWithVocab
    /* generate a list of resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* return a list of objects in scope matching our adjective */
        return getWordMatches(adj_, &adjective, resolver,
                              extraFlags, VocabTruncated);
    }
    getAdjustedTokens()
    {
        return [adj_, &adjective];
    }
;

grammar adjWord(adjApostS): adjApostS->adj_ tokApostropheS->apost_
    : AdjPhraseWithVocab
    /* generate a list of resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* return a list of objects in scope matching our adjective */
        return getWordMatches(adj_, &adjApostS, resolver,
                              extraFlags, VocabTruncated);
    }
    getAdjustedTokens()
    {
        return [adj_, &adjApostS];
    }
;

grammar adjWord(adjAbbr): adjective->adj_ tokAbbrPeriod->period_
    : AdjPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /*
         *   return the list matching our adjective *with* the period
         *   attached; the period is part of the dictionary entry for an
         *   abbreviated word
         */
        return getWordMatches(adj_ + period_, &adjective, resolver,
                              extraFlags, VocabTruncated);
    }
    getAdjustedTokens()
    {
        /* the adjective includes the period as part of the literal text */
        return [adj_ + period_, &adjective];
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Possessive phrase.  This is a noun phrase expressing ownership of
 *   another object.
 *   
 *   Note that all possessive phrases that can possibly be ambiguous must
 *   define getOrigMainText() to return the "main noun phrase" text, which
 *   means that we must omit any "'s" suffix.  This is needed only when the
 *   phrase can be ambiguous, so pronouns don't need it since they are
 *   inherently unambiguous.
 *
 *   The German possessive determiners ("sein", "ihr", "dein", "mein")
 *   take endings like "ein"; we accept every ending.  "sein" can be
 *   masculine or neuter and "ihr" feminine or plural; the parser tries
 *   both readings.
 */
grammar possessiveAdjPhrase(its):
    'sein' | 'seine' | 'seinen' | 'seinem' | 'seiner' | 'seines'
    : ItsAdjProd
    /* we only agree with a singular ungendered noun */
    checkAnaphorAgreement(lst)
        { return lst.length() == 1 && lst[1].obj_.canMatchIt; }
;
grammar possessiveAdjPhrase(his):
    'sein' | 'seine' | 'seinen' | 'seinem' | 'seiner' | 'seines'
    : HisAdjProd
    /* we only agree with a singular masculine noun */
    checkAnaphorAgreement(lst)
        { return lst.length() == 1 && lst[1].obj_.canMatchHim; }
;
grammar possessiveAdjPhrase(her):
    'ihr' | 'ihre' | 'ihren' | 'ihrem' | 'ihrer' | 'ihres'
    : HerAdjProd
    /* we only agree with a singular feminine noun */
    checkAnaphorAgreement(lst)
        { return lst.length() == 1 && lst[1].obj_.canMatchHer; }
;
grammar possessiveAdjPhrase(their):
    'ihr' | 'ihre' | 'ihren' | 'ihrem' | 'ihrer' | 'ihres'
    : TheirAdjProd
    /* we only agree with a single noun that has plural usage */
    checkAnaphorAgreement(lst)
        { return lst.length() == 1 && lst[1].obj_.isPlural; }
;
grammar possessiveAdjPhrase(your):
    'dein' | 'deine' | 'deinen' | 'deinem' | 'deiner' | 'deines'
    : YourAdjProd
    /* we are non-anaphoric */
    checkAnaphorAgreement(lst) { return nil; }
;
grammar possessiveAdjPhrase(my):
    'mein' | 'meine' | 'meinen' | 'meinem' | 'meiner' | 'meines'
    : MyAdjProd
    /* we are non-anaphoric */
    checkAnaphorAgreement(lst) { return nil; }
;

grammar possessiveAdjPhrase(npApostropheS):
    nounPhrase->np_ tokApostropheS->apost_ : LayeredNounPhraseProd

    /* get the original text without the "'s" suffix */
    getOrigMainText()
    {
        /* return just the basic noun phrase part */
        return np_.getOrigText();
    }
;

grammar possessiveAdjPhrase(ppApostropheS):
    pluralPhrase->np_
       (tokApostropheS->apost_ | tokPluralApostrophe->apost_)
    : LayeredNounPhraseProd

    /* get the original text without the "'s" suffix */
    getOrigMainText()
    {
        /* return just the basic noun phrase part */
        return np_.getOrigText();
    }

    resolveNouns(resolver, results)
    {
        /* note that we have a plural phrase, structurally speaking */
        results.notePlural();

        /* inherit the default handling */
        return inherited(resolver, results);
    }

    /* the possessive phrase is plural */
    isPluralPossessive = true
;

/*
 *   Possessive noun phrases.  These are similar to possessive phrases, but
 *   are stand-alone phrases that can act as nouns rather than as
 *   qualifiers for other noun phrases.  For example, for a first-person
 *   player character, "meins" would be a possessive noun phrase referring
 *   to an object owned by the player character.
 *
 *   The German possessive pronouns are the determiners with the strong
 *   endings ("seiner", "seins", "meins"); we accept the usual forms.
 */
grammar possessiveNounPhrase(its): 'seins' | 'seines' : ItsNounProd;
grammar possessiveNounPhrase(his): 'seiner' | 'seins' | 'seines' : HisNounProd;
grammar possessiveNounPhrase(hers): 'ihrer' | 'ihrs' | 'ihres' : HersNounProd;
grammar possessiveNounPhrase(theirs): 'ihre' | 'ihrs' | 'ihres' :
    TheirsNounProd;
grammar possessiveNounPhrase(yours):
    'deiner' | 'deins' | 'deines' | 'deine' : YoursNounProd;
grammar possessiveNounPhrase(mine):
    'meiner' | 'meins' | 'meines' | 'meine' : MineNounProd;

grammar possessiveNounPhrase(npApostropheS):
    (nounPhrase->np_ tokApostropheS->apost_
     | pluralPhrase->np (tokApostropheS->apost_ | tokPluralApostrophe->apost_))
    : LayeredNounPhraseProd

    /* get the original text without the "'s" suffix */
    getOrigMainText()
    {
        /* return just the basic noun phrase part */
        return np_.getOrigText();
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   Simple plural phrase.  This is the most basic plural phrase, which is
 *   simply a plural noun, optionally preceded by one or more adjectives.
 *   
 *   (English doesn't have any sort of adjective declension in number, so
 *   there's no need to distinguish between plural and singular adjectives;
 *   this equivalent rule in languages with adjective-noun agreement in
 *   number would use plural adjectives here as well as plural nouns.)  
 */
grammar simplePluralPhrase(plural): plural->plural_ : NounPhraseWithVocab
    /* generate a list of my resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        local lst;

        /* get the list of matching plurals */
        lst = getWordMatches(plural_, &plural, resolver,
                             extraFlags, PluralTruncated);

        /* get the list of matching 'noun' definitions */
        local nLst = getWordMatches(plural_, &noun, resolver,
                                    extraFlags, VocabTruncated);

        /* get the combined list */
        local comboLst = combineWordMatches(lst, nLst);

        /*
         *   If we're in global scope, add in the matches for just plain
         *   'noun' properties as well.  This is important because we'll
         *   sometimes want to define a word that's actually a plural
         *   usage (in terms of the real-world English) under the 'noun'
         *   property.  This occurs particularly when a single game-world
         *   object represents a multiplicity of real-world objects.  When
         *   the scope is global, it's hard to anticipate all of the
         *   possible interactions with vocabulary along these lines, so
         *   it's easiest just to include the 'noun' matches.
         */
        if (resolver.isGlobalScope)
        {
            /* keep the combined list */
            lst = comboLst;
        }
        else if (comboLst.length() > lst.length())
        {
            /*
             *   ordinary scope, so don't include the noun matches; but
             *   since we found extra items to add, at least mark the
             *   plural matches as potentially ambiguous
             */
            lst.forEach({x: x.flags_ |= UnclearDisambig});
        }

        /* return the result list */
        return lst;
    }
    getAdjustedTokens()
    {
        return [plural_, &plural];
    }
;

grammar simplePluralPhrase(adj): adjWord->adj_ simplePluralPhrase->np_ :
    NounPhraseWithVocab

    /* resolve my object list */
    getVocabMatchList(resolver, results, extraFlags)
    {
        /*
         *   return the list of objects in scope matching our adjective
         *   plus the list from the underlying noun phrase
         */
        return intersectNounLists(
            adj_.getVocabMatchList(resolver, results, extraFlags),
            np_.getVocabMatchList(resolver, results, extraFlags));
    }
    getAdjustedTokens()
    {
        return adj_.getAdjustedTokens() + np_.getAdjustedTokens();
    }
;

grammar simplePluralPhrase(poundNum):
    poundNumberPhrase->num_ simplePluralPhrase->np_
    : NounPhraseWithVocab

    /* resolve my object list */
    getVocabMatchList(resolver, results, extraFlags)
    {
        local baseList;
        local numList;

        /* get the base list for the rest of the phrase */
        baseList = np_.getVocabMatchList(resolver, results, extraFlags);

        /* get the numeric matches, including numeric wildcards */
        numList = getWordMatches(num_.getStrVal(), &adjective,
                                 resolver, extraFlags, VocabTruncated)
                  + getWordMatches('#', &adjective,
                                   resolver, extraFlags, VocabTruncated);

        /* return the intersection of the lists */
        return intersectNounLists(numList, baseList);
    }
    getAdjustedTokens()
    {
        return [num_.getStrVal(), &adjective] + np_.getAdjustedTokens();
    }
;

/*
 *   A simple plural phrase can end with an adjective and "ones," as in
 *   "the red ones."
 */
grammar simplePluralPhrase(adjAndOnes): adjective->adj_ 'welche'
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* generate a list of objects matching the adjective */
        return getWordMatches(adj_, &adjective, resolver,
                              extraFlags | EndsWithAdj, VocabTruncated);
    }
    getAdjustedTokens()
    {
        return [adj_, &adjective];
    }
;

/*
 *   If the command has qualifiers that require a plural, but omits
 *   everything else, we can have an empty simple noun phrase.
 */
grammar simplePluralPhrase(empty): [badness 600] : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* we have an empty noun phrase */
        return results.emptyNounPhrase(resolver);
    }
    getAdjustedTokens()
    {
        return [];
    }
;

/*
 *   A simple plural phrase can match unknown words as a last resort.
 */
grammar simplePluralPhrase(misc):
    [badness 300] miscWordList->lst_ : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* get the match list from the underlying list */
        local lst = lst_.getVocabMatchList(resolver, results, extraFlags);

        /*
         *   if there are no matches, note in the results that we have an
         *   arbitrary word list that doesn't correspond to any object
         */
        if (lst == nil || lst.length() == 0)
            results.noteMiscWordList(lst_.getOrigText());

        /* return the vocabulary match list */
        return lst;
    }
    getAdjustedTokens()
    {
        return lst_.getAdjustedTokens();
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   An "adjective phrase" is a phrase made entirely of adjectives.
 */
grammar adjPhrase(adj): adjective->adj_ : AdjPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* note the adjective ending */
        results.noteAdjEnding();

        /* return the match list */
        local lst = getWordMatches(adj_, &adjective, resolver,
                                   extraFlags | EndsWithAdj, VocabTruncated);

        /* if in global scope, also try a noun interpretation */
        if (resolver.isGlobalScope)
            lst = addNounMatchList(lst, resolver, results, extraFlags);

        /* return the result */
        return lst;
    }

    getAdjustedTokens()
    {
        return [adj_, &adjective];
    }
;

grammar adjPhrase(adjAdj): adjective->adj_ adjPhrase->ap_
    : NounPhraseWithVocab
    /* generate a list of my resolved objects */
    getVocabMatchList(resolver, results, extraFlags)
    {
        /*
         *   return the list of objects in scope matching our adjective
         *   plus the list from the underlying adjective phrase
         */
        return intersectWordMatches(
            adj_, &adjective, resolver, extraFlags, VocabTruncated,
            ap_.getVocabMatchList(resolver, results, extraFlags));
    }
    getAdjustedTokens()
    {
        return [adj_, &adjective] + ap_.getAdjustedTokens();
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   A "topic" is a special type of noun phrase used in commands like "ask
 *   <actor> about <topic>."  We define a topic as simply an ordinary
 *   single-noun phrase.  We distinguish this in the grammar to allow games
 *   to add special syntax for these.  
 */
grammar topicPhrase(main): singleNoun->np_ : TopicProd
;

/*
 *   Explicitly match a miscellaneous word list as a topic.
 *
 *   This might seem redundant with the ordinary topicPhrase that accepts a
 *   singleNoun, because singleNoun can match a miscellaneous word list.
 *   The difference is that singleNoun only matches a miscWordList with a
 *   "badness" value, whereas we match a miscWordList here without any
 *   badness.  We want to be more tolerant of unrecognized input in topic
 *   phrases than in ordinary noun phrases, because it's in the nature of
 *   topic phrases to go outside of what's implemented directly in the
 *   simulation model.  At a grammatical level, we don't want to treat
 *   topic phrases that we can resolve to the simulation model any
 *   differently than we treat those we can't resolve, so we must add this
 *   rule to eliminate the badness that singleNoun associated with a
 *   miscWordList match.
 *
 *   Note that we do prefer resolvable noun phrase matches to miscWordList
 *   matches, but we handle this preference with the resolver's scoring
 *   mechanism rather than with badness.
 */
grammar topicPhrase(misc): miscWordList->np_ : TopicProd
   resolveNouns(resolver, results)
   {
       /* note in the results that we have an arbitrary word list */
       results.noteMiscWordList(np_.getOrigText());

       /* inherit the default TopicProd behavior */
       return inherited(resolver, results);
   }
;

/* ------------------------------------------------------------------------ */
/*
 *   A "quoted string" phrase is a literal enclosed in single or double
 *   quotes.
 *
 *   Note that this is a separate production from literalPhrase.  This
 *   production can be used when *only* a quoted string is allowed.  The
 *   literalPhrase production allows both quoted and unquoted text.
 */
grammar quotedStringPhrase(main): tokString->str_ : LiteralProd
    /*
     *   get my string, with the quotes trimmed off (so we return simply
     *   the contents of the string)
     */
    getStringText() { return stripQuotesFrom(str_); }
;

/*
 *   Service routine: strip quotes from a *possibly* quoted string.  If the
 *   string starts with a quote, we'll remove the open quote.  If it starts
 *   with a quote and it ends with a corresponding close quote, we'll
 *   remove that as well.  
 */
stripQuotesFrom(str)
{
    local hasOpen;
    local hasClose;

    /* presume we won't find open or close quotes */
    hasOpen = hasClose = nil;

    /*
     *   Check for quotes.  We'll accept regular ASCII "straight" single
     *   or double quotes, as well as Latin-1 curly single or double
     *   quotes.  The curly quotes must be used in their normal
     */
    if (str.startsWith('\'') || str.startsWith('"'))
    {
        /* single or double quote - check for a matching close quote */
        hasOpen = true;
        hasClose = (str.length() > 2 && str.endsWith(str.substr(1, 1)));
    }
    else if (str.startsWith('`'))
    {
        /* single in-slanted quote - check for either type of close */
        hasOpen = true;
        hasClose = (str.length() > 2
                    && (str.endsWith('`') || str.endsWith('\'')));
    }
    else if (str.startsWith('\u201C'))
    {
        /* it's a curly double quote */
        hasOpen = true;
        hasClose = str.endsWith('\u201D');
    }
    else if (str.startsWith('\u2018'))
    {
        /* it's a curly single quote */
        hasOpen = true;
        hasClose = str.endsWith('\u2019');
    }

    /* trim off the quotes */
    if (hasOpen)
    {
        if (hasClose)
            str = str.substr(2, str.length() - 2);
        else
            str = str.substr(2);
    }

    /* return the modified text */
    return str;
}

/* ------------------------------------------------------------------------ */
/*
 *   A "literal" is essentially any phrase.  This can include a quoted
 *   string, a number, or any set of word tokens.
 */
grammar literalPhrase(string): quotedStringPhrase->str_ : LiteralProd
    getLiteralText(results, action, which)
    {
        /* get the text from our underlying quoted string */
        return str_.getStringText();
    }

    getTentativeLiteralText()
    {
        /*
         *   our result will never change, so our tentative text is the
         *   same as our regular literal text
         */
        return str_.getStringText();
    }

    resolveLiteral(results)
    {
        /* flag the literal text */
        results.noteLiteral(str_.getOrigText());
    }
;

grammar literalPhrase(miscList): miscWordList->misc_ : LiteralProd
    getLiteralText(results, action, which)
    {
        /* get my original text */
        local txt = misc_.getOrigText();

        /*
         *   if our underlying miscWordList has only one token, strip
         *   quotes, in case that token is a quoted string token
         */
        if (misc_.getOrigTokenList().length() == 1)
            txt = stripQuotesFrom(txt);

        /* return the text */
        return txt;
    }

    getTentativeLiteralText()
    {
        /* our regular text is permanent, so simply use it now */
        return misc_.getOrigText();
    }

    resolveLiteral(results)
    {
        /*
         *   note the length of our literal phrase - when we have a choice
         *   of interpretations, we prefer to choose shorter literal
         *   phrases, since this means that we'll have more of our tokens
         *   being fully interpreted rather than bunched into an
         *   uninterpreted literal
         */
        results.noteLiteral(misc_.getOrigText());
    }
;

/*
 *   In case we have a verb grammar rule that calls for a literal phrase,
 *   but the player enters a command with nothing in that slot, match an
 *   empty token list as a last resort.  Since this phrasing has a badness,
 *   we won't match it unless we don't have any better structural match.
 */
grammar literalPhrase(empty): [badness 400]: EmptyLiteralPhraseProd
    resolveLiteral(results) { }
;

/* ------------------------------------------------------------------------ */
/*
 *   An miscellaneous word list is a list of one or more words of any kind:
 *   any word, any integer, or any apostrophe-S token will do.  Note that
 *   known and unknown words can be mixed in an unknown word list; we care
 *   only that the list is made up of tokWord, tokInt, tokApostropheS,
 *   and/or abbreviation-period tokens.
 *
 *   Note that this kind of phrase is often used with a 'badness' value.
 *   However, we don't assign any badness here, because a miscellaneous
 *   word list might be perfectly valid in some contexts; instead, any
 *   productions that include a misc word list should specify badness as
 *   desired.
 */
grammar miscWordList(wordOrNumber):
    tokWord->txt_ | tokInt->txt_ | tokApostropheS->txt_
    | tokPluralApostrophe->txt_
    | tokPoundInt->txt_ | tokString->txt_ | tokAbbrPeriod->txt_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* we don't match anything directly with our vocabulary */
        return [];
    }
    getAdjustedTokens()
    {
        /* our token type is the special miscellaneous word type */
        return [txt_, &miscWord];
    }
;

grammar miscWordList(list):
    (tokWord->txt_ | tokInt->txt_ | tokApostropheS->txt_
     | tokPluralApostrophe->txt_ | tokAbbrPeriod->txt_
     | tokPoundInt->txt_ | tokString->txt_) miscWordList->lst_
    : NounPhraseWithVocab
    getVocabMatchList(resolver, results, extraFlags)
    {
        /* we don't match anything directly with our vocabulary */
        return [];
    }
    getAdjustedTokens()
    {
        /* our token type is the special miscellaneous word type */
        return [txt_, &miscWord] + lst_.getAdjustedTokens();
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   A main disambiguation phrase consists of a disambiguation phrase,
 *   optionally terminated with a period.
 */
grammar mainDisambigPhrase(main):
    disambigPhrase->dp_
    | disambigPhrase->dp_ '.'
    : BasicProd
    resolveNouns(resolver, results)
    {
        return dp_.resolveNouns(resolver, results);
    }
    getResponseList() { return dp_.getResponseList(); }
;

/*
 *   A "disambiguation phrase" is a phrase that answers a disambiguation
 *   question ("which book do you mean...").
 *   
 *   A disambiguation question can be answered with several types of
 *   syntax:
 *   
 *.  all/everything/all of them
 *.  both/both of them
 *.  any/any of them
 *.  <disambig list>
 *.  the <ordinal list> ones
 *.  the former/the latter
 *   
 *   Note that we assign non-zero badness to all of the ordinal
 *   interpretations, so that we will take an actual vocabulary
 *   interpretation instead of an ordinal interpretation whenever possible.
 *   For example, if an object's name is actually "the third button," this
 *   will give us greater affinity for using "third" as an adjective than
 *   as an ordinal in our own list.  
 */
grammar disambigPhrase(all):
    'alle' | 'alles' | 'alle' 'davon' | 'alle' 'beide' : DisambigProd
    resolveNouns(resolver, results)
    {
        /* they want everything we proposed - return the whole list */
        return removeAmbigFlags(resolver.getAll(self));
    }

    /* there's only me in the response list */
    getResponseList() { return [self]; }
;

grammar disambigPhrase(both):
    'beide' | 'beides' | 'beide' 'davon' : DisambigProd
    resolveNouns(resolver, results)
    {
        /*
         *   they want two items - return the whole list (if it has more
         *   than two items, we'll simply act as though they wanted all of
         *   them)
         */
        return removeAmbigFlags(resolver.getAll(self));
    }

    /* there's only me in the response list */
    getResponseList() { return [self]; }
;

grammar disambigPhrase(any):
    'egal' | 'egal' ('welche' | 'welcher' | 'welches' | 'welchen')
    | 'irgendein' | 'irgendeine' | 'irgendeinen' | 'irgendeiner'
    | 'irgendeines' | 'irgendeins' | 'irgendwelche' | 'beliebig'
    : DisambigProd
    resolveNouns(resolver, results)
    {
        local lst;

        /* they want any item - arbitrarily pick the first one */
        lst = resolver.matchList.sublist(1, 1);

        /*
         *   add the "unclear disambiguation" flag to the item we picked,
         *   to indicate that the selection was arbitrary
         */
        if (lst.length() > 0)
            lst[1].flags_ |= UnclearDisambig;

        /* return the result */
        return lst;
    }

    /* there's only me in the response list */
    getResponseList() { return [self]; }
;

grammar disambigPhrase(list): disambigList->lst_ : DisambigProd
    resolveNouns(resolver, results)
    {
        return removeAmbigFlags(lst_.resolveNouns(resolver, results));
    }

    /* there's only me in the response list */
    getResponseList() { return lst_.getResponseList(); }
;

grammar disambigPhrase(ordinalList):
    disambigOrdinalList->lst_
    | ('die' | 'den') disambigOrdinalList->lst_
    : DisambigProd

    resolveNouns(resolver, results)
    {
        /* return the list with the ambiguity flags removed */
        return removeAmbigFlags(lst_.resolveNouns(resolver, results));
    }

    /* the response list consists of my single ordinal list item */
    getResponseList() { return [lst_]; }
;

/*
 *   A disambig list consists of one or more disambig list items, connected
 *   by noun phrase conjunctions.  
 */
grammar disambigList(single): disambigListItem->item_ : DisambigProd
    resolveNouns(resolver, results)
    {
        return item_.resolveNouns(resolver, results);
    }

    /* the response list consists of my single item */
    getResponseList() { return [item_]; }
;

grammar disambigList(list):
    disambigListItem->item_ commandOrNounConjunction disambigList->lst_
    : DisambigProd

    resolveNouns(resolver, results)
    {
        return item_.resolveNouns(resolver, results)
            + lst_.resolveNouns(resolver, results);
    }

    /* my response list consists of each of our list items */
    getResponseList() { return [item_] + lst_.getResponseList(); }
;

/*
 *   Base class for ordinal disambiguation items
 */
class DisambigOrdProd: DisambigProd
    resolveNouns(resolver, results)
    {
        /* note the ordinal match */
        results.noteDisambigOrdinal();

        /* select the result by the ordinal */
        return selectByOrdinal(ord_, resolver, results);
    }

    selectByOrdinal(ordTok, resolver, results)
    {
        local idx;
        local matchList = resolver.ordinalMatchList;

        /*
         *   look up the meaning of the ordinal word (note that we assume
         *   that each ordinalWord is unique, since we only create one of
         *   each)
         */
        idx = cmdDict.findWord(ordTok, &ordinalWord)[1].numval;

        /*
         *   if it's the special value -1, it indicates that we should
         *   select the *last* item in the list
         */
        if (idx == -1)
            idx = matchList.length();

        /* if it's outside the limits of the match list, it's an error */
        if (idx > matchList.length())
        {
            /* note the problem */
            results.noteOrdinalOutOfRange(ordTok);

            /* no results */
            return [];
        }

        /* return the selected item as a one-item list */
        return matchList.sublist(idx, 1);
    }
;

/*
 *   A disambig vocab production is the base class for disambiguation
 *   phrases that involve vocabulary words.
 */
class DisambigVocabProd: DisambigProd
;

/*
 *   A disambig list item consists of:
 *
 *.  first/second/etc
 *.  the first/second/etc
 *.  first one/second one/etc
 *.  the first one/the second one/etc
 *.  <compound noun phrase>
 *.  possessive
 */

grammar disambigListItem(ordinal):
    ordinalWord->ord_
    | ('der' | 'die' | 'das' | 'den' | 'dem') ordinalWord->ord_
    : DisambigOrdProd
;

grammar disambigListItem(noun):
    completeNounPhraseWithoutAll->np_
    | terminalNounPhrase->np_
    : DisambigVocabProd
    resolveNouns(resolver, results)
    {
        /* get the matches for the underlying noun phrase */
        local lst = np_.resolveNouns(resolver, results);

        /* note the matches */
        results.noteMatches(lst);

        /* return the match list */
        return lst;
    }
;

grammar disambigListItem(plural):
    pluralPhrase->np_
    : DisambigVocabProd
    resolveNouns(resolver, results)
    {
        local lst;

        /*
         *   get the underlying match list; since we explicitly have a
         *   plural, the result doesn't need to be unique, so simply
         *   return everything we find
         */
        lst = np_.resolveNouns(resolver, results);

        /*
         *   if we didn't get anything, it's an error; otherwise, take
         *   everything, since we explicitly wanted a plural usage
         */
        if (lst.length() == 0)
            results.noMatch(resolver.getAction(), np_.getOrigText());
        else
            results.noteMatches(lst);

        /* return the list */
        return lst;
    }
;

grammar disambigListItem(possessive): possessiveNounPhrase->poss_
    : DisambigPossessiveProd
;

/*
 *   A disambig ordinal list consists of two or more ordinal words
 *   separated by noun phrase conjunctions.  Note that there is a minimum
 *   of two entries in the list.
 */
grammar disambigOrdinalList(tail):
    ordinalWord->ord1_ ('und' | ',') ordinalWord->ord2_ : DisambigOrdProd
    resolveNouns(resolver, results)
    {
        /* note the pair of ordinal matches */
        results.noteDisambigOrdinal();
        results.noteDisambigOrdinal();

        /* combine the selections of our two ordinals */
        return selectByOrdinal(ord1_, resolver, results)
            + selectByOrdinal(ord2_, resolver, results);
    }
;

grammar disambigOrdinalList(head):
    ordinalWord->ord_ ('und' | ',') disambigOrdinalList->lst_
    : DisambigOrdProd
    resolveNouns(resolver, results)
    {
        /* note the ordinal match */
        results.noteDisambigOrdinal();

        /* combine the selections of our ordinal and the sublist */
        return selectByOrdinal(ord_, resolver, results)
            + lst_.resolveNouns(resolver, results);
    }
;


/* ------------------------------------------------------------------------ */
/*
 *   Ordinal words.  We define a limited set of these, since we only use
 *   them in a few special contexts where it would be unreasonable to need
 *   even as many as defined here.  Each ordinal is listed with all of its
 *   adjective endings ("erste", "ersten", "erster", ...).  The value -1 is
 *   special: it means the last item.
 */
object
    ordinalWord = 'erste' 'ersten' 'erster' 'erstes' 'erstem'
    numval = 1
;
object
    ordinalWord = 'zweite' 'zweiten' 'zweiter' 'zweites' 'zweitem'
    numval = 2
;
object
    ordinalWord = 'dritte' 'dritten' 'dritter' 'drittes' 'drittem'
    numval = 3
;
object
    ordinalWord = 'vierte' 'vierten' 'vierter' 'viertes' 'viertem'
    numval = 4
;
object
    ordinalWord = 'fünfte' 'fünften' 'fünfter' 'fünftes' 'fünftem'
    numval = 5
;
object
    ordinalWord = 'sechste' 'sechsten' 'sechster' 'sechstes' 'sechstem'
    numval = 6
;
object
    ordinalWord = 'siebte' 'siebten' 'siebter' 'siebtes' 'siebtem'
    numval = 7
;
object
    ordinalWord = 'achte' 'achten' 'achter' 'achtes' 'achtem'
    numval = 8
;
object
    ordinalWord = 'neunte' 'neunten' 'neunter' 'neuntes' 'neuntem'
    numval = 9
;
object
    ordinalWord = 'zehnte' 'zehnten' 'zehnter' 'zehntes' 'zehntem'
    numval = 10
;
object
    ordinalWord = 'elfte' 'elften' 'elfter' 'elftes' 'elftem'
    numval = 11
;
object
    ordinalWord = 'zwölfte' 'zwölften' 'zwölfter' 'zwölftes' 'zwölftem'
    numval = 12
;
object
    ordinalWord = 'dreizehnte' 'dreizehnten' 'dreizehnter' 'dreizehntes'
        'dreizehntem'
    numval = 13
;
object
    ordinalWord = 'vierzehnte' 'vierzehnten' 'vierzehnter' 'vierzehntes'
        'vierzehntem'
    numval = 14
;
object
    ordinalWord = 'fünfzehnte' 'fünfzehnten' 'fünfzehnter' 'fünfzehntes'
        'fünfzehntem'
    numval = 15
;
object
    ordinalWord = 'sechzehnte' 'sechzehnten' 'sechzehnter' 'sechzehntes'
        'sechzehntem'
    numval = 16
;
object
    ordinalWord = 'siebzehnte' 'siebzehnten' 'siebzehnter' 'siebzehntes'
        'siebzehntem'
    numval = 17
;
object
    ordinalWord = 'achtzehnte' 'achtzehnten' 'achtzehnter' 'achtzehntes'
        'achtzehntem'
    numval = 18
;
object
    ordinalWord = 'neunzehnte' 'neunzehnten' 'neunzehnter' 'neunzehntes'
        'neunzehntem'
    numval = 19
;
object
    ordinalWord = 'zwanzigste' 'zwanzigsten' 'zwanzigster' 'zwanzigstes'
        'zwanzigstem'
    numval = 20
;
object
    ordinalWord = 'letzte' 'letzten' 'letzter' 'letztes' 'letztem'
    numval = -1
;

class NumberProd: BasicProd
    getval() { return 0; }

    getStrVal() { return toString(getval()); }
;

grammar numberPhrase(digits): tokInt->num_ : NumberProd
    getval() { return toInteger(num_); }

    getStrVal() { return num_; }
;

grammar numberPhrase(spelled): spelledNumber->num_ : NumberProd
    getval() { return num_.getval(); }
;

grammar poundNumberPhrase(main): tokPoundInt->num_ : NumberProd
    getval() { return toInteger(num_.substr(2)); }

    getStrVal() { return num_.substr(2); }
;

/*
 *   Spelled-out numbers.  German writes numbers below a million as one
 *   word ("einundzwanzig", "dreihundertzwölf"); the tokenizer splits such
 *   words into their parts ("eins", "und", "zwanzig"), so the grammar
 *   below sees them as separate words.  "ein" in a compound becomes
 *   "eins".  The player can also type the parts as separate words.
 */
#define defDigit(num, val) object digitWord=#@num numval=val
#define defTeen(num, val)  object teenWord=#@num numval=val
#define defTens(num, val)  object tensWord=#@num numval=val

defDigit(eins, 1);
defDigit(zwei, 2);
defDigit(drei, 3);
defDigit(vier, 4);
object digitWord = 'fünf' numval = 5;
defDigit(sechs, 6);
defDigit(sieben, 7);
defDigit(acht, 8);
defDigit(neun, 9);
defTeen(zehn, 10);
defTeen(elf, 11);
object teenWord = 'zwölf' numval = 12;
defTeen(dreizehn, 13);
defTeen(vierzehn, 14);
object teenWord = 'fünfzehn' numval = 15;
defTeen(sechzehn, 16);
defTeen(siebzehn, 17);
defTeen(achtzehn, 18);
defTeen(neunzehn, 19);
defTens(zwanzig, 20);
object tensWord = 'dreißig' numval = 30;
defTens(vierzig, 40);
object tensWord = 'fünfzig' numval = 50;
defTens(sechzig, 60);
defTens(siebzig, 70);
defTens(achtzig, 80);
defTens(neunzig, 90);

grammar spelledSmallNumber(digit): digitWord->num_ : NumberProd
    getval()
    {
        return cmdDict.findWord(num_, &digitWord)[1].numval;
    }
;

grammar spelledSmallNumber(teen): teenWord->num_ : NumberProd
    getval()
    {
        return cmdDict.findWord(num_, &teenWord)[1].numval;
    }
;

grammar spelledSmallNumber(tens): tensWord->num_ : NumberProd
    getval()
    {
        return cmdDict.findWord(num_, &tensWord)[1].numval;
    }
;

/* "einundzwanzig": units, "und", tens */
grammar spelledSmallNumber(tensAndUnits):
    digitWord->units_ 'und' tensWord->tens_
    : NumberProd
    getval()
    {
        return cmdDict.findWord(tens_, &tensWord)[1].numval
            + cmdDict.findWord(units_, &digitWord)[1].numval;
    }
;

grammar spelledSmallNumber(zero): 'null' : NumberProd
    getval() { return 0; }
;

grammar spelledHundred(small): spelledSmallNumber->num_ : NumberProd
    getval() { return num_.getval(); }
;

/* "zweihundert", "hundert" */
grammar spelledHundred(hundreds):
    spelledSmallNumber->hun_ 'hundert'
    | 'hundert'
    : NumberProd
    getval() { return (hun_ != nil ? hun_.getval() : 1) * 100; }
;

/* "zweihundertzwölf", "hundertundeins" */
grammar spelledHundred(hundredsPlus):
    (spelledSmallNumber->hun_ | ) 'hundert' ('und' | )
    spelledSmallNumber->num_
    : NumberProd
    getval() { return (hun_ != nil ? hun_.getval() : 1) * 100 + num_.getval();
        }
;

/* "dreitausend", "tausend" */
grammar spelledThousand(thousands):
    spelledHundred->thou_ 'tausend'
    | 'tausend'
    : NumberProd
    getval() { return (thou_ != nil ? thou_.getval() : 1) * 1000; }
;

/* "dreitausendzweihundert", "tausendundeins" */
grammar spelledThousand(thousandsPlus):
    (spelledHundred->thou_ | ) 'tausend' ('und' | ) spelledHundred->num_
    : NumberProd
    getval()
    {
        return (thou_ != nil ? thou_.getval() : 1) * 1000 + num_.getval();
    }
;

/* "zwei Millionen", "eine Million" */
grammar spelledMillion(millions):
    spelledHundred->mil_ ('millionen' | 'million')
    | ('eine' | ) 'million'
    : NumberProd
    getval() { return (mil_ != nil ? mil_.getval() : 1) * 1000000; }
;

grammar spelledMillion(millionsPlus):
    (spelledHundred->mil_ ('millionen' | 'million') | ('eine' | ) 'million')
    ('und' | ) (spelledThousand->nxt_ | spelledHundred->nxt_)
    : NumberProd
    getval()
    {
        return (mil_ != nil ? mil_.getval() : 1) * 1000000 + nxt_.getval();
    }
;

grammar spelledNumber(main):
    spelledHundred->num_
    | spelledThousand->num_
    | spelledMillion->num_
    : NumberProd
    getval() { return num_.getval(); }
;


/* ------------------------------------------------------------------------ */
/*
 *   "OOPS" command syntax
 */
grammar oopsCommand(main):
    oopsPhrase->oops_ | oopsPhrase->oops_ '.' : BasicProd
    getNewTokens() { return oops_.getNewTokens(); }
;

grammar oopsPhrase(main):
    ('oops' | 'ups' | 'hoppla') miscWordList->lst_
    | ('oops' | 'ups' | 'hoppla') ',' miscWordList->lst_
    : BasicProd
    getNewTokens() { return lst_.getOrigTokenList(); }
;

grammar oopsPhrase(missing):
    'oops' | 'ups' | 'hoppla'
    : BasicProd
    getNewTokens() { return nil; }
;

/* ------------------------------------------------------------------------ */
/*
 *   finishGame options.  We provide descriptions and keywords for the
 *   option objects here, because these are inherently language-specific.
 *   
 *   Note that we provide hyperlinks for our descriptions when possible.
 *   When we're in plain text mode, we can't show links, so we'll instead
 *   show an alternate form with the single-letter response highlighted in
 *   the text.  We don't highlight the single-letter response in the
 *   hyperlinked version because (a) if the user wants a shortcut, they can
 *   simply click the hyperlink, and (b) most UI's that show hyperlinks
 *   show a distinctive appearance for the hyperlink itself, so adding even
 *   more highlighting within the hyperlink starts to look awfully busy.  
 */
modify finishOptionQuit
    desc = "<<aHrefAlt('beenden', 'BEENDEN', '<b>B</b>EENDEN',
            'Die Geschichte verlassen')>>"
    responseKeyword = 'beenden'
    responseChar = 'b'
;

modify finishOptionRestore
    desc = "einen Spielstand <<aHrefAlt('laden', 'LADEN', '<b>L</b>ADEN',
            'Einen gespeicherten Spielstand laden')>>"
    responseKeyword = 'laden'
    responseChar = 'l'
;

modify finishOptionRestart
    desc = "die Geschichte <<aHrefAlt('neu starten', 'NEU STARTEN',
            '<b>N</b>EU STARTEN', 'Die Geschichte von vorn beginnen')>>"
    responseKeyword = 'neu starten'
    responseChar = 'n'
;

modify finishOptionUndo
    desc = "den letzten Zug <<aHrefAlt('zurücknehmen', 'ZURÜCKNEHMEN',
            '<b>Z</b>URÜCKNEHMEN', 'Den letzten Zug zurücknehmen')>>"
    responseKeyword = 'zurücknehmen'
    responseChar = 'z'
;

modify finishOptionCredits
    desc = "die <<aHrefAlt('danksagung', 'DANKSAGUNG', '<b>D</b>ANKSAGUNG',
            'Die Danksagung zeigen')>> sehen"
    responseKeyword = 'danksagung'
    responseChar = 'd'
;

modify finishOptionFullScore
    desc = "<<aHrefAlt('alle punkte', 'ALLE PUNKTE', 'ALLE <b>P</b>UNKTE',
            'Alle Punkte zeigen')>> sehen"
    responseKeyword = 'alle punkte'
    responseChar = 'p'
;

modify finishOptionAmusing
    desc = "ein paar <<aHrefAlt('amüsantes', 'AMÜSANTE', '<b>A</b>MÜSANTE',
            'Ein paar amüsante Dinge zum Ausprobieren zeigen')>> Dinge zum
            Ausprobieren sehen"
    responseKeyword = 'amüsantes'
    responseChar = 'a'
;

modify restoreOptionStartOver
    desc = "das Spiel von vorn <<aHrefAlt('beginnen', 'BEGINNEN',
            'BEGI<b>N</b>NEN', 'Von vorn beginnen')>>"
    responseKeyword = 'beginnen'
    responseChar = 'n'
;

modify restoreOptionRestoreAnother
    desc = "einen anderen Spielstand <<aHrefAlt('laden', 'LADEN',
            '<b>L</b>ADEN', 'Einen gespeicherten Spielstand laden')>>"
;

/* ------------------------------------------------------------------------ */
/*
 *   Context for Action.getVerbPhrase().  This keeps track of pronoun
 *   antecedents in cases where we're stringing together a series of verb
 *   phrases.
 */
class GetVerbPhraseContext: object
    /*
     *   Get the name of an object in the given case, using a pronoun if
     *   it's the pronoun antecedent and the full name with the definite
     *   article otherwise.
     */
    objName(obj, kase)
    {
        if (obj == pronounObj)
            return [obj.erName, obj.ihnName, obj.ihmName, obj.desName][kase];
        else
            return obj.declName(kase, ArtDef);
    }

    /* are we showing the given object pronomially? */
    isObjPronoun(obj) { return (obj == pronounObj); }

    /* set the pronoun antecedent */
    setPronounObj(obj) { pronounObj = obj; }

    /* the pronoun antecedent */
    pronounObj = nil
;

/*
 *   Default getVerbPhrase context.  This can be used when no other context
 *   is needed.  This context instance has no state - it doesn't track any
 *   antecedents.
 */
defaultGetVerbPhraseContext: GetVerbPhraseContext
    /* we don't remember any antecedents */
    setPronounObj(obj) { }
;

/* ------------------------------------------------------------------------ */
/*
 *   Implicit action context.  This is passed to the message methods that
 *   generate implicit action announcements, to indicate the context in
 *   which the message is to be used.
 */
class ImplicitAnnouncementContext: object
    /*
     *   Should we use the zu-infinitive of the verb ("die Tür zu öffnen"),
     *   or the finite form for generating the announcement?  By default,
     *   we use the finite form: "(zuerst ÖFFNEST DU DIE TÜR)".
     */
    useInfPhrase = nil

    /* is this message going in a list? */
    isInList = nil

    /*
     *   Are we in a sublist of 'just trying' or 'just asking' messages?
     *   (We can only have sublist groupings one level deep, so we don't
     *   need to worry about what kind of sublist we're in.)
     */
    isInSublist = nil

    /* our getVerbPhrase context - by default, don't use one */
    getVerbCtx = nil

    /* generate the announcement message given the action description */
    buildImplicitAnnouncement(txt)
    {
        /* if we're not in a list, make it a full, stand-alone message */
        if (!isInList)
            txt = '<./p0>\n<.assume>zuerst ' + txt + '<./assume>\n';

        /* return the result */
        return txt;
    }
;

/* the standard implicit action announcement context */
standardImpCtx: ImplicitAnnouncementContext;

/* the "just trying" implicit action announcement context */
tryingImpCtx: ImplicitAnnouncementContext
    /*
     *   The action was merely attempted, so use the zu-infinitive in the
     *   announcement: "(zuerst versuchst du, DIE TÜR ZU ÖFFNEN)".
     */
    useInfPhrase = true

    /* build the announcement */
    buildImplicitAnnouncement(txt)
    {
        /*
         *   If we're not in a list of 'trying' messages, add the 'trying'
         *   prefix message to the action description.  This isn't
         *   necessary if we're in a 'trying' list, since the list itself
         *   will have the 'trying' part.
         */
        if (!isInSublist)
            txt = gActor.verbForm(['versuchst', 'versucht', 'versuchen'])
                + ' ' + gActor.derName + ', ' + txt;

        /* now build the message into the full text as usual */
        return inherited(txt);
    }
;

/*
 *   The "asking question" implicit action announcement context.  By
 *   default, we generate the message exactly the same way we do for the
 *   'trying' case.
 */
askingImpCtx: tryingImpCtx;

/*
 *   A class for messages appearing in a list.  Within a list, we want to
 *   keep track of the last direct object, so that we can refer to it with
 *   a pronoun later in the list.
 */
class ListImpCtx: ImplicitAnnouncementContext, GetVerbPhraseContext
    /*
     *   Set the appropriate base context for the given implicit action
     *   announcement report (an ImplicitActionAnnouncement object).
     */
    setBaseCtx(ctx)
    {
        /*
         *   if this is a failed attempt, use a 'trying' context;
         *   otherwise, use a standard context
         */
        if (ctx.justTrying)
            baseCtx = tryingImpCtx;
        else if (ctx.justAsking)
            baseCtx = askingImpCtx;
        else
            baseCtx = standardImpCtx;
    }

    /* we're in a list */
    isInList = true

    /* we are our own getVerbPhrase context */
    getVerbCtx = (self)

    /* delegate the phrase format to our underlying announcement context */
    useInfPhrase = (delegated baseCtx)

    /* build the announcement using our underlying context */
    buildImplicitAnnouncement(txt) { return delegated baseCtx(txt); }

    /* our base context - we delegate some unoverridden behavior to this */
    baseCtx = nil
;

/* ------------------------------------------------------------------------ */
/*
 *   The German verbPhrase format.
 *
 *   Each action's verbPhrase describes the verb and its objects, so that
 *   the library can build questions ("Wohin willst du die Lampe legen?"),
 *   implicit action announcements ("zuerst hebst du die Lampe auf") and
 *   default object announcements ("(in die Kiste)").  The format is:
 *
 *.    'infinitive/second person/third person (object) (object)'
 *
 *   The infinitive marks a separable prefix with a bar: 'auf|heben'.  The
 *   second and third person singular are given without the prefix:
 *   'auf|heben/hebst/hebt'.  Words after the verb forms are a complement
 *   that follows the objects: 'gehen/gehst/geht nach Norden' gives "nach
 *   Norden gehen" and "gehst du nach Norden".  Each object is given in
 *   parentheses with an optional preposition, its case (nom, akk, dat or
 *   gen) and the question word: '(akk was)', '(dat wem)', '(in akk
 *   wohin)', '(mit dat womit)'.  The first object is the direct object,
 *   the second the indirect object (or the topic or literal, for those
 *   actions).  A complement starting with "sich" marks a reflexive verb:
 *   'setzen/setzt/setzt sich (auf akk wohin)' gives "setzt du dich auf den
 *   Stuhl"; the pronoun agrees with the actor.  Examples:
 *
 *.    verbPhrase = 'nehmen/nimmst/nimmt (akk was)'
 *.    verbPhrase = 'legen/legst/legt (akk was) (in akk wohin)'
 *.    verbPhrase = 'auf|schließen/schließt/schließt (akk was) (mit dat womit)'
 *.    verbPhrase = 'warten/wartest/wartet'
 */
deVerbPhrase: object
    /*
     *   Parse a verbPhrase string.  Returns a list: [prefix, stem, second
     *   person form, third person form, object specs, complement], where
     *   each object spec is a list [preposition, case, question word], and
     *   the complement is any text between the verb forms and the object
     *   specs.  The results are cached.
     */
    parse(vp)
    {
        local ret;

        /* use the cached result if we have one */
        if ((ret = cache_[vp]) != nil)
            return ret;

        /* split off the object specs */
        local specs = [];
        local verb = vp;
        local idx = vp.find('(');
        if (idx != nil)
        {
            verb = vp.substr(1, idx - 1);
            local rest = vp.substr(idx);
            local m;

            /* parse each "(prep case word)" spec */
            while ((m = rexSearch(patSpec, rest)) != nil)
            {
                local words = rexGroup(1)[3].split(' ').subset({w: w != ''});
                local kase = AccCase;
                local prep = '';
                local q = 'was';

                /* the last word is the question word */
                if (words.length() > 0)
                    q = words[words.length()];

                /* the word before it is the case, if it names one */
                if (words.length() > 1)
                {
                    local c = caseNames.indexOf(words[words.length() - 1]);
                    if (c != nil)
                    {
                        kase = c;
                        words = words.sublist(1, words.length() - 2);
                    }
                    else
                        words = words.sublist(1, words.length() - 1);

                    /* anything left is the preposition */
                    prep = words.join(' ');
                }

                specs += [[prep, kase, q]];
                rest = rest.substr(m[1] + m[2]);
            }
        }

        /*
         *   split off a complement after the verb forms ("nach Norden" in
         *   'gehen/gehst/geht nach Norden')
         */
        verb = rexReplace(patTrim, verb, '', ReplaceAll);
        local complement = '';
        if ((idx = verb.find(' ')) != nil)
        {
            complement = rexReplace(patTrim, verb.substr(idx + 1), '',
                                    ReplaceAll);
            verb = verb.substr(1, idx - 1);
        }

        /* split the verb forms */
        local forms = verb.split('/');
        local inf = forms[1];
        local prefix = '';
        local stem = inf;
        if ((idx = inf.find('|')) != nil)
        {
            prefix = inf.substr(1, idx - 1);
            stem = inf.substr(idx + 1);
        }

        /* fill in missing finite forms with the stem */
        local f2 = (forms.length() >= 2 ? forms[2] : stem);
        local f3 = (forms.length() >= 3 ? forms[3] : stem);

        /* cache and return the result */
        ret = [prefix, stem, f2, f3, specs, complement];
        cache_[vp] = ret;
        return ret;
    }

    /* the case names used in object specs, in case order */
    caseNames = ['nom', 'akk', 'dat', 'gen']

    /* an object spec in parentheses */
    patSpec = static new RexPattern('<lparen>(.*?)<rparen>')

    /* leading and trailing spaces */
    patTrim = static new RexPattern('^<space>+|<space>+$')

    /* the cache of parsed verbPhrase strings */
    cache_ = static new LookupTable(64, 128)

    /* the infinitive: "aufheben" */
    infinitive(p) { return p[1] + p[2]; }

    /* the zu-infinitive: "aufzuheben", "zu nehmen" */
    zuInfinitive(p) { return p[1] == '' ? 'zu ' + p[2] : p[1] + 'zu' + p[2]; }

    /* the finite form agreeing with the actor, without the prefix */
    finite(p, actor) { return actor.verbForm([p[3], p[4], p[2]]); }

    /*
     *   Build the phrase for one object: the preposition (contracted with
     *   the article where German does that) and the object's name in the
     *   spec's case.  'txt' is the text to use instead of an object, for a
     *   topic or literal.
     */
    objPhrase(spec, obj, ctx, txt)
    {
        local np;

        /* a topic or literal is shown as given */
        if (obj == nil)
            return spPrefix(spec[1], txt);

        /* a pronoun takes no contraction */
        if (ctx != nil && ctx.isObjPronoun(obj))
            return spPrefix(spec[1], ctx.objName(obj, spec[2]));

        /* with a preposition, use the contracting phrase builder */
        if (spec[1] != '')
            return deGrammar.prepPhrase(spec[1], obj, spec[2]);

        /* otherwise just the name in the case */
        np = (ctx != nil ? ctx.objName(obj, spec[2])
              : obj.declName(spec[2], ArtDef));
        return np;
    }

    /*
     *   Build the announcement phrase for an object chosen by default:
     *   the preposition and the name in the spec's case, as in "(in die
     *   Kiste)".  If the object has to be told apart from others in
     *   scope, we use the distinguishing name ("die Lampe im Karton"),
     *   which is in the nominative.
     */
    defaultObjPhrase(spec, obj)
    {
        local d = obj.getAnnouncementDistinguisher(gActor.scopeList());

        /* with a distinguishing name, use it */
        if (d.theName(obj) != obj.theName)
            return spPrefix(spec[1], d.theName(obj));

        /* otherwise decline the name, with the preposition */
        return objPhrase(spec, obj, nil, nil);
    }

    /* prefix a non-empty preposition to a phrase */
    spPrefix(prep, txt) { return prep == '' ? txt : prep + ' ' + txt; }

    /*
     *   Build a complete phrase.  'objs' is the list of object phrases,
     *   already in order.  'form' is 'inf' for the infinitive phrase ("die
     *   Lampe aufheben"), 'zu' for the zu-infinitive phrase ("die Lampe
     *   aufzuheben"), or 'finite' for the clause with the verb first ("hebst
     *   du die Lampe auf").
     */
    build(p, objs, form, actor)
    {
        local comp = p[6];

        /*
         *   A complement starting with "sich" marks a reflexive verb
         *   ('setzen/setzt/setzt sich'): the pronoun comes before the
         *   objects and agrees with the actor ("setzt du dich auf den
         *   Stuhl", "Wohin willst du dich setzen?").
         */
        if (comp == 'sich' || comp.startsWith('sich '))
        {
            objs = [actor != nil ? actor.sichAkk : 'sich'] + objs;
            comp = comp.substr(5);
        }

        local o = (objs + comp).subset({x: x != nil && x != ''}).join(' ');

        switch (form)
        {
        case 'inf':
            return (o == '' ? '' : o + ' ') + infinitive(p);

        case 'zu':
            return (o == '' ? '' : o + ' ') + zuInfinitive(p);

        default:
            return finite(p, actor) + ' ' + actor.derName
                + (o == '' ? '' : ' ' + o)
                + (p[1] == '' ? '' : ' ' + p[1]);
        }
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Language-specific Action modifications.
 */
modify Action
    /*
     *   In the German grammar, all 'predicate' grammar definitions (which
     *   are usually made via the VerbRule macro) are associated with
     *   Action match tree objects; in fact, each 'predicate' grammar match
     *   tree is the specific Action subclass associated with the grammar
     *   for the predicate.  This means that the Action associated with a
     *   grammar match is simply the grammar match object itself.  Hence,
     *   we can resolve the action for a 'predicate' match simply by
     *   returning the match itself: it is the Action as well as the
     *   grammar match.
     */
    resolveAction(issuingActor, targetActor) { return self; }

    /* the parsed verbPhrase (see deVerbPhrase) */
    parsedVerbPhrase = (deVerbPhrase.parse(verbPhrase))

    /*
     *   Return the question word for one of the objects of the action
     *   ("was", "wen", "wohin").  'which' is one of the role markers
     *   (DirectObject, IndirectObject, etc).  The basic action has no
     *   objects, so it has no question word.
     */
    whatObj(which)
    {
        local spec = objSpec(which);

        /*
         *   A question about a person with a preposition keeps the
         *   preposition: "Mit wem willst du reden?"  For things, the
         *   question word already includes it: "womit", "worein".
         */
        if (spec[1] not in (nil, '') && spec[3] is in ('wen', 'wem'))
            return spec[1] + ' ' + spec[3];
        return spec[3];
    }

    /*
     *   Get the verbPhrase object spec ([preposition, case, question
     *   word]) for an object role.
     */
    objSpec(which)
    {
        local specs = parsedVerbPhrase[5];
        local i = (which == IndirectObject ? 2 : 1);
        return (i <= specs.length() ? specs[i] : ['', AccCase, 'was']);
    }

    /*
     *   Get a pronoun for a list of ResolveInfo objects, in the given case
     *   (AccCase by default).
     */
    objListPronoun(objList, kase?)
    {
        local obj;

        if (kase == nil)
            kase = AccCase;

        /* with no list or several objects, use the plural pronoun */
        if (objList == nil || objList == [] || objList.length() > 1)
            return ['sie', 'sie', 'ihnen', 'ihrer'][kase];

        /* use the object's own pronoun */
        obj = objList[1].obj_;
        return [obj.erName, obj.ihnName, obj.ihmName, obj.desName][kase];
    }

    /*
     *   Announce the object of an action that we chose by default.  The
     *   basic action takes no objects, so there can be no default
     *   announcement.
     */
    announceDefaultObject(obj, whichObj, resolvedAllObjects)
    {
        return '';
    }

    /*
     *   Announce all defaulted objects in the action.  By default, we
     *   show nothing.
     */
    announceAllDefaultObjects(allResolved) { }

    /*
     *   Return a phrase describing the action performed implicitly.
     *   'ctx' is an ImplicitAnnouncementContext object describing the
     *   context in which we're generating the phrase.  If the context
     *   indicates we're only attempting the action, we'll return a
     *   zu-infinitive phrase ("die Tür zu öffnen") for use in a larger
     *   phrase describing the attempt ("versuchst du, ...").  Otherwise,
     *   we'll describe the action as actually having been performed, with
     *   the finite verb first ("öffnest du die Tür"), to follow "zuerst".
     */
    getImplicitPhrase(ctx)
    {
        return buildVerbPhrase(ctx.useInfPhrase ? 'zu' : 'finite',
                               ctx.getVerbCtx);
    }

    /* get the infinitive phrase of the action: "die Lampe aufheben" */
    getInfPhrase() { return buildVerbPhrase('inf', nil); }

    /*
     *   Get the phrase for a question about one of the verb's objects,
     *   which is the "unknown" of the question: the other objects and the
     *   infinitive, as in "Wohin willst du <die Lampe legen>?" or "Was
     *   willst du <in die Kiste legen>?".  'which' is the role being asked
     *   about (DirectObject, IndirectObject, etc).
     */
    getQuestionInf(which) { return getInfPhrase(); }

    /*
     *   Get the action as a clause with the finite verb first, using the
     *   current command objects: "nimmst du die Uhr", "legst du das Buch
     *   auf das Regal".
     */
    getParticiplePhrase() { return buildVerbPhrase('finite', nil); }

    /*
     *   Get the full verb phrase in either the infinitive (inf true) or
     *   the finite form.  'ctx' is a GetVerbPhraseContext object, which
     *   lets us keep track of antecedents when we're stringing together
     *   multiple verb phrases; it can be nil.
     */
    getVerbPhrase(inf, ctx) { return buildVerbPhrase(inf ? 'inf' : 'finite',
        ctx); }

    /*
     *   Build the verb phrase in the given form ('inf', 'zu' or 'finite';
     *   see deVerbPhrase.build()).  The basic action has no objects.
     */
    buildVerbPhrase(form, ctx)
    {
        return deVerbPhrase.build(parsedVerbPhrase, [], form, gActor);
    }

    /*
     *   Show the "noMatch" library message.  For most verbs, we use the
     *   basic "du siehst hier nichts dergleichen".  Verbs that are mostly
     *   used with intangible objects, such as LISTEN TO and SMELL, might
     *   want to override this to use a less visually-oriented message.
     */
    noMatch(msgObj, actor, txt) { msgObj.noMatchCannotSee(actor, txt); }

    /*
     *   Verb flags - these are used to control certain aspects of verb
     *   formatting.  By default, we have no special flags.
     */
    verbFlags = 0

    /* add a space prefix/suffix to a string if the string is non-empty */
    spPrefix(str) { return (str == '' ? str : ' ' + str); }
    spSuffix(str) { return (str == '' ? str : str + ' '); }
;

/*
 *   German-specific additions for single-object verbs.
 */
modify TAction
    /* announce a default object used with this action: "(die Lampe)" */
    announceDefaultObject(obj, whichObj, resolvedAllObjects)
    {
        local spec = objSpec(DirectObject);

        /*
         *   let the verb adjust the preposition for the object: GET OUT
         *   announces "(von der Pritsche)" or "(aus dem Auto)" according to
         *   the object's actorOutOfPrep
         */
        if (spec[1] != '')
        {
            local prep = adjustDefaultObjectPrep(spec[1] + ' ', obj);
            prep = rexReplace('<space>+$', prep, '', ReplaceAll);
            spec = [prep, spec[2], spec[3]];
        }

        return deVerbPhrase.defaultObjPhrase(spec, obj);
    }

    /*
     *   Adjust the preposition of a defaulted object.  'prep' is the
     *   verbPhrase's preposition with a trailing space; return the
     *   preposition to use instead, also with a trailing space.  By
     *   default we keep it.
     */
    adjustDefaultObjectPrep(prep, obj) { return prep; }

    /* announce all defaulted objects */
    announceAllDefaultObjects(allResolved)
    {
        /* announce a defaulted direct object if appropriate */
        maybeAnnounceDefaultObject(dobjList_, DirectObject, allResolved);
    }

    /* build the verb phrase with the direct object */
    buildVerbPhrase(form, ctx)
    {
        local dobj = getDobj();
        local ret;

        /* use the default pronoun context if one wasn't supplied */
        if (ctx == nil)
            ctx = defaultGetVerbPhraseContext;

        /* build the phrase */
        ret = deVerbPhrase.build(
            parsedVerbPhrase,
            [dobj == nil ? nil
             : deVerbPhrase.objPhrase(objSpec(DirectObject), dobj, ctx, nil)],
            form, gActor);

        /* set the pronoun antecedent to my direct object */
        ctx.setPronounObj(dobj);

        /* return the result */
        return ret;
    }

    /* the question phrase: just the infinitive ("Was willst du nehmen?") */
    getQuestionInf(which)
        { return deVerbPhrase.build(parsedVerbPhrase, [], 'inf', gActor); }
;

/*
 *   German-specific additions for two-object verbs.
 */
modify TIAction
    /*
     *   Flag: omit the indirect object in a query for a missing direct
     *   object.  For most verbs, if we already know the indirect object
     *   and we need to ask for the direct object, the query sounds best
     *   when it includes the indirect object: "Was willst du in die Kiste
     *   legen?".  For verbs where that sounds odd, set this to true to
     *   leave it out.
     */
    omitIobjInDobjQuery = nil

    /*
     *   For VerbRules: does this verb rule have a prepositional or
     *   structural phrasing of the direct and indirect object slots?  That
     *   is, are the object slots determined by a prepositional marker, or
     *   purely by word order?  Most two-object verbs mark the indirect
     *   object with a preposition: LEG BUCH IN KISTE.  A few use the word
     *   order only: GIB BOB DAS BUCH.  We define these phrasings with
     *   separate verb rules, which we mark with this property, so that the
     *   parser can rank them below the prepositional phrasings.
     */
    isPrepositionalPhrasing = true

    /* resolve noun phrases */
    resolveNouns(issuingActor, targetActor, results)
    {
        /*
         *   If we're a non-prepositional phrasing (GIB BOB BUCH), give the
         *   phrasing a lower match probability when the dobj phrase
         *   doesn't start with an article: GIB GRÜNES BUCH could be read
         *   as two objects, but more likely an object is missing.
         */
        if (!isPrepositionalPhrasing)
        {
            if (rexMatch('(der|die|das|den|dem|des|ein|eine|einen|einem'
                         + '|einer|eines)<space>',
                         dobjMatch.getOrigText()) == nil)
            {
                /* note this as weak phrasing level 100 */
                results.noteWeakPhrasing(100);
            }
        }

        /* inherit the base handling */
        inherited(issuingActor, targetActor, results);
    }

    /* announce a default object used with this action: "(in die Kiste)" */
    announceDefaultObject(obj, whichObj, resolvedAllObjects)
    {
        return deVerbPhrase.defaultObjPhrase(objSpec(whichObj), obj);
    }

    /* announce all defaulted objects */
    announceAllDefaultObjects(allResolved)
    {
        /* announce a defaulted direct object if appropriate */
        maybeAnnounceDefaultObject(dobjList_, DirectObject, allResolved);

        /* announce a defaulted indirect object if appropriate */
        maybeAnnounceDefaultObject(iobjList_, IndirectObject, allResolved);
    }

    /*
     *   The question phrase: the other object and the infinitive.  Asking
     *   for the indirect object: "Wohin willst du <die Lampe legen>?";
     *   asking for the direct object: "Was willst du <in die Kiste
     *   legen>?".
     */
    getQuestionInf(which)
    {
        local other = getOtherMessageObjectPhrase(which);
        local objs = [];

        if (other != nil && (which != DirectObject || !omitIobjInDobjQuery))
            objs = [other];

        return deVerbPhrase.build(parsedVerbPhrase, objs, 'inf', gActor);
    }

    /*
     *   Get the phrase for the message object in the role other than the
     *   given one, with its preposition: "die Lampe", "in die Kiste".
     *   Returns nil if the other object isn't known yet.
     */
    getOtherMessageObjectPhrase(which)
    {
        local lst;
        local otherWhich = (which == DirectObject
                            ? IndirectObject : DirectObject);
        local spec = objSpec(otherWhich);

        /*
         *   Get the resolution list (or tentative resolution list) for the
         *   *other* object.
         */
        lst = (which == DirectObject ? iobjList_ : dobjList_);
        if (lst == nil || lst == [])
            lst = (which == DirectObject
                   ? tentativeIobj_ : tentativeDobj_);

        /* if there's no list, there's no phrase */
        if (lst == nil || lst == [])
            return nil;

        /* a single object is named; several are a pronoun */
        if (lst.length() == 1)
            return deVerbPhrase.objPhrase(spec, lst[1].obj_, nil, nil);
        return deVerbPhrase.spPrefix(spec[1], objListPronoun(lst, spec[2]));
    }

    /*
     *   Get the pronoun for the message object in the role other than the
     *   given one, or nil if it isn't known yet.
     */
    getOtherMessageObjectPronoun(which)
    {
        local lst = (which == DirectObject ? iobjList_ : dobjList_);
        if (lst == nil || lst == [])
            lst = (which == DirectObject ? tentativeIobj_ : tentativeDobj_);
        if (lst != nil && lst != [])
            return objListPronoun(lst, objSpec(which == DirectObject
                                               ? IndirectObject
                                               : DirectObject)[2]);
        return nil;
    }

    /* build the verb phrase with both objects */
    buildVerbPhrase(form, ctx)
    {
        local dobj = getDobj();
        local iobj = getIobj();
        local ret;

        /* use the default context if one wasn't supplied */
        if (ctx == nil)
            ctx = defaultGetVerbPhraseContext;

        /* build the phrase */
        ret = deVerbPhrase.build(
            parsedVerbPhrase,
            [dobj == nil ? nil
             : deVerbPhrase.objPhrase(objSpec(DirectObject), dobj, ctx, nil),
             iobj == nil ? nil
             : deVerbPhrase.objPhrase(objSpec(IndirectObject), iobj, ctx,
                                      nil)],
            form, gActor);

        /*
         *   Set the antecedent for the next verb phrase.  Our direct
         *   object is normally the antecedent; however, if the indirect
         *   object matches the current antecedent, keep the current
         *   antecedent, so that the pronoun remains the same for the next
         *   verb phrase.
         */
        if (ctx.pronounObj != iobj)
            ctx.setPronounObj(dobj);

        /* return the result */
        return ret;
    }
;

/*
 *   German-specific additions for verbs taking a literal phrase as the
 *   sole object.
 */
modify LiteralAction
    /* provide a base verbPhrase, in case an instance leaves it out */
    verbPhrase = 'tun/tust/tut (akk was)'

    /* build the verb phrase with the literal */
    buildVerbPhrase(form, ctx)
    {
        return deVerbPhrase.build(
            parsedVerbPhrase,
            [deVerbPhrase.objPhrase(objSpec(DirectObject), nil, nil,
                                    '&ldquo;' + gLiteral + '&rdquo;')],
            form, gActor);
    }

    /* the question phrase: just the infinitive */
    getQuestionInf(which)
        { return deVerbPhrase.build(parsedVerbPhrase, [], 'inf', gActor); }
;

/*
 *   German-specific additions for verbs of a direct object and a literal
 *   phrase.  The verbPhrase lists the object and the literal in the
 *   order of whichMessageLiteral: the literal's spec is the second one if
 *   it's in the indirect object slot.
 */
modify LiteralTAction
    /* announce a default object used with this action */
    announceDefaultObject(obj, whichObj, resolvedAllObjects)
    {
        /* use the TIAction handling for the object's message role */
        return delegated TIAction(obj, whichMessageObject,
                                  resolvedAllObjects);
    }

    /* the question phrase: the other part and the infinitive */
    getQuestionInf(which)
    {
        local objs = [];

        /* asking for the literal: include the object */
        if (which == whichMessageLiteral && getDobj() != nil)
            objs = [deVerbPhrase.objPhrase(objSpec(whichMessageObject),
                                           getDobj(), nil, nil)];

        return deVerbPhrase.build(parsedVerbPhrase, objs, 'inf', gActor);
    }

    /* build the verb phrase with the object and the literal */
    buildVerbPhrase(form, ctx)
    {
        local dobj = getDobj();
        local objPh, litPh;
        local ret;

        if (ctx == nil)
            ctx = defaultGetVerbPhraseContext;

        objPh = (dobj == nil ? nil
                 : deVerbPhrase.objPhrase(objSpec(whichMessageObject), dobj,
                                          ctx, nil));
        litPh = deVerbPhrase.objPhrase(objSpec(whichMessageLiteral), nil, nil,
                                       '&ldquo;' + gLiteral + '&rdquo;');

        ret = deVerbPhrase.build(
            parsedVerbPhrase,
            whichMessageLiteral == DirectObject ? [litPh, objPh] : [objPh,
                litPh],
            form, gActor);

        ctx.setPronounObj(dobj);
        return ret;
    }
;

/*
 *   German-specific additions for verbs taking a topic phrase as the sole
 *   object.
 */
modify TopicAction
    /* build the verb phrase with the topic */
    buildVerbPhrase(form, ctx)
    {
        return deVerbPhrase.build(
            parsedVerbPhrase,
            [deVerbPhrase.objPhrase(objSpec(DirectObject), nil, nil,
                                    getTopic().getTopicText().toLower())],
            form, gActor);
    }

    /* the question phrase: just the infinitive */
    getQuestionInf(which)
        { return deVerbPhrase.build(parsedVerbPhrase, [], 'inf', gActor); }
;

/*
 *   German-specific additions for verbs with topic phrases.  As for
 *   LiteralTAction, the verbPhrase lists the object and the topic in the
 *   order of their message roles.
 */
modify TopicTAction
    /* announce a default object used with this action */
    announceDefaultObject(obj, whichObj, resolvedAllObjects)
    {
        /* use the TIAction handling for the object's message role */
        return delegated TIAction(obj, whichMessageObject,
                                  resolvedAllObjects);
    }

    /* the question phrase: the other part and the infinitive */
    getQuestionInf(which)
    {
        local objs = [];

        /* asking for the topic: include the object */
        if (which == whichMessageTopic && getDobj() != nil)
            objs = [deVerbPhrase.objPhrase(objSpec(whichMessageObject),
                                           getDobj(), nil, nil)];

        return deVerbPhrase.build(parsedVerbPhrase, objs, 'inf', gActor);
    }

    /* build the verb phrase with the object and the topic */
    buildVerbPhrase(form, ctx)
    {
        local dobj = getDobj();
        local objPh, topPh;
        local ret;

        if (ctx == nil)
            ctx = defaultGetVerbPhraseContext;

        objPh = (dobj == nil ? nil
                 : deVerbPhrase.objPhrase(objSpec(whichMessageObject), dobj,
                                          ctx, nil));
        topPh = deVerbPhrase.objPhrase(objSpec(whichMessageTopic), nil, nil,
                                       getTopic().getTopicText().toLower());

        ret = deVerbPhrase.build(
            parsedVerbPhrase,
            whichMessageTopic == DirectObject ? [topPh, objPh] : [objPh,
                topPh],
            form, gActor);

        ctx.setPronounObj(dobj);
        return ret;
    }
;

/* ------------------------------------------------------------------------ */
/*
 *   Verbs.
 *
 *   The actual body of each of our verbs is defined in the main
 *   language-independent part of the library.  We only define the
 *   language-specific grammar rules here.
 */

VerbRule(Take)
    ('nimm' | 'nehme' | 'nehm' | 'hol' | 'hole') dobjList
    | ('nimm' | 'nehme' | 'nehm' | 'heb' | 'hebe') dobjList 'auf'
    | dobjList ('nehmen' | 'aufnehmen' | 'aufheben' | 'holen')
    : TakeAction
    verbPhrase = 'nehmen/nimmst/nimmt (akk was)'
;

VerbRule(TakeFrom)
    ('nimm' | 'nehme' | 'nehm' | 'hol' | 'hole') dobjList
        ('aus' | 'von' | 'vom') singleIobj
        ('heraus' | 'raus' | 'herunter' | 'runter' | )
    | dobjList ('aus' | 'von' | 'vom') singleIobj
        ('nehmen' | 'holen' | 'herausnehmen' | 'rausnehmen'
         | 'herunternehmen' | 'runternehmen')
    : TakeFromAction
    verbPhrase = 'nehmen/nimmst/nimmt (akk was) (aus dat woraus)'
;

VerbRule(Remove)
    ('entfern' | 'entferne') dobjList
    | dobjList 'entfernen'
    : RemoveAction
    verbPhrase = 'entfernen/entfernst/entfernt (akk was)'
;

VerbRule(Drop)
    ('lass' | 'lasse') dobjList 'fallen'
    | ('leg' | 'lege' | 'stell' | 'stelle' | 'setz' | 'setze') dobjList 'ab'
    | ('wirf' | 'werf' | 'werfe') dobjList 'weg'
    | dobjList ('ablegen' | 'abstellen' | 'absetzen' | 'wegwerfen'
                | 'fallenlassen')
    | dobjList 'fallen' 'lassen'
    : DropAction
    verbPhrase = 'ab|legen/legst/legt (akk was)'
;

VerbRule(Examine)
    ('untersuche' | 'untersuch' | 'betrachte' | 'betracht' | 'x' | 'u'
     | 'b') dobjList
    | ('schau' | 'schaue' | 'sieh' | 'seh' | 'sehe' | 'guck' | 'gucke'
       | 'l') dobjList 'an'
    | dobjList ('untersuchen' | 'betrachten' | 'ansehen' | 'anschauen'
                | 'angucken')
    : ExamineAction
    verbPhrase = 'untersuchen/untersuchst/untersucht (akk was)'
;

VerbRule(Read)
    ('lies' | 'lese' | 'les') dobjList
    | dobjList ('lesen' | 'durchlesen')
    : ReadAction
    verbPhrase = 'lesen/liest/liest (akk was)'
;

VerbRule(LookIn)
    ('schau' | 'schaue' | 'sieh' | 'seh' | 'sehe' | 'guck' | 'gucke'
     | 'blick' | 'blicke' | 'l') ('in' | 'ins') dobjList
        ('hinein' | 'rein' | )
    | ('in' | 'ins') dobjList ('schauen' | 'sehen' | 'gucken' | 'blicken'
                               | 'hineinschauen' | 'reinschauen')
    : LookInAction
    verbPhrase = 'schauen/schaust/schaut (in akk worein)'
;

VerbRule(Search)
    ('durchsuche' | 'durchsuch' | 'durchwühle' | 'durchwuehle') dobjList
    | dobjList ('durchsuchen' | 'durchwühlen')
    : SearchAction
    verbPhrase = 'durchsuchen/durchsuchst/durchsucht (akk was)'
;

VerbRule(LookThrough)
    ('schau' | 'schaue' | 'sieh' | 'seh' | 'sehe' | 'guck' | 'gucke'
     | 'blick' | 'blicke' | 'l') ('durch' | 'durchs') dobjList
    | ('durch' | 'durchs') dobjList ('schauen' | 'sehen' | 'gucken'
                                     | 'blicken')
    : LookThroughAction
    verbPhrase = 'schauen/schaust/schaut (durch akk wodurch)'
;

VerbRule(LookUnder)
    ('schau' | 'schaue' | 'sieh' | 'seh' | 'sehe' | 'guck' | 'gucke'
     | 'blick' | 'blicke' | 'l') 'unter' dobjList
    | 'unter' dobjList ('schauen' | 'sehen' | 'gucken' | 'blicken')
    : LookUnderAction
    verbPhrase = 'schauen/schaust/schaut (unter akk worunter)'
;

VerbRule(LookBehind)
    ('schau' | 'schaue' | 'sieh' | 'seh' | 'sehe' | 'guck' | 'gucke'
     | 'blick' | 'blicke' | 'l') 'hinter' dobjList
    | 'hinter' dobjList ('schauen' | 'sehen' | 'gucken' | 'blicken')
    : LookBehindAction
    verbPhrase = 'schauen/schaust/schaut (hinter akk wohinter)'
;

VerbRule(Feel)
    ('berühr' | 'berühre' | 'beruehr' | 'beruehre' | 'betaste' | 'betast'
     | 'fühl' | 'fühle' | 'fuehl' | 'fuehle') dobjList
    | ('fass' | 'fasse' | 'tast' | 'taste') dobjList 'an'
    | dobjList ('berühren' | 'anfassen' | 'betasten' | 'fühlen')
    : FeelAction
    verbPhrase = 'berühren/berührst/berührt (akk was)'
;

VerbRule(Taste)
    ('schmeck' | 'schmecke' | 'koste' | 'kost' | 'probier' | 'probiere')
        dobjList
    | ('leck' | 'lecke') 'an' dobjList
    | dobjList ('schmecken' | 'kosten' | 'probieren')
    : TasteAction
    verbPhrase = 'kosten/kostest/kostet (akk was)'
;

VerbRule(Smell)
    ('riech' | 'rieche' | 'schnupper' | 'schnuppere' | 'schnüffel'
     | 'schnüffle') ('an' | 'am' | ) dobjList
    | ('an' | 'am' | ) dobjList ('riechen' | 'schnuppern')
    : SmellAction
    verbPhrase = 'riechen/riechst/riecht (an dat woran)'

    noMatch(msgObj, actor, txt) { msgObj.noMatchNotAware(actor, txt); }
;

VerbRule(SmellImplicit)
    'riech' | 'rieche' | 'schnupper' | 'schnuppere' | 'riechen'
    : SmellImplicitAction
    verbPhrase = 'riechen/riechst/riecht'
;

VerbRule(ListenTo)
    ('hör' | 'höre' | 'hoer' | 'hoere' | 'horch' | 'horche' | 'lausch'
     | 'lausche') dobjList ('zu' | )
    | ('horch' | 'horche' | 'lausch' | 'lausche') ('an' | 'am') dobjList
    | ('hör' | 'höre' | 'hoer' | 'hoere') ('dir' | ) dobjList 'an'
    | dobjList ('zuhören' | 'anhören' | 'hören' | 'belauschen')
    : ListenToAction
    verbPhrase = 'zu|hören/hörst/hört (dat wem)'

    noMatch(msgObj, actor, txt) { msgObj.noMatchNotAware(actor, txt); }
;

VerbRule(ListenImplicit)
    'hör' | 'höre' | 'hoer' | 'hoere' | 'horch' | 'horche' | 'lausch'
    | 'lausche' | ('hör' | 'höre' | 'hoer' | 'hoere') 'zu' | 'hören'
    | 'lauschen'
    : ListenImplicitAction
    verbPhrase = 'lauschen/lauschst/lauscht'
;

VerbRule(PutIn)
    ('leg' | 'lege' | 'steck' | 'stecke' | 'stell' | 'stelle' | 'tu'
     | 'tue' | 'pack' | 'packe' | 'gib' | 'gebe') dobjList
        ('in' | 'ins') singleIobj ('hinein' | 'rein' | )
    | dobjList ('in' | 'ins') singleIobj
        ('legen' | 'stecken' | 'stellen' | 'tun' | 'packen' | 'geben')
    : PutInAction
    verbPhrase = 'legen/legst/legt (akk was) (in akk wohin)'
    askIobjResponseProd = inSingleNoun
;

VerbRule(PutOn)
    ('leg' | 'lege' | 'stell' | 'stelle' | 'setz' | 'setze' | 'tu'
     | 'tue') dobjList ('auf' | 'aufs') singleIobj
    | dobjList ('auf' | 'aufs') singleIobj
        ('legen' | 'stellen' | 'setzen' | 'tun')
    : PutOnAction
    verbPhrase = 'legen/legst/legt (akk was) (auf akk worauf)'
    askIobjResponseProd = onSingleNoun
;

VerbRule(PutUnder)
    ('leg' | 'lege' | 'steck' | 'stecke' | 'stell' | 'stelle' | 'schieb'
     | 'schiebe' | 'tu' | 'tue') dobjList 'unter' singleIobj
    | dobjList 'unter' singleIobj ('legen' | 'stecken' | 'stellen'
                                   | 'schieben' | 'tun')
    : PutUnderAction
    verbPhrase = 'legen/legst/legt (akk was) (unter akk worunter)'
;

VerbRule(PutBehind)
    ('leg' | 'lege' | 'steck' | 'stecke' | 'stell' | 'stelle' | 'schieb'
     | 'schiebe' | 'tu' | 'tue') dobjList 'hinter' singleIobj
    | dobjList 'hinter' singleIobj ('legen' | 'stecken' | 'stellen'
                                    | 'schieben' | 'tun')
    : PutBehindAction
    verbPhrase = 'legen/legst/legt (akk was) (hinter akk wohinter)'
;

VerbRule(PutInWhat)
    [badness 500] ('steck' | 'stecke' | 'tu' | 'tue' | 'pack' | 'packe')
        dobjList ('hinein' | 'rein' | )
    : PutInAction
    verbPhrase = 'legen/legst/legt (akk was) (in akk wohin)'
    construct()
    {
        iobjMatch = new EmptyNounPhraseProd();
        iobjMatch.responseProd = inSingleNoun;
    }
;

VerbRule(Wear)
    ('zieh' | 'ziehe' | 'leg' | 'lege') dobjList 'an'
    | ('setz' | 'setze') dobjList 'auf'
    | ('trag' | 'trage') dobjList
    | dobjList ('anziehen' | 'anlegen' | 'aufsetzen' | 'tragen')
    : WearAction
    verbPhrase = 'an|ziehen/ziehst/zieht (akk was)'
;

VerbRule(Doff)
    ('zieh' | 'ziehe') dobjList ('aus' | 'ab')
    | ('nimm' | 'nehme' | 'nehm' | 'setz' | 'setze') dobjList 'ab'
    | dobjList ('ausziehen' | 'abnehmen' | 'absetzen')
    : DoffAction
    verbPhrase = 'aus|ziehen/ziehst/zieht (akk was)'
;

VerbRule(Kiss)
    ('küss' | 'küsse' | 'kuess' | 'kuesse') singleDobj
    | singleDobj 'küssen'
    : KissAction
    verbPhrase = 'küssen/küsst/küsst (akk wen)'
;

VerbRule(AskFor)
    ('bitt' | 'bitte' | 'frag' | 'frage') singleDobj 'um' singleTopic
    | singleDobj 'um' singleTopic ('bitten' | 'fragen')
    : AskForAction
    verbPhrase = 'bitten/bittest/bittet (akk wen) (um akk worum)'
    omitIobjInDobjQuery = true
    askDobjResponseProd = singleNoun
    askIobjResponseProd = forSingleNoun
;

VerbRule(AskWhomFor)
    ('bitt' | 'bitte') 'um' singleTopic
    : AskForAction
    verbPhrase = 'bitten/bittest/bittet (akk wen) (um akk worum)'
    omitIobjInDobjQuery = true
    construct()
    {
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = singleNoun;
    }
;

VerbRule(AskAbout)
    ('frag' | 'frage' | 'f') singleDobj ('nach' | 'über' | 'ueber')
        singleTopic
    | singleDobj ('nach' | 'über' | 'ueber') singleTopic ('fragen'
                                                          | 'befragen')
    | ('befrag' | 'befrage') singleDobj ('zu' | 'zum' | 'zur' | 'über'
                                         | 'ueber') singleTopic
    : AskAboutAction
    verbPhrase = 'fragen/fragst/fragt (akk wen) (nach dat wonach)'
    omitIobjInDobjQuery = true
    askDobjResponseProd = singleNoun
;

VerbRule(AskAboutImplicit)
    'f' singleTopic
    | ('frag' | 'frage' | 'f') 'nach' singleTopic
    : AskAboutAction
    verbPhrase = 'fragen/fragst/fragt (akk wen) (nach dat wonach)'
    omitIobjInDobjQuery = true
    construct()
    {
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = singleNoun;
    }
;

VerbRule(AskAboutWhat)
    [badness 500] ('frag' | 'frage' | 'befrag' | 'befrage') singleDobj
    : AskAboutAction
    verbPhrase = 'fragen/fragst/fragt (akk wen) (nach dat wonach)'
    askDobjResponseProd = singleNoun
    omitIobjInDobjQuery = true
    construct()
    {
        topicMatch = new EmptyNounPhraseProd();
        topicMatch.responseProd = aboutTopicPhrase;
    }
;


VerbRule(TellAbout)
    ('erzähl' | 'erzähle' | 'erzaehl' | 'erzaehle' | 'e') singleDobj
        ('von' | 'vom' | 'über' | 'ueber') singleTopic
    | ('berichte' | 'bericht') singleDobj ('von' | 'vom' | 'über'
                                           | 'ueber') singleTopic
    : TellAboutAction
    verbPhrase = 'erzählen/erzählst/erzählt (dat wem) (von dat wovon)'
    askDobjResponseProd = singleNoun
    omitIobjInDobjQuery = true
;

VerbRule(TellAboutImplicit)
    'e' singleTopic
    | ('erzähl' | 'erzähle' | 'erzaehl' | 'erzaehle' | 'e') ('von' | 'vom'
        | 'über' | 'ueber') singleTopic
    : TellAboutAction
    verbPhrase = 'erzählen/erzählst/erzählt (dat wem) (von dat wovon)'
    omitIobjInDobjQuery = true
    construct()
    {
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = singleNoun;
    }
;

VerbRule(TellAboutWhat)
    [badness 500] ('erzähl' | 'erzähle' | 'erzaehl' | 'erzaehle')
        singleDobj
    : TellAboutAction
    verbPhrase = 'erzählen/erzählst/erzählt (dat wem) (von dat wovon)'
    askDobjResponseProd = singleNoun
    omitIobjInDobjQuery = true
    construct()
    {
        topicMatch = new EmptyNounPhraseProd();
        topicMatch.responseProd = aboutTopicPhrase;
    }
;

VerbRule(AskVague)
    [badness 500] ('frag' | 'frage') singleDobj singleTopic
    : AskVagueAction
    verbPhrase = 'fragen/fragst/fragt (akk wen)'
;

VerbRule(TellVague)
    [badness 500] ('erzähl' | 'erzähle' | 'erzaehl' | 'erzaehle')
        singleDobj singleTopic
    : AskVagueAction
    verbPhrase = 'erzählen/erzählst/erzählt (dat wem)'
;

VerbRule(TalkTo)
    ('rede' | 'red' | 'sprich' | 'sprech' | 'spreche') 'mit' singleDobj
    | ('sprich' | 'sprech' | 'spreche') singleDobj 'an'
    | ('begrüß' | 'begrüße' | 'begruess' | 'begruesse' | 'grüß' | 'grüße'
       | 'gruess' | 'gruesse') singleDobj
    | 'mit' singleDobj ('reden' | 'sprechen')
    : TalkToAction
    verbPhrase = 'reden/redest/redet (mit dat wem)'
    askDobjResponseProd = singleNoun
;

VerbRule(TalkToWhat)
    [badness 500] 'rede' | 'red' | 'sprich' | 'sprech' | 'spreche'
    : TalkToAction
    verbPhrase = 'reden/redest/redet (mit dat wem)'
    askDobjResponseProd = singleNoun

    construct()
    {
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = withSingleNoun;
    }
;

VerbRule(Topics)
    'themen' | 'gesprächsthemen' | 'topics'
    : TopicsAction
    verbPhrase = 'zeigen/zeigst/zeigt die Themen'
;

VerbRule(Hello)
    ('sag' | 'sage' | ) ('hallo' | 'hi' | 'servus' | 'moin')
    | 'guten' ('tag' | 'morgen' | 'abend')
    | 'grüß' 'gott' | 'gruess' 'gott'
    : HelloAction
    verbPhrase = 'grüßen/grüßt/grüßt'
;

VerbRule(Goodbye)
    ('sag' | 'sage' | ) ('tschüss' | 'tschüs' | 'tschuess' | 'tschues'
                         | 'ciao' | 'bye')
    | ('sag' | 'sage' | ) 'auf' 'wiedersehen'
    | 'wiedersehen'
    : GoodbyeAction
    verbPhrase = 'sagen/sagst/sagt auf Wiedersehen'
;

VerbRule(Yes)
    'ja' | ('sag' | 'sage') 'ja' | 'jawohl'
    : YesAction
    verbPhrase = 'sagen/sagst/sagt ja'
;

VerbRule(No)
    'nein' | ('sag' | 'sage') 'nein'
    : NoAction
    verbPhrase = 'sagen/sagst/sagt nein'
;

VerbRule(Yell)
    'schrei' | 'schreie' | 'brüll' | 'brülle' | 'bruell' | 'bruelle'
    | 'ruf' | 'rufe' | 'schreien' | 'brüllen'
    : YellAction
    verbPhrase = 'schreien/schreist/schreit'
;

VerbRule(GiveTo)
    ('gib' | 'gebe' | 'überreich' | 'überreiche' | 'ueberreiche'
     | 'biete' | 'biet') dobjList ('an' | 'zu') singleIobj
    | dobjList ('an' | 'zu') singleIobj ('geben' | 'überreichen')
    : GiveToAction
    verbPhrase = 'geben/gibst/gibt (akk was) (dat wem)'
    askIobjResponseProd = toSingleNoun
;

VerbRule(GiveToType2)
    ('gib' | 'gebe' | 'überreich' | 'überreiche' | 'ueberreiche'
     | 'biete' | 'biet') singleIobj dobjList ('an' | )
    | singleIobj dobjList ('geben' | 'überreichen' | 'anbieten')
    : GiveToAction
    verbPhrase = 'geben/gibst/gibt (akk was) (dat wem)'
    askIobjResponseProd = toSingleNoun

    isPrepositionalPhrasing = nil

    /* the recipient comes first; see rankByObjectOrder */
    deRecipientFirst = true
;

/* the thing first, without a preposition: "gib den Ball der Wache" */
VerbRule(GiveToType3)
    ('gib' | 'gebe' | 'überreich' | 'überreiche' | 'ueberreiche')
    dobjList singleIobj
    : GiveToAction
    verbPhrase = 'geben/gibst/gibt (akk was) (dat wem)'
    askIobjResponseProd = toSingleNoun

    isPrepositionalPhrasing = nil
;

VerbRule(GiveToWhom)
    ('gib' | 'gebe' | 'überreich' | 'überreiche' | 'ueberreiche')
        dobjList
    : GiveToAction
    verbPhrase = 'geben/gibst/gibt (akk was) (dat wem)'
    construct()
    {
        iobjMatch = new ImpliedActorNounPhraseProd();
        iobjMatch.responseProd = toSingleNoun;
    }
;

VerbRule(ShowTo)
    ('zeig' | 'zeige') dobjList singleIobj
    | dobjList singleIobj 'zeigen'
    : ShowToAction
    verbPhrase = 'zeigen/zeigst/zeigt (akk was) (dat wem)'
    askIobjResponseProd = toSingleNoun

    /* only the word order tells the objects apart */
    isPrepositionalPhrasing = nil
;

VerbRule(ShowToType2)
    ('zeig' | 'zeige') singleIobj dobjList
    | singleIobj dobjList 'zeigen'
    : ShowToAction
    verbPhrase = 'zeigen/zeigst/zeigt (akk was) (dat wem)'
    askIobjResponseProd = toSingleNoun

    isPrepositionalPhrasing = nil

    /* the recipient comes first; see rankByObjectOrder */
    deRecipientFirst = true
;

VerbRule(ShowToWhom)
    ('zeig' | 'zeige') dobjList ('vor' | )
    : ShowToAction
    verbPhrase = 'zeigen/zeigst/zeigt (akk was) (dat wem)'
    construct()
    {
        iobjMatch = new ImpliedActorNounPhraseProd();
        iobjMatch.responseProd = toSingleNoun;
    }
;

VerbRule(Throw)
    ('wirf' | 'werf' | 'werfe' | 'schmeiß' | 'schmeiss' | 'schmeiße'
     | 'schmeisse') dobjList
    | dobjList ('werfen' | 'schmeißen')
    : ThrowAction
    verbPhrase = 'werfen/wirfst/wirft (akk was)'
;

VerbRule(ThrowAt)
    ('wirf' | 'werf' | 'werfe' | 'schmeiß' | 'schmeiss' | 'schmeiße'
     | 'schmeisse') dobjList ('nach' | 'auf' | 'aufs' | 'gegen')
        singleIobj
    | dobjList ('nach' | 'auf' | 'aufs' | 'gegen') singleIobj
        ('werfen' | 'schmeißen')
    : ThrowAtAction
    verbPhrase = 'werfen/wirfst/wirft (akk was) (nach dat wonach)'
    askIobjResponseProd = atSingleNoun
;

VerbRule(ThrowTo)
    ('wirf' | 'werf' | 'werfe') dobjList ('zu' | 'zum' | 'zur')
        singleIobj ('hin' | 'hinüber' | 'rüber' | )
    : ThrowToAction
    verbPhrase = 'zu|werfen/wirfst/wirft (akk was) (dat wem)'
    askIobjResponseProd = toSingleNoun
;

VerbRule(ThrowToType2)
    ('wirf' | 'werf' | 'werfe') singleIobj dobjList 'zu'
    | singleIobj dobjList 'zuwerfen'
    : ThrowToAction
    verbPhrase = 'zu|werfen/wirfst/wirft (akk was) (dat wem)'
    askIobjResponseProd = toSingleNoun

    isPrepositionalPhrasing = nil
;

VerbRule(ThrowDir)
    ('wirf' | 'werf' | 'werfe' | 'schmeiß' | 'schmeiss' | 'schmeiße'
     | 'schmeisse') dobjList ('nach' | ) singleDir
    : ThrowDirAction
    verbPhrase = ('werfen/wirfst/wirft ' + dirMatch.dir.travelPhrase
                  + ' (akk was)')
;

/* a special rule for THROW DOWN <dobj> */
VerbRule(ThrowDirDown)
    ('wirf' | 'werf' | 'werfe') ('runter' | 'hinunter' | 'herunter')
        dobjList
    : ThrowDirAction
    verbPhrase = 'werfen/wirfst/wirft nach unten (akk was)'

    getDirection() { return downDirection; }
;

VerbRule(Follow)
    ('folg' | 'folge' | 'verfolg' | 'verfolge') singleDobj
    | singleDobj ('folgen' | 'verfolgen')
    | ('geh' | 'gehe') singleDobj 'nach'
    : FollowAction
    verbPhrase = 'folgen/folgst/folgt (dat wem)'
    askDobjResponseProd = singleNoun
;

VerbRule(Attack)
    ('greif' | 'greife') singleDobj 'an'
    | ('attackier' | 'attackiere' | 'schlag' | 'schlage' | 'hau' | 'haue'
       | 'tritt' | 'trete' | 'töte' | 'toete' | 'töt' | 'bekämpf'
       | 'bekämpfe' | 'bekaempfe') singleDobj
    | singleDobj ('angreifen' | 'attackieren' | 'schlagen' | 'töten'
                  | 'bekämpfen')
    : AttackAction
    verbPhrase = 'an|greifen/greifst/greift (akk wen)'
    askDobjResponseProd = singleNoun
;

VerbRule(AttackWith)
    ('greif' | 'greife') singleDobj 'mit' singleIobj 'an'
    | ('attackier' | 'attackiere' | 'schlag' | 'schlage' | 'hau' | 'haue'
       | 'töte' | 'toete' | 'töt' | 'bekämpf' | 'bekämpfe' | 'bekaempfe')
        singleDobj 'mit' singleIobj
    | singleDobj 'mit' singleIobj ('angreifen' | 'attackieren'
                                   | 'schlagen' | 'töten' | 'bekämpfen')
    : AttackWithAction
    verbPhrase = 'an|greifen/greifst/greift (akk wen) (mit dat womit)'
    askDobjResponseProd = singleNoun
    askIobjResponseProd = withSingleNoun
;

VerbRule(Inventory)
    'i' | 'inv' | 'inventar' | 'inventur' | 'besitz'
    : InventoryAction
    verbPhrase = 'prüfen/prüfst/prüft das Inventar'
;

VerbRule(InventoryTall)
    ('i' | 'inv' | 'inventar') ('lang' | 'hoch' | 'tall')
    : InventoryTallAction
    verbPhrase = 'zeigen/zeigst/zeigt das Inventar als Liste'
;

VerbRule(InventoryWide)
    ('i' | 'inv' | 'inventar') ('breit' | 'wide')
    : InventoryWideAction
    verbPhrase = 'zeigen/zeigst/zeigt das Inventar als Satz'
;

VerbRule(Wait)
    'z' | 'warte' | 'wart' | 'warten'
    : WaitAction
    verbPhrase = 'warten/wartest/wartet'
;

VerbRule(Look)
    'schau' | 'schaue' | 'l' | 'umschauen' | 'umsehen'
    | ('schau' | 'schaue' | 'sieh' | 'seh' | 'sehe' | 'guck' | 'gucke')
      ('dich' | 'mich' | ) ('um' | 'umher')
    : LookAction
    verbPhrase = 'umher|schauen/schaust/schaut'
;

VerbRule(Quit)
    'ende' | 'beenden' | 'beende' | 'schluss' | 'q' | 'quit'
    : QuitAction
    verbPhrase = 'beenden/beendest/beendet das Spiel'
;

VerbRule(Again)
    'g' | 'nochmal' | 'noch' 'mal' | 'nochmals' | 'wiederhole'
    | 'wiederholen'
    : AgainAction
    verbPhrase = 'wiederholen/wiederholst/wiederholt den letzten Befehl'
;

VerbRule(Footnote)
    ('fußnote' | 'fussnote' | 'anmerkung' | 'footnote' | 'note')
        singleNumber
    : FootnoteAction
    verbPhrase = 'zeigen/zeigst/zeigt eine Fußnote'
;

VerbRule(FootnotesFull)
    ('fußnoten' | 'fussnoten' | 'footnotes') ('alle' | 'full')
    : FootnotesFullAction
    verbPhrase = 'zeigen/zeigst/zeigt alle Fußnoten'
;

VerbRule(FootnotesMedium)
    ('fußnoten' | 'fussnoten' | 'footnotes') ('mittel' | 'medium')
    : FootnotesMediumAction
    verbPhrase = 'zeigen/zeigst/zeigt neue Fußnoten'
;

VerbRule(FootnotesOff)
    ('fußnoten' | 'fussnoten' | 'footnotes') ('aus' | 'off')
    : FootnotesOffAction
    verbPhrase = 'verbergen/verbirgst/verbirgt die Fußnoten'
;

VerbRule(FootnotesStatus)
    'fußnoten' | 'fussnoten' | 'footnotes'
    : FootnotesStatusAction
    verbPhrase = 'zeigen/zeigst/zeigt die Einstellung der Fußnoten'
;

VerbRule(TipsOn)
    ('tipps' | 'tips') ('ein' | 'an' | 'on')
    : TipModeAction

    stat_ = true

    verbPhrase = 'ein|schalten/schaltest/schaltet die Tipps'
;

VerbRule(TipsOff)
    ('tipps' | 'tips') ('aus' | 'off')
    : TipModeAction

    stat_ = nil

    verbPhrase = 'aus|schalten/schaltest/schaltet die Tipps'
;

VerbRule(Verbose)
    'ausführlich' | 'ausfuehrlich' | 'lang' | 'verbose'
    : VerboseAction
    verbPhrase = 'wechseln/wechselst/wechselt in den ausführlichen Modus'
;

VerbRule(Terse)
    'knapp' | 'kurz' | 'brief' | 'terse'
    : TerseAction
    verbPhrase = 'wechseln/wechselst/wechselt in den knappen Modus'
;

VerbRule(Score)
    'punkte' | 'punktestand' | 'score'
    : ScoreAction
    verbPhrase = 'zeigen/zeigst/zeigt den Punktestand'
;

VerbRule(FullScore)
    'alle' 'punkte' | 'volle' 'punkte' | 'punkte' 'komplett' | 'fullscore'
    | 'full' 'score'
    : FullScoreAction
    verbPhrase = 'zeigen/zeigst/zeigt den vollen Punktestand'
;

VerbRule(Notify)
    'hinweise' | 'notify'
    : NotifyAction
    verbPhrase = 'zeigen/zeigst/zeigt die Einstellung der Hinweise'
;

VerbRule(NotifyOn)
    ('hinweise' | 'notify') ('ein' | 'an' | 'on')
    : NotifyOnAction
    verbPhrase = 'ein|schalten/schaltest/schaltet die Hinweise'
;

VerbRule(NotifyOff)
    ('hinweise' | 'notify') ('aus' | 'off')
    : NotifyOffAction
    verbPhrase = 'aus|schalten/schaltest/schaltet die Hinweise'
;

VerbRule(Save)
    'speichern' | 'speichere' | 'sichern' | 'sichere' | 'save'
    : SaveAction
    verbPhrase = 'speichern/speicherst/speichert das Spiel'
;

VerbRule(SaveString)
    ('speichern' | 'speichere' | 'speicher' | 'sichern' | 'sichere'
     | 'save') quotedStringPhrase->fname_
    : SaveStringAction
    verbPhrase = 'speichern/speicherst/speichert das Spiel'
;

VerbRule(Restore)
    'laden' | 'lade' | 'restore'
    : RestoreAction
    verbPhrase = 'laden/lädst/lädt einen Spielstand'
;

VerbRule(RestoreString)
    ('laden' | 'lade' | 'lad' | 'restore') quotedStringPhrase->fname_
    : RestoreStringAction
    verbPhrase = 'laden/lädst/lädt einen Spielstand'
;

VerbRule(SaveDefaults)
    ('speichern' | 'speichere' | 'speicher' | 'save')
        ('voreinstellungen' | 'defaults')
    : SaveDefaultsAction
    verbPhrase = 'speichern/speicherst/speichert die Voreinstellungen'
;

VerbRule(RestoreDefaults)
    ('laden' | 'lade' | 'lad' | 'restore')
        ('voreinstellungen' | 'defaults')
    : RestoreDefaultsAction
    verbPhrase = 'laden/lädst/lädt die Voreinstellungen'
;

VerbRule(Restart)
    'neustart' | 'neustarten' | 'neu' 'starten' | 'restart'
    : RestartAction
    verbPhrase = 'neu|starten/startest/startet das Spiel'
;

VerbRule(Pause)
    'pause' | 'pausieren'
    : PauseAction
    verbPhrase = 'an|halten/hältst/hält die Geschichte'
;

VerbRule(Undo)
    'undo' | 'rückgängig' | 'zurücknehmen' | ('nimm' | 'nehme') 'zurück'
    : UndoAction
    verbPhrase = 'zurück|nehmen/nimmst/nimmt den letzten Zug'
;

VerbRule(Version)
    'version'
    : VersionAction
    verbPhrase = 'zeigen/zeigst/zeigt die Version'
;

VerbRule(Credits)
    'danksagung' | 'danksagungen' | 'mitwirkende' | 'credits'
    : CreditsAction
    verbPhrase = 'zeigen/zeigst/zeigt die Danksagung'
;

VerbRule(About)
    'info' | 'über' 'das' 'spiel' | 'ueber' 'das' 'spiel' | 'about'
    : AboutAction
    verbPhrase = 'zeigen/zeigst/zeigt die Informationen zur Geschichte'
;

VerbRule(Script)
    ('mitschrift' | 'skript' | 'script') ('ein' | 'an' | 'on' | )
    : ScriptAction
    verbPhrase = 'beginnen/beginnst/beginnt die Mitschrift'
;

VerbRule(ScriptString)
    ('mitschrift' | 'skript' | 'script') quotedStringPhrase->fname_
    : ScriptStringAction
    verbPhrase = 'beginnen/beginnst/beginnt die Mitschrift'
;

VerbRule(ScriptOff)
    ('mitschrift' | 'skript' | 'script') ('aus' | 'off') | 'unscript'
    : ScriptOffAction
    verbPhrase = 'beenden/beendest/beendet die Mitschrift'
;

VerbRule(Record)
    ('aufzeichnung' | 'aufzeichnen' | 'record') ('ein' | 'an' | 'on' | )
    : RecordAction
    verbPhrase = 'auf|zeichnen/zeichnest/zeichnet die Befehle'
;

VerbRule(RecordString)
    ('aufzeichnung' | 'aufzeichnen' | 'record') quotedStringPhrase->fname_
    : RecordStringAction
    verbPhrase = 'auf|zeichnen/zeichnest/zeichnet die Befehle'
;

VerbRule(RecordEvents)
    ('aufzeichnung' | 'aufzeichnen' | 'record') ('ereignisse' | 'events')
        ('ein' | 'an' | 'on' | )
    : RecordEventsAction
    verbPhrase = 'auf|zeichnen/zeichnest/zeichnet die Ereignisse'
;

VerbRule(RecordEventsString)
    ('aufzeichnung' | 'aufzeichnen' | 'record') ('ereignisse' | 'events')
        quotedStringPhrase->fname_
    : RecordEventsStringAction
    verbPhrase = 'auf|zeichnen/zeichnest/zeichnet die Ereignisse'
;

VerbRule(RecordOff)
    ('aufzeichnung' | 'aufzeichnen' | 'record') ('aus' | 'off')
    : RecordOffAction
    verbPhrase = 'beenden/beendest/beendet die Aufzeichnung'
;

VerbRule(ReplayString)
    ('abspielen' | 'replay') ('leise'->quiet_ | 'quiet'->quiet_
                              | 'durchgehend'->nonstop_
                              | 'nonstop'->nonstop_ | )
        (quotedStringPhrase->fname_ | )
    : ReplayStringAction
    verbPhrase = 'ab|spielen/spielst/spielt die Aufzeichnung'

    scriptOptionFlags = ((quiet_ != nil ? ScriptFileQuiet : 0)
                         | (nonstop_ != nil ? ScriptFileNonstop : 0))
;
VerbRule(ReplayQuiet)
    'rq' (quotedStringPhrase->fname_ | )
    : ReplayStringAction

    scriptOptionFlags = ScriptFileQuiet
;

VerbRule(VagueTravel)
    'geh' | 'gehe' | 'lauf' | 'laufe' | 'gehen' | 'laufen'
    : VagueTravelAction
    verbPhrase = 'gehen/gehst/geht'
;

VerbRule(Travel)
    ('geh' | 'gehe' | 'lauf' | 'laufe' | 'renn' | 'renne' | 'fahr'
     | 'fahre') ('nach' | ) singleDir
    | singleDir
    | ('nach' | ) singleDir ('gehen' | 'laufen' | 'rennen' | 'fahren')
    : TravelAction
    verbPhrase = ('gehen/gehst/geht ' + dirMatch.dir.travelPhrase)
;

/*
 *   Create a TravelVia subclass merely so we can supply a verbPhrase.
 *   (The parser looks for subclasses of each specific Action class to find
 *   its verb phrase, since the language-specific Action definitions are
 *   always in the language module's 'grammar' subclasses.  We don't need
 *   an actual grammar rule, since this isn't an input-able verb, so we
 *   merely need to create a regular subclass in order for the verbPhrase
 *   to get found.)  
 */
class EnTravelVia: TravelViaAction
    verbPhrase = 'benutzen/benutzt/benutzt (akk was)'
;

VerbRule(Port)
    ('geh' | 'gehe') ('nach' | 'richtung' | ) ('backbord' | 'bb')
    : PortAction
    dirMatch: DirectionProd { dir = portDirection }
    verbPhrase = 'gehen/gehst/geht nach Backbord'
;

VerbRule(Starboard)
    ('geh' | 'gehe') ('nach' | 'richtung' | ) ('steuerbord' | 'stb')
    : StarboardAction
    dirMatch: DirectionProd { dir = starboardDirection }
    verbPhrase = 'gehen/gehst/geht nach Steuerbord'
;

VerbRule(In)
    'eintreten' | 'hineingehen' | 'reingehen' | ('tritt' | 'trete') 'ein'
    : InAction
    dirMatch: DirectionProd { dir = inDirection }
    verbPhrase = 'hinein|gehen/gehst/geht'
;

VerbRule(Out)
    'verlassen' | 'hinausgehen' | 'rausgehen' | 'aussteigen'
    | ('steig' | 'steige') 'aus'
    : OutAction
    dirMatch: DirectionProd { dir = outDirection }
    verbPhrase = 'hinaus|gehen/gehst/geht'
;

VerbRule(GoThrough)
    ('geh' | 'gehe' | 'lauf' | 'laufe' | 'kriech' | 'krieche' | 'kletter'
     | 'klettere') ('durch' | 'durchs') singleDobj ('hindurch' | )
    | ('durch' | 'durchs') singleDobj ('gehen' | 'laufen' | 'kriechen')
    | ('durchquer' | 'durchquere') singleDobj
    : GoThroughAction
    verbPhrase = 'gehen/gehst/geht (durch akk wodurch)'
    askDobjResponseProd = singleNoun
;

VerbRule(Enter)
    ('betritt' | 'betrete' | 'betret') singleDobj
    | ('geh' | 'gehe' | 'lauf' | 'laufe' | 'kriech' | 'krieche')
        ('in' | 'ins') singleDobj
        ('hinein' | 'rein' | )
    | ('in' | 'ins') singleDobj ('gehen' | 'laufen' | 'kriechen')
    | singleDobj ('betreten' | 'hineingehen')
    : EnterAction
    verbPhrase = 'betreten/betrittst/betritt (akk was)'
    askDobjResponseProd = singleNoun
;

VerbRule(GoBack)
    'zurück' | ('geh' | 'gehe') 'zurück' | 'zurückgehen'
    : GoBackAction
    verbPhrase = 'zurück|gehen/gehst/geht'
;

VerbRule(Dig)
    ('grab' | 'grabe' | 'buddel' | 'buddle' | 'buddele') ('in' | 'im')
        singleDobj
    | ('in' | 'im') singleDobj ('graben' | 'buddeln')
    : DigAction
    verbPhrase = 'graben/gräbst/gräbt (in dat worin)'
    askDobjResponseProd = inSingleNoun
;

VerbRule(DigWith)
    ('grab' | 'grabe' | 'buddel' | 'buddle' | 'buddele') ('in' | 'im')
        singleDobj 'mit' singleIobj
    | ('in' | 'im') singleDobj 'mit' singleIobj ('graben' | 'buddeln')
    : DigWithAction
    verbPhrase = 'graben/gräbst/gräbt (in dat worin) (mit dat womit)'
    omitIobjInDobjQuery = true
    askDobjResponseProd = inSingleNoun
    askIobjResponseProd = withSingleNoun
;

VerbRule(Jump)
    'spring' | 'springe' | 'hüpf' | 'hüpfe' | 'huepf' | 'huepfe'
    | 'springen' | 'hüpfen'
    : JumpAction
    verbPhrase = 'springen/springst/springt'
;

VerbRule(JumpOffI)
    ('spring' | 'springe') ('ab' | 'runter' | 'herunter' | 'hinunter')
    | 'abspringen' | 'runterspringen' | 'hinunterspringen'
    : JumpOffIAction
    verbPhrase = 'hinunter|springen/springst/springt'
;

VerbRule(JumpOff)
    ('spring' | 'springe') ('von' | 'vom') singleDobj ('herunter'
        | 'hinunter' | 'runter' | 'ab' | )
    | ('von' | 'vom') singleDobj ('springen' | 'herunterspringen'
                                  | 'hinunterspringen' | 'runterspringen')
    : JumpOffAction
    verbPhrase = 'springen/springst/springt (von dat wovon)'
    askDobjResponseProd = singleNoun
;

VerbRule(JumpOver)
    ('spring' | 'springe' | 'hüpf' | 'hüpfe' | 'huepf' | 'huepfe')
        ('über' | 'ueber' | 'übers') singleDobj ('hinweg' | 'drüber' | )
    | ('überspring' | 'überspringe' | 'ueberspringe') singleDobj
    | ('über' | 'ueber' | 'übers') singleDobj ('springen' | 'hüpfen')
    | singleDobj 'überspringen'
    : JumpOverAction
    verbPhrase = 'springen/springst/springt (über akk worüber)'
    askDobjResponseProd = singleNoun
;

VerbRule(Push)
    ('drück' | 'drücke' | 'drueck' | 'druecke' | 'schieb' | 'schiebe')
        dobjList
    | ('drück' | 'drücke' | 'drueck' | 'druecke') ('auf' | 'aufs')
        dobjList
    | dobjList ('drücken' | 'schieben')
    : PushAction
    verbPhrase = 'drücken/drückst/drückt (akk was)'
;

VerbRule(Pull)
    ('zieh' | 'ziehe') ('an' | 'am' | ) dobjList
    | ('an' | 'am' | ) dobjList 'ziehen'
    : PullAction
    verbPhrase = 'ziehen/ziehst/zieht (an dat woran)'
;

VerbRule(Move)
    ('beweg' | 'bewege' | 'verschieb' | 'verschiebe' | 'rück' | 'rücke'
     | 'rueck' | 'ruecke') dobjList
    | dobjList ('bewegen' | 'verschieben' | 'rücken')
    : MoveAction
    verbPhrase = 'bewegen/bewegst/bewegt (akk was)'
;

VerbRule(MoveTo)
    ('schieb' | 'schiebe' | 'beweg' | 'bewege' | 'rück' | 'rücke'
     | 'rueck' | 'ruecke') dobjList
        ('zu' | 'zum' | 'zur' | 'unter' | 'an' | 'ans') singleIobj
    : MoveToAction
    verbPhrase = 'schieben/schiebst/schiebt (akk was) (zu dat wohin)'
    askIobjResponseProd = toSingleNoun
    omitIobjInDobjQuery = true
;

VerbRule(MoveWith)
    ('beweg' | 'bewege' | 'schieb' | 'schiebe' | 'rück' | 'rücke')
        singleDobj 'mit' singleIobj
    : MoveWithAction
    verbPhrase = 'bewegen/bewegst/bewegt (akk was) (mit dat womit)'
    askDobjResponseProd = singleNoun
    askIobjResponseProd = withSingleNoun
    omitIobjInDobjQuery = true
;

VerbRule(Turn)
    ('dreh' | 'drehe' | 'verdreh' | 'verdrehe') ('an' | 'am' | ) dobjList
    | dobjList ('drehen' | 'verdrehen')
    : TurnAction
    verbPhrase = 'drehen/drehst/dreht (an dat woran)'
;

VerbRule(TurnWith)
    ('dreh' | 'drehe') ('an' | 'am' | ) singleDobj 'mit' singleIobj
    : TurnWithAction
    verbPhrase = 'drehen/drehst/dreht (an dat woran) (mit dat womit)'
    askDobjResponseProd = singleNoun
    askIobjResponseProd = withSingleNoun
;

VerbRule(TurnTo)
    ('dreh' | 'drehe' | 'stell' | 'stelle') singleDobj
        'auf' singleLiteral
    : TurnToAction
    verbPhrase = 'drehen/drehst/dreht (akk was) (auf akk worauf)'
    askDobjResponseProd = singleNoun
    omitIobjInDobjQuery = true
;

VerbRule(Set)
    ('stell' | 'stelle') dobjList 'ein'
    | dobjList 'einstellen'
    : SetAction
    verbPhrase = 'ein|stellen/stellst/stellt (akk was)'
;

VerbRule(SetTo)
    ('stell' | 'stelle') singleDobj 'auf' singleLiteral 'ein'
    : SetToAction
    verbPhrase = 'ein|stellen/stellst/stellt (akk was) (auf akk worauf)'
    askDobjResponseProd = singleNoun
    omitIobjInDobjQuery = true
;

VerbRule(TypeOn)
    ('tipp' | 'tippe' | 'schreib' | 'schreibe') ('auf' | 'an' | 'am')
        singleDobj
    : TypeOnAction
    verbPhrase = 'tippen/tippst/tippt (auf dat worauf)'
;

VerbRule(TypeLiteralOn)
    ('tipp' | 'tippe' | 'schreib' | 'schreibe') singleLiteral
        ('auf' | 'an' | 'am' | 'in' | 'im') singleDobj ('ein' | )
    : TypeLiteralOnAction
    verbPhrase = 'tippen/tippst/tippt (akk was) (auf dat worauf)'
    askDobjResponseProd = singleNoun
;

VerbRule(TypeLiteralOnWhat)
    [badness 500] ('tipp' | 'tippe') singleLiteral ('ein' | )
    : TypeLiteralOnAction
    verbPhrase = 'tippen/tippst/tippt (akk was) (auf dat worauf)'
    construct()
    {
        /* set up the empty direct object phrase */
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = onSingleNoun;
    }
;

VerbRule(EnterOn)
    ('gib' | 'gebe') singleLiteral
        ('in' | 'ins' | 'auf' | 'an' | 'am' | 'mit') singleDobj 'ein'
    : EnterOnAction
    verbPhrase = 'ein|geben/gibst/gibt (akk was) (auf dat worauf)'
    askDobjResponseProd = singleNoun
;

VerbRule(EnterOnWhat)
    ('gib' | 'gebe') singleLiteral 'ein'
    : EnterOnAction
    verbPhrase = 'ein|geben/gibst/gibt (akk was) (auf dat worauf)'
    construct()
    {
        /*
         *   GIB <text> EIN means GIB <text> IN <keypad> EIN.  Look for a
         *   suitable default object to serve as the keypad; if there's
         *   none, the custom "asker" retries the command as GO INTO
         *   instead of prompting for the object (see enterOnWhatAsker).
         */
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.setPrompt(onSingleNoun, enterOnWhatAsker);
    }
;

/* our custom "asker" for the missing iobj in an "ENTER <text>" command */
enterOnWhatAsker: ResolveAsker
    askMissingObject(targetActor, action, which)
    {
        /*
         *   This method is called when the resolver has failed to find a
         *   suitable default for the missing indirect object of ENTER
         *   <text> ON <iobj>.
         *
         *   Instead of issuing the prompt that we'd normally issue under
         *   these circumstances, assume that we're totally wrong about the
         *   way we've been interpreting the command: assume that it's not
         *   meant as ENTER <text> ON <iobj> after all, but was actually
         *   meant as GO IN <object>.  So, rephrase the command as such and
         *   start over with the new phrasing.
         */
        throw new ReplacementCommandStringException(
            'get in ' + action.getLiteral(), gIssuingActor, gActor);
    }
;

VerbRule(Consult)
    ('konsultier' | 'konsultiere' | 'befrag' | 'befrage') singleDobj
    | ('schlag' | 'schlage' | 'lies' | 'les' | 'lese') ('in' | 'im')
        singleDobj 'nach'
    : ConsultAction
    verbPhrase = 'nach|schlagen/schlägst/schlägt (in dat worin)'
    askDobjResponseProd = singleNoun
;

VerbRule(ConsultAbout)
    ('konsultier' | 'konsultiere' | 'befrag' | 'befrage') singleDobj
        ('zu' | 'zum' | 'zur' | 'über' | 'ueber' | 'nach') singleTopic
    | ('such' | 'suche' | 'lies' | 'les' | 'lese') ('in' | 'im') singleDobj
        ('nach' | 'über' | 'ueber') singleTopic
    | ('schlag' | 'schlage') singleTopic ('in' | 'im') singleDobj 'nach'
    | ('schlag' | 'schlage') ('in' | 'im') singleDobj singleTopic 'nach'
    | ('such' | 'suche') ('nach' | ) singleTopic ('in' | 'im') singleDobj
    | ('lies' | 'les' | 'lese') ('über' | 'ueber') singleTopic ('in' | 'im')
        singleDobj
    : ConsultAboutAction
    verbPhrase = 'nach|schlagen/schlägst/schlägt (akk was) (in dat worin)'
    omitIobjInDobjQuery = true
    askDobjResponseProd = singleNoun
;

VerbRule(ConsultWhatAbout)
    ('schlag' | 'schlage') singleTopic 'nach'
    | ('such' | 'suche') 'nach' singleTopic
    | ('lies' | 'les' | 'lese') ('über' | 'ueber') singleTopic
    : ConsultAboutAction
    verbPhrase = 'nach|schlagen/schlägst/schlägt (akk was) (in dat worin)'
    whichMessageTopic = DirectObject
    construct()
    {
        /* set up the empty direct object phrase */
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = inSingleNoun;
    }
;

VerbRule(Switch)
    ('schalt' | 'schalte') dobjList ('um' | )
    | dobjList ('schalten' | 'umschalten')
    : SwitchAction
    verbPhrase = 'um|schalten/schaltest/schaltet (akk was)'
;

VerbRule(Flip)
    ('kipp' | 'kippe' | 'leg' | 'lege') dobjList 'um'
    | dobjList ('umkippen' | 'umlegen')
    : FlipAction
    verbPhrase = 'um|legen/legst/legt (akk was)'
;

VerbRule(TurnOn)
    ('aktivier' | 'aktiviere') dobjList
    | ('schalt' | 'schalte' | 'mach' | 'mache' | 'knips' | 'knipse')
        dobjList ('ein' | 'an')
    | dobjList ('einschalten' | 'anschalten' | 'anmachen' | 'aktivieren'
                | 'anknipsen')
    : TurnOnAction
    verbPhrase = 'ein|schalten/schaltest/schaltet (akk was)'
;

VerbRule(TurnOff)
    ('deaktivier' | 'deaktiviere') dobjList
    | ('schalt' | 'schalte') dobjList ('aus' | 'ab')
    | ('mach' | 'mache' | 'knips' | 'knipse') dobjList 'aus'
    | dobjList ('ausschalten' | 'abschalten' | 'ausmachen' | 'deaktivieren'
                | 'ausknipsen')
    : TurnOffAction
    verbPhrase = 'aus|schalten/schaltest/schaltet (akk was)'
;

VerbRule(Light)
    ('zünd' | 'zünde' | 'zuend' | 'zuende') dobjList 'an'
    | ('entzünd' | 'entzünde' | 'entzuend' | 'entzuende') dobjList
    | dobjList ('anzünden' | 'entzünden')
    : LightAction
    verbPhrase = 'an|zünden/zündest/zündet (akk was)'
;

DefineTAction(Strike);
VerbRule(Strike)
    ('streich' | 'streiche' | 'reib' | 'reibe') dobjList ('an' | )
    | dobjList ('anstreichen' | 'anreiben')
    : StrikeAction
    verbPhrase = 'an|reiben/reibst/reibt (akk was)'
;

VerbRule(Burn)
    ('verbrenn' | 'verbrenne' | 'brenn' | 'brenne') dobjList ('an' | )
    | ('steck' | 'stecke') dobjList 'in' 'brand'
    | dobjList ('verbrennen' | 'anbrennen')
    : BurnAction
    verbPhrase = 'an|zünden/zündest/zündet (akk was)'
;

VerbRule(BurnWith)
    ('zünd' | 'zünde' | 'zuend' | 'zuende') singleDobj 'mit' singleIobj 'an'
    | ('entzünd' | 'entzünde' | 'entzuend' | 'entzuende' | 'verbrenn'
       | 'verbrenne') singleDobj 'mit' singleIobj
    | ('steck' | 'stecke') singleDobj 'mit' singleIobj 'in' 'brand'
    : BurnWithAction
    verbPhrase = 'an|zünden/zündest/zündet (akk was) (mit dat womit)'
    omitIobjInDobjQuery = true
    askDobjResponseProd = singleNoun
    askIobjResponseProd = withSingleNoun
;

VerbRule(Extinguish)
    ('lösch' | 'lösche' | 'loesch' | 'loesche') dobjList ('aus' | )
    | ('blas' | 'blase' | 'puste' | 'pust') dobjList 'aus'
    | dobjList ('löschen' | 'auslöschen' | 'ausblasen' | 'auspusten')
    : ExtinguishAction
    verbPhrase = 'löschen/löschst/löscht (akk was)'
;

VerbRule(Break)
    ('zerbrich' | 'zerbrech' | 'zerbreche' | 'brich' | 'brech' | 'breche'
     | 'zerstör' | 'zerstöre' | 'zerstoer' | 'zerstoere' | 'zertrümmer'
     | 'zertrümmere' | 'zertruemmere' | 'ruinier' | 'ruiniere') dobjList
    | ('mach' | 'mache') dobjList 'kaputt'
    | dobjList ('zerbrechen' | 'zerstören' | 'zertrümmern'
                | 'kaputtmachen')
    : BreakAction
    verbPhrase = 'zerbrechen/zerbrichst/zerbricht (akk was)'
;

VerbRule(CutWithWhat)
    [badness 500] ('schneid' | 'schneide' | 'zerschneid' | 'zerschneide')
        singleDobj ('durch' | 'ab' | )
    : CutWithAction
    verbPhrase = 'schneiden/schneidest/schneidet (akk was) (mit dat womit)'
    construct()
    {
        /* set up the empty indirect object phrase */
        iobjMatch = new EmptyNounPhraseProd();
        iobjMatch.responseProd = withSingleNoun;
    }
;

VerbRule(CutWith)
    ('schneid' | 'schneide' | 'zerschneid' | 'zerschneide') singleDobj
        'mit' singleIobj ('durch' | 'ab' | )
    : CutWithAction
    verbPhrase = 'schneiden/schneidest/schneidet (akk was) (mit dat womit)'
    askDobjResponseProd = singleNoun
    askIobjResponseProd = withSingleNoun
;

VerbRule(Eat)
    ('iss' | 'ess' | 'esse' | 'friss' | 'verspeise' | 'verzehre'
     | 'verzehr') dobjList ('auf' | )
    | dobjList ('essen' | 'aufessen' | 'verspeisen' | 'verzehren')
    : EatAction
    verbPhrase = 'essen/isst/isst (akk was)'
;

VerbRule(Drink)
    ('trink' | 'trinke') dobjList ('aus' | )
    | dobjList ('trinken' | 'austrinken')
    : DrinkAction
    verbPhrase = 'trinken/trinkst/trinkt (akk was)'
;

VerbRule(Pour)
    ('gieß' | 'gieße' | 'giess' | 'giesse' | 'schütt' | 'schütte'
     | 'schuett' | 'schuette' | 'kipp' | 'kippe') dobjList ('aus' | )
    | dobjList ('ausgießen' | 'ausschütten' | 'auskippen' | 'gießen'
                | 'schütten')
    : PourAction
    verbPhrase = 'aus|gießen/gießt/gießt (akk was)'
;

VerbRule(PourInto)
    ('gieß' | 'gieße' | 'giess' | 'giesse' | 'schütt' | 'schütte'
     | 'schuett' | 'schuette' | 'kipp' | 'kippe' | 'füll' | 'fülle'
     | 'fuell' | 'fuelle') dobjList ('in' | 'ins') singleIobj
        ('hinein' | 'rein' | )
    | dobjList ('in' | 'ins') singleIobj ('gießen' | 'schütten' | 'kippen'
                                          | 'füllen')
    : PourIntoAction
    verbPhrase = 'gießen/gießt/gießt (akk was) (in akk wohin)'
    askIobjResponseProd = inSingleNoun
;

VerbRule(PourOnto)
    ('gieß' | 'gieße' | 'giess' | 'giesse' | 'schütt' | 'schütte'
     | 'schuett' | 'schuette' | 'kipp' | 'kippe') dobjList
        ('auf' | 'aufs' | 'über' | 'ueber' | 'übers') singleIobj
    | dobjList ('auf' | 'aufs' | 'über' | 'ueber' | 'übers') singleIobj
        ('gießen' | 'schütten' | 'kippen')
    : PourOntoAction
    verbPhrase = 'gießen/gießt/gießt (akk was) (auf akk worauf)'
    askIobjResponseProd = onSingleNoun
;

VerbRule(Climb)
    ('erklimm' | 'erklimme' | 'ersteig' | 'ersteige') singleDobj
    | ('kletter' | 'klettere' | 'klettre') ('auf' | 'aufs' | 'an' | 'am')
        singleDobj
    | ('auf' | 'aufs') singleDobj 'klettern'
    | singleDobj ('erklimmen' | 'ersteigen')
    : ClimbAction
    verbPhrase = 'klettern/kletterst/klettert (auf akk worauf)'
    askDobjResponseProd = singleNoun
;

VerbRule(ClimbUp)
    ('kletter' | 'klettere' | 'klettre' | 'steig' | 'steige' | 'geh'
     | 'gehe' | 'lauf' | 'laufe') singleDobj ('hinauf' | 'herauf'
        | 'rauf' | 'hoch' | 'nach' 'oben')
    | singleDobj ('hinaufklettern' | 'hochklettern' | 'hinaufsteigen'
                  | 'hinaufgehen')
    : ClimbUpAction
    verbPhrase = 'hinauf|steigen/steigst/steigt (akk was)'
    askDobjResponseProd = singleNoun
;

VerbRule(ClimbUpWhat)
    [badness 200] ('kletter' | 'klettere' | 'klettre' | 'steig' | 'steige')
        ('hinauf' | 'herauf' | 'rauf' | 'hoch' | 'nach' 'oben')
    : ClimbUpAction
    verbPhrase = 'hinauf|steigen/steigst/steigt (akk was)'
    askDobjResponseProd = singleNoun
    construct()
    {
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = onSingleNoun;
    }
;

VerbRule(ClimbDown)
    ('kletter' | 'klettere' | 'klettre' | 'steig' | 'steige' | 'geh'
     | 'gehe' | 'lauf' | 'laufe') singleDobj ('hinunter' | 'herunter'
        | 'hinab' | 'herab' | 'runter' | 'nach' 'unten')
    | singleDobj ('hinunterklettern' | 'hinuntersteigen'
                  | 'hinuntergehen' | 'runterklettern')
    : ClimbDownAction
    verbPhrase = 'hinunter|steigen/steigst/steigt (akk was)'
    askDobjResponseProd = singleNoun
;

VerbRule(ClimbDownWhat)
    [badness 200] ('kletter' | 'klettere' | 'klettre' | 'steig' | 'steige')
        ('hinunter' | 'herunter' | 'hinab' | 'herab' | 'runter'
         | 'nach' 'unten')
    : ClimbDownAction
    verbPhrase = 'hinunter|steigen/steigst/steigt (akk was)'
    askDobjResponseProd = singleNoun
    construct()
    {
        dobjMatch = new EmptyNounPhraseProd();
        dobjMatch.responseProd = onSingleNoun;
    }
;

VerbRule(Clean)
    ('putz' | 'putze' | 'reinig' | 'reinige' | 'säuber' | 'säubere'
     | 'saeubere' | 'wisch' | 'wische' | 'wasch' | 'wasche') dobjList
        ('ab' | 'sauber' | )
    | ('mach' | 'mache') dobjList 'sauber'
    | dobjList ('putzen' | 'reinigen' | 'säubern' | 'abwischen'
                | 'waschen')
    : CleanAction
    verbPhrase = 'putzen/putzt/putzt (akk was)'
;

VerbRule(CleanWith)
    ('putz' | 'putze' | 'reinig' | 'reinige' | 'säuber' | 'säubere'
     | 'saeubere' | 'wisch' | 'wische' | 'wasch' | 'wasche') dobjList
        'mit' singleIobj ('ab' | 'sauber' | )
    : CleanWithAction
    verbPhrase = 'putzen/putzt/putzt (akk was) (mit dat womit)'
    askIobjResponseProd = withSingleNoun
    omitIobjInDobjQuery = true
;

VerbRule(AttachTo)
    ('befestig' | 'befestige' | 'häng' | 'hänge' | 'haeng' | 'haenge'
     | 'mach' | 'mache') dobjList ('an' | 'am' | 'ans') singleIobj
        ('an' | 'fest' | )
    | ('verbind' | 'verbinde') dobjList 'mit' singleIobj
    : AttachToAction
    askIobjResponseProd = toSingleNoun
    verbPhrase = 'befestigen/befestigst/befestigt (akk was) (an dat woran)'
;

VerbRule(AttachToWhat)
    [badness 500] ('befestig' | 'befestige' | 'verbind' | 'verbinde')
        dobjList
    : AttachToAction
    verbPhrase = 'befestigen/befestigst/befestigt (akk was) (an dat woran)'
    construct()
    {
        /* set up the empty indirect object phrase */
        iobjMatch = new EmptyNounPhraseProd();
        iobjMatch.responseProd = toSingleNoun;
    }
;

VerbRule(DetachFrom)
    ('lös' | 'löse' | 'loes' | 'loese' | 'trenn' | 'trenne' | 'mach'
     | 'mache') dobjList ('von' | 'vom') singleIobj ('ab' | 'los' | )
    : DetachFromAction
    verbPhrase = 'ab|lösen/löst/löst (akk was) (von dat wovon)'
    askIobjResponseProd = fromSingleNoun
;

VerbRule(Detach)
    ('lös' | 'löse' | 'loes' | 'loese') dobjList ('ab' | )
    | ('trenn' | 'trenne') dobjList ('ab' | )
    | dobjList ('ablösen' | 'abtrennen' | 'lösen' | 'trennen')
    : DetachAction
    verbPhrase = 'ab|lösen/löst/löst (akk was)'
;

VerbRule(Open)
    ('öffne' | 'öffn' | 'oeffne') dobjList
    | ('mach' | 'mache') dobjList 'auf'
    | dobjList ('öffnen' | 'aufmachen')
    : OpenAction
    verbPhrase = 'öffnen/öffnest/öffnet (akk was)'
;

VerbRule(Close)
    ('schließ' | 'schließe' | 'schliess' | 'schliesse') dobjList
    | ('mach' | 'mache') dobjList 'zu'
    | dobjList ('schließen' | 'zumachen')
    : CloseAction
    verbPhrase = 'schließen/schließt/schließt (akk was)'
;

VerbRule(Lock)
    ('schließ' | 'schließe' | 'schliess' | 'schliesse' | 'sperr'
     | 'sperre') dobjList 'ab'
    | ('verschließ' | 'verschließe' | 'versperr' | 'versperre') dobjList
    | dobjList ('abschließen' | 'verschließen' | 'absperren' | 'zusperren')
    : LockAction
    verbPhrase = 'ab|schließen/schließt/schließt (akk was)'
;

VerbRule(Unlock)
    ('schließ' | 'schließe' | 'schliess' | 'schliesse' | 'sperr'
     | 'sperre') dobjList 'auf'
    | dobjList ('aufschließen' | 'aufsperren')
    : UnlockAction
    verbPhrase = 'auf|schließen/schließt/schließt (akk was)'
;

VerbRule(LockWith)
    ('schließ' | 'schließe' | 'schliess' | 'schliesse' | 'sperr'
     | 'sperre') singleDobj 'mit' singleIobj 'ab'
    | ('verschließ' | 'verschließe' | 'versperr' | 'versperre') singleDobj
      'mit' singleIobj
    | singleDobj 'mit' singleIobj ('abschließen' | 'verschließen'
                                   | 'absperren' | 'zusperren')
    : LockWithAction
    verbPhrase = 'ab|schließen/schließt/schließt (akk was) (mit dat womit)'
    omitIobjInDobjQuery = true
    askDobjResponseProd = singleNoun
    askIobjResponseProd = withSingleNoun
;

VerbRule(UnlockWith)
    ('schließ' | 'schließe' | 'schliess' | 'schliesse' | 'sperr'
     | 'sperre') singleDobj 'mit' singleIobj 'auf'
    | singleDobj 'mit' singleIobj ('aufschließen' | 'aufsperren')
    : UnlockWithAction
    verbPhrase = 'auf|schließen/schließt/schließt (akk was) (mit dat womit)'
    omitIobjInDobjQuery = true
    askDobjResponseProd = singleNoun
    askIobjResponseProd = withSingleNoun
;

VerbRule(SitOn)
    ('setz' | 'setze') 'dich' ('auf' | 'aufs' | 'in' | 'ins') singleDobj
    | ('sitz' | 'sitze') ('auf' | 'in' | 'im') singleDobj
    | ('auf' | 'aufs' | 'in' | 'ins') singleDobj ('setzen' | 'sitzen')
    : SitOnAction
    verbPhrase = 'setzen/setzt/setzt sich (auf akk wohin)'
    askDobjResponseProd = singleNoun

    /* use the actorInPrep, if there's a direct object available */
    adjustDefaultObjectPrep(prep, obj)
        { return (obj != nil ? obj.actorInPrep + ' ' : prep); }
;

VerbRule(Sit)
    ('setz' | 'setze') 'dich' ('hin' | )
    | 'sitz' | 'sitze' | 'hinsetzen' | 'setzen' | 'sitzen'
    : SitAction
    verbPhrase = 'hin|setzen/setzt/setzt sich'
;

VerbRule(LieOn)
    ('leg' | 'lege') 'dich' ('auf' | 'aufs' | 'in' | 'ins') singleDobj
    | ('lieg' | 'liege') ('auf' | 'in' | 'im') singleDobj
    | ('auf' | 'aufs' | 'in' | 'ins') singleDobj ('legen' | 'liegen')
    : LieOnAction
    verbPhrase = 'legen/legst/legt sich (auf akk wohin)'
    askDobjResponseProd = singleNoun

    /* use the actorInPrep, if there's a direct object available */
    adjustDefaultObjectPrep(prep, obj)
        { return (obj != nil ? obj.actorInPrep + ' ' : prep); }
;

VerbRule(Lie)
    ('leg' | 'lege') 'dich' ('hin' | )
    | 'lieg' | 'liege' | 'hinlegen' | 'liegen'
    : LieAction
    verbPhrase = 'hin|legen/legst/legt sich'
;

VerbRule(StandOn)
    ('stell' | 'stelle') 'dich' ('auf' | 'aufs' | 'in' | 'ins') singleDobj
    | ('steh' | 'stehe') ('auf' | 'in' | 'im') singleDobj
    | ('steig' | 'steige' | 'kletter' | 'klettere' | 'klettre')
        ('auf' | 'aufs') singleDobj ('hinauf' | 'rauf' | )
    | ('auf' | 'aufs' | 'in' | 'ins') singleDobj ('stellen' | 'stehen')
    : StandOnAction
    verbPhrase = 'stellen/stellst/stellt sich (auf akk wohin)'
    askDobjResponseProd = singleNoun

    /* use the actorInPrep, if there's a direct object available */
    adjustDefaultObjectPrep(prep, obj)
        { return (obj != nil ? obj.actorInPrep + ' ' : prep); }
;

VerbRule(Stand)
    ('steh' | 'stehe') ('auf' | )
    | ('stell' | 'stelle') 'dich' ('hin' | )
    | 'aufstehen' | 'stehen'
    : StandAction
    verbPhrase = 'auf|stehen/stehst/steht'
;

VerbRule(GetOutOf)
    ('steig' | 'steige' | 'kletter' | 'klettere' | 'klettre' | 'kriech'
     | 'krieche' | 'geh' | 'gehe') 'aus' singleDobj ('aus' | 'heraus'
        | 'hinaus' | 'raus' | )
    | ('verlass' | 'verlasse') singleDobj
    | 'aus' singleDobj ('aussteigen' | 'steigen' | 'klettern'
                        | 'herausklettern')
    | singleDobj 'verlassen'
    : GetOutOfAction
    verbPhrase = 'aus|steigen/steigst/steigt (aus dat woraus)'
    askDobjResponseProd = singleNoun

    /* use the actorOutOfPrep, if there's a direct object available */
    adjustDefaultObjectPrep(prep, obj)
        { return (obj != nil ? obj.actorOutOfPrep + ' ' : prep); }
;

VerbRule(GetOffOf)
    ('steig' | 'steige' | 'kletter' | 'klettere' | 'klettre' | 'geh'
     | 'gehe') ('von' | 'vom') singleDobj ('ab' | 'herunter' | 'hinunter'
        | 'runter' | )
    | ('von' | 'vom') singleDobj ('absteigen' | 'heruntersteigen'
                                  | 'runtersteigen' | 'runterklettern')
    : GetOffOfAction
    verbPhrase = 'ab|steigen/steigst/steigt (von dat wovon)'
    askDobjResponseProd = singleNoun

    /* use the actorOutOfPrep, if there's a direct object available */
    adjustDefaultObjectPrep(prep, obj)
        { return (obj != nil ? obj.actorOutOfPrep + ' ' : prep); }
;

VerbRule(GetOut)
    ('steig' | 'steige') ('aus' | 'ab' | 'herunter' | 'runter')
    | ('kletter' | 'klettere' | 'klettre') ('heraus' | 'hinaus' | 'raus'
                                            | 'herunter' | 'runter')
    | 'aussteigen' | 'absteigen'
    : GetOutAction
    verbPhrase = 'aus|steigen/steigst/steigt'
;

VerbRule(Board)
    ('steig' | 'steige' | 'kletter' | 'klettere' | 'klettre')
        ('in' | 'ins') singleDobj ('ein' | 'hinein' | 'rein' | )
    | ('steig' | 'steige') ('auf' | 'aufs') singleDobj ('auf' | )
    | ('besteig' | 'besteige') singleDobj
    | ('in' | 'ins') singleDobj ('einsteigen' | 'steigen')
    | singleDobj 'besteigen'
    : BoardAction
    verbPhrase = 'ein|steigen/steigst/steigt (in akk wohin)'
    askDobjResponseProd = singleNoun
;

VerbRule(Sleep)
    'schlaf' | 'schlafe' | 'schlafen' | ('leg' | 'lege') 'dich' 'schlafen'
    : SleepAction
    verbPhrase = 'schlafen/schläfst/schläft'
;

VerbRule(Fasten)
    ('schnall' | 'schnalle' | 'mach' | 'mache') dobjList ('an' | 'fest')
    | ('schnall' | 'schnalle') 'dich' 'an'
    | dobjList ('anschnallen' | 'festmachen' | 'zuschnallen')
    : FastenAction
    verbPhrase = 'fest|machen/machst/macht (akk was)'
;

VerbRule(FastenTo)
    ('schnall' | 'schnalle' | 'bind' | 'binde' | 'mach' | 'mache')
        dobjList ('an' | 'am' | 'ans') singleIobj ('an' | 'fest' | )
    : FastenToAction
    verbPhrase = 'fest|binden/bindest/bindet (akk was) (an dat woran)'
    askIobjResponseProd = toSingleNoun
;

VerbRule(Unfasten)
    ('schnall' | 'schnalle') dobjList ('ab' | 'los' | 'auf')
    | ('bind' | 'binde' | 'mach' | 'mache') dobjList 'los'
    | ('schnall' | 'schnalle') 'dich' 'ab'
    | dobjList ('abschnallen' | 'losbinden' | 'losmachen')
    : UnfastenAction
    verbPhrase = 'los|machen/machst/macht (akk was)'
;

VerbRule(UnfastenFrom)
    ('schnall' | 'schnalle' | 'bind' | 'binde' | 'mach' | 'mache')
        dobjList ('von' | 'vom') singleIobj ('ab' | 'los')
    : UnfastenFromAction
    verbPhrase = 'los|binden/bindest/bindet (akk was) (von dat wovon)'
    askIobjResponseProd = fromSingleNoun
;

VerbRule(PlugInto)
    ('schließ' | 'schließe' | 'schliess' | 'schliesse') dobjList
        ('an' | 'am' | 'ans') singleIobj 'an'
    | ('steck' | 'stecke') dobjList ('in' | 'ins') singleIobj 'ein'
    : PlugIntoAction
    verbPhrase = 'an|schließen/schließt/schließt (akk was) (an akk wohin)'
    askIobjResponseProd = toSingleNoun
;

VerbRule(PlugIntoWhat)
    [badness 500] ('stöpsel' | 'stöpsle' | 'stoepsel' | 'stoepsle')
        dobjList ('ein' | 'an' | )
    : PlugIntoAction
    verbPhrase = 'an|schließen/schließt/schließt (akk was) (an akk wohin)'
    construct()
    {
        /* set up the empty indirect object phrase */
        iobjMatch = new EmptyNounPhraseProd();
        iobjMatch.responseProd = toSingleNoun;
    }
;

VerbRule(PlugIn)
    ('schließ' | 'schließe' | 'schliess' | 'schliesse') dobjList 'an'
    | ('steck' | 'stecke') dobjList 'ein'
    | dobjList ('anschließen' | 'einstecken')
    : PlugInAction
    verbPhrase = 'ein|stecken/steckst/steckt (akk was)'
;

VerbRule(UnplugFrom)
    ('zieh' | 'ziehe') dobjList 'aus' singleIobj ('heraus' | 'raus' | )
    | ('steck' | 'stecke' | 'trenn' | 'trenne') dobjList ('von' | 'vom')
        singleIobj 'ab'
    : UnplugFromAction
    verbPhrase = 'heraus|ziehen/ziehst/zieht (akk was) (aus dat woraus)'
    askIobjResponseProd = fromSingleNoun
;

VerbRule(Unplug)
    ('steck' | 'stecke') dobjList ('aus' | 'ab')
    | ('zieh' | 'ziehe') dobjList ('heraus' | 'raus')
    | dobjList ('ausstecken' | 'abstecken' | 'herausziehen')
    : UnplugAction
    verbPhrase = 'aus|stecken/steckst/steckt (akk was)'
;

VerbRule(Screw)
    ('schraub' | 'schraube') dobjList ('an' | 'fest' | 'zu' | 'ein' | )
    | dobjList ('anschrauben' | 'festschrauben' | 'zuschrauben'
                | 'einschrauben')
    : ScrewAction
    verbPhrase = 'fest|schrauben/schraubst/schraubt (akk was)'
;

VerbRule(ScrewWith)
    ('schraub' | 'schraube') dobjList 'mit' singleIobj
        ('an' | 'fest' | 'zu' | 'ein' | )
    : ScrewWithAction
    verbPhrase = 'fest|schrauben/schraubst/schraubt (akk was) (mit dat womit)'
    omitIobjInDobjQuery = true
    askIobjResponseProd = withSingleNoun
;

VerbRule(Unscrew)
    ('schraub' | 'schraube') dobjList ('ab' | 'los' | 'auf' | 'heraus'
                                       | 'raus')
    | dobjList ('abschrauben' | 'losschrauben' | 'aufschrauben'
                | 'herausschrauben')
    : UnscrewAction
    verbPhrase = 'ab|schrauben/schraubst/schraubt (akk was)'
;

VerbRule(UnscrewWith)
    ('schraub' | 'schraube') dobjList 'mit' singleIobj
        ('ab' | 'los' | 'auf' | 'heraus' | 'raus')
    : UnscrewWithAction
    verbPhrase = 'ab|schrauben/schraubst/schraubt (akk was) (mit dat womit)'
    omitIobjInDobjQuery = true
    askIobjResponseProd = withSingleNoun
;

VerbRule(PushTravelDir)
    ('schieb' | 'schiebe' | 'zieh' | 'ziehe' | 'roll' | 'rolle' | 'schlepp'
     | 'schleppe') singleDobj ('nach' | ) singleDir
    : PushTravelDirAction
    verbPhrase = ('schieben/schiebst/schiebt (akk was) '
                  + dirMatch.dir.travelPhrase)
;

VerbRule(PushTravelThrough)
    ('schieb' | 'schiebe' | 'zieh' | 'ziehe' | 'roll' | 'rolle' | 'schlepp'
     | 'schleppe') singleDobj ('durch' | 'durchs') singleIobj
        ('hindurch' | )
    : PushTravelThroughAction
    verbPhrase = 'schieben/schiebst/schiebt (akk was) (durch akk wodurch)'
;

VerbRule(PushTravelEnter)
    ('schieb' | 'schiebe' | 'zieh' | 'ziehe' | 'roll' | 'rolle' | 'schlepp'
     | 'schleppe') singleDobj ('in' | 'ins') singleIobj
        ('hinein' | 'rein' | )
    : PushTravelEnterAction
    verbPhrase = 'schieben/schiebst/schiebt (akk was) (in akk wohin)'
;

VerbRule(PushTravelGetOutOf)
    ('schieb' | 'schiebe' | 'zieh' | 'ziehe' | 'roll' | 'rolle' | 'schlepp'
     | 'schleppe') singleDobj 'aus' singleIobj ('heraus' | 'hinaus'
                                                | 'raus' | )
    : PushTravelGetOutOfAction
    verbPhrase = 'schieben/schiebst/schiebt (akk was) (aus dat woraus)'
;


VerbRule(PushTravelClimbUp)
    ('schieb' | 'schiebe' | 'zieh' | 'ziehe' | 'roll' | 'rolle' | 'schlepp'
     | 'schleppe') singleDobj singleIobj ('hinauf' | 'herauf' | 'rauf'
                                          | 'hoch')
    : PushTravelClimbUpAction
    verbPhrase = 'schieben/schiebst/schiebt (akk was) (akk was) hinauf'
    omitIobjInDobjQuery = true
;

VerbRule(PushTravelClimbDown)
    ('schieb' | 'schiebe' | 'zieh' | 'ziehe' | 'roll' | 'rolle' | 'schlepp'
     | 'schleppe') singleDobj singleIobj ('hinunter' | 'herunter'
                                          | 'runter' | 'hinab')
    : PushTravelClimbDownAction
    verbPhrase = 'schieben/schiebst/schiebt (akk was) (akk was) hinunter'
;

VerbRule(Exits)
    'ausgänge' | 'ausgaenge' | 'exits'
    : ExitsAction
    verbPhrase = 'zeigen/zeigst/zeigt die Ausgänge'
;

VerbRule(ExitsMode)
    ('ausgänge' | 'ausgaenge' | 'exits')
        ('ein'->on_ | 'an'->on_ | 'alle'->on_ | 'on'->on_
         | 'aus'->off_ | 'keine'->off_ | 'off'->off_
         | ('status' ('zeile' | ) | 'statuszeile') 'schau'->on_
         | 'schau'->on_ ('status' ('zeile' | ) | 'statuszeile')
         | 'status'->stat_ ('zeile' | ) | 'statuszeile'->stat_
         | 'schau'->look_)
    : ExitsModeAction
    verbPhrase = 'ein|stellen/stellst/stellt die Anzeige der Ausgänge'
;

VerbRule(HintsOff)
    ('hilfe' | 'hilfen' | 'hints') ('aus' | 'off')
    : HintsOffAction
    verbPhrase = 'ab|schalten/schaltest/schaltet die Hilfen'
;

VerbRule(Hint)
    'hilfe' | 'hilfen' | 'hint' | 'hints'
    : HintAction
    verbPhrase = 'zeigen/zeigst/zeigt die Hilfen'
;

VerbRule(Oops)
    ('oops' | 'ups' | 'hoppla') singleLiteral
    : OopsAction
    verbPhrase = 'verbessern/verbesserst/verbessert (akk was)'
;

VerbRule(OopsOnly)
    'oops' | 'ups' | 'hoppla'
    : OopsIAction
    verbPhrase = 'verbessern/verbesserst/verbessert'
;

/* ------------------------------------------------------------------------ */
/*
 *   "debug" verb - special verb to break into the debugger.  We'll only
 *   compile this into the game if we're compiling a debug version to begin
 *   with, since a non-debug version can't be run under the debugger.  
 */
#ifdef __DEBUG

VerbRule(Debug)
    'debug'
    : DebugAction
    verbPhrase = 'debuggen/debuggst/debuggt'
;

#endif /* __DEBUG */

