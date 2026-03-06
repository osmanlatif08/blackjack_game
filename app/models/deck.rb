class Deck
  def initialize
    @cards = build_deck
    shuffle!
  end

  def draw
    @cards.pop
  end

  def remaining_cards
    @cards.length
  end

  def shuffle!
    @cards.shuffle!
  end

  private

  def build_deck
    cards = []
    Card::SUITS.each do |suit|
      Card::RANKS.each do |rank|
        cards << Card.new(suit, rank)
      end
    end
    cards
  end
end
