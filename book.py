#!/usr/bin/env python3
"""Interactive CLI for browsing and booking golf tee times via ForeUp."""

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
        print(f"Error: missing required env vars: {', '.join(missing)}")
        print("Copy .env.example to .env and fill in your credentials.")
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


def format_time_12h(time_str):
    """Convert HH:MM (24h) to h:MMam/pm."""
    try:
        t = datetime.strptime(time_str, "%H:%M")
        return t.strftime("%-I:%M%p").lower()
    except (ValueError, TypeError):
        return time_str


def format_date(date_str):
    """Format MM-DD-YYYY to a readable string."""
    try:
        d = datetime.strptime(date_str, "%m-%d-%Y")
        return d.strftime("%A, %B %-d, %Y")
    except (ValueError, TypeError):
        return date_str


def display_tee_times(tee_times):
    """Print a numbered list of available tee times."""
    if not tee_times:
        print("\n  No tee times available for the selected criteria.")
        return

    print(f"\n  {'#':<4} {'Time':<10} {'Holes':<7} {'Players':<9} {'Green Fee':<10}")
    print(f"  {'─'*4} {'─'*10} {'─'*7} {'─'*9} {'─'*10}")
    for i, tt in enumerate(tee_times, 1):
        time_str = format_time_12h(tt.get("time", ""))
        holes = tt.get("holes", "")
        spots = tt.get("available_spots", "")
        fee = tt.get("green_fee", "")
        fee_str = f"${fee:.2f}" if isinstance(fee, (int, float)) else str(fee)
        print(f"  {i:<4} {time_str:<10} {holes:<7} {spots:<9} {fee_str:<10}")


def cmd_search(client, config, args):
    """Search for available tee times."""
    if args.date:
        date_str = args.date
    else:
        # Default to tomorrow
        date_obj = datetime.now() + timedelta(days=1)
        date_str = date_obj.strftime("%m-%d-%Y")

    players = args.players or config["players"]
    holes = args.holes or config["holes"]
    time_filter = args.time or config["time_filter"]

    print(f"\n  Searching tee times for {format_date(date_str)}...")
    print(f"  Players: {players} | Holes: {holes} | Time: {time_filter or 'all day'}")

    tee_times = client.get_tee_times(
        date=date_str,
        time_filter=time_filter,
        holes=holes,
        players=players,
    )
    display_tee_times(tee_times)
    return tee_times


def cmd_book(client, config, args):
    """Search and interactively book a tee time."""
    tee_times = cmd_search(client, config, args)
    if not tee_times:
        return

    print()
    choice = input("  Enter tee time # to book (or 'q' to quit): ").strip()
    if choice.lower() == "q":
        return

    try:
        idx = int(choice) - 1
        if idx < 0 or idx >= len(tee_times):
            print("  Invalid selection.")
            return
    except ValueError:
        print("  Invalid input.")
        return

    selected = tee_times[idx]
    players = args.players or config["players"]
    holes = args.holes or config["holes"]
    time_str = format_time_12h(selected.get("time", ""))

    print(f"\n  Booking {time_str} for {players} players, {holes} holes...")
    confirm = input("  Confirm? (y/n): ").strip().lower()
    if confirm != "y":
        print("  Booking cancelled.")
        return

    try:
        result = client.book_tee_time(selected, players=players, holes=holes)
        print(f"\n  Tee time booked successfully!")
        res_id = result.get("id") or result.get("reservation_id", "")
        if res_id:
            print(f"  Reservation ID: {res_id}")
    except Exception as e:
        print(f"\n  Booking failed: {e}")


def cmd_reservations(client, config, args):
    """List current reservations."""
    print("\n  Fetching your reservations...")
    try:
        reservations = client.get_reservations()
        if not reservations:
            print("  No upcoming reservations found.")
            return

        for r in reservations:
            date = r.get("date", "")
            time = format_time_12h(r.get("time", ""))
            rid = r.get("id", "")
            course = r.get("course_name", "")
            print(f"  [{rid}] {date} at {time} - {course}")
    except Exception as e:
        print(f"  Error fetching reservations: {e}")


def cmd_cancel(client, config, args):
    """Cancel a reservation."""
    if not args.reservation_id:
        # Show reservations first, let user pick
        cmd_reservations(client, config, args)
        print()
        rid = input("  Enter reservation ID to cancel (or 'q' to quit): ").strip()
        if rid.lower() == "q":
            return
    else:
        rid = args.reservation_id

    confirm = input(f"  Cancel reservation {rid}? (y/n): ").strip().lower()
    if confirm != "y":
        print("  Cancellation aborted.")
        return

    try:
        client.cancel_reservation(rid)
        print(f"  Reservation {rid} cancelled.")
    except Exception as e:
        print(f"  Cancellation failed: {e}")


def main():
    parser = argparse.ArgumentParser(
        description="Golf tee time booking bot for ForeUp courses"
    )
    subparsers = parser.add_subparsers(dest="command", help="Available commands")

    # Shared arguments
    date_help = "Date in MM-DD-YYYY format (default: tomorrow)"
    players_help = "Number of players (default: from .env)"
    holes_help = "Number of holes: 9 or 18 (default: from .env)"
    time_help = "Time filter: morning, midday, afternoon, evening (default: from .env)"

    # search
    sp_search = subparsers.add_parser("search", help="Search available tee times")
    sp_search.add_argument("-d", "--date", help=date_help)
    sp_search.add_argument("-p", "--players", type=int, help=players_help)
    sp_search.add_argument("-o", "--holes", type=int, help=holes_help)
    sp_search.add_argument("-t", "--time", help=time_help)

    # book
    sp_book = subparsers.add_parser("book", help="Search and book a tee time")
    sp_book.add_argument("-d", "--date", help=date_help)
    sp_book.add_argument("-p", "--players", type=int, help=players_help)
    sp_book.add_argument("-o", "--holes", type=int, help=holes_help)
    sp_book.add_argument("-t", "--time", help=time_help)

    # reservations
    subparsers.add_parser("reservations", help="List your reservations")

    # cancel
    sp_cancel = subparsers.add_parser("cancel", help="Cancel a reservation")
    sp_cancel.add_argument("reservation_id", nargs="?", help="Reservation ID to cancel")

    args = parser.parse_args()

    if not args.command:
        parser.print_help()
        sys.exit(0)

    config = load_config()
    client = ForeUpClient(config["course_id"], config["schedule_id"])

    # Login for commands that need auth
    needs_auth = args.command in ("book", "reservations", "cancel")
    if needs_auth:
        print("  Logging in...")
        try:
            client.login(config["email"], config["password"])
            print("  Logged in successfully.")
        except Exception as e:
            print(f"  Login failed: {e}")
            sys.exit(1)

    commands = {
        "search": cmd_search,
        "book": cmd_book,
        "reservations": cmd_reservations,
        "cancel": cmd_cancel,
    }
    commands[args.command](client, config, args)


if __name__ == "__main__":
    main()
