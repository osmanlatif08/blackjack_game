class Hand
  attr_reader :cards

  def initialize
    @cards = []
  end

  def add_card(card)
    @cards << card
  end

  # Calculate the best possible hand value (handling aces optimally)
  def value
    total = 0
    aces = 0

    @cards.each do |card|
      total += card.value
      aces += 1 if card.ace?
    end

    # Adjust for aces if we're over 21
    while total > 21 && aces > 0
      total -= 10  # Convert one ace from 11 to 1
      aces -= 1
    end

    total
  end

  def blackjack?
    @cards.length == 2 && value == 21
  end

  def bust?
    value > 21
  end

  def clear
    @cards = []
  end

  def card_count
    @cards.length
  end

  def cards_display
    @cards.map(&:display_value)
  end
end
