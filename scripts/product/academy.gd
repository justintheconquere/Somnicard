extends RefCounted
## Offline authored fundamentals. Completion is learning progress, never a skill rating.
const LESSONS = [
  {
    "id": "start",
    "title": "Read a hand",
    "subtitle": "Know the goal first, then make decisions.",
    "topic": "Preflop entry",
    "questions": [
      {
        "prompt": "You have two hole cards and five community cards on the board. How do hands compare at showdown?",
        "choices": [
          "Both hole cards must be used",
          "Pick the strongest five of the seven cards",
          "Compare all seven cards"
        ],
        "correct": 1,
        "reason": "Texas Hold'em makes the best five-card hand from seven cards. You may use two, one or zero hole cards; the remaining cards do not count."
      },
      {
        "prompt": "The board is A♠ K♠ Q♠ J♠ 10♠ and neither player folded. Who wins?",
        "choices": [
          "The player with higher hole cards",
          "The dealer",
          "They split the pot they both can win"
        ],
        "correct": 2,
        "reason": "The board already makes the highest straight flush, and no hole card can improve it. Players eligible for the same pot split it; a sixth card cannot break the tie."
      },
      {
        "prompt": "You had only about a 30% pot share, but you won this hand. What does that show?",
        "choices": [
          "You definitely made the right play",
          "Your opponent definitely made a mistake",
          "Results alone cannot judge a decision"
        ],
        "correct": 2,
        "reason": "A single result depends on the randomness of the deal. Review should return to the moment of the action and check the price, ranges and available actions, not judge the decision by the final win or loss."
      },
      {
        "prompt": "Board K♠ 9♦ 5♣ 2♥ 2♦: Player A has K♥ Q♣ and Player B has K♦ J♥. Who wins?",
        "choices": [
          "Player A wins: Q kicker beats J",
          "Player B wins: J is closer to the board",
          "A tie: both have two pair, kings and twos"
        ],
        "correct": 0,
        "reason": "Both best five-card hands have a pair of kings and a pair of twos from the board, so the first four cards are equal. The fifth card compares kickers: Player A uses Q and Player B uses J, so Player A wins. Do not call it a tie just because both have two pair."
      },
      {
        "prompt": "When comparing hand types, which is stronger: a flush or a straight?",
        "choices": [
          "A straight is stronger",
          "A flush is stronger",
          "Only the highest card counts"
        ],
        "correct": 1,
        "reason": "A flush ranks above a straight, so the top ranks of the two hands do not matter. Only when both hands have the same type do rank and kicker rules apply; suits have no ranking."
      }
    ]
  },
  {
    "id": "position",
    "title": "Blinds and position",
    "subtitle": "See clearly who acts first.",
    "topic": "Preflop entry",
    "questions": [
      {
        "prompt": "In a heads-up game, which blind does the player with the dealer button (D) usually post?",
        "choices": [
          "Small blind",
          "Big blind",
          "No blind"
        ],
        "correct": 0,
        "reason": "Heads-up, the button is also the small blind. Preflop the small blind acts first; postflop the big blind acts first. Do not confuse this with multiway order."
      },
      {
        "prompt": "A heads-up hand reaches the flop. Who acts first?",
        "choices": [
          "Button / small blind",
          "Big blind",
          "The last raiser on the previous street"
        ],
        "correct": 1,
        "reason": "Postflop, the first player still in the hand to the left of the button acts first. Heads-up that is the big blind, so the button has position and acts last."
      },
      {
        "prompt": "In a nine-handed game, why should an early-position player usually be more careful with a marginal starting hand than a late-position player?",
        "choices": [
          "Early-position cards are naturally smaller",
          "More opponents are still to act behind",
          "Early position must always raise"
        ],
        "correct": 1,
        "reason": "Players behind may raise, and you are also more likely to be out of position postflop. Entry ranges should consider position, stack depth and opponents, not just the absolute ranks of your two cards."
      },
      {
        "prompt": "Six-handed, after the flop: if the dealer (button) is still in the hand and can act, who acts last?",
        "choices": [
          "Big blind",
          "The last preflop raiser",
          "The dealer (button)"
        ],
        "correct": 2,
        "reason": "Postflop action starts with the first player still able to act to the left of the button and goes in seat order. A button still in the hand and able to act goes last; who raised preflop does not change this order."
      },
      {
        "prompt": "Why can late position usually play more starting hands than early position?",
        "choices": [
          "Acting later means seeing more action, and fewer players are left to act behind",
          "Late position gets better cards by luck",
          "Late position never posts blinds at any table"
        ],
        "correct": 0,
        "reason": "Late position sees more players' choices before acting, and fewer players are left to act behind. Information and position help with marginal hands, but ranges still depend on stack depth and opponents."
      }
    ]
  },
  {
    "id": "price",
    "title": "Price a call",
    "subtitle": "Use one fraction to cut expensive calls.",
    "topic": "Facing a bet",
    "questions": [
      {
        "prompt": "Facing a bet, the pot already has 60 chips and you must call 20 more. No side pot. Considering only this investment, what is the break-even threshold?",
        "choices": [
          "20%",
          "25%",
          "33.3%"
        ],
        "correct": 1,
        "reason": "After calling, the total pot is 60 + 20 = 80, so the threshold is 20 ÷ 80 = 25%. The 60 already includes the opponent's bet; do not add it twice."
      },
      {
        "prompt": "On the river the pot has 150 and you must call 50. You estimate only a 15% pot share against the opponent's range. Ignoring rake, which choice is better supported?",
        "choices": [
          "Call, because the pot is large",
          "Go all-in, because you already invested a lot",
          "Fold, because the share is below the 25% threshold"
        ],
        "correct": 2,
        "reason": "Chips already invested cannot be recovered and are not a reason to put in more. 50 ÷ 200 = 25%, and 15% is below the threshold a call needs; this also does not make going all-in viable."
      },
      {
        "prompt": "If your flop equity is above the current call threshold, must you call?",
        "choices": [
          "Not necessarily; later bets and equity realization also matter",
          "Yes; call whenever the equity is enough",
          "Yes; never fold any draw"
        ],
        "correct": 0,
        "reason": "The flop is not the end, and later bets may stop you from reaching showdown. Position, future pressure, reverse implied odds and multiway ranges all affect the real decision."
      },
      {
        "prompt": "Pot 100, opponent bets 50. Ignoring rake and later bets, what is the break-even threshold for calling 50?",
        "choices": [
          "50%",
          "25%",
          "33.3%"
        ],
        "correct": 1,
        "reason": "Before your call the pot holds the original 100 plus the opponent's 50; adding your 50 makes 200. The threshold is 50 ÷ (100 + 50 + 50) = 25%, not the call divided by the original pot."
      },
      {
        "prompt": "Pot 100, opponent bets 100. Ignoring rake and later bets, roughly what is the break-even threshold for calling?",
        "choices": [
          "25%",
          "50%",
          "33.3%"
        ],
        "correct": 2,
        "reason": "After calling, the total pot is 100 + 100 + 100 = 300, so the threshold is 100 ÷ 300 ≈ 33.3%. Compared with 25% against a half-pot bet, larger bets demand more equity to call."
      }
    ]
  },
  {
    "id": "sizing",
    "title": "Betting and raising",
    "subtitle": "Tell 'raise to' apart from 'raise by'.",
    "topic": "Taking initiative",
    "questions": [
      {
        "prompt": "Blinds 5 / 10, and the screen shows 'raise to 3 BB'. You have put in nothing this street yet; what is the target total?",
        "choices": [
          "15",
          "30",
          "40"
        ],
        "correct": 1,
        "reason": "1 BB is one big blind, or 10 chips. Raising to 3 BB means a total of 30 on this street, not 30 more on top of the existing bet."
      },
      {
        "prompt": "You have put in 10 this street and choose 'raise to 30'. How much more comes out of your remaining stack?",
        "choices": [
          "20",
          "30",
          "40"
        ],
        "correct": 0,
        "reason": "The raise amount is the street total. The new investment is 30 − 10 = 20; switching between BB and chips display does not change the actual amount."
      },
      {
        "prompt": "With a strong hand, should you always choose the largest raise?",
        "choices": [
          "Yes; strong hands must go all-in quickly",
          "Not necessarily; consider whether weaker hands continue and the effective stack",
          "Always betting one size is what GTO means"
        ],
        "correct": 1,
        "reason": "A value bet needs weaker hands to keep paying. An oversized bet may make them all fold; the board, ranges and effective stack decide which sizes are worth comparing."
      },
      {
        "prompt": "Blinds 5 / 10 and someone raised to 30. With a full stack, what is the minimum reraise total?",
        "choices": [
          "50",
          "40",
          "60"
        ],
        "correct": 0,
        "reason": "The previous raise went from the big blind's 10 to 30, so the full raise increment is 20. The next full raise must add at least 20, so the minimum raise is to 30 + 20 = 50; this is a total."
      },
      {
        "prompt": "Pot 100: you bluff 50 and lose if called, with no later action. What minimum fold rate does the opponent need to give for you to break even?",
        "choices": [
          "25%",
          "50%",
          "33.3%"
        ],
        "correct": 2,
        "reason": "When the opponent folds you win the original 100; when called you lose the 50 bet. Setting EV to zero gives a fold rate of 50 ÷ (100 + 50) ≈ 33.3%, which differs from the equity threshold for calling."
      }
    ]
  },
  {
    "id": "draw",
    "title": "Draws and risk",
    "subtitle": "Turn 'might hit' into a sensible estimate.",
    "topic": "Facing a bet",
    "questions": [
      {
        "prompt": "On the flop, your hole cards and the board hold four cards of one suit. How many cards of that suit remain unseen?",
        "choices": [
          "8",
          "9",
          "13"
        ],
        "correct": 1,
        "reason": "A suit has 13 cards; four are known, so nine remain. These are nominal outs and do not guarantee a win."
      },
      {
        "prompt": "On the turn you have 9 clean outs, with your two hole cards and four board cards known. What is the approximate chance to hit on the river?",
        "choices": [
          "19.6%",
          "36%",
          "50%"
        ],
        "correct": 0,
        "reason": "There are 52 − 6 = 46 unseen cards, and 9 ÷ 46 ≈ 19.6%. This is the one-card chance under the simplifying assumptions that all outs are clean and every unseen card is equally likely."
      },
      {
        "prompt": "You make your flush, but the board is paired. Why still watch the opponent's range?",
        "choices": [
          "A flush cannot beat a straight",
          "An opponent may have a full house or four of a kind",
          "A paired board cancels the flush"
        ],
        "correct": 1,
        "reason": "Hitting your draw does not mean you hold the nuts. With a paired board, full houses or four of a kind are possible and some outs may be dirty; judge with the public action."
      },
      {
        "prompt": "The flop gives 8 open-ended straight outs. Assuming you see both the turn and the river, about what is the chance at least one out appears?",
        "choices": [
          "17%",
          "31.5%",
          "50%"
        ],
        "correct": 1,
        "reason": "After five known cards there are 47 unseen cards, 39 of them not outs. The chance both cards miss is 39/47 × 38/46, so the complement is 1 − (39/47 × 38/46) ≈ 31.5%; hitting still does not guarantee a win."
      },
      {
        "prompt": "How should you understand the 'rule of 4 and 2' for draws?",
        "choices": [
          "A quick approximation: with two cards to come, outs × 4%; with one card, outs × 2%",
          "It is the exact probability for every draw",
          "With 9 outs, the next card is always 36%"
        ],
        "correct": 0,
        "reason": "It is a quick approximation: about × 4% when seeing two cards from the flop and × 2% for one card. With 9 outs and one card to come that is about 18%; on the turn the exact value is 9 ÷ 46 ≈ 19.6%. Also check whether the outs are clean."
      }
    ]
  },
  {
    "id": "range",
    "title": "From one hand to ranges",
    "subtitle": "Give each opponent a set of possible hands.",
    "topic": "River decisions",
    "questions": [
      {
        "prompt": "An opponent makes a large river bet. From this action alone, which statement is more reliable?",
        "choices": [
          "They surely have the nuts",
          "They surely are bluffing",
          "Update their range using earlier action and the board"
        ],
        "correct": 2,
        "reason": "One action usually mixes value hands and bluffs. Position, earlier bets, board changes and opponent style all provide information; you cannot read exact hole cards directly."
      },
      {
        "prompt": "You hold A♠. When building the opponent's possible hands, which must be excluded?",
        "choices": [
          "All ace-high hands",
          "Combos that contain the same A♠",
          "All suited hands"
        ],
        "correct": 1,
        "reason": "The same card cannot be in two hands. Blockers change the number of combos, but holding A♠ does not stop the opponent from holding another ace or other suited hands."
      },
      {
        "prompt": "The phone coach shows a 169-cell range grid. What does it express?",
        "choices": [
          "It has seen the opponent's exact hand",
          "An estimated relative distribution from public information",
          "The future order of the deck"
        ],
        "correct": 1,
        "reason": "A range grid groups combos into starting-hand classes. It comes from a model and known information, is an estimate that can be wrong, and is not proof of the opponent's hole cards."
      },
      {
        "prompt": "Ignoring blockers from known cards, how many hole-card combos make a specific pocket pair such as AA?",
        "choices": [
          "4",
          "12",
          "6"
        ],
        "correct": 2,
        "reason": "Choose two of the four aces: 4 × 3 ÷ 2 = 6 combos. Suited AK has one combo per suit, 4 total; offsuit AK has 4 × 3 = 12. Do not treat every class as the same number of combos."
      },
      {
        "prompt": "The board has one ace and you hold no ace. How many combos of AA remain possible for an opponent?",
        "choices": [
          "3",
          "6",
          "1"
        ],
        "correct": 0,
        "reason": "One ace is on the board and you hold none, so three aces remain unseen. An opponent's AA picks two of those three: C(3,2) = 3. Known cards reduce the number of combos."
      }
    ]
  },
  {
    "id": "review",
    "title": "Make review useful",
    "subtitle": "Improve one decision at a time.",
    "topic": "River decisions",
    "questions": [
      {
        "prompt": "To evaluate a flop call, what should you look at first?",
        "choices": [
          "The final river card and who won",
          "The pot, price, visible cards and action before the call",
          "The opponent's shown hole cards, treated as known at the time"
        ],
        "correct": 1,
        "reason": "Start from the information set before the action. Cards shown at the end can help you understand afterward, but they are not information you had at the time."
      },
      {
        "prompt": "Review shows two actions with very close estimated EV, and the gap is smaller than the estimation error. How should you read this?",
        "choices": [
          "The lower number must be a serious mistake",
          "It is a close choice; do not overread the ordering",
          "Always pick the first option from now on"
        ],
        "correct": 1,
        "reason": "Sampling and range modeling both carry error. When the gap is small, the reliable conclusion is usually that more evidence is needed, not that one option is certainly wrong."
      },
      {
        "prompt": "Which practice approach is better for steady improvement?",
        "choices": [
          "Only review the biggest loss and blame luck",
          "Repeat the largest raise without reading the spot",
          "Pick one topic, answer on your own first, then explain your choice"
        ],
        "correct": 2,
        "reason": "Practice price, sizing or river decisions separately, and note spots where you are still unsure. Thinking before revealing advice finds gaps in understanding better than just reading answers."
      },
      {
        "prompt": "In review, what information should judge the decision you made at the time?",
        "choices": [
          "Replace ranges with the opponent's final shown cards",
          "Only your hole cards, the board, public action and stacks visible at the time",
          "Only the final win/loss and pot size"
        ],
        "correct": 1,
        "reason": "Judge with what was visible when you decided: your hole cards, the board at that moment, public action and stacks. Cards shown later can aid understanding but were not facts you knew then."
      },
      {
        "prompt": "After one losing call, what is the most useful next step?",
        "choices": [
          "Switch to a more aggressive style at once",
          "Switch to a more conservative style at once",
          "Review and note your reasons at the time, then practice similar spots in the Training Room"
        ],
        "correct": 2,
        "reason": "Record the price, range and future plan you used when calling, then practice similar decisions in the Training Room to find gaps in understanding. One loss does not prove your style is wrong, and switching styles hides the real cause."
      }
    ]
  },
  {
    "id": "tools",
    "title": "Using the coach and GTO correctly",
    "subtitle": "Know what the tools can answer.",
    "topic": "River decisions",
    "questions": [
      {
        "prompt": "Can this game's heads-up river abstract CFR result be called full nine-handed GTO?",
        "choices": [
          "Yes; it is all poker",
          "No; player count, ranges and the action tree are restricted",
          "Yes, if it computes long enough"
        ],
        "correct": 1,
        "reason": "The current solve is limited to heads-up rivers with abstract ranges and a betting tree. Error inside the model is not error in the real game, and it does not apply to full multiway play."
      },
      {
        "prompt": "If the local coach advises calling, does that mean the opponent is surely weaker than you?",
        "choices": [
          "Yes; the coach knows the right answer for sure",
          "No; advice depends on estimated ranges and can be wrong",
          "Yes; it can see the opponent's hole cards"
        ],
        "correct": 1,
        "reason": "The coach uses only currently visible information and gives reference advice from estimated ranges; it cannot prove the opponent's actual hole cards."
      },
      {
        "prompt": "After switching the app to the background and coming back, how do you continue the current practice?",
        "choices": [
          "You must uninstall the game",
          "Return to the table and continue manually",
          "The background automatically acts for you"
        ],
        "correct": 1,
        "reason": "Going to the background pauses the hand; continue manually when you return so you do not miss an action. All practice and coach analysis run on this device."
      },
      {
        "prompt": "What does this game's detailed CFR analysis cover?",
        "choices": [
          "Only heads-up river abstractions",
          "All streets of full multiway games",
          "Exact multiway GTO for every starting hand"
        ],
        "correct": 0,
        "reason": "Detailed CFR analysis handles only heads-up river abstractions; ranges and available betting actions are limited by the model. It helps compare choices inside the model, but it is not full multiway GTO and does not apply directly to every street."
      },
      {
        "prompt": "When the coach's advice differs from your choice, what is the better way to handle it?",
        "choices": [
          "Decide at once that your choice must be wrong",
          "State your own reasons first, then compare with the basis of the advice",
          "Ignore all advice whenever the hand wins"
        ],
        "correct": 1,
        "reason": "Explain your range, price and plan first, then check which assumptions the advice used; this makes the source of disagreement easier to find. The coach has range estimates and model error; advice is a reference, not the only right answer."
      }
    ]
  },
  {
    "id": "texture",
    "title": "Read board texture",
    "subtitle": "Check connectedness and suits before choosing a size.",
    "topic": "Taking initiative",
    "questions": [
      {
        "prompt": "Between K♠ 7♦ 2♣ and J♥ 10♥ 9♣, which board is 'wetter' with more draws?",
        "choices": [
          "K♠ 7♦ 2♣",
          "Both have the same number of draws",
          "J♥ 10♥ 9♣"
        ],
        "correct": 2,
        "reason": "J♥ 10♥ 9♣ has connected ranks and two hearts, so it offers more straight and flush draws. K♠ 7♦ 2♣ has spread-out ranks and different suits, so it is usually drier. Wet describes draw structure; it does not mean someone already has a strong hand."
      },
      {
        "prompt": "On a board like J♥ 10♥ 9♣, how does equity usually shift for both sides after the turn?",
        "choices": [
          "It shifts more; many turn cards change who is ahead",
          "No turn card changes who is ahead",
          "Only an ace changes equity"
        ],
        "correct": 0,
        "reason": "On a connected board with a flush draw, many turn cards complete draws or bring new strong draws, changing both ranges' equity more. Leading now does not mean leading on the river; update your judgment with each card and action."
      },
      {
        "prompt": "On a dry high-card board like K♠ 7♦ 2♣, what is usually true of the preflop raiser?",
        "choices": [
          "With no flush draw, they must go all-in",
          "They usually have a range advantage and can often consider a small bet",
          "They must check regardless of position and ranges"
        ],
        "correct": 1,
        "reason": "A preflop raising range usually has more kings and strong pocket pairs, and often a range advantage on a dry high-card board, so a small bet is reasonable. The exact choice still depends on position, both ranges and the opponent; do not bet a fixed size from the board alone."
      },
      {
        "prompt": "Board 8♠ 8♦ 3♣: ignoring other known cards, how many eights remain unseen?",
        "choices": [
          "0",
          "2",
          "3"
        ],
        "correct": 1,
        "reason": "Two of the four eights are on the board, so two remain unseen; holding either makes three of a kind. To judge whether an opponent has trips, consider which hands with an 8 they enter the pot with preflop, such as A8 or suited 98, not just the paired board."
      },
      {
        "prompt": "On a single-suit board Q♠ 8♠ 4♠, what should you watch for when holding a pair with no spade?",
        "choices": [
          "Combos where the opponent already has a flush exist; be careful",
          "Three of a suit cancel the opponent's flush",
          "A pair with no spade is surely ahead"
        ],
        "correct": 0,
        "reason": "Three spades on the board let an opponent make a flush with two spades, so a pair with no spade needs care. Holding high spades blocks some flush combos, but blocking is only range information and does not prove you are ahead."
      }
    ]
  },
  {
    "id": "spr",
    "title": "Stack depth and SPR",
    "subtitle": "Look at remaining stacks together with the pot.",
    "topic": "Taking initiative",
    "questions": [
      {
        "prompt": "In a two-player pot, what does effective stack mean?",
        "choices": [
          "The two remaining stacks added together",
          "The larger remaining stack",
          "The smaller of the two remaining stacks"
        ],
        "correct": 2,
        "reason": "What the two players can win from each other later is limited by the smaller stack, so the effective stack is the smaller value. The deeper side's extra chips cannot be matched by this opponent and do not count toward effective depth."
      },
      {
        "prompt": "Flop pot 100, you have 400 left and your opponent has 300. What is the SPR?",
        "choices": [
          "3",
          "4",
          "7"
        ],
        "correct": 0,
        "reason": "SPR is the effective remaining stack divided by the current pot. The smaller remaining stack is 300, so SPR = 300 ÷ 100 = 3; do not use your own 400 or add both stacks."
      },
      {
        "prompt": "With a low SPR (such as 1–2), what is usually true of top pair on the flop?",
        "choices": [
          "Top pair must fold regardless of kicker",
          "It is easier to commit the whole stack",
          "It needs more large-bet streets than deep stacks"
        ],
        "correct": 1,
        "reason": "A low SPR means the remaining stack is small relative to the pot, so top pair more easily becomes a hand that can commit everything. Still consider kickers, board and opponent ranges; this is a change from stack depth, not automatic shoving with top pair."
      },
      {
        "prompt": "When the SPR is very high, how does the value of one pair usually change against several large bets?",
        "choices": [
          "With more chips, one pair is closer to the nuts",
          "One pair's value is unrelated to stack depth",
          "Its value drops and calls for more care"
        ],
        "correct": 2,
        "reason": "Deep stacks support several large bets, and when an opponent keeps putting in many chips, their range is more likely to hold hands stronger than one pair. One pair can still have showdown value, but shallow-stack commitment plans should not be copied directly."
      },
      {
        "prompt": "When an opponent has very little left and goes all-in, how should your draw treat implied odds?",
        "choices": [
          "There are no later bets to win, so implied odds are low; judge by current pot odds",
          "You can count chips the opponent would put in later as winnings",
          "A draw needs no price check as long as it can hit"
        ],
        "correct": 0,
        "reason": "The opponent is already all-in with no chips left to pay later, so you cannot count on winning another bet after hitting. Implied odds are low; compare your draw's equity with the call cost against the currently contestable pot, and check whether the outs are clean."
      }
    ]
  },
  {
    "id": "value",
    "title": "Value bets and bluffs",
    "subtitle": "First decide which hands you want to call or fold.",
    "topic": "River decisions",
    "questions": [
      {
        "prompt": "What is the key condition for a value bet to make sense?",
        "choices": [
          "Your hand only needs to look strong",
          "Worse hands will call",
          "All better hands must fold"
        ],
        "correct": 1,
        "reason": "A value bet wants calls from worse hands, so ask which weaker combos will pay this price. Holding a hand that looks good is not enough; bet size and the opponent's continuing range also affect value."
      },
      {
        "prompt": "What is the main purpose of a bluff bet?",
        "choices": [
          "Make worse hands pay",
          "Make every hand call",
          "Make better hands fold"
        ],
        "correct": 2,
        "reason": "A bluff profits by making hands that beat you fold, not by hoping weaker hands call. Whether it works depends on which combos the opponent folds, the cost of the bet and the board; do not bluff automatically just because your hand is weak."
      },
      {
        "prompt": "River pot 100: you bluff 100 and lose if called. What minimum fold rate does the opponent need for you to break even?",
        "choices": [
          "50%",
          "33.3%",
          "25%"
        ],
        "correct": 0,
        "reason": "A successful bluff wins the original 100; a failed one loses the 100 bet, so the break-even fold rate is 100 ÷ (100 + 100) = 50%. This assumes you lose when called and is not the equity needed to call."
      },
      {
        "prompt": "On the river you act first with a medium hand that beats some bluffs but loses to all value hands. What is usually reasonable?",
        "choices": [
          "Always shove to turn the medium hand into a bluff",
          "Check and try to reach showdown",
          "Always bet, because a pair must get value"
        ],
        "correct": 1,
        "reason": "Such hands rarely get called by worse and rarely fold out better, so checking toward showdown is common. If you face a bet later, judge with the price and the opponent's range; checking is not a promise to call any size."
      },
      {
        "prompt": "River pot 100, opponent bets 50, and you can only beat bluffs. Ignoring ties and rake, what minimum share of bluffs must the opponent's bet have for you to call?",
        "choices": [
          "50%",
          "33.3%",
          "25%"
        ],
        "correct": 2,
        "reason": "Calling 50 makes the total pot 100 + 50 + 50 = 200, so you need 50 ÷ 200 = 25% of the pot to win. When you can only beat bluffs, estimate whether the bluff share of the opponent's betting range reaches this threshold; above it, calling has a positive-EV basis."
      }
    ]
  },
  {
    "id": "multiway",
    "title": "Multiway pots",
    "subtitle": "Count every opponent still in the hand.",
    "topic": "Facing a bet",
    "questions": [
      {
        "prompt": "Compared with a heads-up pot, how does the chance a pure bluff takes the pot immediately usually change in a multiway pot?",
        "choices": [
          "It drops, because every opponent must fold",
          "It rises, because the pot is surely easier to take",
          "It stays the same; only one opponent needs to fold"
        ],
        "correct": 0,
        "reason": "For a pure bluff to win the pot outright, every opponent still in the hand must fold. Each extra opponent adds another chance to continue, so the success rate usually drops; do not decide to bluff multiway by reading only one opponent's range."
      },
      {
        "prompt": "When three players see the flop, how should your reading of strong hands change compared with a heads-up pot?",
        "choices": [
          "The chance someone has a strong hand is lower",
          "The chance someone has a strong hand is higher, and big commitments need stronger hands",
          "Top pair is enough to ignore the third player"
        ],
        "correct": 1,
        "reason": "With more players, the chance at least one has a strong hand is usually higher, and continued bets and raises deserve more respect. Large commitments generally need stronger hands, still judged with actual ranges, board and effective stacks."
      },
      {
        "prompt": "Blinds 5 / 10, two players have limped 10 each preflop, and the pot already holds 35. On the button with a small suited connector, roughly what is the price threshold for calling 10?",
        "choices": [
          "28.6%",
          "33.3%",
          "22.2%"
        ],
        "correct": 2,
        "reason": "After calling, the pot is 35 + 10 = 45, so the threshold is 10 ÷ 45 ≈ 22.2%. A multiway pot may pay more when you hit, but this threshold is only a starting point; also consider postflop position, equity realization and the risk of a raise behind."
      },
      {
        "prompt": "In a multiway pot, one opponent bets and another raises. What should you usually do with top pair and a weak kicker?",
        "choices": [
          "Be more careful; you are often behind",
          "Top pair is strong enough to call any raise",
          "Read only the bettor and ignore the raiser"
        ],
        "correct": 0,
        "reason": "A bet plus a raise in a multiway pot usually shows stronger continuing ranges, and top pair with a weak kicker is often dominated by a better top pair, two pair or a set. Consider both opponents' actions and the price; top pair is no guarantee for a large commitment."
      },
      {
        "prompt": "Two opponents go all-in in front of you, and your hand beats only one of them. How should you estimate the pot you can win?",
        "choices": [
          "Beating one is enough to win the whole pot",
          "Calculate the main pot and side pots you are eligible for separately",
          "Just split the three players' total chips into thirds"
        ],
        "correct": 1,
        "reason": "Different contributions form a main pot and side pots; each is calculated using your eligibility and the opponents in that pot. Beating only one opponent does not mean winning all the chips; split ties and side-pot awards change the actual share."
      }
    ]
  }
]

