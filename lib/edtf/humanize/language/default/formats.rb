# frozen_string_literal: true

module Edtf
  module Humanize
    module Language
      module Default
        module Formats
          extend self

          private

          def date_format(date)
            "#{apply_prefix_if_uncertain(date)}#{apply_if_unspecified_year(date)}#{apply_suffix_if_uncertain(date)}"
          end

          def date_precision(date)
            case known_precision(date)
            when :day # 2010-10-25
              day_precision_format(date)
            when :month # 2010-10
              month_precision_format(date)
            when :year # 2010
              year_precision_format(date)
            end
          end

          # edtf 5 adds no EDTF methods to plain Ruby dates, and its date-times
          # have time precisions; show both as days, as with edtf 3 and 4
          def known_precision(date)
            return date.precision if date.respond_to?(:precision) && %i[year month day].include?(date.precision)

            :day
          end

          # October 5, 1995
          def day_precision_format(date)
            I18n.localize(
              date,
              format: I18n.t('edtf.formats.day_precision_strftime_format',
                             default: '%B %-d, %Y')
            )
          end

          # October 1995
          def month_precision_format(date)
            I18n.localize(
              date,
              format: I18n.t('edtf.formats.month_precision_strftime_format',
                             default: '%B %Y')
            )
          end

          # 1995
          def year_precision_format(date)
            date.strftime(I18n.t('edtf.formats.year_precision_strftime_format',
                                 default: '%Y'))
          end

          # '1990~' => circa 1990
          def apply_prefix_if_approximate(date)
            return unless date.respond_to?(:approximate?) && date.approximate?

            case date.precision
            when :year
              I18n.t('edtf.terms.approximate_date_prefix_year',
                     default: 'circa ')
            when :month
              I18n.t('edtf.terms.approximate_date_prefix_month',
                     default: 'circa ')
            when :day
              I18n.t('edtf.terms.approximate_date_prefix_day',
                     default: 'circa ')
            end
          end

          # '1990~' => 1990 environ
          def apply_suffix_if_approximate(date)
            return '' unless date.respond_to?(:approximate?) &&
                             date.approximate?

            case date.precision
            when :year
              I18n.t('edtf.terms.approximate_date_suffix_year', default: '')
            when :month
              I18n.t('edtf.terms.approximate_date_suffix_month', default: '')
            when :day
              I18n.t('edtf.terms.approximate_date_suffix_day', default: '')
            end
          end

          # '1990?' => 1990?
          def apply_suffix_if_uncertain(date)
            return '' unless date.respond_to?(:uncertain?) && date.uncertain?

            I18n.t('edtf.terms.uncertain_date_suffix', default: '?')
          end

          # '1990?' => ?1990
          def apply_prefix_if_uncertain(date)
            return '' unless date.respond_to?(:uncertain?) && date.uncertain?

            I18n.t('edtf.terms.uncertain_date_prefix', default: '')
          end

          # '198u' => 198x
          def apply_if_unspecified_year(date)
            return Edtf::Humanize::Language.language_strategy::Unknown.humanizer(date) if unknown_year?(date)

            display = date_precision(date)
            if date.respond_to?(:unspecified?) && (date.unspecified? :year)
              year_substitute =
                unspecified_year_edtf(date).gsub(
                  'u',
                  I18n.t('edtf.terms.unspecified_digit_substitute',
                         default: 'x')
                )
              # Match the zero-padded year as formatted, not year.to_s, which
              # mismatches for years 0-999 and negative years ('00XX', '-01XX')
              display.sub!(date.strftime('%Y'), year_substitute)
            end
            display
          end

          # edtf 5 parses 'XXXX' as a date with an unspecified year instead of
          # an EDTF::Unknown
          def unknown_year?(date)
            date.respond_to?(:unspecified?) && date.unspecified?(:year) &&
              known_precision(date) == :year && unspecified_year_digits(date).all?
          end

          # The year as written, with its unspecified digits: '197X'. edtf 3
          # and 4 give it directly; edtf 5 only has the year and a bitmask.
          def unspecified_year_edtf(date)
            return date.year_precision.edtf if date.respond_to?(:year_precision)

            year = written_year(date)
            digits = format('%04d', year.abs).chars
            unspecified_year_digits(date).each_with_index do |unspecified, index|
              digits[index] = 'X' if unspecified
            end
            "#{'-' if year.negative?}#{digits.join}"
          end

          # edtf 3 and 4 list the year digits; edtf 5 marks them in a bitmask,
          # one bit per digit from the left ('198X' => 0b1000)
          def unspecified_year_digits(date)
            unspecified = date.unspecified
            return unspecified.year.map { |digit| digit == true } if unspecified.respond_to?(:year)

            Array.new(4) { |digit| unspecified.to_i[digit] == 1 }
          end

          # edtf 5 can read years before 1 without a year 0 (year_zero: false), but
          # stores them astronomically: '-007X' has year -69
          def written_year(date)
            return date.year unless date.respond_to?(:year_zero?) && !date.year_zero?

            date.year.positive? ? date.year : date.year - 1
          end

          # Decades and centuries before year 0: '-001x' => 10s BCE
          def bc_suffix(date)
            return '' unless date.begin.year.negative?

            I18n.t('edtf.terms.bc_suffix', default: ' BCE')
          end
        end
      end
    end
  end
end
