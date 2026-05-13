"""Development entry point.

Use a real WSGI server (gunicorn, waitress, etc.) in production:

    gunicorn 'app:create_app()' --bind 0.0.0.0:5528
"""

import os

from app import create_app

app = create_app()


if __name__ == "__main__":
    port = int(os.getenv("PORT", "5528"))
    debug = os.getenv("FLASK_DEBUG", "0") == "1"
    app.run(host="127.0.0.1", port=port, debug=debug)
