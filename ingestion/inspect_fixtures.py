import json

with open("data/fixtures_2024.json", encoding="utf-8-sig") as file:
    payload = json.load(file)

reported_count = payload['results']
actual_length = len(payload['response'])

print(reported_count)
print(actual_length)

first_fixture = payload["response"][0]
print(list(first_fixture))

print(list(first_fixture["score"]["halftime"]))



fixture_ids = set()

for match in payload["response"]:
    fixture_ids.add(match["fixture"]["id"])

print(f"Total fixtures: {len(payload['response'])}")
print(f"Unique fixture IDs: {len(fixture_ids)}")


unique_teams = set()
for team in payload["response"]:
    unique_teams.add(team["teams"]["home"]['id'])


print(f"Unique team IDs: {len(unique_teams)}")