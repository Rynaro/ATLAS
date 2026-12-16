#!/usr/bin/env bats
# The installed receiver is a prompt. Exercise its shipped constraints and templates.

setup() {
  cd "$BATS_TEST_DIRNAME/.."
}

@test "locke retains ATLAS and its declared skill set" {
  jq -e '.name == "locke" and .methodology == "ATLAS"' manifest.json
  grep -Fx 'name: locke' PERSONA.md
  grep -Fx 'methodology: ATLAS' PERSONA.md
  for skill in $(jq -r '.skills | keys[]' manifest.json); do
    grep -Fx "name: locke-$skill" "skills/$skill/SKILL.md"
    grep -F 'methodology: ATLAS' "skills/$skill/SKILL.md"
  done
}

@test "each sender profile accepts the previous and current IDs only" {
  jq -e '[.. | objects | .eidolon? | select(.) | .enum] == [["locke","atlas"]]' schemas/scout-report-profile.v2.json
  jq -e '[.. | objects | .eidolon? | select(.) | .const] == ["atlas"]' schemas/scout-report-profile.v1.json
}

@test "scout handoff keeps old recipient names and the methodology identifier" {
  jq -e '.from.eidolon == "locke" and (.ise.provenance.methodology_version | startswith("atlas-"))' templates/scout-report.envelope.json
  jq -e '.. | objects | .recipient? | select(.) | .enum | contains(["Locke", "ATLAS"])' schemas/scout-report.v2.json
  jq -e '.. | objects | .enum? | select(. and index("follow-up-Locke")) | index("follow-up-ATLAS") != null' schemas/findings.v2.json
}
