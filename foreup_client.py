"""ForeUp Golf Booking API client."""

import requests


BASE_URL = "https://foreupsoftware.com"
API_BASE = f"{BASE_URL}/index.php/api/booking"


class ForeUpClient:
    """Client for interacting with the ForeUp golf booking API."""

    def __init__(self, course_id, schedule_id):
        self.course_id = course_id
        self.schedule_id = schedule_id
        self.session = requests.Session()
        self.session.headers.update({
            "User-Agent": (
                "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
                "AppleWebKit/537.36 (KHTML, like Gecko) "
                "Chrome/120.0.0.0 Safari/537.36"
            ),
            "Accept": "application/json, text/javascript, */*; q=0.01",
            "X-Requested-With": "XMLHttpRequest",
            "Origin": BASE_URL,
            "Referer": f"{BASE_URL}/index.php/booking/{course_id}/{schedule_id}",
        })
        self.logged_in = False

    def login(self, email, password):
        """Authenticate with ForeUp and establish a session.

        Returns True on success, raises on failure.
        """
        url = f"{API_BASE}/users/login"
        payload = {
            "username": email,
            "password": password,
            "booking_class_id": "",
            "api_key": "no_limits",
            "course_id": self.course_id,
        }
        resp = self.session.post(
            url,
            data=payload,
            headers={"Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"},
        )
        resp.raise_for_status()
        self.logged_in = True
        return True

    def get_tee_times(self, date, time_filter="", holes=18, players=2,
                      booking_class="", specials_only=0):
        """Fetch available tee times for a given date.

        Args:
            date: Date string in MM-DD-YYYY format.
            time_filter: One of 'morning', 'midday', 'afternoon', 'evening', or '' for all.
            holes: Number of holes (9 or 18).
            players: Number of players (1-4).
            booking_class: Booking class ID, or empty for default/public.
            specials_only: 1 to show only specials, 0 for all.

        Returns:
            List of tee time dicts from the API.
        """
        url = f"{API_BASE}/times"
        params = {
            "time": time_filter,
            "date": date,
            "holes": holes,
            "players": players,
            "booking_class": booking_class,
            "schedule_id": self.schedule_id,
            "specials_only": specials_only,
            "api_key": "no_limits",
        }
        resp = self.session.get(url, params=params)
        resp.raise_for_status()
        return resp.json()

    def book_tee_time(self, tee_time, players=2, holes=18):
        """Book a specific tee time.

        Args:
            tee_time: A tee time dict as returned by get_tee_times().
            players: Number of players.
            holes: Number of holes.

        Returns:
            The API response dict.
        """
        if not self.logged_in:
            raise RuntimeError("Must be logged in to book a tee time.")

        url = f"{API_BASE}/users/reservations"

        time_val = tee_time.get("time", "")
        green_fee = tee_time.get("green_fee", 0)
        cart_fee = tee_time.get("cart_fee", 0)

        payload = {
            "time": time_val,
            "date": tee_time.get("date", ""),
            "holes": holes,
            "players": players,
            "carts": False,
            "course_id": self.course_id,
            "schedule_id": self.schedule_id,
            "teesheet_id": self.schedule_id,
            "teesheet_holes": holes,
            "booking_class_id": tee_time.get("booking_class_id", False),
            "course_name": tee_time.get("course_name", ""),
            "schedule_name": tee_time.get("schedule_name", ""),
            "available_spots": tee_time.get("available_spots", 4),
            "minimum_players": tee_time.get("minimum_players", 1),
            "green_fee": green_fee,
            "cart_fee": cart_fee,
            "rate_type": "walking",
            "pay_online": "no",
            "has_special": False,
            "special_id": False,
            "special_discount_percentage": 0,
            "group_id": False,
            "require_credit_card": tee_time.get("require_credit_card", "0"),
            "green_fee_tax_rate": False,
            "cart_fee_tax_rate": False,
            "green_fee_tax": 0,
            "cart_fee_tax": 0,
            "promo_code": "",
            "promo_discount": 0,
            "player_list": False,
            "hide_prices": False,
            "show_course_name": False,
            "show_course_info": False,
            "min_players": tee_time.get("minimum_players", 1),
            "total": green_fee * players,
            "subtotal": green_fee * players,
            "purchased": False,
            "pay_players": players,
            "pay_carts": False,
            "pay_total": green_fee * players,
            "pay_subtotal": green_fee * players,
            "paid_player_count": 0,
            "discount_percent": 0,
            "discount": 0,
            "course": False,
        }

        resp = self.session.post(
            url,
            json=payload,
            headers={"Content-Type": "application/json"},
        )
        resp.raise_for_status()
        return resp.json()

    def get_reservations(self):
        """Get the current user's reservations.

        Returns:
            List of reservation dicts.
        """
        if not self.logged_in:
            raise RuntimeError("Must be logged in to view reservations.")

        url = f"{API_BASE}/users/reservations"
        resp = self.session.get(url)
        resp.raise_for_status()
        return resp.json()

    def cancel_reservation(self, reservation_id):
        """Cancel a reservation by ID.

        Returns:
            True on success.
        """
        if not self.logged_in:
            raise RuntimeError("Must be logged in to cancel a reservation.")

        url = f"{API_BASE}/users/reservations/{reservation_id}"
        resp = self.session.delete(url)
        resp.raise_for_status()
        return True
