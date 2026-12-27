source "https://rubygems.org"

ruby file: ".ruby-version"

gem "rails", "~> 8.1.4"
gem "pg", "~> 1.7"
gem "puma", "~> 8.2"
gem "bootsnap", require: false

gem "active_model_serializers", "~> 0.10.16"
gem "bcrypt", "~> 3.1"
gem "jwt", "~> 3.5"
gem "rack-cors", "~> 3.0"

# Only db/seeds.rb uses this.
gem "rest-client", "~> 2.1", require: false

# Windows has no time zone files of its own.
gem "tzinfo-data", platforms: %i[windows jruby]

group :development, :test do
  gem "brakeman", require: false
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
end
