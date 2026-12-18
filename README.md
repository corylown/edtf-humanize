# edtf-humanize

[![CI](https://github.com/corylown/edtf-humanize/actions/workflows/ci.yml/badge.svg)](https://github.com/corylown/edtf-humanize/actions/workflows/ci.yml)

edtf-humanize turns [Extended Date/Time Format (EDTF)](https://www.loc.gov/standards/datetime/) dates into human-readable strings, in English, French, German and Italian:

```ruby
EDTF.parse('1984~/2004-06').humanize # => "circa 1984 to June 2004"
```

It adds a `humanize` method to `Date` and to the `EDTF::Century`, `EDTF::Decade`, `EDTF::Interval`, `EDTF::Season` and `EDTF::Set` objects that the [edtf-ruby](https://github.com/inukshuk/edtf-ruby) gem parses, plus `EDTF::Unknown` with edtf 3 and 4, and `EDTF::List` and `EDTF::DateTime` with edtf 5. See edtf-ruby's documentation for the EDTF syntax it supports.

## Requirements

- Ruby 3.1 or later
- [edtf](https://rubygems.org/gems/edtf) 3.1 or later
- ActiveSupport 6.1 or later

On Ruby 4.0 with edtf 3.x, if nothing else in your bundle depends on `racc` (Rails apps usually get it through nokogiri), add `gem 'racc'` to your Gemfile. edtf 3.x needs it but doesn't declare it ([inukshuk/edtf-ruby#50](https://github.com/inukshuk/edtf-ruby/issues/50)); edtf 4 declares it.

## Installation

Add the gem to your Gemfile and run `bundle install`:

```ruby
gem 'edtf-humanize'
```

Or install it directly with `gem install edtf-humanize`. Outside Rails, require it with:

```ruby
require 'edtf-humanize'
```

## Examples

Parse an EDTF string with `EDTF.parse` and call `humanize` on the result. (`Date.edtf` works too with edtf 3 and 4, but edtf 5 removed it.)

### Dates

| EDTF | `humanize` |
|---|---|
| `1975-07-01` | July 1, 1975 |
| `1975-07` | July 1975 |
| `1975` | 1975 |
| `1981~` | circa 1981 |
| `1981?` | 1981? |
| `1981%` | circa 1981? |
| `2004-06-11~` | circa June 11, 2004 |

### Unspecified digits

| EDTF | `humanize` |
|---|---|
| `198X-05` | May, 1980s (year unknown) |
| `1990-XX` | 1990 (month unknown) |
| `1990-05-XX` | May 1990 (day unknown) |

A year on its own, such as `198X`, renders differently depending on the edtf version: see [Decades and centuries](#decades-and-centuries).

edtf 5 also reads unspecified digits elsewhere in the year. The leftmost one sets the span, so `1X99` is "2nd millennium (year unknown)" and `19X5` "20th century (year unknown)". When the first digit is unspecified, so is the whole year: `XXXX-05` is "May (year unknown)".

### Decades and centuries

| EDTF | `humanize` |
|---|---|
| `197x` | 1970s |
| `19xx` | 20th century |

With edtf 3 and 4, a lowercase `x` and an uppercase `X` mean different things:

- **`197x` is a decade:** the whole span, 1970 through 1979. edtf-ruby parses it as an `EDTF::Decade` (`19xx` as an `EDTF::Century`).
- **`197X` is one unknown year:** a single year whose last digit isn't known. edtf-ruby parses it as a `Date` with an unspecified digit, so it renders as "1970s (year unknown)".

edtf 5 reads `197X` and `19XX` as a decade and a century too. To read them as unknown years, parse with `EDTF.parse('197X', centuries: false)`.

| EDTF | edtf 5 | edtf 3 and 4 |
|---|---|---|
| `197X` | 1970s | 1970s (year unknown) |
| `19XX` | 20th century | 20th century (year unknown) |
| `1985/199X` | 1985 to 1990s | 1985 to 1990s (year unknown) |

With edtf 5, decades and centuries can also be approximate or uncertain: `198X~` is "circa 1980s". edtf 5 has none before year 0, so `-007X` stays an unknown year: "70s BCE (year unknown)".

### Seasons

| EDTF | `humanize` |
|---|---|
| `1975-22` | summer 1975 |
| `1975-22~` | circa summer 1975 |

edtf 5 also parses the ISO 8601-2 codes 25 to 41. Codes 25 to 32 are the seasons of each hemisphere, which render with the same names. Quarters (33 to 36), quadrimesters (37 to 39) and semesters (40 and 41) render as the months they span, so `2001-33` is "January 2001 to March 2001".

### Intervals

| EDTF | `humanize` |
|---|---|
| `1981/1985` | 1981 to 1985 |
| `1984~/2004-06` | circa 1984 to June 2004 |
| `1990-XX/1991` | 1990 (month unknown) to 1991 |
| `1980/open` | since 1980 |
| `unknown/1980` | unknown date to 1980 |

### Sets

| EDTF | `humanize` |
|---|---|
| `[1888, 1889, 1891]` | 1888, 1889 or 1891 |
| `{1888, 1889}` | 1888 and 1889 |
| `[..1760-12-03]` | on or before December 3, 1760 |
| `[1760-12..]` | on or after December 1760 |

### Unknown dates

| EDTF | `humanize` |
|---|---|
| `XXXX` | unknown |

## Internationalization

Output follows the current `I18n.locale`. The supported locales are `:en`, `:fr`, `:de` and `:it`:

| EDTF | `:fr` |
|---|---|
| `1975-24` | hiver 1975 |
| `20xx` | XXIe siècle |
| `197x` | Les années 1970 |
| `1990-XX/1991` | De 1990 (mois inconnu) à 1991 |

Intervals between decades or centuries contract the article: with edtf 5, `198X/199X` is "Des années 1980 aux années 1990". With edtf 3 and 4, each end also carries "(année inconnue)".

### Setting the locale

Set the locale globally or for a block:

```ruby
I18n.locale = :de
EDTF.parse('1975-07-01').humanize # => "1. Juli 1975"

I18n.with_locale(:fr) { EDTF.parse('1975-07-01').humanize } # => "1 Juillet 1975"
```

Setting any other locale raises `I18n::InvalidLocale` unless you provide translations for it (see [Adding a language](#adding-a-language)).

### Using outside Rails

No extra setup is needed. `require 'edtf-humanize'` adds the gem's locale files to `I18n.load_path`:

```ruby
require 'edtf-humanize'

I18n.locale = :it
EDTF.parse('1975-22').humanize # => "estate 1975"
```

Require `edtf-humanize`, not `edtf/humanize`. The latter loads the code without the locale files, so setting a non-English locale raises `I18n::InvalidLocale: :fr is not a valid locale`.

### Customizing terms

Most wording comes from the I18n keys in [`config/locales`](config/locales). To change a term, add your own locale file to `I18n.load_path` after requiring the gem; later files take precedence:

```yaml
# config/locales/my_overrides.en.yml
en:
  edtf:
    terms:
      approximate_date_prefix_year: "about "
```

```ruby
I18n.load_path << 'config/locales/my_overrides.en.yml'
I18n.reload! # only needed if translations were already used

EDTF.parse('1981~').humanize # => "about 1981"
```

Some language-specific wording, such as century names ("20th century", "XXe siècle"), is built in each language's module rather than read from I18n.

## Adding a language

Pull requests adding languages are welcome. A new language needs:

- a module in `lib/edtf/humanize/language/` that includes `Edtf::Humanize::Language::Default` and overrides what the language needs (see [`french.rb`](lib/edtf/humanize/language/french.rb))
- a locale file in [`config/locales`](config/locales) (see [`fr.edtf.yml`](config/locales/fr.edtf.yml))
- an entry for the locale in `Configuration` in [`lib/edtf/humanize.rb`](lib/edtf/humanize.rb)
- a spec file (see [`humanize_fr_spec.rb`](spec/edtf/humanize_fr_spec.rb))

## Development

Tests use RSpec and style is enforced with RuboCop. Run both with:

```bash
bundle exec rake
```
