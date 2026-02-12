# Golf Booking Bot

A command-line bot for browsing and booking golf tee times on courses that use [ForeUp](https://www.foreupgolf.com/) booking software.

## Setup

### 1. Install dependencies

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 2. Configure credentials

```bash
cp .env.example .env
```

Edit `.env` with your ForeUp account email/password and course details. The `COURSE_ID` and `SCHEDULE_ID` come from your booking URL:

```
https://foreupsoftware.com/index.php/booking/{COURSE_ID}/{SCHEDULE_ID}#teetimes
```

For the preconfigured URL, these are already set to `19765` and `2431`.

### 3. Configuration options

| Variable | Description | Default |
|---|---|---|
| `FOREUP_EMAIL` | Your ForeUp login email | *(required)* |
| `FOREUP_PASSWORD` | Your ForeUp login password | *(required)* |
| `COURSE_ID` | Course ID from booking URL | `19765` |
| `SCHEDULE_ID` | Schedule ID from booking URL | `2431` |
| `DEFAULT_PLAYERS` | Number of players | `2` |
| `DEFAULT_HOLES` | Number of holes (9 or 18) | `18` |
| `DEFAULT_TIME_FILTER` | Time of day: morning, midday, afternoon, evening | *(empty = all)* |
| `PREFERRED_TEE_TIME` | Preferred time in HH:MM 24h format | *(empty = any)* |

## Usage

### Search for tee times

```bash
# Search tomorrow's tee times (default)
python book.py search

# Search a specific date
python book.py search --date 03-15-2026

# Filter by time of day and player count
python book.py search --time morning --players 4 --holes 18
```

### Book a tee time interactively

```bash
python book.py book --date 03-15-2026
```

This displays available times and lets you pick one to book.

### Auto-book the best available time

```bash
# Book 7 days from now at your preferred time
python autobook.py

# Book for next weekend
python autobook.py --next-weekend

# Book a specific date with a preferred time
python autobook.py --date 03-15-2026 --time 09:30

# Dry run (search only, don't book)
python autobook.py --dry-run --date 03-15-2026
```

### View and cancel reservations

```bash
# List your reservations
python book.py reservations

# Cancel a reservation
python book.py cancel
python book.py cancel <reservation_id>
```

## Scheduling with cron

To automatically book a tee time when they open (e.g., 7 days ahead at midnight):

```bash
crontab -e
```

Add:

```
0 0 * * * cd /path/to/musical-chainsaw && /path/to/.venv/bin/python autobook.py --days-ahead 7 >> /tmp/golf-autobook.log 2>&1
```

## Project structure

```
.env.example       # Template for configuration
.gitignore         # Git ignore rules
foreup_client.py   # ForeUp API client library
book.py            # Interactive CLI for searching/booking
autobook.py        # Automated booking script (for cron)
requirements.txt   # Python dependencies
```
