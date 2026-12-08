// Elara's four flirt conversations, appended to ED#ELARJ (bg1/dlg).
//
// ED#ElaraFlirtTalk counts them: even = waiting, odd = ready (F n is 2n-1),
// 8 = all four done. Her override script (bg1/baf/ED#ELARA.baf) raises it on
// its own timer (ED#ElaraFTimer, %ed_flirt_delay% s) and only when no ordinary
// talk is ready (ED#ElaraTalk and ED#ElaraTalkB even), and starts the dialogue.
//
//   F1  she lingers after sparring     ED#ElaraFlirt 1+, CHAPTER above 1
//   F2  a walk at dusk                 ED#ElaraFlirt 2+, CHAPTER above 2
//   F3  she asks if the player meant it ED#ElaraFlirt 3+, CHAPTER above 4
//   F1-F3 also need talk 9 not yet played (ED#ElaraTalk9 below 2) and
//   ED#ElaraFlirtEnd 0.
//   F4  she will remember this in Amn  ED#ElaraTalk9 2, ED#ElaraFlirtEnd 1,
//                                      CHAPTER 7
//
// F1-F3 have a "keep going" reply, which adds 1 to ED#ElaraFlirt2 (0-3, a BG2
// seed, read nowhere in BG1), and a cooling reply. Neither writes the old
// flirt counter ED#ElaraFlirt, nor ED#ElaraFlirtEnd, nor ED#ElaraTalk9; the
// peak stays in talk9.d. F4 has no counter. Words, looks and a held hand
// only. Text: bg1_group.tra @9200-@9399, 40 numbers per conversation. Compiled
// with EVALUATE_BUFFER (%ed_flirt_delay% from lib/config.tpa), after
// talks_group.d and talk9.d so that the talks come first in the file.

APPEND ~ED#ELARJ~

// --- F1: she lingers after sparring ----------------------------------

IF ~Global("ED#ElaraFlirtTalk","GLOBAL",1) GlobalGT("ED#ElaraFlirt","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",1) GlobalLT("ED#ElaraTalk9","GLOBAL",2) Global("ED#ElaraFlirtEnd","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt1
  SAY @9200 = @9201
  IF ~~ THEN REPLY @9202 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraFTimer","GLOBAL",%ed_flirt_delay%) IncrementGlobal("ED#ElaraFlirt2","GLOBAL",1)~ GOTO flirt1_a
  IF ~~ THEN REPLY @9203 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraFTimer","GLOBAL",%ed_flirt_delay%)~ GOTO flirt1_b
END

IF ~~ THEN BEGIN flirt1_a
  SAY @9204 = @9205
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt1_b
  SAY @9206 = @9207
  IF ~~ THEN EXIT
END

// --- F2: a walk at dusk ----------------------------------------------

IF ~Global("ED#ElaraFlirtTalk","GLOBAL",3) GlobalGT("ED#ElaraFlirt","GLOBAL",1) GlobalGT("CHAPTER","GLOBAL",2) GlobalLT("ED#ElaraTalk9","GLOBAL",2) Global("ED#ElaraFlirtEnd","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt2
  SAY @9240 = @9241
  IF ~~ THEN REPLY @9242 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraFTimer","GLOBAL",%ed_flirt_delay%) IncrementGlobal("ED#ElaraFlirt2","GLOBAL",1)~ GOTO flirt2_a
  IF ~~ THEN REPLY @9243 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraFTimer","GLOBAL",%ed_flirt_delay%)~ GOTO flirt2_b
END

IF ~~ THEN BEGIN flirt2_a
  SAY @9244 = @9245
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt2_b
  SAY @9246 = @9247
  IF ~~ THEN EXIT
END

// --- F3: she asks whether the player meant it ------------------------

IF ~Global("ED#ElaraFlirtTalk","GLOBAL",5) GlobalGT("ED#ElaraFlirt","GLOBAL",2) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("ED#ElaraTalk9","GLOBAL",2) Global("ED#ElaraFlirtEnd","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt3
  SAY @9280 = @9281
  IF ~~ THEN REPLY @9282 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraFTimer","GLOBAL",%ed_flirt_delay%) IncrementGlobal("ED#ElaraFlirt2","GLOBAL",1)~ GOTO flirt3_a
  IF ~~ THEN REPLY @9283 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraFTimer","GLOBAL",%ed_flirt_delay%)~ GOTO flirt3_b
END

IF ~~ THEN BEGIN flirt3_a
  SAY @9284 = @9285
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt3_b
  SAY @9286 = @9287
  IF ~~ THEN EXIT
END

// --- F4: after the peak (Chapter 7): she will remember this in Amn ----

IF ~Global("ED#ElaraFlirtTalk","GLOBAL",7) Global("ED#ElaraTalk9","GLOBAL",2) Global("ED#ElaraFlirtEnd","GLOBAL",1) Global("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt4
  SAY @9320 = @9321
  IF ~~ THEN REPLY @9322 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1)~ GOTO flirt4_a
  IF ~~ THEN REPLY @9323 DO ~IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1)~ GOTO flirt4_b
END

IF ~~ THEN BEGIN flirt4_a
  SAY @9324 = @9325
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt4_b
  SAY @9326 = @9327
  IF ~~ THEN EXIT
END

END
