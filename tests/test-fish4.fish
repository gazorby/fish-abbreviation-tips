# From the repository root, run fishtape tests/test-fish4.fish.
# Keep the interactive suite in its own shell and leave diagnostics on stderr.
@test "Fish 4 abbreviation and alias regressions" (
    command fish --no-config (status dirname)/run.fish >/dev/null
    echo $status
) -eq 0
