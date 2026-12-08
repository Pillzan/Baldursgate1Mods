# Elara's caravan quest: walkthrough

> **Spoiler warning.** This page tells you the whole quest: who is behind the ambush, every choice, how each one ends, and what you get for it. If you want to find it out in play, stop reading here.

Elara's personal quest comes in three acts. "The Ravine Road" plays in Baldur's Gate: Enhanced Edition and is complete on its own: six steps, from her fourth talk to the widow of the man who died in the ravine. "What the Wagons Carried" plays in Shadows of Amn and follows the same thread to the man who paid for the ambush. You don't need to have played act 1 to play act 2. "The Collector" plays in Throne of Bhaal and ends the quest.

The quest is about justice, not revenge. Each act ends with a choice that is yours: kill the guilty man, hand him over to the law, or let him go. Elara gives her opinion and remembers what you chose, but she doesn't leave the party over any of the choices.

---

## Act 1: The Ravine Road (Baldur's Gate)

This act is for the Baldur's Gate: Enhanced Edition part of the mod. It tells the whole of "The Ravine Road", a quest in six steps that runs from her fourth talk in Chapter 3 to a widow's door in the city of Baldur's Gate. It says nothing about Shadows of Amn beyond the one thing Hask tells you.

**The idea.** Elara wants to know who is behind the ambush that killed her caravan. The trail runs through a cache of stolen goods, a meeting place, the bandit camp and a ravine hideout to the man who led the ambush, and then, as an epilogue, on to the city, where the coin came from.

**What you need.**

- Elara in the party. Every step is started by her or needs her to be there. Dismissing her only pauses the quest; nothing is created twice if you take her back.
- Her **fourth personal talk** (the one about the ambush in the ravine) for the first step. In scripts that is `ED#ElaraTalk` 8 or more.
- **Chapter 4 to 6** for the camp lead and Peldvale. The expanded steps before the camp need **Chapter 3**.
- **Chapter 5 to 7** for the epilogue in Baldur's Gate, because the city is closed before Chapter 5. The epilogue is only offered in a game that started in Baldur's Gate (not on a character imported from Siege of Dragonspear).

**The journal.** The quest has one journal title, "The Ravine Road". Each step replaces the earlier entry, so only one entry is open at a time and it tells you what to do next. The first entry is the exception: it names no place.

**A note on timing.** Her talks come after a pause, about 45 minutes of play by default (`ed_talk_delay` in `lib/config.tpa`; if you changed it, every "45 minutes" in this guide changes with it). The quest talks use no timer of their own, with one exception: step 6 has a three-day fallback in game time. The scenes after a fight start when the fight is over and nobody is in sight; they never start in combat.

### Overview

| Step | Where | What you do |
|---|---|---|
| 1 | Anywhere, Chapter 3 | Hear her ask to follow the trail |
| 2 | Lion's Way (AR2700) | Fight the scavengers at the cache, see the graves |
| 3 | High Hedge (AR3200) | Fight the sergeant and his scouts |
| 4 | Anywhere, Chapter 4 to 6 | Hear about the signet ring and Corvin Hask |
| 5 | Peldvale (AR2400) | Meet Hask, fight, choose his fate |
| 6 | Baldur's Gate (Chapter 5 to 7) | Follow three leads, fight the mercenaries, find the widow |

Steps 2 and 3 are optional. If you reach Chapter 4 before you have played them, they are skipped and the quest goes on from step 4.

### Step 1: the hook

**What triggers it.** You finish Elara's fourth talk while the game is still in **Chapter 3** (before the party has picked up Davaeorn's note to Tazok in the bandit camp, which begins Chapter 4). All three endings of the talk continue into the hook.

**What happens.** She says that wagons that heavy do not vanish. Whoever took them carried the goods away and sold them, and that leaves a trail. She wants to find where they took what they stole. There is no choice to make. The journal gets the first entry, "The Ravine Road":

> **The Ravine Road.** Elara cannot forget the caravan she lost to bandits on the ravine road south of Elturel. The wagons were not simply burned: the goods were carried off to be sold. She wants to find where the bandits took what they stole, and she asks that we watch for any sign of it on the roads.

