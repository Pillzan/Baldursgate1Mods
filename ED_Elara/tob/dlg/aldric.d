// Ser Aldric Vane in Throne of Bhaal (ED#ACCT.DLG), with Elara's lines in
// ED#E25J. Text: tob_aldric.tra. He is created near the party by her ToB
// override script (ED#E2Aldric 1) and starts this dialogue when he sees the
// player (tob/baf/acct.baf). He carries the order's final verdict on her.
//
// Ending:
//   ED#E2Aldric 2  he yields (the player's Reputation is 15 or more and the
//                  player asks him to), hands over the verdict and leaves
//   ED#E2Aldric 4  he fights; once he is dead the override script sets 3
// Either way the override script then readies the verdict talk
// (tob/dlg/talks.d), where she reads the letter.
//
// Hostility always goes through ActionOverride("ED#ACCT",Enemy()), so it can
// never land on Elara whatever speaker owns the last transition.
//
// His second line depends on the SoA hearing (mutually exclusive):
//   won       ED#E2Quest 2, not ED#E2Absentia 1
//   absentia  ED#E2Absentia 1 (her name was cleared while she was away)
//   fallen    ED#E2Quest 3

BEGIN ~ED#ACCT~

CHAIN IF ~Global("ED#E2Aldric","GLOBAL",1)~ THEN ~ED#ACCT~ ed_aldric
  @4300
  == ~ED#E25J~ @4301
  == ~ED#ACCT~ IF ~Global("ED#E2Quest","GLOBAL",2)
!Global("ED#E2Absentia","GLOBAL",1)~ THEN @4302
  == ~ED#ACCT~ IF ~Global("ED#E2Absentia","GLOBAL",1)~ THEN @4303
  == ~ED#ACCT~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @4304
  == ~ED#ACCT~ @4305
  == ~ED#E25J~ @4306
  == ~ED#ACCT~ @4307
END
  + ~ReputationGT(Player1,14)~ + @4308 + ed_aldric_yield
  + ~!ReputationGT(Player1,14)~ + @4308 + ed_aldric_refuse
  ++ @4309 EXTERN ~ED#E25J~ ed_aldric_elara
  ++ @4310 + ed_aldric_fight

CHAIN ~ED#ACCT~ ed_aldric_yield
  @4311
  == ~ED#E25J~ @4312
  == ~ED#ACCT~ @4313
  DO ~SetGlobal("ED#E2Aldric","GLOBAL",2)
ActionOverride("ED#ACCT",EscapeArea())~
EXIT

CHAIN ~ED#ACCT~ ed_aldric_refuse
  @4314
  == ~ED#E25J~ @4315
  DO ~SetGlobal("ED#E2Aldric","GLOBAL",4)
ActionOverride("ED#ACCT",Enemy())~
EXIT

CHAIN ~ED#E25J~ ed_aldric_elara
  @4316
  == ~ED#E25J~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @4317
  == ~ED#E25J~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @4318
  == ~ED#ACCT~ @4319
  DO ~SetGlobal("ED#E2Aldric","GLOBAL",4)
ActionOverride("ED#ACCT",Enemy())~
EXIT

CHAIN ~ED#ACCT~ ed_aldric_fight
  @4320
  == ~ED#E25J~ @4321
  DO ~SetGlobal("ED#E2Aldric","GLOBAL",4)
ActionOverride("ED#ACCT",Enemy())~
EXIT
