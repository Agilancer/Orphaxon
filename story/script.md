# Orphaxon: the script

Every word of the story that the game shows (the prompts for the buttons are in `scripts/hud.gd`). The game reads this file: each `##` heading is a text's name, the line in brackets under it is its heading on the screen, and the rest is shown as it stands (`~~so~~` is crossed out). Lines beginning with `>` are for us and are never shown, and neither are the `#` headings.

# 1. The line

## orders
[LIGHTER 3 OF THE TAMAR. ONE CREW.]
> Black screen, before anything is seen.

The lease on Selkirk passes to new owners on the first. They have asked for it empty. Walk the site and certify that it is. The Tamar is going to be broken up and can put you down on the way. She has no crew.

Complement was 212. 54 were brought off. The other 158 were written off in the second year and you need not account for them. Anything you find standing is to be treated as remains.

There was one application for this post.

## speaker
[PAD SPEAKER]
> A recorded voice, a woman's, as he steps down. It comes round again while he is near the pad.

Lighter on the pad. Lighter on the pad. Boarding is by number. This lift is for numbers fifty-five to seventy-two. Please have your number in your hand. Please walk. The lighter will not leave without you.

## log_first
[LIGHTER 3, SELKIRK PAD TO TAMAR]
> The ship's log, on the lighter. Not pressed on the player.

Lift 1. Left 08:00. Up 18. Remarks:
Lift 2. Left 08:40. Up 18. Remarks:
Lift 3. Left 09:20. Up 18. Remarks:
Lift 4. Due 10:00. Landed 10:00. Late by 4,018 days.

## call_1
[RADIO, CALL 1]
> A handset on the ground beside number 55.

Selkirk to Tamar. That's forty minutes, so I'm just asking. You've got my dad up there, he was last on. He'll have started telling somebody about his knees. If it's the captain, sorry. Over.

## notice
[FROM THE OFFICE, TO ALL STAFF]
> On the board inside the gate.

Some of the Level Six shift have a skin complaint. It is not serious. As a precaution everybody will be taken off tomorrow while the site is cleaned. You will be away for ten days. One bag each. Please strip your beds.

## rules
[PAINTED ON THE WALL]
> Painted large enough to read while moving. The seventh is in another paint.

THE LINE

1. Your number is your place.
2. You want to swap, you tell me.
3. Eighteen go up each time. It is how many seats.
4. You can leave to eat, sleep or use the toilet. Leave something on your number so we know you are coming back.
5. Don't touch what people leave.
6. If you are carrying somebody you stand on their number and not yours.

HRUSKA

7. If a number dies leave the gap. We are not closing up.

## place_58
[ON NUMBER 58]

Back in ten minutes

## place_61
[ON NUMBER 61]
> Nothing is said about number 62. Of all the walkers on their way to the pad, two go side by side.

Gone to look for my wife. Please keep my place.

## place_80
[ON NUMBERS 80 TO 83]

We are ~~four~~ three together. If there are only ~~three~~ two seats we will wait for the next one, thank you.

## suit_booth
[SUIT BOOTH]
> The machine speaks when he steps in for the first upgrade.

Good morning. You are not on the staff list.

Please stand still.

Left arm, present. Right arm ends eleven centimetres below the elbow. Healed. The mount is seated on the bone and the fit is good.

Please remove any rings.

## back_of_the_line
[PAINTED ON THE FLOOR, BEHIND NUMBER 212]

BACK OF THE LINE
STAND HERE

