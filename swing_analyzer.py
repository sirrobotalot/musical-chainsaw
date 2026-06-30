import base64
import json
import os
from flask import Flask, render_template, request, jsonify
import anthropic
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
client = anthropic.Anthropic()

CLOCK_POSITIONS = {
    "6:00": {
        "label": "Address / 6 o'clock",
        "description": "Club at address position — start of swing.",
        "tip": "This is your setup. Focus on grip pressure, ball position, and spine angle.",
    },
    "7:00": {
        "label": "7 o'clock",
        "description": "Very short chip swing.",
        "tip": "Arms barely moving from address. Use wrist hinge and shoulder rotation for a bump-and-run.",
    },
    "7:30": {
        "label": "7:30",
        "description": "Short chip swing.",
        "tip": "Small arm swing. Let the club do the work — keep wrists firm for consistent chips.",
    },
    "8:00": {
        "label": "8 o'clock",
        "description": "Chip/pitch swing — hands below hip level.",
        "tip": "Hands below hip height. Good for 20-40 yard pitches. Keep weight forward.",
    },
    "8:30": {
        "label": "8:30",
        "description": "Pitch swing — hands near hip level.",
        "tip": "Hands approaching hip height. Control distance by matching follow-through length.",
    },
    "9:00": {
        "label": "9 o'clock — Half Swing",
        "description": "Lead arm parallel to the ground. Classic half-swing.",
        "tip": "Lead arm parallel to ground is a key checkpoint. Wrist should be hinged 90°. Great for 50-70 yard shots.",
    },
    "9:30": {
        "label": "9:30",
        "description": "Between half and three-quarter swing.",
        "tip": "Slightly past parallel. Good for adding distance to your pitch while keeping control. Check that wrists are fully hinged.",
    },
    "10:00": {
        "label": "10 o'clock — Three-Quarter Swing",
        "description": "Three-quarter swing — lead arm above shoulder level.",
        "tip": "Club points roughly at 10 o'clock. Great all-around swing length. Easier to control than a full swing.",
    },
    "10:30": {
        "label": "10:30",
        "description": "Between three-quarter and full swing.",
        "tip": "Approaching full swing. Make sure your body rotation is keeping up with arm swing.",
    },
    "11:00": {
        "label": "11 o'clock",
        "description": "Full swing — nearly complete backswing.",
        "tip": "Nearly at the top. Ensure shoulder turn is full and wrists are fully cocked.",
    },
    "12:00": {
        "label": "12 o'clock — Full Swing",
        "description": "Complete full backswing — club points straight up.",
        "tip": "Maximum backswing. Club shaft points at 12 o'clock. Focus on keeping the left arm straight (for right-handed golfers).",
    },
}

ANALYSIS_PROMPT = """You are an expert golf instructor analyzing a golf swing using the CLOCK METHOD.

The clock method maps the position of the lead arm (left arm for right-handed golfers, right arm for left-handed) at the TOP of the backswing to a clock face:
- 6:00 = address position
- 7:00-8:00 = short chip swings (hands below hip)
- 9:00 = half swing (lead arm parallel to ground)
- 10:00 = three-quarter swing
- 12:00 = full swing (club pointing straight up)

Analyze the golf swing image and determine the clock position of the backswing.

Respond with a JSON object in exactly this format:
{
  "clock_position": "9:30",
  "confidence": "high",
  "lead_arm_description": "Brief description of the lead arm position",
  "swing_phase": "what phase of the swing is shown",
  "notes": "Any additional observations about the swing"
}

The clock_position must be one of: 6:00, 7:00, 7:30, 8:00, 8:30, 9:00, 9:30, 10:00, 10:30, 11:00, 12:00
Confidence should be: high, medium, or low

If the image does not show a golf swing clearly, set clock_position to "unknown" and explain in notes.
Only output valid JSON, nothing else."""


@app.route("/")
def index():
    return render_template("index.html")


@app.route("/analyze", methods=["POST"])
def analyze():
    if "image" not in request.files:
        return jsonify({"error": "No image uploaded"}), 400

    image_file = request.files["image"]
    if image_file.filename == "":
        return jsonify({"error": "No image selected"}), 400

    content_type = image_file.content_type or "image/jpeg"
    if content_type not in ("image/jpeg", "image/png", "image/gif", "image/webp"):
        content_type = "image/jpeg"

    image_data = base64.standard_b64encode(image_file.read()).decode("utf-8")

    try:
        response = client.messages.create(
            model="claude-opus-4-8",
            max_tokens=512,
            thinking={"type": "adaptive"},
            messages=[
                {
                    "role": "user",
                    "content": [
                        {
                            "type": "image",
                            "source": {
                                "type": "base64",
                                "media_type": content_type,
                                "data": image_data,
                            },
                        },
                        {"type": "text", "text": ANALYSIS_PROMPT},
                    ],
                }
            ],
        )

        result_text = ""
        for block in response.content:
            if block.type == "text":
                result_text = block.text
                break

        try:
            result = json.loads(result_text)
        except json.JSONDecodeError:
            import re
            match = re.search(r"\{.*\}", result_text, re.DOTALL)
            if match:
                result = json.loads(match.group())
            else:
                return jsonify({"error": "Could not parse analysis result", "raw": result_text}), 500

        clock_pos = result.get("clock_position", "unknown")
        clock_info = CLOCK_POSITIONS.get(clock_pos, {})
        result["clock_label"] = clock_info.get("label", clock_pos)
        result["clock_description"] = clock_info.get("description", "")
        result["coaching_tip"] = clock_info.get("tip", "")

        return jsonify(result)

    except anthropic.APIError as e:
        return jsonify({"error": f"API error: {str(e)}"}), 500


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(debug=False, host="0.0.0.0", port=port)
