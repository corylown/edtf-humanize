# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

gem 'rake', '~> 13.1'
gem 'rspec', '~> 3.13'
gem 'rubocop', '~> 1.92'
gem 'rubocop-rake', '~> 0.7'
gem 'rubocop-rspec', '~> 3.10'

# The CI "edtf" jobs test against each major version of edtf, e.g. EDTF_VERSION='~> 4.1'
gem 'edtf', ENV.fetch('EDTF_VERSION') if ENV['EDTF_VERSION']