## swaps
[HRUSKA'S CLIPBOARD]
> By the last door, where he stood.

SWAPS

19 with 140. She is pregnant. OK
55 with 131. So the old man can stand with his daughter. OK
62 with 90. Married. OK
72 with 101. Money changed hands. NOT OK. Change back
91 with 203. He says he is in no hurry. OK
54 with 55. At the door. His knees. OK

## far_side
[SCRAPS OF PAPER, UNDER THE SAME CLIP]
> Pushed under the last door on the night of 24 October, and kept by Hruska behind the swaps. The player turns the page and reads them, and then the door opens, and there are six people on the floor on the other side.

HRUSKA

open it its us
there is six of us
they came up the lift they are in the roof
they dont make any noise
we cant bang on the door they come to it

HRUSKA

we can hear you

# 2. Level Four

> Behind the last door the mine lift goes down. What he finds to use was drawn from the stores and has the stores' tag on it still, and that is all that is said about any of it. Three of the heads are in the three large animals, because the people who had them could not put them down. Beside each lies a tin: 82, 140, 171. On the screen the name of the thing stands large, the tag under it, and under that the one line that says how it is used (`how_`; %s is the button).

## animals
[SAFETY OFFICE. LEVEL FOUR AND BELOW.]
> At the top of the mine lift.

CRABS. On the walls. Leave alone.
WASHING. In the air. Blind. Keep lamps low.
LAMPS. On the ceiling. Do not touch.
DOGS. Shy. Go round.
THE GUT. In the floor. You will not see it.

None of these has ever hurt anybody.

## got_boots
[DOUBLE-JUMP BOOTS]
> They stand on number 201 in the long hall, side by side. The fifth rule is on the wall two rooms back.

BOOTS, RIGGER'S, SPRUNG. ONE PAIR

Out: 2 October, to Pask
Due: 13 October
Back:

## how_boots

JUMP ONCE MORE IN THE AIR

## got_missiles
[MISSILES]

CHARGES, BLASTING. TWENTY

Out: 14 November, ten, to the Site Manager
There was nobody in the stores so I have signed for these myself. T. Oyelaran

## how_missiles

%s FIRES ONE

## got_three
[TRI-SHOT]

HEAD, DRILLING, THREE-WAY

Out: 19 September, to Sorley
Due: 19 September
Back:

## how_three

THREE BOLTS AT ONCE

## got_dash
[DASH HARNESS]

HARNESS, SLED. ONE MAN

Out: 11 May, to Voss
Due: 12 May
Asked him. Says Thursday
Asked him. Says Thursday

## how_dash

%s TO DASH, ON THE GROUND OR IN THE AIR

## got_claw
[CLIMBING GLOVE]

GLOVES, CLIMBING. ONE PAIR

Out: 20 September, to Ferris
Due: 21 September
Back: left hand only

## how_claw

LEAN ON A WALL TO HOLD IT, AND JUMP TO KICK OFF

## got_plate
[BLAST VEST]

VEST, BLASTING

Not been out

## how_plate

YOU TAKE HALF THE DAMAGE

## got_plasma
[PLASMA BEAM]
> In what is left of the gut. The tin beside it is 82.

HEAD, CUTTING, HOT

Out: 26 September, to Lowe
Due: 26 September
Back:

## how_plasma

GOES THROUGH WHATEVER IT HITS

## got_ice
[ICE BEAM]
> In what is left of the washing. The tin beside it is 140: the number somebody took so that a woman who was pregnant could have his.

HEAD, FREEZING, FOR WET GROUND

Out: 12 October, to Amis
Due: 12 October
Brought it to the counter. Could not put it down

## how_ice

WHAT IT FREEZES WILL BEAR YOUR WEIGHT

## got_wave
[WAVE BEAM]
> In what is left of the lamps. The tin beside it is 171. Number 172 was in the shower block, and held her breath.

HEAD, SOUNDING

Out: 20 October, to T. Rudd
Due: 20 October
Not to be sung into
Back:

## how_wave

GOES THROUGH WALLS

## how_heads
> After what each of the four heads does.

%s CHANGES WEAPON

## how_heads_touch
> The same, on a phone, where the button itself says WEAPON.

TAP WEAPON TO CHANGE HEADS

## pump_door
[IN PENCIL, ON A DOOR ON LEVEL FOUR]
> Oyelaran, on his way down to Six with the charges.

Not this way. There is somebody in here with no number. I asked him twice. He began to stand up, and he had not finished when I shut the door.

T. Oyelaran

## boss_borer
> What stands over the line at the foot of the screen that says how much of it is left. The first three are the names on the safety office's sign.

THE GUT

## boss_shroud

WASHING

## boss_lampmother

LAMPS

## boss_titan

NO NUMBER

# 3. The house

## letter_1
[A LETTER HE HAS WITH HIM. FIRST YEAR.]

Dear Mr. Lunn,

I hope you don't mind, the young man at the office gave me your address. I was last on the lighter and you had to get behind me and push. You shook hands with every one of us at the door, which I thought was very decent.

They tell me you have been in hospital and I was sorry to hear it.

They have given me a flat. Everything weighs more here than I remember and I can't lift the kettle if it's full. There is a second bedroom which is Ruth's and I have had the heating on in there because it was damp.

I know there will be a lot to arrange. When you go back, would you tell her the key is with the lady opposite, in case I'm out.

Yours sincerely,
Desmond Pellow

## numbers
[FROM THE SITE MANAGER, 3 OCTOBER]

To everybody who has written to me about the numbers.

They were drawn from a hard hat, in the mess, in front of anyone who wished to watch. Mine is 211. Hruska asked not to draw and to have the last, because somebody has to shut the door.

I looked for a fairer way to do it and I did not find one. If you think of one please come and tell me. I will be in the office until ten.

T. Oyelaran

## supper_158
[CHALKED ON THE BOARD IN THE MESS]

SUPPER FOR 158

Beans
The pink stuff

Whoever has the big ladle bring it back

QUIROGA

## supper_151
[CHALKED ON THE BOARD IN THE MESS]

SUPPER FOR 151

Beans

About the ladle. The doctor has explained it to me. Whoever you are please come in and bring the arm

## supper_127
[CHALKED ON THE BOARD IN THE MESS]

SUPPER FOR 127

I have made it for 158. The pot is the size it is

## supper_last
[CHALKED ON THE BOARD IN THE MESS]

On the stove. Help yourselves. I'm on 116 if anybody wants me

## call_11
[RADIO, CALL 11]

Selkirk to Tamar. You went over at ten past four and we all went out on the pad to have a look at you. You're ever so bright. Somebody waved. I won't say who, he's six foot four and he's asked me not to. Over.

## call_36
[RADIO, CALL 36]

Selkirk to Tamar. That's a day. I've been asked to keep it friendly, so I went and had a lie-down first. Where is he? Over.

## call_41
[RADIO, CALL 41]

Selkirk to Tamar. I do know what you're worried about. The doctor's told us, it's hands. Fine. But he said forty minutes, your lighterman, and we shook on it, so the way I see it he's still on his way and it's you that's keeping him. Over.

## statement
[STATEMENT OF NO. 172, TAKEN BY THE SITE MANAGER, 24 OCTOBER]

I was in the shower block. I had turned the water off and I could hear it on the tiles. It was on the wall and then it was on the ceiling. It was slow. It stopped over each of the stalls and then it went on to the next.

It stopped over mine. I held my breath and it went on.

Tom was in the end one with his water on, singing. He always sang. People had spoken to him about it.

He would not have heard me if I had called out, not with the water running. I would like that put down.

## not_found
[FROM THE SITE MANAGER, 25 OCTOBER]

The lift to Four has been stopped. The last door is shut and will stay shut. Please use the service way to the mess and the ward.

Not found since last night: 82, 118, 129, 140, 144, 150, 166, 171, 203.

I have asked Hruska. He says there was nobody at the door.

T. Oyelaran

## letter_2
[A LETTER HE HAS WITH HIM. FOURTH YEAR.]

Dear Mr. Lunn,

I have had no reply but I expect your post follows you about.

I see that the company had a good year and I thought, well, then they can spare the ship.

I have been trying to think what she had on. I would have said the green jacket, but when I picture it she is about nine, so I must have hold of the wrong day. You were stood right next to her. If you remember I would be glad to know.

When you go back, tell her there's no need to bring anything.

D. Pellow

# 4. The ward

## szabo_sorley
[CASEBOOK OF DR. I. SZABO, 22 SEPTEMBER]

Sorley, driller, Level Six, aged 34. He cannot open his right hand. He has been carrying the same spanner since Tuesday, and has slept with it. No pain. Colour good, skin warm, grip very strong. He is embarrassed more than anything.

I put him under and we took the spanner away by cutting it in three. In the morning he had hold of the bed.

## szabo_six
[CASEBOOK OF DR. I. SZABO, 27 SEPTEMBER]

I have been down to Six. It is one fibre, and I needed a ladder to see the top of it. It comes out of the east wall, and where the drill went there are four metres of nothing, and then the other end. The other end is dead. This end is doing what they all do. It puts out shoots and looks for the part that is missing.

I have written to the Office that it is in the hands of seven men and will not stay in seven. They have asked me to call it a skin complaint.

I wrote orphan axon in the book. The boy who types for me has made one word of it, and now the whole ward says it.

## call_148
[RADIO, CALL 148]

Selkirk to Tamar. It's Ruth. He's had my arm off so if I sound drunk that's why. Listen. I've been lying here working it out. They had to cut the handset out of my hand. I'd had hold of it since the third lift. I slept with it. I told everybody that was in case you called. I'd have had it on the day. I'd have had it when I shook his hand.

So can somebody go and look at him. Your pilot. It'd be the right one.

Please. I'm not being funny. Over.

## call_149
[RADIO, CALL 149]

Selkirk to Tamar. Get a pencil. Dr. Szabo is going to read you something. Go on. No, hold it down.

This is Szabo. You have fifty-four people there, and the pilot. Give each one a cup, and then ask for it back. If he cannot give it to you, you will take the arm, eleven centimetres below the elbow. Do not do it at the wrist. Do it today. Burn what you take, and keep him warm, and he will live. I have done nineteen here and they are all alive.

You do not need to be afraid of us. We can be fetched.

## call_153
[RADIO, CALL 153]

Selkirk to Tamar. Did you get that down? That's four times I've asked. You don't have to talk to us, I know you'll have been told. But if you got it, press your key twice. Just so I can tell him. He's sat here. He's combed his hair. Over.

## szabo_marsh
[CASEBOOK OF DR. I. SZABO, 20 OCTOBER]

Marsh, No. 104, died on the 11th. I was with him and there is no doubt of it. An hour afterwards he got out of bed, and went and stood on his number.

When a nerve is cut, the part beyond the cut is dead, but it has not been told. For a day, or two days, it goes on working. Touch it and the finger will move. Students see this and they do not like it. But it stops. Two days is the most I ever saw.

This is the ninth day. I went down the line this morning and felt for his pulse. He has none. He held my hand.

## szabo_crab
[CASEBOOK OF DR. I. SZABO, 29 OCTOBER]

Hruska brought me one of the crabs from Four, dead. They lived down there before there was a mine, and in fourteen years they never touched anybody. I do not think it was the animals that came up on the 24th.

I opened it on the steel table. The fibre is in it from end to end. It has followed the creature's own nerves, and where there were none it has made them.

## szabo_hands
[CASEBOOK OF DR. I. SZABO, 4 NOVEMBER]

I have done thirty-one. I do not count Sorley, whom I did at the wrist, and whose mother I have still to write to.

This afternoon my left hand closed on the handle of the dispensary door, and they have had to take the handle off the door so that I could sit down.

I am the only person here who can do the operation, and it takes two hands.

## szabo_day
[CASEBOOK OF DR. I. SZABO, 5 NOVEMBER. WRITTEN DOWN FOR HIM BY R. PELLOW]

I have told Mr. Oyelaran what I think. They are not ill. They are dead, and the thing on Six is keeping them on their feet. If it were cut again, on the living side, they would go as any cut nerve goes. They would have a day. They would go on with what they were doing for a day, and then they would stop.

He asked me if they would know. I am a surgeon of hands. I could not tell him.

It ought to be done. I ask only that it is not done while there is anybody who thinks that he is still coming.

## saw
[BOHANNON, WORK LOG, 7 NOVEMBER]

Dr. Szabo to instruct, having no use of his hands. Self to cut. Hruska to hold.

No. 133. Eleven centimetres. Twelve minutes. Died.
No. 160. Six minutes. Died in the night.
No. 97 would not have it. Says the lighterman takes you by the right hand at the door, and what is she going to give him.
No. 88, Mrs. Dunne. Dr. Szabo stopped talking part way. Finished without him. Died.

# 5. The workings

## shift_book
[SHIFT BOOK, LEVEL SIX, 19 SEPTEMBER]

Hole 14, wet.
Hole 15, wet.
Hole 16, dry to eight metres. Then soft for four. Then dry. Sorley says it pulled. Told him rock doesn't pull. Drew the bit and there was skin on it.
Stopped for dinner.
Hole 17.

## call_227
[RADIO, CALL 227]

Selkirk to Tamar. You were due over at ten past four. Everybody came out for it. They always do now, people bring a flask. We gave it half an hour. Over.

## call_402
[RADIO, CALL 402]

Selkirk to Tamar. They know about the handshake. I told Mr. Oyelaran, and he thought people ought to be told. This morning somebody had scraped my number off the pad.

Hruska's painted it back. He did it in front of everybody. Nobody has said anything to me about it, or about anything else. Over.

## call_611
[RADIO, CALL 611]

Selkirk to Tamar. They tell stories about him now, down the line. He's bringing two ships. He had to fight someone. He carried my dad up the steps on his back, apparently, and I was there, and he shoved him up by the behind. Hruska's got him at seven foot. He came up to my eyebrows.

I've stopped saying so. It only upsets them. Over.

## bunk
[SCRATCHED INTO THE UNDERSIDE OF A TOP BUNK]
> In the night shift's bunkroom, at the head of the mine.

his name is LUNN
he shook her hand on it
he told Ferris he has a brother keeps a shop in Leith
when I get off here I am going to see the brother

## call_1240
[RADIO, CALL 1,240]

Selkirk to Tamar. Mrs. Dunne came to take over. You'll know her, she's done my nights since I had my arm off, she's the one who says please. We had a nice talk about budgerigars. She kept her hands in her pockets the whole time, and it isn't cold.

I've told her I'm not tired. I'll do the nights from now on. Over.

## call_1377
[RADIO, CALL 1,377]

Selkirk to Tamar. Three more have stopped talking. They eat if you give it to them. They just go and stand on their numbers, and if you put them to bed they get up and go and stand on their numbers. I got Quiroga mixed up this morning and left him on 110 and when I looked round he'd gone back to 116. Over.

## letter_3
[A LETTER HE HAS WITH HIM. NINTH YEAR.]

Dear Mr. Lunn,

I am not a fool. I know what nine years is, and I know what was in the stores because I used to help count it.

But nobody has written to say so. I looked into it and they have to write, there is a form. So until I get the form I am her father and she has missed a connection, and you are the gentleman who said he was going back. I still have the heating on in there.

I'm not angry with you. I would like to know when.

D. Pellow

# 6. Power

## bohannon
[TAPED TO THE MAIN BOARD]

Down to a fifth. Keeping air, lifts, radio, pad lights, pad speaker. Everything else off from tonight.

Left alone this will run ten years. After that it wants looking at.

Bohannon

## parcel
[A NOTE HE HAS WITH HIM. ELEVENTH YEAR.]
> At the one resting place nobody can go round, before Signals.

Mr. Lunn,

You don't know me, I live opposite Mr. Pellow. He passed away on the second. It was quick, he was putting his shoes on.

He left a list of who should have what. There wasn't much. You are down for this. It's only a bit of tin with 54 on it so I hope it makes sense to you. He has put next to your name, for the count.

What do you want me to do with the key?

P. Corless (Mrs.)

# 7. Signals

## notebook
[RUTH PELLOW'S NOTEBOOK]

The set keeps a tape of everything, every band. I ran it back. After every call I've made there's a burst on the company's band, about a second and a half. It's in code so it's only a noise to me. But it's after, every time. Somebody is sat there.

After 153 there was the burst, and then a minute later two clicks. Hruska says the heater does that.

I told the doctor they'd got it.

## by_the_hand
[THE TAPE, READ WITH THE COMPANY'S KEY. OFFICE TO TAMAR, THE NIGHT BEFORE THE LIFTS.]

It passes by the hand. The site has been told it is a skin complaint. Your pilot is to take each passenger by the right hand at the door. Anybody who does not let go is not to be carried. He is not to say why.

## replies
[THE TAPE, READ WITH THE COMPANY'S KEY]

TAMAR. Lighterman has come forward with his right hand. We have sealed the lighter with him in it. Fifty-four passengers aboard, hands all good. Ready to send another pilot. Please advise.
OFFICE. No further lifts. Do not acknowledge Selkirk.
TAMAR. Selkirk 1 received. Not acknowledged.
TAMAR. Selkirk 2 received. Not acknowledged.

TAMAR. Selkirk 149 received in full and taken down. Passed to surgeon.
TAMAR. Operated 13:30 as per Selkirk. Lighterman will live. It works. Request permission to go back for them.
OFFICE. Not at this time.
TAMAR. Request permission to tell them it worked.
OFFICE. Not at this time.
TAMAR. Selkirk 153 received. They ask us to press the key twice.
OFFICE. Please do not.
TAMAR. Radio operator relieved of duty.

TAMAR. Selkirk 215 received. Not acknowledged.
TAMAR. Leaving orbit. Selkirk still calling.

## call_last
[RADIO, THE LAST CALL]

Selkirk to lighter. I've finished with Tamar. This one is for him.

It's call two thousand and something, I've lost the pencil.

The third light on the pad has gone, so come in from the other side, and come in slower than you did. You frightened people.

There's a hundred and six on their numbers. I went down this morning and counted. They've got them in their hands. That's me on the pad speaker, I did it the night before. I told them the lighter wouldn't leave without them.

I'm going to go down now and sit on mine. I can't say I'll manage the steps. If I don't, it's rule six.

I'd hate to have done all this and not be there when you come. Over.

# 8. Level Six

## oyelaran_last
[SHIFT BOOK, LEVEL SIX. THE LAST PAGE.]

Came down with the charges. Dr. Szabo says that if it is cut on this side they will have a day. I had made up my mind to do it.

There is a man at the end of the heading. He is sitting against the rock, and if he stood he would be four metres. It has given him the helmet and the shoulders. It has not finished his legs. He has his right hand out, open, the way he had it out at the door to everybody who got on.

I have not used the charges. I would have had to go up and walk past everybody and say that I had.

T. Oyelaran

## log_cut
[LIGHTER 3. BY HAND.]
> Comes up by itself when the thing on Six is dead. From here a clock runs in the corner of the screen, from 24:00.

Level Six cut at 16:20. Their hands have opened.

They have a day, by Dr. Szabo's figure, and then they stop.

Nine lifts at forty minutes is six hours.

# 9. The pad

## log_remarks
[LIGHTER 3, SELKIRK PAD TO TAMAR]
> The log again, before the first boarding. The empty column is filled in.

Lift 3. Left 09:20. Up 18. Remarks:

On the way up I could not let go of the throttle. I knew what it was. I had it already, so there was nothing down there that could do me any harm, and there were eighteen of them stood ready. I thought all of that. I had plenty of time to think it.

Then I docked and showed them my hand. I wanted somebody to look at it.

## log_acknowledged
[LIGHTER 3, SELKIRK PAD TO TAMAR]
> One line, under the remarks and above lift 4, and only if he pressed the key twice in the radio room. Nothing else is ever said about it.

Selkirk acknowledged.

## log_last
[LIGHTER 3, SELKIRK PAD TO TAMAR]
> Filled in from what the player did, a lift at a time, slowly. This is the best that can be done. The times come from the clock on the screen: lift 4 leaves when he has carried number 55 aboard, and the others follow it every forty minutes.

Lift 4. Left 20:00. Up 18. Carried 3, No. 55 first. Walked 15.
Lift 5. Left 20:40. Up 17. Walked 12, carried 5. Seat empty: 82.
Lift 6. Left 21:20. Up 18. Walked 11, carried 7.
Lift 7. Left 22:00. Up 18. Walked 13, carried 5.
Lift 8. Left 22:40. Up 17. Walked 12, carried 5. Seat empty: 140.
Lift 9. Left 23:20. Up 18. Walked 10, carried 8.
Lift 10. Left 00:00. Up 17. Walked 11, carried 6. Seat empty: 171.
Lift 11. Left 00:40. Up 18. Walked 12, carried 6.
Lift 12. Left 01:20. Up 14. Walked 10, carried 4. No. 212 shut the door.

Tamar left orbit 02:30. Nobody calling.

## log_last_shot
[LIGHTER 3, SELKIRK PAD TO TAMAR]
> A lift's line when some of its people were shot or never found. Every number that is missing is named, however many there are. A lift with nobody to take goes up all the same, and then nothing is written but the nought.

Lift 4. Left 20:00. Up 11. Carried 3, No. 55 first. Walked 8. Seats empty: 58, 60, 63, 64, 67, 70, 71.

## log_last_212
[LIGHTER 3, SELKIRK PAD TO TAMAR]
> Lift 12 when Hruska was killed and the rest were not.

Lift 12. Left 01:20. Up 13. Walked 9, carried 4. Seat empty: 212. I shut the door.

## log_last_none
[LIGHTER 3, SELKIRK PAD TO TAMAR]
> If every one of them was shot and only number 55 was carried. He flies all nine.

Lift 4. Left 20:00. Up 1. Carried No. 55.
Lift 5. Left 20:40. Up 0.
Lift 6. Left 21:20. Up 0.
Lift 7. Left 22:00. Up 0.
Lift 8. Left 22:40. Up 0.
Lift 9. Left 23:20. Up 0.
Lift 10. Left 00:00. Up 0.
Lift 11. Left 00:40. Up 0.
Lift 12. Left 01:20. Up 0. Door left open.

Tamar left orbit 02:30. Nobody calling.

## certificate
[CERTIFICATE OF VACANCY]
> The last screen. The figures are the player's own and always come to 212; these are the best that can be had. The printed form has three lines for figures: complement, brought off, remains. He writes in whatever else is needed for them to add up: somebody who shot some and left others has a line for each.

Site: Selkirk
Complement: 212
Brought off: 209
Not found: 3. Numbers 82, 140 and 171.
Remains: 0

I have walked the site and it is empty.

Signed: Lunn, Lighter 3

## certificate_not_empty
[CERTIFICATE OF VACANCY]
> If there is anybody he did not bring. He signs only what is true.

Site: Selkirk
Complement: 212
Brought off: 187
Not found: 3. Numbers 82, 140 and 171.
Remains: 22

I have walked the site. It is not empty.

Signed: Lunn, Lighter 3

## certificate_shot
[CERTIFICATE OF VACANCY]
> If he shot every one that walked, and carried every one that did not.

Site: Selkirk
Complement: 212
Brought off: 103
Shot: 106
Not found: 3. Numbers 82, 140 and 171.
Remains: 0

I have walked the site and it is empty.

Signed: Lunn, Lighter 3