The entry names no place. The two places in steps 2 and 3 are found by walking into them: **Lion's Way**, the road between Candlekeep and the Coast Way, and later **High Hedge**, south of it.

If you have your fourth talk in Chapter 4 or later, the plain ending plays and the quest starts at step 4.

### Step 2: the cache in Lion's Way

**What triggers it.** You enter **Lion's Way** (AR2700) with Elara in the party, after the hook and before the camp lead. Six bandits are standing around a broken wagon near the middle of the map: three swordsmen, two archers and a leader. They are scavengers picking over the plunder. They are neutral until they see you.

**The fight.** Fight all six. Nothing is hidden: it is a plain fight on open ground.

**What Elara says.** Once the last one has fallen, she stops. Beside the wagon is a row of seven shallow graves, the earth barely turned. She asks you not to walk across them, kneels, and says the seven names. You have two replies: "Take as long as you need, Elara." or "They will be remembered. We will see to it." They only change one line. She takes a creased paper from one of the dead: an **order signed with a single H**, telling the crew to bring what is left of the goods to **High Hedge** and wait. She means to go there.

**Rewards.** 120 gold from the scavengers' purse, and the **Crumpled Order** (a plain item, nothing to equip). The journal entry is replaced:

> **The Ravine Road.** In Lion's Way we found where the goods of Elara's caravan were hidden, and beside them the seven who died with it, buried in shallow graves. We killed the scavengers who were picking over the plunder. One of them carried an order signed only with the letter H: the crew is to bring what is left of the goods to High Hedge, south of Lion's Way, and wait there. Elara wants to see who comes.

### Step 3: the meeting place at High Hedge

**What triggers it.** You enter **High Hedge** (AR3200) with Elara in the party, after step 2 and before the camp lead. A bandit sergeant stands in the middle of the map with four scouts around him: two swordsmen and two archers. They are neutral until they see you.

**The fight.** Fight all five. The sergeant is the hardest of the group.

**What Elara says.** She goes through the sergeant's belongings and finds a second paper, newer than the first and unsigned. It says that the goods have gone on to **Tazok's camp**, in the north, and that the men are to follow as soon as it is quiet. She says she hoped for a name, and that the trail leads her to the place you were heading for all along. You can answer: "Then we follow it to the camp." or "Whoever he is, he has been in this longer than we knew."

**Rewards.** 150 gold. The journal entry is replaced, and tells you to go to Tazok's camp.

### Step 4: the signet

**What triggers it.** All of these:

- Elara is in the party and you have had her fourth talk.
- You have reached **Chapter 4** (the bandit camp) and are not yet past Chapter 6.
- Elara and you can both talk, you are not in combat, and no enemy is in sight.

This is the original lead of the quest. It does not need steps 1 to 3, and it does not wait for the 45-minute timer: it can follow talk 4 directly.

**What happens.** She shows you a signet ring from the bandits' plunder. It belonged to Oren Talvesk, the spice merchant who died in the ravine with his two sons. A note with the ring names the man who took it: **Corvin Hask**, Tazok's lieutenant, who led the ambush. He is hiding with what is left of his crew in **Peldvale**. If you played steps 2 and 3, her words change: the note is in the same hand as the order signed with the H, and now the H has a whole name. If Elara was in the party when you entered the bandit camp, she found the ring herself. If not, it was in your share of the plunder. Only her first line changes.

Your answer doesn't matter: all three replies start the quest. The journal entry is replaced by the one for Peldvale and the earlier entries of steps 1 to 3 are erased.

### Step 5: Peldvale and Corvin Hask

**What triggers it.** You travel to **Peldvale** (AR2400), the wilderness area east of the Friendly Arm Inn, with the quest active and Elara in the party.

**The camp.** Hask is sitting by a dead fire near the middle of the map with four men: two swordsmen and two archers. They don't attack on sight. **Two more archers are on the rocks** to the south, with a view of the camp, and they are neutral as well. When the fight starts, **three more swordsmen come in from the road in the north**.

