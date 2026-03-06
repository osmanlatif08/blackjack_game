require 'rails_helper'

RSpec.describe Game, type: :model do
  describe 'initialization' do
    it 'initializes with proper state' do
      game = Game.new
      expect(game.state).to eq(Game::STATES[:initial])
      expect(game.result).to be_nil
      expect(game.message).to be_nil
      expect(game.history).to be_empty
    end

    it 'has unique id' do
      game1 = Game.new
      game2 = Game.new
      expect(game1.id).not_to eq(game2.id)
    end
  end

  describe 'deal' do
    it 'initializes player and dealer hands' do
      game = Game.new
      game.deal
      expect(game.player_hand.card_count).to eq(2)
      expect(game.dealer_hand.card_count).to eq(2)
    end

    it 'sets appropriate message' do
      game = Game.new
      game.deal
      expect(game.message).not_to be_nil
    end

    it 'adds to history' do
      game = Game.new
      game.deal
      expect(game.history).not_to be_empty
    end

    it 'transitions to player_turn when no blackjack' do
      game = Game.new
      game.deal
      if !game.player_hand.blackjack? && !game.dealer_hand.blackjack?
        expect(game.state).to eq(Game::STATES[:player_turn])
      end
    end

    it 'handles player blackjack when only player has blackjack' do
      game = Game.new
      deck = instance_double(Deck, remaining_cards: 52)
      # deal order: player1, dealer1, player2, dealer2
      allow(deck).to receive(:draw).and_return(
        Card.new('hearts', 'A'),
        Card.new('clubs', '9'),
        Card.new('hearts', 'K'),
        Card.new('clubs', '7')
      )
      game.instance_variable_set(:@deck, deck)

      game.deal

      expect(game.result).to eq(:player_blackjack)
      expect(game.state).to eq(Game::STATES[:finished])
      expect(game.message).to eq("Blackjack! You win!")
    end

    it 'handles dealer blackjack when only dealer has blackjack' do
      game = Game.new
      deck = instance_double(Deck, remaining_cards: 52)
      allow(deck).to receive(:draw).and_return(
        Card.new('hearts', '9'),
        Card.new('clubs', 'A'),
        Card.new('hearts', '7'),
        Card.new('clubs', 'K')
      )
      game.instance_variable_set(:@deck, deck)

      game.deal

      expect(game.result).to eq(:dealer_blackjack)
      expect(game.state).to eq(Game::STATES[:finished])
      expect(game.message).to eq("Dealer has blackjack. You lose.")
    end

    it 'handles push when both have blackjack' do
      game = Game.new
      deck = instance_double(Deck, remaining_cards: 52)
      allow(deck).to receive(:draw).and_return(
        Card.new('hearts', 'A'),
        Card.new('clubs', 'A'),
        Card.new('hearts', 'K'),
        Card.new('clubs', 'Q')
      )
      game.instance_variable_set(:@deck, deck)

      game.deal

      expect(game.result).to eq(:push)
      expect(game.state).to eq(Game::STATES[:finished])
      expect(game.message).to eq("Push! Both have blackjack.")
    end

    it 'handles dealer bust' do
      game = Game.new
      game.instance_variable_set(:@state, Game::STATES[:player_turn])
      game.instance_variable_set(:@player_hand, Hand.new)
      game.instance_variable_set(:@dealer_hand, Hand.new)
      
      # Set up player with 19 (safe) and dealer with cards totaling > 21
      game.player_hand.add_card(Card.new('hearts', 'K'))
      game.player_hand.add_card(Card.new('hearts', '9'))
      game.dealer_hand.add_card(Card.new('diamonds', 'K'))
      game.dealer_hand.add_card(Card.new('diamonds', '9'))
      game.dealer_hand.add_card(Card.new('diamonds', '5'))  # Bust: 24
      
      game.dealer_play
      
      expect(game.result).to eq(:dealer_bust)
      expect(game.message).to eq("Dealer busts! You win!")
    end

  end

  describe 'determine_winner' do
    it 'player wins when higher' do
      game = Game.new
      game.instance_variable_set(:@player_hand, Hand.new)
      game.instance_variable_set(:@dealer_hand, Hand.new)
      game.player_hand.add_card(Card.new('hearts', 'K'))
      game.player_hand.add_card(Card.new('hearts', 'Q'))
      game.dealer_hand.add_card(Card.new('diamonds', 'K'))
      game.dealer_hand.add_card(Card.new('diamonds', '9'))
      
      game.determine_winner
      expect(game.result).to eq(:player_wins)
    end

    it 'dealer wins when higher' do
      game = Game.new
      game.instance_variable_set(:@player_hand, Hand.new)
      game.instance_variable_set(:@dealer_hand, Hand.new)
      game.player_hand.add_card(Card.new('hearts', 'K'))
      game.player_hand.add_card(Card.new('hearts', '9'))
      game.dealer_hand.add_card(Card.new('diamonds', 'K'))
      game.dealer_hand.add_card(Card.new('diamonds', 'Q'))
      
      game.determine_winner
      expect(game.result).to eq(:dealer_wins)
    end

    it 'push when equal' do
      game = Game.new
      game.instance_variable_set(:@player_hand, Hand.new)
      game.instance_variable_set(:@dealer_hand, Hand.new)
      game.player_hand.add_card(Card.new('hearts', 'K'))
      game.player_hand.add_card(Card.new('hearts', 'Q'))
      game.dealer_hand.add_card(Card.new('diamonds', 'K'))
      game.dealer_hand.add_card(Card.new('diamonds', 'Q'))
      
      game.determine_winner
      expect(game.result).to eq(:push)
    end
  end

  describe 'hit' do
    it 'adds card to player hand' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        initial_count = game.player_hand.card_count
        game.hit
        expect(game.player_hand.card_count).to eq(initial_count + 1)
      end
    end

    it 'updates history' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        initial_history = game.history.length
        game.hit
        expect(game.history.length).to be > initial_history
      end
    end

    it 'returns bust status' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn] && !game.player_hand.bust?
        result = game.hit
        expect(result.keys).to include(:bust)
      end
    end

    it 'ends game on bust' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        while game.state == Game::STATES[:player_turn] && !game.player_hand.bust?
          game.hit
        end
        if game.player_hand.bust?
          expect(game.result).to eq(:player_bust)
          expect(game.state).to eq(Game::STATES[:finished])
        end
      end
    end

    it 'returns error when not in player turn state' do
      game = Game.new
      result = game.hit
      expect(result).to be_a(Hash)
      expect(result[:error]).to include('not in player turn state')
    end
  end

  describe 'stand' do
    it 'transitions to finished state' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        game.stand
        expect(game.state).to eq(Game::STATES[:finished])
      end
    end

    it 'sets game result' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        game.stand
        expect(game.result).not_to be_nil
      end
    end

    it 'triggers dealer play' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        game.stand
        if !game.player_hand.bust? && !game.dealer_hand.bust?
          expect(game.dealer_hand.value).to be >= 17
        end
      end
    end

    it 'returns error when not in player turn state' do
      game = Game.new
      result = game.stand
      expect(result).to be_a(Hash)
      expect(result[:error]).to include('not in player turn state')
    end
  end

  describe 'dealer play' do
    it 'hits on 16 or lower' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        game.stand
        if !game.dealer_hand.bust?
          expect(game.dealer_hand.value >= 17).to be true
        end
      end
    end

    it 'stands on 17 or higher' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        game.stand
        if !game.dealer_hand.bust?
          expect(game.dealer_hand.value).to be >= 17
        end
      end
    end

    it 'determines correct winner' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        game.stand
        if !game.player_hand.bust? && !game.dealer_hand.bust?
          if game.player_hand.value > game.dealer_hand.value
            expect(game.result).to eq(:player_wins)
          elsif game.player_hand.value < game.dealer_hand.value
            expect(game.result).to eq(:dealer_wins)
          else
            expect(game.result).to eq(:push)
          end
        end
      end
    end

    it 'marks dealer bust as player win' do
      game = Game.new
      game.deal
      if game.state == Game::STATES[:player_turn]
        game.stand
        if game.dealer_hand.bust?
          expect(game.result).to eq(:dealer_bust)
        end
      end
    end
  end

  describe 'state machine' do
    it 'defines all states' do
      expect(Game::STATES[:initial]).to eq('initial')
      expect(Game::STATES[:player_turn]).to eq('player_turn')
      expect(Game::STATES[:dealer_turn]).to eq('dealer_turn')
      expect(Game::STATES[:finished]).to eq('finished')
    end
  end

  describe 'history tracking' do
    it 'records game progression' do
      game = Game.new
      game.deal
      history_after_deal = game.history.length
      expect(history_after_deal).to be > 0

      if game.state == Game::STATES[:player_turn]
        game.hit
        history_after_hit = game.history.length
        expect(history_after_hit).to be > history_after_deal
      end
    end
  end

  describe 'new game' do
    it 'resets state for new deal' do
      game = Game.new
      game.deal
      first_result = game.result

      game.deal
      expect(game.player_hand.card_count).to eq(2)
      expect(game.dealer_hand.card_count).to eq(2)
    end
  end
end
