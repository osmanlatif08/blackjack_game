require 'rails_helper'

RSpec.describe Deck, type: :model do
  describe 'initialization' do
    it 'initializes with 52 cards' do
      deck = Deck.new
      expect(deck.remaining_cards).to eq(52)
    end
  end

  describe 'draw' do
    it 'removes card from deck' do
      deck = Deck.new
      initial_count = deck.remaining_cards
      card = deck.draw
      expect(card).to be_a(Card)
      expect(deck.remaining_cards).to eq(initial_count - 1)
    end

    it 'can draw all 52 cards' do
      deck = Deck.new
      52.times { deck.draw }
      expect(deck.remaining_cards).to eq(0)
    end

    it 'decreases card count with multiple draws' do
      deck = Deck.new
      5.times { deck.draw }
      expect(deck.remaining_cards).to eq(47)
    end
  end

  describe 'shuffle' do
    it 'randomizes card order' do
      deck1 = Deck.new
      deck2 = Deck.new

      cards1 = 10.times.map { deck1.draw }
      cards2 = 10.times.map { deck2.draw }

      sequence_same = cards1.map(&:to_s) == cards2.map(&:to_s)
      expect(sequence_same).to be false
    end
  end
end
