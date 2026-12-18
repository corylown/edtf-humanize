# frozen_string_literal: true

module Edtf
  module Humanize
    module Language
      module German
        include Default

        module Century
          include Default::Formats

          extend self

          def humanizer(date)
            with_qualifiers(date, century_name(date))
          end

          private

          def century_name(date)
            "#{(date.begin.year.abs / 100) + 1}." \
              "#{century_number_suffix}" \
              "#{century_sign_suffix(date)}"
          end

          def century_number_suffix
            ' Jahrhundert'
          end

          def century_sign_suffix(date)
            return ' v. Chr.' if date.begin.year.negative?

            ''
          end
        end

        module Millennium
          include Default::Millennium

          extend self

          private

          def ordinal(number)
            "#{number}."
          end
        end
      end
    end
  end
end
