import os
import json
from pathlib import Path
from datetime import datetime

import requests

def fetch_fixtures(league: int, season: int) -> dict:
    api_key = os.getenv('API_SPORTS_KEY');
    if not api_key:
        raise RuntimeError("Set API_SPORTS_KEY in your terminal before running this script.")

    response = requests.get(
        "https://v3.football.api-sports.io/fixtures",
        headers={"x-apisports-key": api_key},
        params={"league": league, "season": season},
        timeout=30,
    )
    print(f"HTTP status: {response.status_code}")
    response.raise_for_status()
    payload = response.json()
    if payload['errors']:
         raise RuntimeError(f"API-Football reported errors: {payload['errors']}")

    return payload



if __name__ == "__main__":
    payload = fetch_fixtures(league=39, season=2024)
    reported_count = payload["results"]
    actual_count = len(payload["response"])
    if reported_count != actual_count:
        raise RuntimeError(
            f"API reported {reported_count} fixtures but returned {actual_count} records."
        )

    expected_count = 380
    if actual_count != expected_count:
        raise RuntimeError(
            f"Expected {expected_count} fixtures for 2024/25 but received {actual_count}."
        )

    #looking for matches which were not finished
    non_full_time_fixtures = []
    for match in payload["response"]:
        fixture = match["fixture"]
        status = fixture["status"]["short"]
        if status != "FT":
            non_full_time_fixtures.append(f"{fixture['id']} ({status})")

    if non_full_time_fixtures:
        details = ", ".join(non_full_time_fixtures)
        raise RuntimeError(
            f"Expected all {actual_count} fixtures to be FT. "
            f"Found {len(non_full_time_fixtures)} with other statuses: {details}"
        )

    #checking for matches where goals value is null
    fixtures_with_missing_goals = []
    for match in payload["response"]:
        goals = match["goals"]
        if goals["home"] is None or goals["away"] is None:
            fixtures_with_missing_goals.append(str(match["fixture"]["id"]))

    if fixtures_with_missing_goals:
        fixture_ids = ", ".join(fixtures_with_missing_goals)
        raise RuntimeError(
            f"Missing home or away goals for {len(fixtures_with_missing_goals)} "
            f"fixtures. Fixture IDs: {fixture_ids}"
        )



    fixtures_with_invalid_kickoff = []
    for match in payload["response"]:
        fixture = match["fixture"]
        kickoff = fixture.get("date")
        try:
            if not isinstance(kickoff, str):
                raise ValueError("Kickoff must be a string.")
            kickoff_time = datetime.fromisoformat(kickoff)
            if kickoff_time.utcoffset() is None:
                raise ValueError("Kickoff must include a timezone offset.")
        except ValueError:
            fixtures_with_invalid_kickoff.append(str(fixture["id"]))

    if fixtures_with_invalid_kickoff:
        fixture_ids = ", ".join(fixtures_with_invalid_kickoff)
        raise RuntimeError(
            "Missing or invalid kickoff timestamps. "
            f"Fixture IDs: {fixture_ids}"
        )


    print(f"Verified {actual_count} full-time fixtures for the 2024/25 Premier League season.")

    with open("data/fixtures_2024.json", "w", encoding="utf-8") as file:
        json.dump(payload, file, indent=4)

    print("API response saved successfully.")