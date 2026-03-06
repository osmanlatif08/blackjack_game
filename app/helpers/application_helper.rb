module ApplicationHelper
  RESULT_COLOR = {
    player_blackjack: "text-green-600",
    dealer_blackjack: "text-red-600",
    player_bust:      "text-red-600",
    dealer_bust:      "text-green-600",
    player_wins:      "text-green-600",
    dealer_wins:      "text-red-600",
    push:             "text-yellow-600"
  }.freeze

  RESULT_LABEL = {
    player_blackjack: "🎉 BLACKJACK! YOU WIN! 🎉",
    dealer_blackjack: "☠️ Dealer has Blackjack. You lose.",
    player_bust:      "💥 You bust! Dealer wins.",
    dealer_bust:      "🎉 Dealer busts! You win!",
    player_wins:      "🎉 You win!",
    dealer_wins:      "☠️ Dealer wins.",
    push:             "🤝 Push - It's a tie!"
  }.freeze

  def result_color(result)
    RESULT_COLOR.fetch(result, "text-gray-700")
  end

  def result_label(result)
    RESULT_LABEL.fetch(result, "")
  end
end
