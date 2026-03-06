class Card
  SUITS = %w[hearts diamonds clubs spades].freeze
  RANKS = %w[2 3 4 5 6 7 8 9 10 J Q K A].freeze

  attr_reader :suit, :rank

  def initialize(suit, rank)
    @suit = suit
    @rank = rank
  end

  # Returns the black jack value of the card
  # Aces are 11 by default; face cards are 10; number cards are face value
  def value
    case @rank
    when 'J', 'Q', 'K'
      10
    when 'A'
      11
    else
      @rank.to_i
    end
  end

  # Ace cards can be counted as 1 instead of 11
  def ace?
    @rank == 'A'
  end

  def to_s
    "#{@rank} of #{@suit}"
  end

  def display_value
    "#{@rank}#{suit_emoji}"
  end

  private

  def suit_emoji
    case @suit
    when 'hearts'
      '♥'
    when 'diamonds'
      '♦'
    when 'clubs'
      '♣'
    when 'spades'
      '♠'
    end
  end
end
