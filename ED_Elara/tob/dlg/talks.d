// Elara's talks in Throne of Bhaal, appended to ED#E25J. Compiled after
// ED#E25.d with EVALUATE_BUFFER (%ed_tob_talk_delay% from lib/config.tpa).
// Text: tob_talks.tra. Scheduling: tob/baf/ED#E225.baf.
//
//   verdict       ED#E2Verdict 1  after Ser Aldric yielded (ED#E2Aldric 2) or
//                                 died (3): she reads the order's verdict; if
//                                 she fell in SoA she is redeemed; Dawn's
//                                 Promise is reforged (ED#DAWN3)
//   friendship 1  ED#E2Tob 1      Bhaalspawn and the oath
//   friendship 2  ED#E2Tob 3      Saradush
//   friendship 3  ED#E2Tob 5      her father's forge
//   friendship 4  ED#E2Tob 7      Bhaal's other children
//   friendship 5  ED#E2Tob 9      after the verdict: Elturel
//   friendship 6  ED#E2Tob 11     after the verdict: faith
//   friendship 7  ED#E2Tob 13     Chapter 10: the choice at the Throne
//   romance 1-5   ED#E2TobRom 1,3,5,7,9 (ED#E2RomActive 1): afraid of
//                 losing you, the eighth name, the scar, room for two
//                 (after the verdict), the night before the Throne
//                 (after the verdict, Chapter 10)
//   withdrawal    ED#E2TobRomBye 1
//
// Every reply of a talk's opening state makes its counter even and restarts
// ED#E2TobTimer. Branches on the hearing use mutually exclusive triggers:
//   fallen  = ED#E2Quest 3 and not ED#E2Redeemed 1
//   absentia = ED#E2Absentia 1 (never fallen)
//   knight  = ED#E2Knight 1 and ED#E2Quest 2: the won hearing after the SoA
//             knighting vigil (bg2/dlg/romance2.d). She is already Ser Elara,
//             so her lines never call her a squire and the verdict letter
//             closes the charge and gives her a lance of knights to lead
//             instead of the knighthood. Old saves (ED#E2Knight 0) keep the
//             original text; every knight variant is a state of its own with
//             the exact complement of the old trigger, and the checks in
//             tools/tests/wave3-gate.py (tob_knight_variants) walk both.
//   Strings of the knight variants: @4291-@4298.

APPEND ~ED#E25J~

// =============================================================================
// THE VERDICT
// =============================================================================
IF ~Global("ED#E2Verdict","GLOBAL",1)
Global("ED#E2Aldric","GLOBAL",3)~ THEN BEGIN ed_verdict_dead
  SAY @4100
  IF ~~ THEN DO ~SetGlobal("ED#E2Verdict","GLOBAL",2)~ GOTO ed_verdict_read
END

IF ~Global("ED#E2Verdict","GLOBAL",1)
Global("ED#E2Aldric","GLOBAL",2)~ THEN BEGIN ed_verdict_yield
  SAY @4101
  IF ~~ THEN DO ~SetGlobal("ED#E2Verdict","GLOBAL",2)~ GOTO ed_verdict_read
END

IF ~~ THEN BEGIN ed_verdict_read
  SAY @4102
  IF ~Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_verdict_fallen
  IF ~OR(2)
!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2Redeemed","GLOBAL",1)
OR(2)
!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_verdict_paladin
  IF ~Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_verdict_knight
END

// The vigil is behind her (ED#E2Knight 1): the letter closes the charge for
// good and offers a command instead of the accolade.
IF ~~ THEN BEGIN ed_verdict_knight
  SAY @4291 = @4292
  IF ~~ THEN REPLY @4293 GOTO ed_verdict_sword_k
  IF ~~ THEN REPLY @4106 GOTO ed_verdict_sword_k
END

IF ~~ THEN BEGIN ed_verdict_paladin
  SAY @4103 = @4104
  IF ~~ THEN REPLY @4105 GOTO ed_verdict_sword
  IF ~~ THEN REPLY @4106 GOTO ed_verdict_sword
END

IF ~~ THEN BEGIN ed_verdict_fallen
  SAY @4107 = @4108
  IF ~~ THEN REPLY @4109 GOTO ed_verdict_prayer
  IF ~~ THEN REPLY @4110 GOTO ed_verdict_prayer
END

IF ~~ THEN BEGIN ed_verdict_prayer
  SAY @4111
  IF ~~ THEN DO ~RegainPaladinHood()
SetGlobal("ED#E2Redeemed","GLOBAL",1)~ GOTO ed_verdict_sword
END

IF ~~ THEN BEGIN ed_verdict_sword
  SAY @4112 = @4113
  IF ~~ THEN DO ~TakePartyItem("ED#DAWN2")
DestroyItem("ED#DAWN2")
GiveItemCreate("ED#DAWN3",Myself,0,0,0)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ EXIT
END

IF ~~ THEN BEGIN ed_verdict_sword_k
  SAY @4112 = @4294
  IF ~~ THEN DO ~TakePartyItem("ED#DAWN2")
