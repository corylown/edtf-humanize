# frozen_string_literal: true

require 'edtf-humanize'

RSpec.describe Edtf::Humanize do
  before do
    I18n.locale = :it
  end

  it { is_expected.to be_a(Module) }

  context 'with a decade' do
    it 'returns a humanized decade string' do
      expect(EDTF.parse!('199x').humanize).to eq('anni 1990')
    end

    it 'returns a humanized BC decade string', :edtf4_or_earlier do
      expect(EDTF::Decade.new(-10).humanize).to eq('anni 10 a. C.')
    end

    it 'returns a humanized uncertain decade string', :edtf5 do
      expect(EDTF.parse!('198X?').humanize).to eq('anni 1980 ?')
    end
  end

  context 'with a century' do
    it 'returns a humanized century string' do
      expect(EDTF.parse!('19xx').humanize).to eq('XX secolo')
    end

    it 'returns a humanized century string as edtf 5 reads it', :edtf5 do
      expect(EDTF.parse!('19XX').humanize).to eq('XX secolo')
    end

    it 'returns a humanized approximate century string', :edtf5 do
      expect(EDTF.parse!('19XX~').humanize).to eq('circa XX secolo')
    end
  end

  context 'with an interval' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('1970/1980').humanize).to eq('1970 - 1980')
    end

    # edtf 5 reads 197X and 19XX as a decade and a century unless told
    # otherwise; edtf 3 and 4 ignore the option
    it 'returns a humanized interval string with unspecified decades' do
      expect(EDTF.parse!('198X/199X', centuries: false).humanize).to(
        eq('anni 1980 (anno sconosciuto) - anni 1990 (anno sconosciuto)')
      )
    end

    it 'returns a humanized interval string with unspecified centuries' do
      expect(EDTF.parse!('19XX/20XX', centuries: false).humanize).to(
        eq('XX secolo (anno sconosciuto) - XXI secolo (anno sconosciuto)')
      )
    end
  end

  context 'with an open interval' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('1970/open').humanize).to eq('1970 - ')
    end
  end

  context 'with an unknown interval start' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('unknown/1970').humanize).to eq('data sconosciuta a 1970')
    end
  end

  context 'with an unknown interval end' do
    it 'returns a humanized interval string' do
      expect(EDTF.parse!('1970/unknown').humanize).to eq('1970 a data sconosciuta')
    end
  end

  context 'with an unknown year as an interval end', :edtf5 do
    it 'returns a humanized unknown start string' do
      expect(EDTF.parse!('XXXX/1970').humanize).to eq('data sconosciuta a 1970')
    end

    it 'returns a humanized unknown end string' do
      expect(EDTF.parse!('1970/XXXX').humanize).to eq('1970 a data sconosciuta')
    end
  end

  context 'with an interval without dates', :edtf5 do
    %w[/ ../.. ../ /.. XXXX/XXXX XXXX/..].each do |edtf|
      it "returns a humanized unknown string for #{edtf}" do
        expect(EDTF.parse!(edtf).humanize).to eq('data sconosciuta')
      end
    end
  end

  context 'with an approximate interval'
  it 'returns a humanized approximate interval string' do
    expect(EDTF.parse!('1970~/1980~').humanize).to(
      eq('circa 1970 - circa 1980')
    )
  end

  context 'with an iso date' do
    it 'returns a humanized ISO date string' do
      expect(EDTF.parse!('1975-07-01').humanize).to eq('1 luglio 1975')
    end
  end

  context 'with an uncertain iso date' do
    it 'returns a humanized uncertain ISO date string' do
      expect(EDTF.parse!('1975?').humanize).to eq('1975 ?')
    end
  end

  context 'with an unspecified year iso date' do
    it 'returns a humanized unspecified year ISO date string' do
      expect(EDTF.parse!('197X', centuries: false).humanize).to eq('anni 1970 (anno sconosciuto)')
    end

    it 'returns a humanized unspecified year in a century string' do
      expect(EDTF.parse!('19XX', centuries: false).humanize).to eq('XX secolo (anno sconosciuto)')
    end

    it 'returns a humanized unspecified year string with month precision' do
      expect(EDTF.parse!('198X-05').humanize).to eq('maggio anni 1980 (anno sconosciuto)')
    end

    it 'returns a humanized unspecified year string for negative years' do
      expect(EDTF.parse!('-01XX').humanize).to eq('II secolo a. C. (anno sconosciuto)')
    end
  end

  context 'with unspecified digits elsewhere in the year', :edtf5 do
    it 'returns a humanized unspecified year in a millennium string' do
      expect(EDTF.parse!('1XXX').humanize).to eq('II millennio (anno sconosciuto)')
    end

    it 'returns a humanized unspecified year string for negative millennia' do
      expect(EDTF.parse!('-1XXX').humanize).to eq('II millennio a. C. (anno sconosciuto)')
    end

    it 'returns a humanized unknown year string with month precision' do
      expect(EDTF.parse!('XXXX-05').humanize).to eq('maggio (anno sconosciuto)')
    end

    it 'returns a humanized unknown year string with day precision' do
      expect(EDTF.parse!('XXXX-05-12').humanize).to eq('12 maggio (anno sconosciuto)')
    end
  end

  context 'with an unspecified month or day' do
    it 'returns a humanized string with an unspecified month' do
      expect(EDTF.parse!('1990-XX').humanize).to eq('1990 (mese sconosciuto)')
    end

    it 'returns a humanized string with an unspecified month and day' do
      expect(EDTF.parse!('1990-XX-XX').humanize).to eq('1990 (data esatta sconosciuta)')
    end
  end

  context 'with a season' do
    it 'returns a humanized season string' do
      expect(EDTF.parse!('1975-22').humanize).to eq('estate 1975')
    end

    it 'returns a humanized approximate season string' do
      expect(EDTF.parse!('1975-22~').humanize).to eq('circa estate 1975')
    end

    it 'returns a humanized uncertain and approximate season string' do
      expect(EDTF.parse!('1975-22?~').humanize).to eq('circa estate 1975 ?')
    end

    it 'returns the months of a quarter', :edtf5 do
      expect(EDTF.parse!('2001-33').humanize).to eq('gennaio 2001 - marzo 2001')
    end
  end

  context 'with a set' do
    it 'returns a humanized exclusive set string' do
      expect(EDTF.parse!('[1980, 1981, 1983]').humanize).to(
        eq('1980, 1981 o 1983')
      )
    end

    it 'returns a humanized inclusive set string' do
      expect(EDTF.parse!('{1980, 1981, 1983}').humanize).to(
        eq('1980, 1981 e 1983')
      )
    end

    it 'returns a humanized open (before) exclusive set string' do
      expect(EDTF.parse!('[..1980]').humanize).to(
        eq('prima di 1980')
      )
    end

    it 'returns a humanized open (after) exclusive set string' do
      expect(EDTF.parse!('[1980..]').humanize).to(
        eq('dopo 1980')
      )
    end

    it 'returns a humanized open (before) inclusive set string' do
      expect(EDTF.parse!('{..1980}').humanize).to(
        eq('prima di 1980')
      )
    end

    it 'returns a humanized open (after) inclusive set string' do
      expect(EDTF.parse!('{1980..}').humanize).to(
        eq('dopo 1980')
      )
    end
  end

  context 'with an unknown value' do
    it 'returns a humanized unknown string' do
      expect(EDTF.parse!('XXXX').humanize).to eq('data sconosciuta')
    end
  end
end
