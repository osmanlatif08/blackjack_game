require 'rails_helper'

RSpec.describe 'Games Requests', type: :request do
  describe 'GET /' do
    it 'shows the games index' do
      get '/'
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Blackjack')
    end
  end

  describe 'GET /games' do
    it 'returns success status' do
      get '/games'
      expect(response).to have_http_status(:success)
    end

    it 'displays Blackjack title' do
      get '/games'
      expect(response.body).to include('Blackjack')
    end

    it 'displays game rules' do
      get '/games'
      expect(response.body).to include('Game Rules')
    end

    it 'displays deal button' do
      get '/games'
      expect(response.body).to include('Deal New Game')
    end

    it 'contains game instructions' do
      get '/games'
      expect(response.body).to include('dealer')
      expect(response.body).to include('21')
    end
  end

  describe 'POST /games' do
    it 'creates a new game and redirects' do
      post '/games'
      expect(response).to have_http_status(:redirect)
      expect(response.location).to match(%r{/games})
    end

    it 'each new game has a unique ID' do
      post '/games'
      id1 = response.location.split('/').last

      post '/games'
      id2 = response.location.split('/').last

      expect(id1).not_to eq(id2)
    end
  end

  describe 'GET /games/:id' do
    it 'displays a game after creation' do
      post '/games'
      game_location = response.location

      get game_location
      expect(response).to have_http_status(:success)
    end

    it 'shows Blackjack title on game page' do
      post '/games'
      game_location = response.location

      get game_location
      expect(response.body).to include('Blackjack')
    end

    it 'shows Dealer section on game page' do
      post '/games'
      game_location = response.location

      get game_location
      expect(response.body).to include('Dealer')
    end

    it 'shows Your Hand section' do
      post '/games'
      game_location = response.location

      get game_location
      expect(response.body).to include('Your Hand')
    end

    it 'redirects invalid game IDs to home' do
      get '/games/fake_id_12345'
      expect(response).to redirect_to(root_path)
    end
  end

  describe 'POST /games/:id/hit' do
    it 'accepts hit requests' do
      post '/games'
      game_location = response.location

      post "#{game_location}/hit"
      expect(response).to have_http_status(:redirect)
    end
  end

  describe 'POST /games/:id/stand' do
    it 'accepts stand requests' do
      post '/games'
      game_location = response.location

      post "#{game_location}/stand"
      expect(response).to have_http_status(:redirect)
    end
  end
end




