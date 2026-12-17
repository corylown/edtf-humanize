# frozen_string_literal: true

module Edtf
  module Humanize
    module Language
      module Default
        module Millennium
          extend self

          # '1XXX' => 2nd millennium, '-1XXX' => 2nd millennium BCE
          def humanizer(date)
            year = date.begin.year
            ordinal = ordinal((year.abs / 1000) + 1)
            if year.negative?
              I18n.t('edtf.terms.millennium_bce', ordinal: ordinal, default: "#{ordinal} millennium BCE")
            else
              I18n.t('edtf.terms.millennium', ordinal: ordinal, default: "#{ordinal} millennium")
            end
          end

          private

          def ordinal(number)
            I18n.with_locale(:en) { number.ordinalize }
          end
        end
      end
    end
  end
end