**Hask.** Talk to Hask, or walk up to him. He recognizes Elara from the ravine. Whatever you ask him, he confesses the same thing: **the ambush was not chance. A man from Athkatla paid Tazok with Amnian gold for that caravan and only that one.** Hask never learned his name: soft hands, an Athkatla voice, rings on every finger. Elara says that she came for justice, not blood, and that the judgment is yours as well as hers. You choose:

| Choice | What happens | Elara |
|---|---|---|
| **"He dies here."** | Hask and all his men attack. | She does it, but it doesn't feel the way she thought it would. |
| **Hand him to the Flaming Fist.** | Hask gives up. His men attack anyway, because they won't go to the gallows. After the fight Hask walks off to give himself up. **Reputation +1.** | This is what she wanted: the names of the seven read aloud in a court. |
| **Let him go.** | Elara objects, then accepts your judgment. Hask's men don't trust him any more and attack anyway. After the fight Hask leaves. | She stays angry, but she accepts it. |

You fight his men in every case: the four at the fire, the two archers on the rocks and the three from the north. Hask himself only fights if you choose to kill him.

**The ending and the reward.** Once Hask is dealt with and the fight is over, Elara speaks one last time about the outcome. You get:

- **2500 XP** for the party.
- **The Seven Names**, a plain silver amulet with the names of the seven dead cut into the back. +1 to all saving throws and immunity to fear. Anyone in the party can wear it.

The journal entry for Peldvale is closed. If you stop here, the quest is complete. The epilogue below opens a little later.

### Step 6: the man from Athkatla (epilogue)

This step is the detective part of the quest. It starts after step 5 is closed.

**What triggers it.** You have closed step 5, you are in **Chapter 5, 6 or 7**, Elara is in the party and no friendship talk of hers is waiting. She starts it herself. She says that a man paid for the ravine from a warm room, and that coin like that came north by ship, through the harbour of Baldur's Gate. She wants to ask in three places: the harbour master's office, the dockside tavern, and the Low Lantern. You can answer "Then we ask. Lead the way, Elara." or "He is in Amn, Elara. Do we follow him that far?" (she says one city at a time). The journal gets the entry "The Ravine Road" again, and the three places.

**The three leads.** Each lead is a person who appears the first time you enter his place after she started the talk. They have nothing to say before that:

| Lead | Where | What he says |
|---|---|---|
| Harbour clerk | The harbour master's office (AR0702), Docks | **Right.** The ledger shows an Amnian crate every autumn, signed for by four hard men who went to the inn at the far south-east end of the first district. |
| Dockhand | The dockside tavern (AR1215), Docks | **Right.** He remembers a chest that took six men to lift, and the four men who signed for it. He followed them to the same inn. |
| Doorman | The Low Lantern (AR0133) | **A dead end.** Men like that do not come here. He sends you back to the harbour. |

Each of the two right leads gives you the same result, and either one is enough. After either, the journal points to the inn.

