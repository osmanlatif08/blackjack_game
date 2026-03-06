class Game
  # Game states
  STATES = {
    initial:     'initial',
    player_turn: 'player_turn',
    dealer_turn: 'dealer_turn',
    finished:    'finished'
  }.freeze

  attr_reader :player_hand, :dealer_hand, :deck, :state, :message, :result, :history, :id

  def initialize
    @id           = SecureRandom.hex(8)
    @deck         = Deck.new
    @player_hand  = Hand.new
    @dealer_hand  = Hand.new
    @state        = STATES[:initial]
    @message      = nil
    @result       = nil
    @history      = []
  end

  def deal
    # Clear hands from any previous game
    @player_hand.clear
    @dealer_hand.clear
    @result  = nil
    @message = nil
    @history = []

    # Check if we need a new deck (when less than 20 cards remain, reshuffle)
    @deck = Deck.new if @deck.remaining_cards < 20

    # Deal two cards to player and dealer (alternating)
    @player_hand.add_card(@deck.draw)
    @dealer_hand.add_card(@deck.draw)
    @player_hand.add_card(@deck.draw)
    @dealer_hand.add_card(@deck.draw)

    @history << "Player dealt: #{@player_hand.cards_display.join(', ')} (#{@player_hand.value})"
    @history << "Dealer showing: #{@dealer_hand.cards[0].display_value}"

    if @player_hand.blackjack?
      # Player has blackjack
      if dealer_blackjack?
        @result  = :push
        @message = "Push! Both have blackjack."
        @state.  = STATES[:finished]
      else
        @result  = :player_blackjack
        @message = "Blackjack! You win!"
        @state   = STATES[:finished]
      end
    elsif dealer_blackjack?
      @result   = :dealer_blackjack
      @message  = "Dealer has blackjack. You lose."
      @state    = STATES[:finished]
    else
      @state    = STATES[:player_turn]
      @message  = "Your turn. Hit or Stand?"
    end
  end

  # Player hits (takes another card)
  def hit
    return { error: "Game is not in player turn state" } unless @state == STATES[:player_turn]

    @player_hand.add_card(@deck.draw)
    @history << "Player hits: #{@player_hand.cards_display.join(', ')} (#{@player_hand.value})"

    if @player_hand.bust?
      @result  = :player_bust
      @message = "Bust! You went over 21. You lose."
      @state   = STATES[:finished]
      return { bust: true }
    end

    { bust: false, value: @player_hand.value }
  end

  # Player stands
  def stand
    return { error: "Game is not in player turn state" } unless @state == STATES[:player_turn]

    @state   = STATES[:dealer_turn]
    @message = "You stand. Dealer's turn..."

    dealer_play
  end

  # Dealer plays according to standard rules: hits on 16 or less, stands on 17 or more
  def dealer_play
    while @dealer_hand.value < 17
      @dealer_hand.add_card(@deck.draw)
      @history << "Dealer hits: #{@dealer_hand.cards_display.join(', ')} (#{@dealer_hand.value})"
    end

    @history << "Dealer final: #{@dealer_hand.cards_display.join(', ')} (#{@dealer_hand.value})"

    if @dealer_hand.bust?
      @result = :dealer_bust
      @message = "Dealer busts! You win!"
    else
      determine_winner
    end

    @state = STATES[:finished]
  end

  # Determine winner when neither busts
  def determine_winner
    player_value = @player_hand.value
    dealer_value = @dealer_hand.value

    if player_value > dealer_value
      @result = :player_wins
      @message = "You win! #{player_value} beats #{dealer_value}."
    elsif dealer_value > player_value
      @result = :dealer_wins
      @message = "Dealer wins. #{dealer_value} beats #{player_value}."
    else
      @result = :push
      @message = "Push! Both have #{player_value}."
    end
  end

  # Check if dealer has blackjack
  private

  def dealer_blackjack?
    @dealer_hand.blackjack?
  end
end