DestroyItem("ED#DAWN2")
GiveItemCreate("ED#DAWN3",Myself,0,0,0)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ EXIT
END

// =============================================================================
// FRIENDSHIP
// =============================================================================

// --- Talk 1: Bhaal's child ------------------------------------------------------
IF ~Global("ED#E2Tob","GLOBAL",1)~ THEN BEGIN ed_t1
  SAY @4200 = @4201
  IF ~~ THEN REPLY @4202 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t1_trouble
  IF ~~ THEN REPLY @4203 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t1_leave
  IF ~~ THEN REPLY @4204 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t1_glad
END

IF ~~ THEN BEGIN ed_t1_trouble
  SAY @4205
  IF ~~ THEN GOTO ed_t1_order
END

IF ~~ THEN BEGIN ed_t1_leave
  SAY @4206
  IF ~~ THEN GOTO ed_t1_order
END

IF ~~ THEN BEGIN ed_t1_glad
  SAY @4207
  IF ~~ THEN GOTO ed_t1_order
END

IF ~~ THEN BEGIN ed_t1_order
  SAY @4211
  IF ~Global("ED#E2Absentia","GLOBAL",1)~ THEN GOTO ed_t1_absentia
  IF ~Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_t1_fallen
  IF ~!Global("ED#E2Absentia","GLOBAL",1)
OR(2)
!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2Redeemed","GLOBAL",1)
OR(2)
!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_t1_paladin
  IF ~!Global("ED#E2Absentia","GLOBAL",1)
Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_t1_knight
END

IF ~~ THEN BEGIN ed_t1_absentia
  SAY @4208
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t1_fallen
  SAY @4209
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t1_paladin
  SAY @4210
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t1_knight
  SAY @4295
  IF ~~ THEN EXIT
END

// --- Talk 2: Saradush -------------------------------------------------------------
IF ~Global("ED#E2Tob","GLOBAL",3)~ THEN BEGIN ed_t2
  SAY @4220
  IF ~~ THEN REPLY @4221 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t2_a
  IF ~~ THEN REPLY @4222 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t2_b
  IF ~~ THEN REPLY @4225 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t2_c
END

IF ~~ THEN BEGIN ed_t2_a
  SAY @4223
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t2_b
  SAY @4224
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t2_c
  SAY @4226
  IF ~~ THEN EXIT
END

// --- Talk 3: her father's forge ------------------------------------------------
IF ~Global("ED#E2Tob","GLOBAL",5)~ THEN BEGIN ed_tf
  SAY @4140 = @4141
  IF ~~ THEN REPLY @4142 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tf_a
  IF ~~ THEN REPLY @4143 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tf_b
  IF ~~ THEN REPLY @4144 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tf_c
END

IF ~~ THEN BEGIN ed_tf_a
  SAY @4145
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tf_b
  SAY @4146
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tf_c
  SAY @4147
  IF ~~ THEN EXIT
END

// --- Talk 4: Bhaal's other children -----------------------------------------
IF ~Global("ED#E2Tob","GLOBAL",7)~ THEN BEGIN ed_ts
  SAY @4150 = @4151
  IF ~~ THEN REPLY @4152 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_ts_a
  IF ~~ THEN REPLY @4153 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_ts_b
  IF ~~ THEN REPLY @4154 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_ts_c
END

IF ~~ THEN BEGIN ed_ts_a
  SAY @4155
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_ts_b
  SAY @4156
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_ts_c
  SAY @4157
  IF ~~ THEN EXIT
END

// --- Talk 5: after the verdict, Elturel ---------------------------------------
IF ~Global("ED#E2Tob","GLOBAL",9)
OR(2)
!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",2)~ THEN BEGIN ed_t3
  SAY @4230 = @4231
  IF ~~ THEN REPLY @4232 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_a
  IF ~~ THEN REPLY @4233 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_b
END

IF ~~ THEN BEGIN ed_t3_a
  SAY @4234
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t3_b
  SAY @4235
  IF ~~ THEN EXIT
END

// The same talk after the vigil: the order has promised her a lance to lead.
IF ~Global("ED#E2Tob","GLOBAL",9)
Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)~ THEN BEGIN ed_t3_lance
  SAY @4297 = @4231
  IF ~~ THEN REPLY @4232 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_lance_a
  IF ~~ THEN REPLY @4233 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_b
END

IF ~~ THEN BEGIN ed_t3_lance_a
  SAY @4298
  IF ~~ THEN EXIT
END

// --- Talk 6: after the verdict, faith (redeemed, or a new knight) -----------
IF ~Global("ED#E2Tob","GLOBAL",11)~ THEN BEGIN ed_tp
  SAY @4160
  IF ~Global("ED#E2Redeemed","GLOBAL",1)~ THEN DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tp_redeemed
  IF ~!Global("ED#E2Redeemed","GLOBAL",1)
OR(2)
!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",2)~ THEN DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tp_knight
  IF ~!Global("ED#E2Redeemed","GLOBAL",1)
Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)~ THEN DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tp_lance
END

