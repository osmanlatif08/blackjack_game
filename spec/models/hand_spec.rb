require 'rails_helper'

RSpec.describe Hand, type: :model do
  describe 'initialization' do
    it 'starts with empty cards' do
      hand = Hand.new
      expect(hand.cards).to be_empty
      expect(hand.card_count).to eq(0)
    end
  end

  describe 'add_card' do
    it 'adds card to hand' do
      hand = Hand.new
      card = Card.new('hearts', '5')
      hand.add_card(card)
      expect(hand.card_count).to eq(1)
      expect(hand.cards).to include(card)
    end
  end

  describe 'value' do
    it 'calculates correct total without aces' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', '5'))
      hand.add_card(Card.new('diamonds', '7'))
      expect(hand.value).to eq(12)
    end

    it 'calculates total with face cards' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'K'))
      hand.add_card(Card.new('diamonds', 'Q'))
      expect(hand.value).to eq(20)
    end

    it 'counts single ace as 11 when safe' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'A'))
      hand.add_card(Card.new('diamonds', '5'))
      expect(hand.value).to eq(16)
    end

    it 'counts single ace as 1 when needed' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'A'))
      hand.add_card(Card.new('diamonds', 'K'))
      expect(hand.value).to eq(21)
    end

    it 'handles multiple aces correctly' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'A'))
      hand.add_card(Card.new('diamonds', 'A'))
      hand.add_card(Card.new('clubs', '9'))
      expect(hand.value).to eq(21)

      hand2 = Hand.new
      hand2.add_card(Card.new('hearts', 'A'))
      hand2.add_card(Card.new('diamonds', 'A'))
      hand2.add_card(Card.new('clubs', 'A'))
      expect(hand2.value).to eq(13)
    end
  end

  describe 'blackjack?' do
    it 'is true with ace and face card' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'A'))
      hand.add_card(Card.new('diamonds', 'K'))
      expect(hand.blackjack?).to be true
    end

    it 'is true with ace and 10' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'A'))
      hand.add_card(Card.new('diamonds', '10'))
      expect(hand.blackjack?).to be true
    end

    it 'is false with 21 from 3+ cards' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', '5'))
      hand.add_card(Card.new('diamonds', '7'))
      hand.add_card(Card.new('clubs', '9'))
      expect(hand.blackjack?).to be false
    end

    it 'is false without 21' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', '5'))
      hand.add_card(Card.new('diamonds', '7'))
      expect(hand.blackjack?).to be false
    end
  end

  describe 'bust?' do
    it 'is true when over 21' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'K'))
      hand.add_card(Card.new('diamonds', 'Q'))
      hand.add_card(Card.new('clubs', '5'))
      expect(hand.bust?).to be true
    end

    it 'is false at 21' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', 'K'))
      hand.add_card(Card.new('diamonds', 'Q'))
      hand.add_card(Card.new('clubs', 'A'))
      expect(hand.bust?).to be false
    end

    it 'is false under 21' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', '5'))
      hand.add_card(Card.new('diamonds', '7'))
      expect(hand.bust?).to be false
    end
  end

  describe 'clear' do
    it 'removes all cards' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', '5'))
      hand.add_card(Card.new('diamonds', '7'))
      expect(hand.card_count).to eq(2)
      hand.clear
      expect(hand.card_count).to eq(0)
      expect(hand.cards).to be_empty
    end
  end

  describe 'cards_display' do
    it 'returns display values of cards' do
      hand = Hand.new
      hand.add_card(Card.new('hearts', '5'))
      hand.add_card(Card.new('diamonds', 'K'))
      display = hand.cards_display
      expect(display).to have(2).items
      expect(display[0]).to match(/5♥/)
      expect(display[1]).to match(/K♦/)
    end
  end
end
