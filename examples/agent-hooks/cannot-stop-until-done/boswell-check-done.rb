# .claude/scripts/check-done (excerpt: the items after the plan's tasks, in order)
# Exit: 0 done; 1 an item is unmet; 2 only GitHub's checks are pending, or missing on the head.
unmet("Commit or remove the uncommitted changes: #{files.join(", ")}") unless dirty.empty?
unless counted
  unmet("The done list (#{done_path}) is not done: #{count}. Check each line with its " \
        "evidence, or N/A with a reason, or record the blocker")
end
unmet("Push the branch and open the PR with build-gh pr") unless pr
unmet("Done: PR ##{number} is merged", 0) if pr["merged_at"]
if pr["state"] != "open"
  unmet("PR ##{number} is closed: reopen it, or record the blocker for #{state["caller"] || "the caller"}")
end
pr_head = pr.dig("head", "sha")
unless head == pr_head
  unmet("Push with .claude/scripts/build-gh push #{number}: HEAD #{head[0, 8]} is not the PR's head #{pr_head[0, 8]}")
end

statuses = gh("#{REPO}/commits/#{head}/status")["statuses"].to_h { [it["context"], it["state"]] }
# A failed check first, whichever it is: a failed review while CI still runs is work to do now, not a wait.
if (check = CHECKS.find { %w[failure error].include?(statuses[it]) })
  unmet("#{check} is #{statuses[check]} on #{head[0, 8]}: fix the items in #{where}, commit, and run " \
        ".claude/scripts/build-gh push #{number}")
end
if (check = CHECKS.find { statuses[it] != "success" })
  unmet("Wait for #{check} on #{head[0, 8]} (#{statuses[check] || "not posted"}): subscribe to PR " \
        "##{number}'s activity and end the turn; its result arrives as an event", 2)
end
puts "Done: PR ##{number} at #{head[0, 8]} has every task, every done-list line checked, and both checks green"