**The inn.** Walk to the **inn at the far south-east end of the first district** of the city (its door is on the first district's map near the bottom right). Go through the inn to its **back room**. A broad man in a good coat sits there with five others.

**The fight.** The captain talks to you first. He knows you have been asking at the docks. Whatever you answer ("Who pays you? We want the man behind the ravine." or "We are leaving. One way or the other."), he attacks, and so do the five others: three swordsmen and two archers. If you spared Hask or gave him to the Fist, the captain also says something about it.

**The note.** When the room is quiet, Elara goes through the captain's coat. Under the lining is an unsigned note from the man who paid them: "a merchant who has never had to hold a sword himself", of Athkatla, who does not want any coin traced to a house there. It names no one. Elara says that she will find him one day, and that there is one thing she can do now: find Oren Talvesk's widow, Isbel, who sold the stall and came to Baldur's Gate. You get **250 gold** from the mercenaries. The journal tells you to look for Isbel on the plaza of the first district.

**The widow.** Isbel Talvesk is standing on the **plaza of the first district**. Walk up to her with Elara. She asks Elara to tell her how her husband and sons died. Elara tells the truth and holds out Oren's signet ring. You choose:

| Choice | What happens |
|---|---|
| **"Give her the ring, Elara."** | The ring goes home. **Reputation +1.** Isbel gives you **400 gold** and **Talvesk's Ward**. |
| **Keep the ring, as proof against the man who paid.** | Isbel agrees. Elara promises that it comes home when he is named. Isbel gives you **100 gold** and the Ward. |

**Talvesk's Ward** is a round steel shield, a Medium Shield +1 (AC +2) with an extra +1 against missile weapons. Anyone can use it. On its inner rim are the seven names. The journal entry is closed.

The epilogue gives no extra XP. The quest is now over in Baldur's Gate.

### Choices at a glance

| Where | Choice | Result |
|---|---|---|
| Graves (step 2) | Either reply | Only a line changes |
| Camp lead (step 4) | Any reply | All start the quest |
| Peldvale (step 5) | Kill / Flaming Fist / let go | The three endings above. Fist: Reputation +1 |
| The leads (step 6) | Which place you ask | Harbour or tavern lead on; the Low Lantern is a dead end |
| The captain (step 6) | Either reply | He attacks anyway |
| The widow (step 6) | Return the ring / keep it | Reputation +1 and 400 gold, or 100 gold. The shield either way |

### If a step does not trigger

- **Keep Elara in the party.** Every step needs her. Dismiss her and nothing new appears; bring her back and walk into the place again. Nothing is created twice.
- **No hook.** It plays only if you have her fourth talk in Chapter 3. In Chapter 4 or later the quest simply starts at the signet (step 4).
- **No fight in Lion's Way or at High Hedge.** You need the hook (step 1), Elara in the party when you **enter**, Chapter 3 and no camp lead yet. If you entered without her, leave and come back: the bandits are created on entry, once. High Hedge also needs the cache (step 2) to be won. If you reach Chapter 4 first, steps 2 and 3 are never offered; the quest continues from step 4 and nothing is lost. If you raided the camp but did not pick up Davaeorn's note, the chapter is still 3 and the fights are still offered.
- **A bandit is missing.** The step finishes when every bandit of the group that still exists is dead. A man who walked away or who died out of sight does not hold it up.
- **Her scene at the graves or at High Hedge does not start.** It starts only in that area, with no enemy in sight and both of you able to talk. Stay in the area a moment; if you left, it plays when you return.
- **Both steps skipped, or only one played.** The signet talk (step 4) has three versions: with no earlier step, after the hook, and after the cache or High Hedge. The earlier journal entries are always replaced. If the lead can no longer be given (Chapter 7), the old entries are erased by the game itself.
- **No Hask.** Hask and his men appear when you enter Peldvale with the lead given and Elara in the party. They are created once. If you left Elara behind, the camp is empty; take her back and walk in again.
- **Hask's men, archers or reinforcements are dead before the talk.** The fight still ends the quest. If one of them is missing (not dead), the close does not wait for him.
- **Hask dies before he speaks.** The quest still ends. The confession about Amn is then missing from the journal and the journal entry that closes the quest is shorter.
- **The close does not start.** Elara must be alive and in the party, and the whole fight must be over: Hask dealt with and every man dead. If she is dead, the close waits until she is back. Leaving Peldvale mid-fight does not close the quest.
- **Old saves.** A game saved with version 0.7.0 keeps its quest. If the fight was already over, the close plays as before. If it was not, the archers on the rocks are missing but the reinforcements come. A game that closed the quest before still gets the epilogue in Chapter 5 to 7.
- **The epilogue does not start.** You must be in Chapter 5 to 7 in a game that began in Baldur's Gate, step 5 must be closed, Elara must be in the party, and none of her friendship talks may be waiting. If Elara is dead it never starts.
- **No leads in the three places.** They are created when you first enter the place **after** she started the talk. Enter each one with the party. A lead that is killed is gone, but the other right lead still works.
- **Both right leads are dead, or you have lost the thread.** If both right leads are dead, or three days of game time have passed since she began and you still do not know the inn, Elara remembers the inn herself, in a short talk, and the journal points to it. (A rare gap: if Elara is not in the party at that moment, the recall waits until she is.)
- **The back room is empty.** Go through the inn's front door. The mercenaries appear when you enter the back room once the inn is known (a lead's word, or her recall). They are created once.
- **No note scene.** It plays only in the back room, once the mercenaries are dead and nobody is in sight. If you left first, it plays on your next visit.
- **No widow.** She appears on the plaza of the first district, once, after the mercenaries are dead. She stands in the open part of the plaza; walk up to her.
- **The widow does not talk.** She talks when she sees the party and Elara can talk. If Elara is not in the party, she waits and tells you she is waiting for Elara. If Elara has died, the widow has her own lines for it and the ending is the same.
- **The widow is dead.** The journal entries are erased, you get no shield and the epilogue stays unfinished. It does not affect anything else.
- **The journal looks stuck.** Each entry tells you the next step. If it names a place, go there with Elara.

