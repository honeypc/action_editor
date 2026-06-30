# frozen_string_literal: true

module ActionEditor
  module Serializer
    # Serializes a Document to an HTML string without a Rails view context.
    # Uses a simplified, block-type aware HTML generator.
    class HtmlSerializer < Base
      # @param document [ActionEditor::Document]
      # @return [String]
      def serialize(document)
        parts = document.blocks.map { |block| serialize_block(block) }
        %(<div class="action-editor-document">#{parts.join("\n")}</div>)
      end

      # @param block [ActionEditor::Block::Base]
      # @return [String]
      def serialize_block(block)
        method_name = :"render_#{block.class.block_type}"
        if respond_to?(method_name, true)
          send(method_name, block)
        else
          render_generic(block)
        end
      end

      private

      def render_paragraph(block)
        content = block.content&.to_html.to_s
        %(<div class="ae-block ae-block--paragraph">#{content}</div>)
      end

      def render_heading(block)
        tag   = block.level || 'h2'
        text  = escape(block.text)
        anchor = block.anchor.present? ? %( id="#{escape(block.anchor)}") : ''
        %(<div class="ae-block ae-block--heading"><#{tag}#{anchor}>#{text}</#{tag}></div>)
      end

      def render_quote(block)
        content  = block.content&.to_html.to_s
        citation = block.citation.present? ? "<cite>#{escape(block.citation)}</cite>" : ''
        %(<div class="ae-block ae-block--quote"><blockquote>#{content}#{citation}</blockquote></div>)
      end

      def render_image(block)
        img     = block.image || {}
        src     = escape(img['url'].to_s)
        alt     = escape(block.alt || img['alt'] || '')
        caption = block.caption.present? ? "<figcaption>#{escape(block.caption)}</figcaption>" : ''
        inner   = %(<img src="#{src}" alt="#{alt}" loading="lazy">#{caption})
        inner   = %(<a href="#{escape(block.link)}">#{inner}</a>) if block.link.present?
        %(<div class="ae-block ae-block--image"><figure>#{inner}</figure></div>)
      end

      def render_hero(block)
        title    = escape(block.title)
        subtitle = block.subtitle&.to_html.to_s
        cta = ''
        if block.cta_text.present?
          cta = %(<a href="#{escape(block.cta_url)}" class="ae-btn ae-btn--primary">#{escape(block.cta_text)}</a>)
        end
        <<~HTML
          <section class="ae-block ae-block--hero ae-hero--#{escape(block.align)} ae-hero--#{escape(block.theme)}">
            <div class="ae-hero__content">
              <h1 class="ae-hero__title">#{title}</h1>
              <div class="ae-hero__subtitle">#{subtitle}</div>
              <div class="ae-hero__actions">#{cta}</div>
            </div>
          </section>
        HTML
      end

      def render_code(block)
        code     = escape(block.code)
        lang     = escape(block.language || 'plaintext')
        filename = block.filename.present? ? %(<div class="ae-code__filename">#{escape(block.filename)}</div>) : ''
        "#{filename}<pre class=\"ae-block ae-block--code\"><code class=\"language-#{lang}\">#{code}</code></pre>"
      end

      def render_button(block)
        text   = escape(block.text)
        url    = escape(block.url)
        target = block.target == '_blank' ? 'target="_blank" rel="noopener noreferrer"' : ''
        %(<div class="ae-block ae-block--button"><a href="#{url}" class="ae-btn ae-btn--#{escape(block.variant)}" #{target}>#{text}</a></div>)
      end

      def render_divider(_block)
        %(<div class="ae-block ae-block--divider"><hr></div>)
      end

      def render_html(block)
        sanitized = RichText::Sanitizer.sanitize(block.html.to_s)
        %(<div class="ae-block ae-block--html">#{sanitized}</div>)
      end

      def render_markdown(block)
        begin
          html = Commonmarker.to_html(block.content.to_s)
        rescue StandardError
          html = "<p>#{escape(block.content)}</p>"
        end
        sanitized = RichText::Sanitizer.sanitize(html)
        %(<div class="ae-block ae-block--markdown">#{sanitized}</div>)
      end

      def render_faq(block)
        heading = block.heading.present? ? "<h2>#{escape(block.heading)}</h2>" : ''
        items = Array(block.items).map do |item|
          q = escape(item['question'].to_s)
          a = escape(item['answer'].to_s)
          "<details><summary>#{q}</summary><div>#{a}</div></details>"
        end.join
        %(<div class="ae-block ae-block--faq">#{heading}<div class="ae-faq__list">#{items}</div></div>)
      end

      def render_generic(block)
        %(<div class="ae-block ae-block--#{escape(block.class.block_type.to_s)}" data-block-type="#{escape(block.class.block_type.to_s)}"></div>)
      end

      def escape(str)
        str.to_s
           .gsub('&', '&amp;')
           .gsub('<', '&lt;')
           .gsub('>', '&gt;')
           .gsub('"', '&quot;')
           .gsub("'", '&#39;')
      end
    end
  end
end
