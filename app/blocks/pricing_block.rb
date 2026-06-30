# frozen_string_literal: true

# A pricing table block with tiered plans.
class PricingBlock < ActionEditor::Block::Base
  field :heading,  :string
  field :subtext,  :string
  field :currency, :string, default: 'USD'
  field :period,   :enum,   values: %w[monthly annually lifetime], default: 'monthly'
  field :plans,    :repeater

  # Each plan item: { name, price, description, features: [], cta_text, cta_url, highlighted }

  def search_text
    texts = [heading, subtext]
    Array(plans).each do |plan|
      texts << plan['name']
      texts << plan['description']
      texts.concat(Array(plan['features']))
    end
    texts.compact.join(' ')
  end
end

ActionEditor.register PricingBlock
