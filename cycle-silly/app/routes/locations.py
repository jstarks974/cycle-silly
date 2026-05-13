from flask import Blueprint, redirect, render_template, request

from app.db import call_proc, fetch_all

from ._helpers import handle_errors, parse_int, proc_status

bp = Blueprint("locations", __name__)


@bp.route("/locations", methods=["GET"])
@handle_errors("/")
def index():
    locations = fetch_all(
        "SELECT location_id, city, state FROM Locations ORDER BY state, city"
    )
    return render_template("locations.j2", locations=locations)


@bp.route("/create-location", methods=["POST"])
@handle_errors("/locations")
def create():
    city = (request.form.get("city") or "").strip()
    state = (request.form.get("state") or "").strip().upper()

    if not city or not state:
        return redirect("/locations?error=missing_fields")
    if len(state) != 2:
        return redirect("/locations?error=invalid_state")

    status = proc_status(call_proc("sp_create_location", (city, state)))

    if "created successfully" in status:
        return redirect("/locations?success=created")
    if "already exists" in status:
        return redirect("/locations?error=duplicate")
    return redirect("/locations?error=create_failed")


@bp.route("/delete-location", methods=["POST"])
@handle_errors("/locations")
def delete():
    location_id = parse_int(request.form.get("location_id"), "location_id")
    status = proc_status(call_proc("sp_delete_location", (location_id,)))

    if "deleted successfully" in status:
        return redirect("/locations?success=deleted")
    if "not found" in status:
        return redirect("/locations?error=not_found")
    return redirect("/locations?error=delete_failed")
