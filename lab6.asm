#-------------------------------------------------------------------
#  Lab 6: Blackjack
#-------------------------------------------------------------------

.intel_syntax noprefix
.data

# String constants
	WelcomeMsg: .asciz "=== Welcome to Jelly Bean Blackjack! ==="
	StartMsg:   .asciz "You start with 10 jelly beans. Try not to lose them all!"
	NewHandMsg: .asciz "--- New Hand ---"
	StashMsg:   .asciz "Your jelly bean stash: "
	BetMsg:     .asciz "How many jelly beans do you wager? "
	MinBetMsg:  .asciz "Minimum bet is 1. Setting bet to 1."
	MaxBetMsg:  .asciz "You can\'t bet more than you have! Setting bet to "
	Card1Msg:   .asciz "Your first card: "
	Card2Msg:   .asciz "Your second card: "
	YourTotal:  .asciz "Your total: "
	DealerShows: .asciz "Dealer shows: "
	HitStandMsg: .asciz "Hit (1) or Stand (2)? "
	DrewMsg:    .asciz "You drew: "
	BustMsg:    .asciz "BUST! You went over 21!"
	RevealMsg:  .asciz "Dealer\'s hidden card is revealed."
	DealerTotal: .asciz "Dealer\'s total: "
	DealerDraws: .asciz "Dealer draws: "
	DealerBust: .asciz "Dealer busts! You win!"
	DealerWins: .asciz "Dealer wins."
	YouWin:     .asciz "You win!"
	PushMsg:    .asciz "Push! It\'s a tie. Bet returned."
	BrokeMsg:   .asciz "You\'re out of jelly beans! Game over."
	AgainMsg:   .asciz "Play another hand? Yes (1) / No (2): "
	WalkMsg:    .asciz "You walk away with "
	WalkEnd:    .asciz " jelly beans. Thanks for playing!"
	NewLine:    .asciz "\n"

# Game state variables
	playertotal: .quad 0
	dealertotal: .quad 0
	playercard:  .quad 0
	dealercard:  .quad 0
	bet:         .quad 0
	stash:       .quad 0
	choice:      .quad 0

.text
.global Program

Program:

# Display Opening Messages

	lea rcx, WelcomeMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, StartMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ

	mov rcx, 10
	mov stash[rip], rcx


# Game Loop
GameLoop:

# Display Opening Loop Messages

	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, NewHandMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, StashMsg[rip]
	call PrintStrZ
	mov rcx, stash[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ


# Get Bet

	lea rcx, BetMsg[rip]
	call PrintStrZ

	call ScanInt64
	mov bet[rip], rcx


# Compare input to valid range

	mov rcx, bet[rip]
	cmp rcx, 1
	jl LessThanOne

	mov rcx, bet[rip]
	cmp rcx, stash[rip]
	jg MoreThanStash

	jmp DealInitialCards

LessThanOne:

	mov rcx, 1
	mov bet[rip], rcx

	lea rcx, MinBetMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ

	jmp DealInitialCards

MoreThanStash:

	mov rcx, stash[rip]
	mov bet[rip], rcx

	lea rcx, MaxBetMsg[rip]
	call PrintStrZ
	mov rcx, bet[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ


DealInitialCards:

# Deal Player Card 1

	mov rcx, 10
	call GetRandom
	add rcx, 1
	mov playercard[rip], rcx
	mov playertotal[rip], rcx

	lea rcx, Card1Msg[rip]
	call PrintStrZ
	mov rcx, playercard[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ


# Deal Player Card 2

	mov rcx, 10
	call GetRandom
	add rcx, 1
	mov playercard[rip], rcx
	mov r12, rcx
	mov rcx, playertotal[rip]
	add rcx, r12
	mov playertotal[rip], rcx

	lea rcx, Card2Msg[rip]
	call PrintStrZ
	mov rcx, playercard[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, YourTotal[rip]
	call PrintStrZ
	mov rcx, playertotal[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ


# Deal Dealer Card 1 (face up)

	mov rcx, 10
	call GetRandom
	add rcx, 1
	mov dealercard[rip], rcx
	mov dealertotal[rip], rcx

	lea rcx, DealerShows[rip]
	call PrintStrZ
	mov rcx, dealercard[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ


# Deal Dealer Card 2 (hidden — no display)

	mov rcx, 10
	call GetRandom
	add rcx, 1
	mov dealercard[rip], rcx
	mov r12, rcx
	mov rcx, dealertotal[rip]
	add rcx, r12
	mov dealertotal[rip], rcx


# Player's Turn (Do...While choice==1 AND playertotal<=21)
PlayerTurnLoop:

	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, HitStandMsg[rip]
	call PrintStrZ

	call ScanInt64
	mov choice[rip], rcx

	cmp rcx, 1
	jne PlayerTurnCheck

# option1: Player hits

	mov rcx, 10
	call GetRandom
	add rcx, 1
	mov playercard[rip], rcx
	mov r12, rcx
	mov rcx, playertotal[rip]
	add rcx, r12
	mov playertotal[rip], rcx

	lea rcx, DrewMsg[rip]
	call PrintStrZ
	mov rcx, playercard[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, YourTotal[rip]
	call PrintStrZ
	mov rcx, playertotal[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ

	# Check for bust
	mov rcx, playertotal[rip]
	cmp rcx, 21
	jle PlayerTurnCheck

	lea rcx, BustMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ

PlayerTurnCheck:
	# Continue while choice==1 AND playertotal<=21
	mov rcx, choice[rip]
	cmp rcx, 1
	jne PlayerTurnDone
	mov rcx, playertotal[rip]
	cmp rcx, 21
	jg PlayerTurnDone
	jmp PlayerTurnLoop

PlayerTurnDone:


# Dealer's Turn (only if player did not bust)

	mov rcx, playertotal[rip]
	cmp rcx, 21
	jg PlayerBusted

	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, RevealMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, DealerTotal[rip]
	call PrintStrZ
	mov rcx, dealertotal[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ

	# Dealer hits while dealertotal < 17
DealerHitLoop:
	mov rcx, dealertotal[rip]
	cmp rcx, 17
	jge DealerHitDone

	mov rcx, 10
	call GetRandom
	add rcx, 1
	mov dealercard[rip], rcx
	mov r12, rcx
	mov rcx, dealertotal[rip]
	add rcx, r12
	mov dealertotal[rip], rcx

	lea rcx, DealerDraws[rip]
	call PrintStrZ
	mov rcx, dealercard[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, DealerTotal[rip]
	call PrintStrZ
	mov rcx, dealertotal[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ

	jmp DealerHitLoop
DealerHitDone:


# Determine Winner

	# If dealerTotal > 21: dealer busts, player wins
	mov rcx, dealertotal[rip]
	cmp rcx, 21
	jle CheckDealerWins

	lea rcx, DealerBust[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ
	mov rcx, stash[rip]
	add rcx, bet[rip]
	mov stash[rip], rcx
	jmp HandDone

CheckDealerWins:
	# Else if dealerTotal > playerTotal: dealer wins
	mov rcx, dealertotal[rip]
	cmp rcx, playertotal[rip]
	jle CheckPlayerWins

	lea rcx, DealerWins[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ
	mov rcx, stash[rip]
	sub rcx, bet[rip]
	mov stash[rip], rcx
	jmp HandDone

CheckPlayerWins:
	# Else if playerTotal > dealerTotal: player wins
	mov rcx, playertotal[rip]
	cmp rcx, dealertotal[rip]
	jle CheckPush

	lea rcx, YouWin[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ
	mov rcx, stash[rip]
	add rcx, bet[rip]
	mov stash[rip], rcx
	jmp HandDone

CheckPush:
	# Tie — push, bet returned (stash unchanged)
	lea rcx, PushMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ
	jmp HandDone

PlayerBusted:
	# Player busted — lose the bet
	mov rcx, stash[rip]
	sub rcx, bet[rip]
	mov stash[rip], rcx

HandDone:

	# Display updated stash
	lea rcx, StashMsg[rip]
	call PrintStrZ
	mov rcx, stash[rip]
	call PrintInt64
	lea rcx, NewLine[rip]
	call PrintStrZ

	# Check if player is broke
	mov rcx, stash[rip]
	cmp rcx, 0
	jg NotBroke

	lea rcx, BrokeMsg[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ
	jmp GameOver

NotBroke:

	# Play again?
	lea rcx, AgainMsg[rip]
	call PrintStrZ
	call ScanInt64
	mov choice[rip], rcx

	cmp rcx, 1
	je GameLoop


GameOver:

	lea rcx, NewLine[rip]
	call PrintStrZ

	lea rcx, WalkMsg[rip]
	call PrintStrZ
	mov rcx, stash[rip]
	call PrintInt64
	lea rcx, WalkEnd[rip]
	call PrintStrZ
	lea rcx, NewLine[rip]
	call PrintStrZ

	call ProgramEnd
