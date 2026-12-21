# lib/health_sweep/sensors.rb (Boswell), cut to the limits and two of the sensors.
# Each sensor is plain Ruby: data in, findings out. No AI model decides whether a number trips.
module Sensors
  TARGET_RATIO = 1.4      # lines of test per line of code
  FILE_SECONDS = 60       # a test file slower than this is a finding
  BROWSER_SHARE = 0.03    # browser tests as a share of all tests
  CEILING_MARGIN = 0.9    # a file within 10% of its line limit is a finding

  # A test that failed and passed on the same commit is flaky.
  def flaky(runs)
    results = Hash.new { |h, k| h[k] = [] }
    runs.each { |run| run["tests"].each { results[[run["sha"], "#{it["file"]} #{it["name"]}"]] << it["result"] } }
    flaky = results.select { |_, list| list.include?("pass") && list.intersect?(%w[fail error]) }
    flaky.keys.map(&:last).uniq.map { Finding.new("flaky", it, "failed and passed on the same commit") }
  end

  # files: the app code merged this week, for the agent to read against docs/standards/ (no number decides it).
  def standards(files)
    return [] if files.empty?

    [Finding.new("standards", "app code merged this week", files.first(40).join(" "))]
  end
end
