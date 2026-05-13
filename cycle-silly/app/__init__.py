"""Application factory for the Cycle Silly gym management web app."""

import logging
import os

from flask import Flask
from dotenv import load_dotenv


def create_app() -> Flask:
    """Build and configure the Flask application."""
    load_dotenv()

    app = Flask(__name__)
    app.config["SECRET_KEY"] = os.getenv("SECRET_KEY", "dev-only-change-me")

    _configure_logging(app)
    _register_blueprints(app)

    return app


def _configure_logging(app: Flask) -> None:
    log_level = os.getenv("LOG_LEVEL", "INFO").upper()
    logging.basicConfig(
        level=log_level,
        format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    )
    app.logger.setLevel(log_level)


def _register_blueprints(app: Flask) -> None:
    from app.routes import (
        admin,
        classes,
        home,
        locations,
        members,
        registrations,
        trainers,
    )

    app.register_blueprint(home.bp)
    app.register_blueprint(locations.bp)
    app.register_blueprint(trainers.bp)
    app.register_blueprint(members.bp)
    app.register_blueprint(classes.bp)
    app.register_blueprint(registrations.bp)
    app.register_blueprint(admin.bp)