---

## The Order's hearing (Shadows of Amn)

This is Elara's other Shadows of Amn quest. It has nothing to do with the caravan, but act 2 below waits for it. You need no earlier act. It is a short quest in three steps: a summons, a hearing and three talks afterwards. Its journal title is "The order's summons".

### How it starts

You have had **four of her talks** in Shadows of Amn (friendship or romance: the counter `ED#E2Friend` or `ED#E2Rom` is 8 or more). Then the next time you are in an Athkatla exterior with Elara in the party and no enemy in sight, a page finds you. The exteriors are the City Gates, the Docks, the Slums, the Bridge District, Waukeen's Promenade, the Temple District and the Government District. Indoor areas do not count.

### Step 1: the summons

**Where.** Any of those exteriors, with Elara in the party and able to talk.

**What happens.** **Page Tomas**, a boy in the tabard of the Radiant Heart, runs up to you out of breath. Ser Aldric Vane has brought a charge before Prelate Wessalen "concerning the company you keep", and the Prelate will hear it in the order's hall in the Temple District. Elara asks what the charge is (Tomas does not know). You answer:

- "We will come. I would like to hear this charge for myself."
- "What business does the order have with my company?" (the page says he is only a page)
- "Tell the Prelate we will come when we have the time."

All three lead to the same place: the quest starts and the journal gets the entry **The order's summons**. The talk timer is restarted, so no friendship talk follows at once. There is no time limit: the hearing waits for you.

### Step 2: the hearing

**Where.** The order's hall (AR0903), in the Temple District, with Elara in the party and able to talk. When you enter, **Ser Aldric Vane**, a tall knight with an iron-grey beard, stands beside the Prelate. Walk up to the Prelate to begin. The hearing starts only when Elara can talk, so if she has left the party or is dead, the hearing waits until she is back in the hall with you.

**The charge.** Ser Aldric says that Elara travels with a child of Bhaal and kept it from the order, and that she should be commanded to leave your company today, by the fourth Tenet (obey the lawful commands of those set above you). If you are in a romance with her, he adds that she is bewitched. Elara answers truthfully.

**Your three replies.** In the hearing you get three chances to speak. The Prelate listens to all of them and to your standing in the city:

1. After the charge: "I did not choose my father..." (calm), "Call me Bhaalspawn once more, knight..." (threatening) or "I have nothing to say to this man." (neutral). If you are a knight of the order yourself, there is a fourth reply that counts as calm.
2. After Elara's answer (she says that she will obey every lawful command, but not a command to abandon someone who has done no wrong): "Do not trust me, then. Trust her." (calm), "The order should be grateful..." (arrogant) or "Trust is your affair, Prelate, not mine." (neutral).
3. After the fourth Tenet: "Only that she has been honest with you and with me..." (calm), "Take her oath from her, Prelate, and you will answer to me for it." (threatening) or "Give your judgment and be done with it." (neutral).

**How it is judged.** The hearing keeps a score and she wins at **3 or more**:

| Part | Points |
|---|---|
| Your Reputation is 14 or more | +2 |
| Your Reputation is 10 to 13 | +1 |
| Your Reputation is under 10 | 0 |
| **Keldorn** is in the party and can speak, or you are a knight of the order (not both) | +1 |
| Each calm reply | +1 |
| Each neutral reply | 0 |
| Each threatening or arrogant reply | -2 |

