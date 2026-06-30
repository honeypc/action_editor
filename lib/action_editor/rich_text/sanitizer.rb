# frozen_string_literal: true

require 'loofah'

module ActionEditor
  module RichText
    # HTML sanitizer using Loofah to prevent XSS.
    #
    # Allowed tags and attributes follow a conservative whitelist suitable for
    # rich text content editing.
    module Sanitizer
      # Tags allowed in rich text output
      ALLOWED_TAGS = %w[
        p br strong em b i u s del ins code pre
        h1 h2 h3 h4 h5 h6
        ul ol li
        blockquote
        a img figure figcaption
        table thead tbody tfoot tr th td
        hr span div section article
        details summary
        mark sub sup
      ].freeze

      # Attributes allowed per tag
      ALLOWED_ATTRIBUTES = {
        'a' => %w[href title target rel],
        'img' => %w[src alt title width height loading],
        'td' => %w[colspan rowspan],
        'th' => %w[colspan rowspan scope],
        'code' => %w[class],
        'pre' => %w[class],
        'div' => %w[class id],
        'span' => %w[class id],
        'p' => %w[class],
        :all => %w[class id]
      }.freeze

      # Sanitize an HTML string.
      #
      # @param html [String] potentially unsafe HTML
      # @return [String] sanitized HTML
      def self.sanitize(html)
        return '' if html.blank?

        Loofah.fragment(html)
              .scrub!(custom_scrubber)
              .to_s
      end

      # Strip all HTML tags, leaving plain text.
      #
      # @param html [String]
      # @return [String]
      def self.strip_tags(html)
        Loofah.fragment(html).scrub!(:strip).to_s
      end

      private_class_method def self.custom_scrubber
        @custom_scrubber ||= Loofah::Scrubber.new do |node|
          next if node.text?

          unless ALLOWED_TAGS.include?(node.name)
            node.before(node.children) unless %w[script style noscript template].include?(node.name)
            node.remove
            next Loofah::Scrubber::STOP
          end

          allowed = ALLOWED_ATTRIBUTES[node.name] || ALLOWED_ATTRIBUTES[:all] || []
          node.attribute_nodes.each do |attr|
            node.remove_attribute(attr.name) unless allowed.include?(attr.name)
          end

          # Ensure external links have rel="noopener noreferrer"
          if node.name == 'a'
            href = node['href'].to_s
            if href.start_with?('http://', 'https://') && node['rel'].to_s.exclude?('noopener')
              node['rel'] = 'noopener noreferrer'
            end
          end
        end
      end
    end
  end
end
