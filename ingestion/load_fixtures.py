import json
import psycopg

from getpass import getpass
from psycopg.types.json import Jsonb


def main():

    # 1. Read the JSON file
    with open("data/fixtures_2024.json", encoding="utf-8-sig") as file:
        response = json.load(file)

    matches = response["response"]

    # 2. Validate the data
    if response["errors"]:
        raise ValueError("API response contains errors.")

    if response["results"] != len(matches):
        raise ValueError("Inconsistent fixture count.")

    if len(matches) != 380:
        raise ValueError("Expected 380 fixtures.")


    # 3. Prepare rows and check for duplicates
    rows = []
    fixture_ids = set()

    for match in matches:
        fixture_id = match["fixture"]["id"]

        if fixture_id in fixture_ids:
            raise ValueError("Duplicate fixture ID found.")

        fixture_ids.add(fixture_id)

        payload = Jsonb(match)
        rows.append((fixture_id, payload))

    # 4. Connect to PostgreSQL
    with psycopg.connect(
        host="localhost",
        port=5432,
        dbname="premier_league",
        user="postgres",
        password=getpass("PostgreSQL password: ")
    ) as conn:

        print("Database connection successful.")

        # 5. Load the data
        with conn.cursor() as cursor:

            query = """
                INSERT INTO raw.fixtures (fixture_id, payload)
                VALUES (%s, %s)
                ON CONFLICT (fixture_id) DO UPDATE
                SET payload = EXCLUDED.payload,
                    loaded_at = now();
            """

            cursor.executemany(query, rows)

    # 6. Confirm successful load
    print(f"Loaded {len(rows)} fixtures.")


if __name__ == "__main__":
    main()