So with a good name (14+) one calm reply is enough, and with a poor one you need Keldorn or your own standing and two or three calm replies. Keldorn speaks for you once Ser Aldric has answered the first reply.

**The outcome.**

| Result | What happens |
|---|---|
| **Won** | The Prelate dismisses the charge: the blood of a companion is not a sin. Elara stays a paladin, and the vigil later makes her a knight of the order (she is a squire until then). Ser Aldric walks out ("I will be watching, squire"). |
| **Lost** | The Prelate casts her out of the Order of the Radiant Heart. Torm's favour leaves her: she is a **fallen paladin**, and her paladin abilities are gone. She **stays in the party** and does not blame you. Ser Aldric walks out. Nobody turns hostile. |

The journal entry is closed in both cases (one entry for each outcome).

### Step 3: the aftermath

The first aftermath talk comes about **5 minutes of play** after the judgment, and the next two about 45 minutes apart (the usual talk pause). They come before any other talk, they play only when no enemy is in sight, and Keldorn adds a closing line to each if he is in the party.

| | If she won | If she lost |
|---|---|---|
| Talk 1 | Outside the hall: her hands are shaking. You answer: "You were magnificent in there." / "It is over. Breathe." / "Ser Aldric will not let this go." | The tabard: she folds it for the last time. "I am sorry, Elara." / "You do not have to stay with me." / "They were wrong." |
| Talk 2 | The vows renewed: she knelt before Torm's statue and said all nine again. | Prayers without an answer: she prayed, and there was nothing. |
| Talk 3 | Ser Aldric's watchers: one of his men has been following her for three days. | Her own oath: she wrote one for herself, to protect the weak, tell the truth and stand beside you. |

Every reply only changes one line of her answer. When the third talk is over, the quest is done, and act 2 below can start (in Chapter 2, 3 or 6).

### If a step does not trigger (Order's hearing)

- **No page.** You need four talks done, Elara in the party, an Athkatla exterior, no enemy in sight, and no page already out. If a page is left behind in another area, wait about 3 minutes of real time and a new one comes. Two pages never talk at once.
- **The page found you without Elara.** He walks away without delivering the summons. A new one comes when she is back.
- **Ser Aldric is not in the hall.** Enter the hall (AR0903) with Elara in the party after the summons. He is created if he is missing.
- **The hearing does not start.** Walk right up to the Prelate, with Elara alive, in the party and able to talk, and no enemy in sight. Ser Aldric tells you the Prelate will hear the matter only when she stands before him.
- **Ser Aldric dies before the hearing.** There is no charge. The quest ends as a win: Elara says one line about him, the journal closes and there are no aftermath talks.
- **Prelate Wessalen dies before the hearing.** Same ending: no one is left to judge. If he dies **before the summons**, no page comes, there is no journal entry, and she says one line. Friendship and romance talks go on as after a hearing, and act 2 is not held up.
- **Dismissed.** Dismissing her changes nothing about the quest. Once she has been cast out, the option to send her back to the order's hall is replaced by waiting in the Temple District.
- **Act 2 does not start.** It waits for the hearing and its aftermath to be over. Leaving for Brynnlaw (Chapters 4 and 5) pauses it until Chapter 6.

---

## Act 2: What the Wagons Carried (Shadows of Amn)

### How it starts

Act 2 starts after **Elara's hearing at the Order of the Radiant Heart** (her other Shadows of Amn quest, described below) is over and its aftermath has been talked through. It also needs:

- Elara in the party.
- Chapter 2 or 3 (Athkatla), or Chapter 6 after you have come back from Spellhold.

Talks come with a pause between them, about 45 minutes of play by default. If you leave Athkatla for Brynnlaw with the quest unfinished, it waits and picks up again in Chapter 6.

### The opener: what happened to Hask?

Elara tells you that she means to find whoever paid for the ambush. If you haven't heard her fifth friendship talk, she first tells the story of the ravine in a few lines.

What she asks depends on whether she was with you in Baldur's Gate. When she rejoined you in Shadows of Amn, she asked whether you had travelled together.