IF ~~ THEN BEGIN ed_tp_redeemed
  SAY @4161
  IF ~~ THEN REPLY @4163 GOTO ed_tp_r1
  IF ~~ THEN REPLY @4164 GOTO ed_tp_r2
END

IF ~~ THEN BEGIN ed_tp_r1
  SAY @4165
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tp_r2
  SAY @4166
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tp_knight
  SAY @4162
  IF ~~ THEN REPLY @4167 GOTO ed_tp_k1
  IF ~~ THEN REPLY @4169 GOTO ed_tp_k2
END

// After the vigil she has been Ser Elara for some time, and the letter's lance
// is the new weight.
IF ~~ THEN BEGIN ed_tp_lance
  SAY @4296
  IF ~~ THEN REPLY @4167 GOTO ed_tp_k1
  IF ~~ THEN REPLY @4169 GOTO ed_tp_k2
END

IF ~~ THEN BEGIN ed_tp_k1
  SAY @4168
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tp_k2
  SAY @4170
  IF ~~ THEN EXIT
END

// --- Talk 7: before the Throne --------------------------------------------------
IF ~Global("ED#E2Tob","GLOBAL",13)~ THEN BEGIN ed_t4
  SAY @4240 = @4241
  IF ~~ THEN REPLY @4242 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t4_a
  IF ~~ THEN REPLY @4243 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t4_stand
  IF ~~ THEN REPLY @4244 DO ~IncrementGlobal("ED#E2Tob","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t4_c
END

IF ~~ THEN BEGIN ed_t4_a
  SAY @4245
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t4_stand
  SAY @4246
  IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN EXIT
  IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN GOTO ed_t4_love
END

IF ~~ THEN BEGIN ed_t4_love
  SAY @4247
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t4_c
  SAY @4248
  IF ~~ THEN EXIT
END

// =============================================================================
// ROMANCE
// =============================================================================

// --- Romance 1: afraid of losing you -----------------------------------------
IF ~Global("ED#E2TobRom","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_tr1
  SAY @4260
  IF ~~ THEN REPLY @4261 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr1_a
  IF ~~ THEN REPLY @4262 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr1_b
  IF ~~ THEN REPLY @4263 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
SetGlobal("ED#E2RomActive","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr1_end
END

IF ~~ THEN BEGIN ed_tr1_a
  SAY @4264
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tr1_b
  SAY @4265
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tr1_end
  SAY @4266
  IF ~~ THEN EXIT
END

// --- Romance 2: the eighth name ----------------------------------------------
IF ~Global("ED#E2TobRom","GLOBAL",3)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_tr2
  SAY @4270
  IF ~~ THEN REPLY @4271 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr2_a
  IF ~~ THEN REPLY @4272 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr2_b
END

IF ~~ THEN BEGIN ed_tr2_a
  SAY @4273
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tr2_b
  SAY @4274
  IF ~~ THEN EXIT
END

// --- Romance 3: the scar -----------------------------------------------------
IF ~Global("ED#E2TobRom","GLOBAL",5)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_trs
  SAY @4180
  IF ~~ THEN REPLY @4181 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_trs_a
  IF ~~ THEN REPLY @4182 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_trs_b
  IF ~~ THEN REPLY @4183 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_trs_c
END

IF ~~ THEN BEGIN ed_trs_a
  SAY @4184 = @4185
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_trs_b
  SAY @4186
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_trs_c
  SAY @4187
  IF ~~ THEN EXIT
END

// --- Romance 4: after the verdict, room for two -----------------------------
IF ~Global("ED#E2TobRom","GLOBAL",7)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_tr3
  SAY @4280 = @4281
  IF ~~ THEN REPLY @4282 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr3_a
  IF ~~ THEN REPLY @4283 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr3_b
  IF ~~ THEN REPLY @4284 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tr3_c
END

IF ~~ THEN BEGIN ed_tr3_a
  SAY @4285
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tr3_b
  SAY @4286
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tr3_c
  SAY @4287
  IF ~~ THEN EXIT
END

// --- Romance 5: Chapter 10, the night before the Throne ---------------------
IF ~Global("ED#E2TobRom","GLOBAL",9)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_trn
  SAY @4190 = @4191
  IF ~~ THEN REPLY @4192 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)
SetGlobal("ED#E2Stay","GLOBAL",1)~ GOTO ed_trn_a
  IF ~~ THEN REPLY @4193 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_trn_b
  IF ~~ THEN REPLY @4194 DO ~IncrementGlobal("ED#E2TobRom","GLOBAL",1)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_trn_c
END

IF ~~ THEN BEGIN ed_trn_a
  SAY @4195
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_trn_b
  SAY @4196
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_trn_c
  SAY @4197
  IF ~~ THEN EXIT
END

// --- Withdrawal: another romance became committed ----------------------------
IF ~Global("ED#E2TobRomBye","GLOBAL",1)~ THEN BEGIN ed_tob_rom_bye
  SAY @4290
  IF ~~ THEN DO ~SetGlobal("ED#E2TobRomBye","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ EXIT
END

END
