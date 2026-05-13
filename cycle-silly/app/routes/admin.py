from flask import Blueprint, redirect

from app.db import call_proc

from ._helpers import handle_errors

bp = Blueprint("admin", __name__)


@bp.route("/reset-database", methods=["POST"])
@handle_errors("/")
def reset_database():
    call_proc("sp_load_sillydb")
    return redirect("/?reset=success")
