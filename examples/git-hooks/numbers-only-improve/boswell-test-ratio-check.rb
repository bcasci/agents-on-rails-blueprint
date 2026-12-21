# lib/test_ratio_check.rb (Boswell, excerpt)
# The lines of test code per line of app code, as `bin/rails stats` counts them, may not rise above the
# ceiling in config/test_ratio.yml. A change that lowers the ratio lowers the ceiling with it, so the suite
# only grows as fast as the code it proves. Stylesheets are not code a test proves, so their lines leave
# the code count: deleting CSS must not raise the ratio.
class TestRatioCheck
  LOC = /Code LOC: (\d+)\s+Test LOC: (\d+)/
  STYLESHEETS = /^\|\s*Stylesheets\s*\|\s*\d+\s*\|\s*(\d+)\s*\|/

  # Test lines per code line, to two decimals, rounded up.
  def ratio
    code, tests = @stats.match(LOC)&.captures&.map(&:to_i)
    raise ArgumentError, "bin/rails stats printed no Code LOC and Test LOC" unless code&.positive?

    code -= @stats[STYLESHEETS, 1].to_i
    (tests * 100.0 / code).ceil / 100.0
  end

  def problems
    return [] if ratio <= @ceiling

    ["The suite holds #{format("%.2f", ratio)} test lines per code line, above its ceiling #{@ceiling} " \
     "(config/test_ratio.yml): prove each behavior once, in its owner's test (docs/process.md#gate-test-ratio)"]
  end
end

# config/test_ratio.yml
# Lower it to the new ratio whenever a change brings the ratio down; never raise it.
# ceiling: 1.65
