#!/usr/bin/env python3
"""Auto-book the best available tee time based on your preferences.

Designed to be run via cron or scheduler at the moment bookings open.
Example crontab entry to run every day at midnight:
  0 0 * * * cd /path/to/musical-chainsaw && /path/to/python autobook.py --days-ahead 7
"""

import argparse
import os
import sys
from datetime import datetime, timedelta

from dotenv import load_dotenv

from foreup_client import ForeUpClient


def load_config():
    load_dotenv()
    required = ["FOREUP_EMAIL", "FOREUP_PASSWORD", "COURSE_ID", "SCHEDULE_ID"]
    missing = [k for k in required if not os.getenv(k)]
    if missing:
        print(f"[ERROR] Missing env vars: {', '.join(missing)}")
        sys.exit(1)
    return {
        "email": os.getenv("FOREUP_EMAIL"),
        "password": os.getenv("FOREUP_PASSWORD"),
        "course_id": os.getenv("COURSE_ID"),
        "schedule_id": os.getenv("SCHEDULE_ID"),
        "players": int(os.getenv("DEFAULT_PLAYERS", "2")),
        "holes": int(os.getenv("DEFAULT_HOLES", "18")),
        "time_filter": os.getenv("DEFAULT_TIME_FILTER", ""),
        "preferred_time": os.getenv("PREFERRED_TEE_TIME", ""),
    }


def time_distance(time_str, preferred):
    """Calculate distance in minutes between two HH:MM time strings."""
    try:
        t = datetime.strptime(time_str, "%H:%M")
        p = datetime.strptime(preferred, "%H:%M")
        return abs((t - p).total_seconds() / 60)
    except (ValueError, TypeError):
        return float("inf")


def find_best_tee_time(tee_times, preferred_time):
    """Find the tee time closest to the preferred time.

    If preferred_time is empty, returns the first available time.
    On ties, prefers the later time (sleep in!).
    """
    if not tee_times:
        return None

    if not preferred_time:
        return tee_times[0]

    best = None
    best_dist = float("inf")
    for tt in tee_times:
        t = tt.get("time", "")
        dist = time_distance(t, preferred_time)
        # On tie, prefer the later time (>=)
        if dist < best_dist or (dist == best_dist and t > (best or {}).get("time", "")):
            best = tt
            best_dist = dist

    return best


def main():
    parser = argparse.ArgumentParser(description="Auto-book a golf tee time")
    parser.add_argument(
        "-d", "--date",
        help="Specific date in MM-DD-YYYY format to book",
    )
    parser.add_argument(
        "--days-ahead", type=int, default=7,
        help="Book this many days from today (default: 7, ignored if --date set)",
    )
    parser.add_argument(
        "--next-weekend", action="store_true",
        help="Book for the next Saturday/Sunday (whichever opens first)",
    )
    parser.add_argument(
        "-p", "--players", type=int,
        help="Number of players (overrides .env)",
    )
    parser.add_argument(
        "-o", "--holes", type=int,
        help="Number of holes (overrides .env)",
    )
    parser.add_argument(
        "-t", "--time", help="Preferred tee time HH:MM (overrides .env)",
    )
    parser.add_argument(
        "--time-filter",
        help="Time of day filter: morning, midday, afternoon, evening",
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="Search and select, but don't actually book",
    )
    args = parser.parse_args()

    config = load_config()
    now = datetime.now()

    # Determine target date
    if args.date:
        date_str = args.date
    elif args.next_weekend:
        d = now + timedelta(days=1)
        while d.weekday() not in (5, 6):  # Saturday=5, Sunday=6
            d += timedelta(days=1)
        date_str = d.strftime("%m-%d-%Y")
    else:
        target = now + timedelta(days=args.days_ahead)
        date_str = target.strftime("%m-%d-%Y")

    players = args.players or config["players"]
    holes = args.holes or config["holes"]
    preferred = args.time or config["preferred_time"]
    time_filter = args.time_filter or config["time_filter"]

    print(f"[{now.strftime('%Y-%m-%d %H:%M:%S')}] Auto-booking tee time")
    print(f"  Date: {date_str}")
    print(f"  Players: {players} | Holes: {holes}")
    print(f"  Preferred time: {preferred or 'any'}")
    print(f"  Time filter: {time_filter or 'all day'}")
    print()

    client = ForeUpClient(config["course_id"], config["schedule_id"])

    # Login
    print("  Logging in...")
    try:
        client.login(config["email"], config["password"])
        print("  Logged in.")
    except Exception as e:
        print(f"  [ERROR] Login failed: {e}")
        sys.exit(1)

    # Fetch tee times
    print("  Fetching available tee times...")
    tee_times = client.get_tee_times(
        date=date_str,
        time_filter=time_filter,
        holes=holes,
        players=players,
    )

    if not tee_times:
        print("  [WARN] No tee times available.")
        sys.exit(2)

    print(f"  Found {len(tee_times)} available tee times.")

    # Find best match
    best = find_best_tee_time(tee_times, preferred)
    if not best:
        print("  [WARN] Could not select a tee time.")
        sys.exit(2)

    best_time = best.get("time", "unknown")
    fee = best.get("green_fee", 0)
    print(f"  Selected: {best_time} (${fee:.2f}/player)")

    if args.dry_run:
        print("  [DRY RUN] Skipping actual booking.")
        sys.exit(0)

    # Book it
    print("  Booking...")
    try:
        result = client.book_tee_time(best, players=players, holes=holes)
        res_id = result.get("id") or result.get("reservation_id", "")
        print(f"  Booked! Reservation ID: {res_id}")
    except Exception as e:
        print(f"  [ERROR] Booking failed: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