- **You travelled together.** She asks how it ended with Hask, and you answer:
  - "We killed him." / "We handed him to the Flaming Fist." / "We let him go." She remembers it with you, the way it went.
  - "We killed him, before he could say a word." For when Hask died before he confessed. The confession reached Elara later, through one of Tazok's men and the Flaming Fist.
  - "We never went after him." She doesn't blame you. The Flaming Fist caught him later, and a letter from Elturel brought her his confession from the gallows.
- **You didn't travel together.** She tells you she hunted Hask down herself after Tazok's camp fell and walked him to the Flaming Fist. He told her about Amn on the road.

In every case she now knows that a man in Amn paid. She means to start with the Council's toll records. The journal gets the entry **What the Wagons Carried**.

### The lead: Ammon Varrel

One talk later, Elara has been through the toll house. Two months after the ravine, Oren Talvesk's own crates of spice came into Athkatla. The toll was paid under the seal of **Ammon Varrel**, a merchant of the city.

She also tells you something she has never told anyone. The caravan carried a relic from Torm's temple in Elturel: **the Bulwark**, the shield of the temple's first knight. It was in her keeping. Varrel kept it to sell to a collector.

Varrel has a warehouse at the north end of the **Docks**. The quest adds a note on the Docks map: **Ammon Varrel's warehouse**.

### The warehouse

Enter the warehouse with Elara in the party. Varrel is there with four hired swords and a mage. They don't attack at once.

Varrel offers you **10,000 gold** to forget the whole thing. Before you choose, Elara says one line that looks back on what was done with Hask, and asks you not to take his gold. You choose:

| Choice | What happens |
|---|---|
| **"You die here, Varrel."** | Varrel and all his men attack. |
| **Hand him to the Council's guard.** | Varrel's men fight. They won't hang for his ledgers. Varrel waits it out, then leaves to give himself up. **Reputation +1.** |
| **"Hand over the shield, and you can walk out of here."** | No fight. Varrel calls off his men, hands over the shield and leaves with them. Elara doesn't like it, but the shield goes home, and that is what she swore. You get no XP from the men. |

Varrel's offer is never actually on the table: there is no reply that takes his gold.

### The ending and the reward

Elara speaks once more, then takes up the shield. You get:

- **15,000 XP** for the party.
- **The Bulwark of Elturel**, a large shield +2: AC +3 (+4 vs. missiles), +1 to saves vs. death, and *Remove Fear* on the whole party once per day. **Only Elara can use it**, because it is a relic of her own temple. She can use it whether or not she has fallen.

The journal entry is closed.

### The last talk: the seven names

Some time later, Elara asks you to listen while she says the names of the seven aloud, once, to someone who knows what they mean:

> Oren Talvesk. Daven Talvesk. Pell Talvesk, who was eleven. Maera Dunholt. Garrow Fenn. Tamsin Reed. Brother Hollis of Torm.

She used to say them as a penance. Now they are only names again, people she knew and lost. This talk ends the quest.

---

## Act 3: The Collector (Throne of Bhaal)

### If an act of Shadows of Amn was left unfinished

Throne of Bhaal closes what Shadows of Amn left open, so nothing is lost. If you never followed the lead to Varrel, or left Athkatla before the shield was recovered from the warehouse, the quest entry is closed in Throne of Bhaal with a few lines (in the second case, the shield is gone from the warehouse when Elara sends for it). If the names talk was still waiting, it plays in Throne of Bhaal. Act 3 starts in every case. You don't need to have played acts 1 or 2.

### How it starts

Act 3 starts in **Chapter 9**, once you have reached Amkethran after the siege of Saradush, when Elara is in the party and you are not in the pocket plane. It comes some time after her previous talk, and after any verdict or caravan talk that is already waiting. It does not start once you have gone to the Throne of Bhaal for the last battles (Chapter 10), because from there you cannot travel back. Finish it before you face Balthazar in Amkethran: the journal says so too. If you go on to the Throne with the collector not yet dealt with, the journal entry is closed there and the shield stays as it was. Elara tells you that a priest of Torm from Elturel found her with a letter from the keeper of the temple's reliquary. Hired men have been watching the party. The man behind them is **Ishaq yn Dalaar**, a collector of holy relics from Calimport, who wants the **Bulwark of Elturel**.

