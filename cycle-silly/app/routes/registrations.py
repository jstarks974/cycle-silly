from flask import Blueprint, jsonify, redirect, render_template, request

from app.db import call_proc, fetch_all

from ._helpers import handle_errors, parse_int, proc_status

bp = Blueprint("registrations", __name__)


@bp.route("/registrations", methods=["GET"])
@handle_errors("/")
def index():
    registrations = fetch_all(
        """
        SELECT r.registration_id, r.member_id, r.class_id,
               CONCAT(m.first_name, ' ', m.last_name) AS member_name,
               m.email AS member_email,
               c.class_name,
               CONCAT(t.first_name, ' ', t.last_name) AS trainer_name,
               l.city, l.state
        FROM Registrations r
        JOIN Members m ON r.member_id = m.member_id
        JOIN Classes c ON r.class_id = c.class_id
        JOIN Trainers t ON c.trainer_id = t.trainer_id
        JOIN Locations l ON c.location_id = l.location_id
        ORDER BY l.state, l.city, c.class_name, m.last_name, m.first_name
        """
    )
    classes = fetch_all(
        """
        SELECT c.class_id, c.class_name, c.location_id, l.city, l.state
        FROM Classes c
        JOIN Locations l ON c.location_id = l.location_id
        ORDER BY l.state, l.city, c.class_name
        """
    )
    members = fetch_all(
        """
        SELECT m.member_id, m.location_id, m.first_name, m.last_name,
               l.city, l.state
        FROM Members m
        JOIN Locations l ON m.location_id = l.location_id
        ORDER BY l.state, l.city, m.last_name, m.first_name
        """
    )
    return render_template(
        "registrations.j2",
        registrations=registrations,
        classes=classes,
        members=members,
    )


@bp.route("/api/members/<int:location_id>", methods=["GET"])
@handle_errors("/registrations")
def members_by_location(location_id: int):
    """Used by the New Registration form to populate the member dropdown."""
    members = fetch_all(
        """
        SELECT member_id, first_name, last_name, email
        FROM Members
        WHERE location_id = %s
        ORDER BY last_name, first_name
        """,
        (location_id,),
    )
    return jsonify(members=members)


@bp.route("/create-registration", methods=["POST"])
@handle_errors("/registrations")
def create():
    class_id = parse_int(request.form.get("class_id"), "class_id")
    member_id = parse_int(request.form.get("member_id"), "member_id")

    status = proc_status(
        call_proc("sp_create_registration", (class_id, member_id))
    )

    if "created successfully" in status:
        return redirect("/registrations?success=created")
    if "already exists" in status:
        return redirect("/registrations?error=duplicate")
    if "different locations" in status:
        return redirect("/registrations?error=location_mismatch")
    if "Class not found" in status:
        return redirect("/registrations?error=class_not_found")
    if "Member not found" in status:
        return redirect("/registrations?error=member_not_found")
    return redirect("/registrations?error=create_failed")


@bp.route("/update-registration", methods=["POST"])
@handle_errors("/registrations")
def update():
    registration_id = parse_int(
        request.form.get("registration_id"), "registration_id"
    )
    class_id = parse_int(request.form.get("class_id"), "class_id")
    member_id = parse_int(request.form.get("member_id"), "member_id")

    status = proc_status(
        call_proc(
            "sp_update_registration", (registration_id, class_id, member_id)
        )
    )

    if "updated successfully" in status:
        return redirect("/registrations?success=updated")
    if "Registration not found" in status:
        return redirect("/registrations?error=not_found")
    if "different locations" in status:
        return redirect("/registrations?error=location_mismatch")
    return redirect("/registrations?error=update_failed")


@bp.route("/delete-registration", methods=["POST"])
@handle_errors("/registrations")
def delete():
    registration_id = parse_int(
        request.form.get("registration_id"), "registration_id"
    )
    status = proc_status(
        call_proc("sp_delete_registration", (registration_id,))
    )

    if "deleted successfully" in status:
        return redirect("/registrations?success=deleted")
    return redirect("/registrations?error=delete_failed")
