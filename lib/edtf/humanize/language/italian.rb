# frozen_string_literal: true

module Edtf
  module Humanize
    module Language
      module Italian
        include Default

        module Century
          extend self

          def humanizer(date)
            "#{RomanNumerals.to_roman((date.begin.year.abs / 100) + 1)}" \
              "#{century_number_suffix}" \
              "#{century_sign_suffix(date)}"
          end

          private

          def century_number_suffix
            ' secolo'
          end

          def century_sign_suffix(date)
            return ' a. C.' if date.begin.year.negative?

            ''
          end
        end

        module Millennium
          include Default::Millennium

          extend self

          private

          def ordinal(number)
            RomanNumerals.to_roman(number)
          end
        end
      end
    end
  end
end