static func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() > question_ids().size(): return false
	for key in value:
		if not key is String or not key in question_ids(): return false
		var item = value[key]
		if not item is Dictionary or not item.get("correct") is bool: return false
		if not item.get("tries") is float and not item.get("tries") is int: return false
		if not is_finite(float(item.tries)) or item.tries < 1 or item.tries > 100000 or item.tries != int(item.tries): return false
		if not item.get("date") is String or item.date.length() > 40: return false
		if item.has("missed") and not item.missed is bool: return false
	return true

static func question_ids() -> Array:
	var out = []
	for lesson in LESSONS:
		for i in range(lesson.questions.size()): out.append(lesson.id + ":" + str(i))
	return out

static func progress(data: Dictionary) -> Dictionary:
	var answers: Dictionary = data.get("academy", {})
	var done = 0
	var next = 0
	var total = 0
	for i in range(LESSONS.size()):
		var count = 0
		for q in range(LESSONS[i].questions.size()):
			if answers.get(LESSONS[i].id + ":" + str(q), {}).get("correct", false): count += 1
		total += count
		if count == LESSONS[i].questions.size(): done += 1
	# First unfinished lesson remains a suggestion; every lesson is freely accessible.
	next = LESSONS.size() - 1
	for i in range(LESSONS.size()):
		if range(LESSONS[i].questions.size()).any(func(q): return not answers.get(LESSONS[i].id + ":" + str(q), {}).get("correct", false)):
			next = i
			break
	var today = Time.get_date_string_from_system()
	var attempts = data.get("attempts", []).filter(func(a): return str(a.get("date", "")).begins_with(today)).size()
	return {"lessons": done, "questions": total, "next": next, "today": attempts}

