# frozen_string_literal: true

require 'edtf-humanize'

RSpec.describe Edtf::Humanize do
  before do
    I18n.locale = :en
  end

  it { is_expected.to be_a(Module) }

  context 'with a decade' do
    it 'returns a humanized decade string' do
      expect(EDTF.parse!('199x').humanize).to eq('1990s')
    end
  end

  context 'with a century' do
    it 'returns a humanized century string' do
      expect(EDTF.parse!('19xx').humanize).to eq('1900s')
    end
  end

  # Locales without their own strategy fall back to the default one
  context 'with the default language strategy' do
    before do
      allow(described_class.configuration).to receive(:language_strategy)
        .and_return(Edtf::Humanize::Language::Default)
    end

    it 'returns a humanized decade string' do
      expect(EDTF.parse!('199x').humanize).to eq('1990s')
    end

    it 'returns a humanized century string' do
      expect(EDTF.parse!('19xx').humanize).to eq('1900s')
    end

    it 'returns a humanized BC century string', :edtf4_or_earlier do
      expect(EDTF::Century.new(-100).humanize).to eq('100s BCE')
    end

    it 'returns a humanized BC decade string', :edtf4_or_earlier do
      expect(EDTF::Decade.new(-10).humanize).to eq('10s BCE')
    end
  end

  context 'with an interval' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('1970/1980').humanize).to eq('1970 to 1980')
    end
  end

  context 'with an open interval' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('1970/open').humanize).to eq('since 1970')
    end
  end

  context 'with an unknown interval start' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('unknown/1970').humanize).to eq('unknown date to 1970')
    end
  end

  context 'with an unknown interval end' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('1970/unknown').humanize).to eq('1970 to unknown date')
    end
  end

  context 'with an unknown year as an interval end', :edtf5 do
    it 'returns a humanized unknown start string' do
      expect(EDTF.parse!('XXXX/1970').humanize).to eq('unknown date to 1970')
    end

    it 'returns a humanized unknown end string' do
      expect(EDTF.parse!('1970/XXXX').humanize).to eq('1970 to unknown date')
    end
  end

  context 'with an interval without dates', :edtf5 do
    %w[/ ../.. ../ /.. XXXX/XXXX XXXX/..].each do |edtf|
      it "returns a humanized unknown string for #{edtf}" do
        expect(EDTF.parse!(edtf).humanize).to eq('unknown')
      end
    end
  end

  context 'with an approximate interval'
  it 'returns a humanized approximate interval string' do
    expect(EDTF.parse!('1970~/1980~').humanize).to(
      eq('circa 1970 to circa 1980')
    )
  end

  context 'with an iso date' do
    it 'returns a humanized ISO date string' do
      expect(EDTF.parse!('1975-07-01').humanize).to eq('July 1, 1975')
    end
  end

  context 'with an uncertain iso date' do
    it 'returns a humanized uncertain ISO date string' do
      expect(EDTF.parse!('1975?').humanize).to eq('1975?')
    end
  end

  context 'with an unspecified year iso date' do
    it 'returns a humanized unspecified year ISO date string' do
      expect(EDTF.parse!('197u', centuries: false).humanize).to eq('197X')
    end

    it 'returns a humanized unspecified year string for year 0' do
      expect(EDTF.parse!('00XX', centuries: false).humanize).to eq('00XX')
    end

    it 'returns a humanized unspecified year string for years 100-999' do
      expect(EDTF.parse!('01XX', centuries: false).humanize).to eq('01XX')
    end

    it 'returns a humanized unspecified year string for negative years' do
      expect(EDTF.parse!('-01XX', centuries: false).humanize).to eq('-01XX')
    end

    it 'returns a humanized unspecified year string with month precision' do
      expect(EDTF.parse!('00XX-05', centuries: false).humanize).to eq('May 00XX')
    end
  end

  context 'with a season' do
    it 'returns a humanized season string' do
      expect(EDTF.parse!('1975-22').humanize).to eq('summer 1975')
    end

    it 'returns a humanized approximate season string' do
      expect(EDTF.parse!('1975-22~').humanize).to eq('circa summer 1975')
    end

    it 'returns a humanized uncertain and approximate season string' do
      expect(EDTF.parse!('1975-22?~').humanize).to eq('circa summer 1975?')
    end
  end

  context 'with a set' do
    it 'returns a humanized exclusive set string' do
      expect(EDTF.parse!('[1980, 1981, 1983]').humanize).to(
        eq('1980, 1981 or 1983')
      )
    end

    it 'returns a humanized inclusive set string' do
      expect(EDTF.parse!('{1980, 1981, 1983}').humanize).to(
        eq('1980, 1981 and 1983')
      )
    end

    it 'returns a humanized open (before) exclusive set string' do
      expect(EDTF.parse!('[..1980]').humanize).to eq('on or before 1980')
    end

    it 'returns a humanized open (after) exclusive set string' do
      expect(EDTF.parse!('[1980..]').humanize).to eq('on or after 1980')
    end

    it 'returns a humanized open (before) inclusive set string' do
      expect(EDTF.parse!('{..1980}').humanize).to eq('on and before 1980')
    end

    it 'returns a humanized open (after) inclusive set string' do
      expect(EDTF.parse!('{1980..}').humanize).to eq('on and after 1980')
    end
  end

  context 'with an unknown value' do
    it 'returns a humanized unknown string' do
      expect(EDTF.parse!('uuuu').humanize).to eq('unknown')
    end
  end

  context 'with types edtf 5 adds', :edtf5 do
    it 'returns a humanized decade string for an unspecified year' do
      expect(EDTF.parse!('197X').humanize).to eq('1970s')
    end

    it 'returns a humanized unknown string for a fully unspecified year' do
      expect(EDTF.parse!('XXXX').humanize).to eq('unknown')
    end

    it 'returns a humanized unspecified year string with month precision' do
      expect(EDTF.parse!('XXXX-05').humanize).to eq('May XXXX')
    end

    it 'returns a humanized negative unspecified year string without a year 0' do
      expect(EDTF.parse!('-007X', centuries: false, year_zero: false).humanize).to eq('-007X')
    end

    it 'returns a humanized inclusive list string' do
      expect(EDTF.parse!('{1667,1668}').humanize).to eq('1667 and 1668')
    end

    it 'returns a humanized set string with a decade' do
      expect(EDTF.parse!('[196X,1972]').humanize).to eq('1960s or 1972')
    end

    it 'returns a humanized interval string between decades' do
      expect(EDTF.parse!('196X/197X').humanize).to eq('1960s to 1970s')
    end

    it 'returns a humanized date-time string' do
      expect(EDTF.parse!('2004-01-01T10:10:10Z').humanize).to eq('January 1, 2004')
    end

    it 'returns a humanized interval string from a date-time' do
      expect(EDTF.parse!('2004-01-01T10:10:10Z/2005').humanize).to eq('January 1, 2004 to 2005')
    end

    it 'returns a humanized plain Ruby date string' do
      expect(Date.new(2020, 1, 2).humanize).to eq('January 2, 2020')
    end

    it 'returns a humanized southern hemisphere season string' do
      expect(EDTF.parse!('2001-29').humanize).to eq('spring 2001')
    end

    it 'returns the months of a quarter' do
      expect(EDTF.parse!('2001-33').humanize).to eq('January 2001 to March 2001')
    end

    it 'returns the months of a semester' do
      expect(EDTF.parse!('2001-40').humanize).to eq('January 2001 to June 2001')
    end
  end

  context 'with a set with a range' do
    it 'puts the open (after) prefix on the last date' do
      expect(EDTF.parse!('[1667,1670..1672,1680..]').humanize).to(
        eq('1667, 1670, 1671, 1672 or on or after 1680')
      )
    end
  end
end
