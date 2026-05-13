from flask import Blueprint, redirect, render_template, request

from app.db import call_proc, fetch_all

from ._helpers import handle_errors, parse_int, proc_status

bp = Blueprint("members", __name__)


@bp.route("/members", methods=["GET"])
@handle_errors("/")
def index():
    members = fetch_all(
        """
        SELECT m.member_id, m.location_id, m.first_name, m.last_name,
               m.email, m.member_since, l.city, l.state
        FROM Members m
        JOIN Locations l ON m.location_id = l.location_id
        ORDER BY l.state, l.city, m.last_name, m.first_name
        """
    )
    locations = fetch_all(
        "SELECT location_id, city, state FROM Locations ORDER BY state, city"
    )
    return render_template("members.j2", members=members, locations=locations)


@bp.route("/create-member", methods=["POST"])
@handle_errors("/members")
def create():
    first_name = (request.form.get("first_name") or "").strip()
    last_name = (request.form.get("last_name") or "").strip()
    email = (request.form.get("email") or "").strip()
    member_since = (request.form.get("member_since") or "").strip()
    location_id = parse_int(request.form.get("location_id"), "location_id")

    if not all([first_name, last_name, email, member_since]):
        return redirect("/members?error=missing_fields")

    status = proc_status(
        call_proc(
            "sp_create_member",
            (location_id, first_name, last_name, email, member_since),
        )
    )

    if "created successfully" in status:
        return redirect("/members?success=created")
    if "Email already exists" in status:
        return redirect("/members?error=email_exists")
    if "Location not found" in status:
        return redirect("/members?error=location_not_found")
    return redirect("/members?error=create_failed")


@bp.route("/update-member", methods=["POST"])
@handle_errors("/members")
def update():
    member_id = parse_int(request.form.get("member_id"), "member_id")
    location_id = parse_int(request.form.get("location_id"), "location_id")
    first_name = (request.form.get("first_name") or "").strip()
    last_name = (request.form.get("last_name") or "").strip()
    email = (request.form.get("email") or "").strip()
    member_since = (request.form.get("member_since") or "").strip()

    status = proc_status(
        call_proc(
            "sp_update_member",
            (
                member_id,
                location_id,
                first_name,
                last_name,
                email,
                member_since,
            ),
        )
    )

    if "updated successfully" in status:
        return redirect("/members?success=updated")
    if "Member not found" in status:
        return redirect("/members?error=not_found")
    if "Email already exists" in status:
        return redirect("/members?error=email_exists")
    return redirect("/members?error=update_failed")


@bp.route("/delete-member", methods=["POST"])
@handle_errors("/members")
def delete():
    member_id = parse_int(request.form.get("member_id"), "member_id")
    status = proc_status(call_proc("sp_delete_member", (member_id,)))

    if "deleted successfully" in status:
        return redirect("/members?success=deleted")
    return redirect("/members?error=delete_failed")
