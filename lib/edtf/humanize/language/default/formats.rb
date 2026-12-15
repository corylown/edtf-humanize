# frozen_string_literal: true

module Edtf
  module Humanize
    module Language
      module Default
        module Formats
          extend self

          private

          def date_format(date)
            "#{apply_prefix_if_uncertain(date)}#{apply_if_unspecified(date)}#{apply_suffix_if_uncertain(date)}"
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

            case wording_precision(date)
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

            case wording_precision(date)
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

          # edtf 5 decades and centuries can be approximate or uncertain:
          # '198X~' => circa 1980s, '19XX?' => 20th century?
          def with_qualifiers(date, text)
            "#{apply_prefix_if_uncertain(date)}" \
              "#{apply_prefix_if_approximate(date)}" \
              "#{text}" \
              "#{apply_suffix_if_approximate(date)}" \
              "#{apply_suffix_if_uncertain(date)}"
          end

          # edtf 5 decades, centuries and seasons take the year wording, and
          # its date-times show as days
          def wording_precision(date)
            case date.precision
            when :year, :month, :day then date.precision
            when :decade, :century, :season then :year
            else :day
            end
          end

          # '198X'       => 1980s (year unknown)
          # '198X-05'    => May, 1980s (year unknown)
          # '1990-XX'    => 1990 (month unknown)
          # '198X-05-XX' => May, 1980s (year and day unknown)
          def apply_if_unspecified(date)
            return Edtf::Humanize::Language.language_strategy::Unknown.humanizer(date) if unknown_year?(date)

            annotate_unknown_parts(date_with_unspecified_year(date), unknown_parts(date))
          end

          # 'XXXX', 'X999' => unknown. edtf 5 parses them as dates with an
          # unspecified year instead of an EDTF::Unknown
          def unknown_year?(date)
            date.respond_to?(:unspecified?) && date.unspecified?(:year) &&
              known_precision(date) == :year && unspecified_year_digits(date).first
          end

          # '1990-XX' has month precision, but only the year is known
          def known_precision(date)
            # edtf 5 adds no EDTF methods to plain Ruby dates, and its date-times
            # have time precisions; show both as days, as with edtf 3 and 4
            return :day unless date.respond_to?(:precision) && %i[year month day].include?(date.precision)
            return date.precision unless date.respond_to?(:unspecified?)
            return :year if date.unspecified?(:month)
            return :month if date.unspecified?(:day)

            date.precision
          end

          def date_with_unspecified_year(date)
            display = date_precision(date)
            return display unless date.respond_to?(:unspecified?) && date.unspecified?(:year)
            return date_without_year(date) if unspecified_year_digits(date).first

            span = unspecified_year_span(date)
            return display unless span

            case known_precision(date)
            when :year then span
            when :month then unspecified_year_with_month(date, span)
            # Match the zero-padded year as formatted, not year.to_s, which
            # mismatches for years 0-999 and negative years ('00XX', '-01XX')
            else display.sub(date.strftime('%Y'), span)
            end
          end

          def unspecified_year_with_month(date, span)
            month = I18n.localize(date, format: '%B')
            I18n.t('edtf.terms.unspecified_year_with_month',
                   month: month, span: span,
                   default: "#{month}, #{span}")
          end

          # 'XXXX-05' => May, 'XXXX-05-12' => May 12
          def date_without_year(date)
            format = if known_precision(date) == :day
                       I18n.t('edtf.formats.day_precision_strftime_format', default: '%B %-d, %Y')
                     else
                       I18n.t('edtf.formats.month_precision_strftime_format', default: '%B %Y')
                     end
            I18n.localize(date, format: format.gsub(/[\s,]*%-?Y[\s,]*/, ' ').strip)
          end

          # A year with unspecified digits is one unknown year within a decade,
          # century or millennium, not the whole span. The leftmost unspecified
          # digit sets the span: '19X5' => 20th century
          def unspecified_year_span(date)
            strategy = Edtf::Humanize::Language.language_strategy
            case unspecified_year_kind(date)
            when :decade then strategy::Decade.humanizer(epoch_of_year(EDTF::Decade, span_start_year(date, 10)))
            when :century then strategy::Century.humanizer(epoch_of_year(EDTF::Century, span_start_year(date, 100)))
            # Only edtf 5 parses these, and it has no millennium class
            when :millennium then strategy::Millennium.humanizer(EDTF::Date.new(span_start_year(date, 1000)))
            end
          end

          # '19X5' => 1900, '-19X5' => -1900; '-00XX' stays -1, as 0 would
          # lose the BCE sign
          def span_start_year(date, span_size)
            year = written_year(date)
            start = year - year.remainder(span_size)
            start.zero? && year.negative? ? year : start
          end

          # edtf 5 can read years before 1 without a year 0 (year_zero: false), but
          # stores them astronomically: '-007X' has year -69
          def written_year(date)
            return date.year unless date.respond_to?(:year_zero?) && !date.year_zero?

            date.year.positive? ? date.year : date.year - 1
          end

          # edtf 5 builds decades and centuries from their leading digits (198,
          # 19) and has none before year 0. The humanizers only read the first
          # year (begin.year), so a year-precision date stands in for them.
          def epoch_of_year(epoch_class, year)
            return epoch_class.new(year) if epoch_class.method_defined?(:year)

            EDTF::Date.new(year)
          end

          # '198X' => :decade, '19XX' => :century, '1XXX' => :millennium,
          # '19X5' => :century
          def unspecified_year_kind(date)
            case unspecified_year_digits(date).index(true)
            when 1 then :millennium
            when 2 then :century
            when 3 then :decade
            end
          end

          # edtf 3 and 4 list the year digits; edtf 5 marks them in a bitmask,
          # one bit per digit from the left ('198X' => 0b1000)
          def unspecified_year_digits(date)
            unspecified = date.unspecified
            return unspecified.year.map { |digit| digit == true } if unspecified.respond_to?(:year)

            Array.new(4) { |digit| unspecified.to_i[digit] == 1 }
          end

          def unknown_parts(date)
            return [] unless date.respond_to?(:unspecified?)

            %i[year month day].select { |part| date.unspecified?(part) }
          end

          # [:month] => (month unknown), [:month, :day] => (exact date unknown)
          def annotate_unknown_parts(display, parts)
            return display if parts.empty?

            key = parts.one? ? parts.first : :exact_date
            note = I18n.t("edtf.terms.unknown_parts.#{key}",
                          default: "(#{key.to_s.tr('_', ' ')} unknown)")
            "#{display} #{note}"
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
