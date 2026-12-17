# frozen_string_literal: true

module Edtf
  module Humanize
    module Language
      module Default
        module Interval
          include Edtf::Humanize::Language::Default::Formats

          extend self

          def humanizer(date)
            if [date.from, date.to].none? { |endpoint| known_date?(endpoint) }
              Edtf::Humanize::Language.language_strategy::Unknown.humanizer(date)
            elsif date.from == :open || date.to == :open
              open_interval(date)
            elsif !known_date?(date.from) || !known_date?(date.to)
              unknown_interval(date)
            else
              "#{interval_prefix(date)}" \
                "#{formatted_date(date.from)}" \
                "#{interval_connector(date)}" \
                "#{formatted_date(date.to)}"
            end
          end

          private

          def open_interval(date)
            if date.from == :open
              open_start_interval(formatted_date: formatted_date(date.to),
                                  precision: wording_precision(date.to))
            elsif date.to == :open
              open_end_interval(formatted_date: formatted_date(date.from),
                                precision: wording_precision(date.from))
            end
          end

          # open/1980 => Jusqu'en 1980
          def open_start_interval(formatted_date:, precision:)
            case precision
            when :year
              I18n.t('edtf.terms.open_start_interval_with_year',
                     date: formatted_date,
                     default: "until #{formatted_date}")
            when :month
              I18n.t('edtf.terms.open_start_interval_with_month',
                     date: formatted_date,
                     default: "until #{formatted_date}")
            when :day
              I18n.t('edtf.terms.open_start_interval_with_day',
                     date: formatted_date,
                     default: "until #{formatted_date}")
            end
          end

          # 1980/open => Depuis 1980
          def open_end_interval(formatted_date:, precision:)
            case precision
            when :year
              I18n.t('edtf.terms.open_end_interval_with_year',
                     date: formatted_date,
                     default: "since #{formatted_date}")
            when :month
              I18n.t('edtf.terms.open_end_interval_with_month',
                     date: formatted_date,
                     default: "since #{formatted_date}")
            when :day
              I18n.t('edtf.terms.open_end_interval_with_day',
                     date: formatted_date,
                     default: "since #{formatted_date}")
            end
          end

          def unknown_interval(date)
            if known_date?(date.to)
              unknown_start_interval(formatted_date: formatted_date(date.to),
                                     precision: wording_precision(date.to))
            else
              unknown_end_interval(formatted_date: formatted_date(date.from),
                                   precision: wording_precision(date.from))
            end
          end

          # 1980 => true; open, unknown and XXXX (edtf 5) => false
          def known_date?(endpoint)
            !endpoint.is_a?(Symbol) && !unknown_year?(endpoint)
          end

          # unknown/1980 => unknown year to 1980
          def unknown_start_interval(formatted_date:, precision:)
            case precision
            when :year
              I18n.t('edtf.terms.unknown_start_interval_with_year',
                     date: formatted_date,
                     default: "unknown date to #{formatted_date}")
            when :month
              I18n.t('edtf.terms.unknown_start_interval_with_month',
                     date: formatted_date,
                     default: "unknown date to #{formatted_date}")
            when :day
              I18n.t('edtf.terms.unknown_start_interval_with_day',
                     date: formatted_date,
                     default: "unknown date to #{formatted_date}")
            end
          end

          # 1980/unknown => 1980 to unknown year
          def unknown_end_interval(formatted_date:, precision:)
            case precision
            when :year
              I18n.t('edtf.terms.unknown_end_interval_with_year',
                     date: formatted_date,
                     default: "#{formatted_date} to unknown date")
            when :month
              I18n.t('edtf.terms.unknown_end_interval_with_month',
                     date: formatted_date,
                     default: "#{formatted_date} to unknown date")
            when :day
              I18n.t('edtf.terms.unknown_end_interval_with_day',
                     date: formatted_date,
                     default: "#{formatted_date} to unknown date")
            end
          end

          def formatted_date(date)
            # edtf 5 intervals can also run between decades, centuries and
            # seasons, which humanize themselves: '196X/197X' => 1960s to 1970s
            return date.humanize unless date.is_a?(::Date)

            "#{apply_prefix_if_approximate(date)}" \
              "#{date_format(date)}" \
              "#{apply_suffix_if_approximate(date)}"
          end

          # edtf 5 interval ends can also be decades, centuries and seasons,
          # which take the year wording, and date-times, which show as days
          def wording_precision(date)
            case date.precision
            when :year, :month, :day then date.precision
            when :decade, :century, :season then :year
            else :day
            end
          end

          def interval_prefix(date)
            case wording_precision(date.from)
            when :year
              I18n.t('edtf.terms.interval_prefix_year', default: '')
            when :month
              I18n.t('edtf.terms.interval_prefix_month', default: '')
            when :day
              I18n.t('edtf.terms.interval_prefix_day', default: '')
            end
          end

          def interval_connector(date)
            return interval_connector_approx if date.to.respond_to?(:approximate?) && date.to.approximate?

            interval_connector_other(date)
          end

          def interval_connector_approx
            I18n.t('edtf.terms.interval_connector_approximate',
                   default: ' to ')
          end

          def interval_connector_other(date)
            case wording_precision(date.to)
            when :year
              I18n.t('edtf.terms.interval_connector_year', default: ' to ')
            when :month
              I18n.t('edtf.terms.interval_connector_month', default: ' to ')
            when :day
              I18n.t('edtf.terms.interval_connector_day', default: ' to ')
            end
          end

          # '198u/199u' => 1980s to 1990s
          def apply_if_unspecified_year(date)
            return Edtf::Humanize::Language.language_strategy::Unknown.humanizer(date) if unknown_year?(date)

            if date.respond_to?(:unspecified?) && date.unspecified?(:year)
              return "#{date_precision(date)}" \
                     "#{I18n.t('edtf.terms.interval_unspecified_suffix',
                               default: 's')}"
            end

            date_precision(date)
          end
        end
      end
    end
  end
end