static func missed(data: Dictionary) -> Array:
	var answers: Dictionary = data.get("academy", {})
	var out: Array = []
	for id in question_ids():
		var item: Dictionary = answers.get(id, {})
		if item.get("missed", int(item.get("tries", 0)) > 1): out.append(id)
	return out

static func answer(store, lesson: int, question: int, choice: int, review_first_try: bool = false) -> Dictionary:
	if lesson < 0 or lesson >= LESSONS.size() or question < 0 or question >= LESSONS[lesson].questions.size(): return {"error": "Question not found"}
	var q = LESSONS[lesson].questions[question]
	if choice < 0 or choice >= q.choices.size(): return {"error": "Please choose an answer"}
	if not store.data.has("academy"): store.data["academy"] = {}
	var key = LESSONS[lesson].id + ":" + str(question)
	var old = store.data.academy.get(key, {})
	var correct: bool = choice == q.correct
	var needs_review: bool = old.get("missed", int(old.get("tries", 0)) > 1)
	if not correct: needs_review = true
	elif review_first_try: needs_review = false
	store.data.academy[key] = {"correct": correct or old.get("correct", false), "tries": mini(100000, int(old.get("tries", 0)) + 1), "date": Time.get_datetime_string_from_system(), "missed": needs_review}
	var saved: bool = store.save()
	return {"correct": correct, "reason": q.reason, "saved": saved}
