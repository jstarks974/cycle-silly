from flask import Blueprint, jsonify, redirect, render_template, request

from app.db import call_proc, fetch_all

from ._helpers import handle_errors, parse_int, proc_status

bp = Blueprint("classes", __name__)


@bp.route("/classes", methods=["GET"])
@handle_errors("/")
def index():
    classes = fetch_all(
        """
        SELECT c.class_id, c.class_name, c.location_id, c.trainer_id,
               l.city, l.state,
               CONCAT(t.first_name, ' ', t.last_name) AS trainer_name
        FROM Classes c
        JOIN Locations l ON c.location_id = l.location_id
        JOIN Trainers t ON c.trainer_id = t.trainer_id
        ORDER BY l.state, l.city, c.class_name
        """
    )
    locations = fetch_all(
        "SELECT location_id, city, state FROM Locations ORDER BY state, city"
    )
    trainers = fetch_all(
        "SELECT trainer_id, location_id, first_name, last_name FROM Trainers"
    )
    return render_template(
        "classes.j2", classes=classes, locations=locations, trainers=trainers
    )


@bp.route("/api/trainers/<int:location_id>", methods=["GET"])
@handle_errors("/classes")
def trainers_by_location(location_id: int):
    """Used by the New Class form to populate the trainer dropdown."""
    trainers = fetch_all(
        """
        SELECT trainer_id, first_name, last_name
        FROM Trainers
        WHERE location_id = %s
        ORDER BY last_name, first_name
        """,
        (location_id,),
    )
    return jsonify(trainers=trainers)


@bp.route("/create-class", methods=["POST"])
@handle_errors("/classes")
def create():
    class_name = (request.form.get("class_name") or "").strip()
    location_id = parse_int(request.form.get("location_id"), "location_id")
    trainer_id = parse_int(request.form.get("trainer_id"), "trainer_id")

    if not class_name:
        return redirect("/classes?error=missing_fields")

    status = proc_status(
        call_proc("sp_create_class", (location_id, trainer_id, class_name))
    )

    if "created successfully" in status:
        return redirect("/classes?success=created")
    if "Class name already exists" in status:
        return redirect("/classes?error=duplicate_name")
    if "not at the specified location" in status:
        return redirect("/classes?error=trainer_location_mismatch")
    if "Trainer not found" in status:
        return redirect("/classes?error=trainer_not_found")
    if "Location not found" in status:
        return redirect("/classes?error=location_not_found")
    return redirect("/classes?error=create_failed")


@bp.route("/update-class", methods=["POST"])
@handle_errors("/classes")
def update():
    class_id = parse_int(request.form.get("class_id"), "class_id")
    location_id = parse_int(request.form.get("location_id"), "location_id")
    trainer_id = parse_int(request.form.get("trainer_id"), "trainer_id")
    class_name = (request.form.get("class_name") or "").strip()

    status = proc_status(
        call_proc(
            "sp_update_class",
            (class_id, location_id, trainer_id, class_name),
        )
    )

    if "updated successfully" in status:
        return redirect("/classes?success=updated")
    if "Class not found" in status:
        return redirect("/classes?error=not_found")
    if "Class name already exists" in status:
        return redirect("/classes?error=duplicate_name")
    if "not at the specified location" in status:
        return redirect("/classes?error=trainer_location_mismatch")
    return redirect("/classes?error=update_failed")


@bp.route("/delete-class", methods=["POST"])
@handle_errors("/classes")
def delete():
    class_id = parse_int(request.form.get("class_id"), "class_id")
    status = proc_status(call_proc("sp_delete_class", (class_id,)))

    if "deleted successfully" in status:
        return redirect("/classes?success=deleted")
    return redirect("/classes?error=delete_failed")