What she says depends on what became of the shield. If you carry it, he wants to buy it. If it was lost or sold, he has it. If Varrel was never judged and you never followed his trail in Shadows of Amn, she first tells the story of the caravan again in a few lines. Either way, the journal gets the entry **The Collector**.

### The camp: Abazigal's Lair

The journal says where to go: the open ground below **Abazigal's Lair**, east of Amkethran, in the southeast of the world map. The place is marked on the world map once Elara has told you about it. When you arrive there, the camp also gets its own note on the area map: **Ishaq yn Dalaar's camp**. Elara must be in the party when you arrive.

The collector sits under an awning with a band of six: Kesra the Sand Lion (a fighter), Jhamal the Kindler (a war mage), Malvek, Priest of Cyric, and three bowmen. They don't attack on sight.

### The offer

Ishaq offers you **50,000 gold** for the Bulwark if you have it. If he has it, he offers to sell it back for **30,000**, or to keep it and give you 10,000 and a letter of credit. There is no reply that takes his gold. Elara says one line that looks back on Hask and Varrel. You choose:

| Choice | What happens |
|---|---|
| **"You die here, Ishaq."** | The collector and all his band attack. |
| **"You will give yourself up to Torm's temple."** | Ishaq agrees and steps back, but his hired band fights. When it is over he walks out to give himself up. |
| **"Leave your relics, and you can walk away."** | Ishaq agrees and steps back, but the band was promised a share of the hoard and fights. When it is over he leaves with empty hands and his relics stay behind. |

There is always a fight with his band. If you choose the temple or let him go, Ishaq himself does not fight. If his band is already dead when you choose, he gives in without ceremony. Once you have spared him, he keeps out of the fight and cannot be killed, so a stray spell does not undo your choice. If one of your spells or arrows makes him hostile, he turns peaceful again at once and goes on his way.

### The ending and the rewards

When the fight is over, Elara speaks one last time. You get:

- **50,000 XP** for the party.
- **The Awakened Bulwark of Elturel**, a large shield +3: AC +4 (+5 vs. missiles), +1 to saves vs. death, *Remove Fear* on the whole party once per day and *Protection from Evil, 10' Radius* once per day. **Only Elara can use it.** If you had the old Bulwark, it becomes the new one in her hands. If not, she finds it in his baggage.
- **The Morning Sunburst**, an amulet stolen from the Song of the Morning in Beregost: AC +2, +2 to all saving throws and immunity to level drain. Anyone can wear it. If you killed Ishaq, take it from his body. Otherwise Elara gives it to you.

The journal entry is closed. When your road ends, the epilogue tells that the shield went home to Torm's temple in Elturel.

---

## Quick reference

| | Act 1: The Ravine Road | Act 2: What the Wagons Carried | Act 3: The Collector |
|---|---|---|---|
| Game | Baldur's Gate | Shadows of Amn | Throne of Bhaal |
| Starts | The hook at the end of talk 4 (Chapter 3), the signet in Chapter 4 to 6, the epilogue in Chapter 5 to 7 | After the hearing at the Radiant Heart, in Chapter 2, 3 or 6 | In Chapter 9, after Saradush |
| Where | Lion's Way, High Hedge, Peldvale, then Baldur's Gate | The Docks, Varrel's warehouse | Abazigal's Lair, east of Amkethran |
| Enemy | Scavengers, a sergeant's band, Corvin Hask with nine men, six mercenaries | Ammon Varrel, four hired swords and a mage | Ishaq yn Dalaar and a band of six |
| Choices | Kill / Flaming Fist / let go; return or keep the ring | Kill / Council's guard / take the shield and let him go | Kill / Torm's temple / let him go |
| Reward | 2500 XP, The Seven Names, Talvesk's Ward | 15,000 XP, The Bulwark of Elturel | 50,000 XP, The Awakened Bulwark of Elturel, The Morning Sunburst |
