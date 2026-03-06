require 'rails_helper'

RSpec.describe Card, type: :model do
  describe 'initialization' do
    it 'initializes with suit and rank' do
      card = Card.new('hearts', '5')
      expect(card.suit).to eq('hearts')
      expect(card.rank).to eq('5')
    end
  end

  describe 'value' do
    it 'returns face value for number cards' do
      (2..10).each do |num|
        card = Card.new('diamonds', num.to_s)
        expect(card.value).to eq(num)
      end
    end

    it 'returns 10 for face cards' do
      %w[J Q K].each do |rank|
        card = Card.new('clubs', rank)
        expect(card.value).to eq(10)
      end
    end

    it 'returns 11 for aces' do
      card = Card.new('spades', 'A')
      expect(card.value).to eq(11)
    end
  end

  describe 'ace?' do
    it 'returns true for aces' do
      ace = Card.new('hearts', 'A')
      expect(ace.ace?).to be true
    end

    it 'returns false for non-aces' do
      card = Card.new('hearts', '5')
      expect(card.ace?).to be false
    end
  end

  describe 'to_s' do
    it 'returns proper card description' do
      card = Card.new('hearts', 'K')
      expect(card.to_s).to eq('K of hearts')
    end
  end

  describe 'display_value' do
    it 'includes rank and suit emoji' do
      card = Card.new('hearts', 'Q')
      expect(card.display_value).to match(/Q♥/)

      card = Card.new('diamonds', '10')
      expect(card.display_value).to match(/10♦/)

      card = Card.new('clubs', 'A')
      expect(card.display_value).to match(/A♣/)

      card = Card.new('spades', '3')
      expect(card.display_value).to match(/3♠/)
    end
  end

  describe 'class constants' do
    it 'defines SUITS' do
      expect(Card::SUITS).to eq(%w[hearts diamonds clubs spades])
    end

    it 'defines RANKS' do
      expect(Card::RANKS).to eq(%w[2 3 4 5 6 7 8 9 10 J Q K A])
    end
  end
end
