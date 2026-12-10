module ActivityWeather
  # The reporting window, written as `7d`, `2w`, or `1m`. Parsed into whole
  # days: everything downstream buckets by UTC calendar day, so a fractional
  # window would only create days that are half inside the report.
  module Period
    MIN_DAYS = 1
    # Bounded by what the paged endpoints can actually cover: past ~90 days a
    # busy repository blows through the page caps and the report would be
    # computed from a silently truncated sample.
    MAX_DAYS = 90

    DEFAULT = "7d"

    def self.parse_days(value : String) : Int32
      match = value.strip.downcase.match(/\A(\d+)\s*([dwm])?\z/)
      unless match
        raise ConfigError.new(
          "`period` must be a number of days, weeks, or months like `7d`, `2w`, or `1m`: got #{value.inspect}")
      end

      count = match[1].to_i?
      days_per_unit =
        case match[2]?
        when "w" then 7
        when "m" then 30
        else          1
        end

      unless count && MIN_DAYS <= count <= MAX_DAYS // days_per_unit
        raise ConfigError.new(
          "`period` must be between #{MIN_DAYS} and #{MAX_DAYS} days: got #{value.inspect}")
      end
      count * days_per_unit
    end

    # `7d` → "last 7 days", `1d` → "last 24 hours" — what the SVG prints.
    def self.label(days : Int32) : String
      days == 1 ? "last 24 hours" : "last #{days} days"
    end
  end
end
