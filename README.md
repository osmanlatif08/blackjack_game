# Blackjack Game

A full-stack Blackjack (21) card game web application built with Ruby on Rails. Play a classic game of Blackjack against the dealer in your browser.

## Features

### Core Game Rules
- **Standard Blackjack gameplay**: Deal cards, hit, stand, and determine winners
- **Correct hand valuation**: Automatically handles Ace values (1 or 11) to maximize hand value without busting
- **Proper dealing order**: Cards dealt alternately to player and dealer (player, dealer, player, dealer)
- **Blackjack detection**: Identifies 21 with two cards for immediate win
- **Dealer AI**: Dealer follows standard rules - hits on 16 or less, stands on 17 or higher
- **All win conditions**: Player blackjack, dealer bust, player higher than dealer, push (tie), dealer wins, player bust
- **Card deck management**: Standard 52-card deck that reshuffles when running low

### Technical Features
- **Session-based game storage**: Games persist during browser session
- **Game history logging**: Tracks all actions during a game for transparency
- **Responsive design**: Works on desktop and mobile browsers
- **Clean architecture**: Separation of game logic, controllers, and views

## Installation & Setup

### Requirements
- Ruby 4.0.1
- Rails 8.1.1 or higher
- SQLite3 (default database)

### Steps

1. **Clone the repository**
   ```bash
   git clone <repo-url>
   cd blackjack_game
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Start the development server**
   ```bash
   bundle exec rails server
   ```
   The application will be available at `http://localhost:3000`

4. **Access the game**
   - Navigate to `http://localhost:3000` in your web browser
   - Click "Deal New Game" to start playing

## How to Play

1. **Start a Game**: From the home page, click "Deal New Game"
2. **View Your Hand**: Your cards and the dealer's first card are displayed
3. **Make Decisions**:
   - Click **Hit** to take another card
   - Click **Stand** to end your turn and let the dealer play
4. **Outcome**: After both hands complete, the result is shown
5. **Play Again**: Click "New Game" to start over without losing your place

## Running Tests

The project includes **comprehensive RSpec test coverage** across all game logic, enforced with SimpleCov (98% minimum).

### Run All Tests

```bash
bundle exec rspec
```

This will:
- Run all unit and integration specs
- Generate a coverage report in `coverage/` directory
- Display coverage statistics in the console
- Random test order for better isolation

### Run Tests by Category

```bash
# All model specs
bundle exec rspec spec/models/

# All controller specs
bundle exec rspec spec/controllers/

# Specific spec file
bundle exec rspec spec/models/game_spec.rb

### View Coverage Report

After running tests, open the coverage report:

```bash
open coverage/index.html
```

## Development Notes

- The application uses stimulus-rails for any interactive features
- Turbo.js handles fast form submissions
- No external dependencies for game logic (pure Ruby models)
- Rails 8 default stack with propshaft for asset management
