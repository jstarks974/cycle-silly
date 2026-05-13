from flask import Blueprint, redirect, render_template, request

from app.db import call_proc, fetch_all

from ._helpers import handle_errors, parse_int, proc_status

bp = Blueprint("trainers", __name__)


@bp.route("/trainers", methods=["GET"])
@handle_errors("/")
def index():
    trainers = fetch_all(
        """
        SELECT t.trainer_id, t.location_id, t.first_name, t.last_name, t.email,
               l.city, l.state
        FROM Trainers t
        JOIN Locations l ON t.location_id = l.location_id
        ORDER BY l.state, l.city, t.last_name, t.first_name
        """
    )
    locations = fetch_all(
        "SELECT location_id, city, state FROM Locations ORDER BY state, city"
    )
    return render_template("trainers.j2", trainers=trainers, locations=locations)


@bp.route("/create-trainer", methods=["POST"])
@handle_errors("/trainers")
def create():
    first_name = (request.form.get("first_name") or "").strip()
    last_name = (request.form.get("last_name") or "").strip()
    email = (request.form.get("email") or "").strip()
    location_id = parse_int(request.form.get("location_id"), "location_id")

    if not all([first_name, last_name, email]):
        return redirect("/trainers?error=missing_fields")

    status = proc_status(
        call_proc(
            "sp_create_trainer", (location_id, first_name, last_name, email)
        )
    )

    if "created successfully" in status:
        return redirect("/trainers?success=created")
    if "Email already exists" in status:
        return redirect("/trainers?error=email_exists")
    if "Location not found" in status:
        return redirect("/trainers?error=location_not_found")
    return redirect("/trainers?error=create_failed")


@bp.route("/update-trainer", methods=["POST"])
@handle_errors("/trainers")
def update():
    trainer_id = parse_int(request.form.get("trainer_id"), "trainer_id")
    location_id = parse_int(request.form.get("location_id"), "location_id")
    first_name = (request.form.get("first_name") or "").strip()
    last_name = (request.form.get("last_name") or "").strip()
    email = (request.form.get("email") or "").strip()

    status = proc_status(
        call_proc(
            "sp_update_trainer",
            (trainer_id, location_id, first_name, last_name, email),
        )
    )

    if "updated successfully" in status:
        return redirect("/trainers?success=updated")
    if "Trainer not found" in status:
        return redirect("/trainers?error=not_found")
    if "Email already exists" in status:
        return redirect("/trainers?error=email_exists")
    return redirect("/trainers?error=update_failed")


@bp.route("/delete-trainer", methods=["POST"])
@handle_errors("/trainers")
def delete():
    trainer_id = parse_int(request.form.get("trainer_id"), "trainer_id")
    status = proc_status(call_proc("sp_delete_trainer", (trainer_id,)))

    if "deleted successfully" in status:
        return redirect("/trainers?success=deleted")
    return redirect("/trainers?error=delete_failed")
