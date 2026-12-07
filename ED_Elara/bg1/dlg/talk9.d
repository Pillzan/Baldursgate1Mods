// Talk 9 (v0.7.0): Elara's answer to the Bhaal reveal, and the peak of the BG1
// flirt track. Appended to ED#ELARJ; compiled with talks.d (lib/bg1.tpa).
// Started by bg1/baf/ED#ELARA.baf in Chapter 7 (ED#ElaraTalk9 1).
//
// The reveal comes in Chapter 6. She may have joined late or been elsewhere,
// so she has heard it rather than seen it. The WEIGHT puts this state before
// the ordinary talks: with talk 9 and talk 7 or 8 both ready, talk 9 plays.
//
// With ED#ElaraFlirt 2 or more (talks.d), the talk goes on into the peak: she
// takes the player's hand. ED#ElaraFlirtEnd 1 = confirmed, 2 = kept as
// friendship. Below 2 the talk ends as a friendship talk and the flag stays 0.
// Words and a held hand only. Text: bg1_flirt.tra.

APPEND ~ED#ELARJ~

IF WEIGHT #-1 ~Global("ED#ElaraTalk9","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk9
  SAY @5050 = @5051
  IF ~~ THEN REPLY @5052 DO ~SetGlobal("ED#ElaraTalk9","GLOBAL",2)~ GOTO talk9_afraid
  IF ~~ THEN REPLY @5053 DO ~SetGlobal("ED#ElaraTalk9","GLOBAL",2)~ GOTO talk9_leave
  IF ~~ THEN REPLY @5054 DO ~SetGlobal("ED#ElaraTalk9","GLOBAL",2)~ GOTO talk9_matter
END

IF ~~ THEN BEGIN talk9_afraid
  SAY @5055 = @5058
  IF ~GlobalGT("ED#ElaraFlirt","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~!GlobalGT("ED#ElaraFlirt","GLOBAL",1)~ THEN GOTO talk9_end
END

IF ~~ THEN BEGIN talk9_leave
  SAY @5056 = @5058
  IF ~GlobalGT("ED#ElaraFlirt","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~!GlobalGT("ED#ElaraFlirt","GLOBAL",1)~ THEN GOTO talk9_end
END

IF ~~ THEN BEGIN talk9_matter
  SAY @5057 = @5058
  IF ~GlobalGT("ED#ElaraFlirt","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~!GlobalGT("ED#ElaraFlirt","GLOBAL",1)~ THEN GOTO talk9_end
END

IF ~~ THEN BEGIN talk9_end
  SAY @5059
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk9_peak
  SAY @5060 = @5061
  IF ~~ THEN REPLY @5062 DO ~SetGlobal("ED#ElaraFlirtEnd","GLOBAL",1)~ GOTO talk9_yes
  IF ~~ THEN REPLY @5063 DO ~SetGlobal("ED#ElaraFlirtEnd","GLOBAL",2)~ GOTO talk9_friend
END

IF ~~ THEN BEGIN talk9_yes
  SAY @5064 = @5065
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk9_friend
  SAY @5066 = @5067
  IF ~~ THEN EXIT
END

END
