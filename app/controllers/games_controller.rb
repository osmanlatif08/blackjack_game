class GamesController < ApplicationController
  before_action :load_game, only: [ :show, :hit, :stand ]

  def index
  end

  def show
  end

  def create
    @game = Game.new
    @game.deal
    save_game(@game)
    redirect_to game_path(@game.id)
  end

  def hit
    @game.hit
    save_game(@game)
    redirect_to game_path(@game.id)
  end

  def stand
    @game.stand
    save_game(@game)
    redirect_to game_path(@game.id)
  end

  private

  def load_game
    @game = Rails.cache.read("game:#{params[:id]}")
    redirect_to root_path, alert: "Game not found" if @game.nil?
  end

  def save_game(game)
    Rails.cache.write("game:#{game.id}", game, expires_in: 1.hour)
  end
end
