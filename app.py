from contextlib import contextmanager
from typing import Any

from flask import Flask, flash, redirect, render_template, request, url_for
import psycopg2
import psycopg2.extras


def create_app() -> Flask:
    app = Flask(__name__)
    app.config["SECRET_KEY"] = "dev-secret-change-me"

    @contextmanager
    def get_db():
        conn = psycopg2.connect(
            host="127.0.0.1",
            port=5432,
            dbname="cuisine_residence",
            user="postgres",
            password="1234",
            cursor_factory=psycopg2.extras.RealDictCursor,
        )
        try:
            yield conn
            conn.commit()
        except Exception:
            conn.rollback()
            raise
        finally:
            conn.close()

    def fetch_all(query: str, params: tuple[Any, ...] = ()) -> list[dict[str, Any]]:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute(query, params)
                return [dict(row) for row in cur.fetchall()]

    def fetch_one(query: str, params: tuple[Any, ...] = ()) -> dict[str, Any] | None:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute(query, params)
                row = cur.fetchone()
                return dict(row) if row else None

    def execute(query: str, params: tuple[Any, ...] = ()) -> None:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute(query, params)

    @app.route("/")
    def index():
        dashboard = fetch_all(
            """
            SELECT
              ms.id AS meal_slot_id,
              ms.service_date,
              ms.meal_type,
              ms.status,
              COUNT(rmc.id) AS total_residents,
              COUNT(*) FILTER (WHERE rmc.response_status = 'pending') AS total_pending,
              COUNT(*) FILTER (WHERE rmc.response_status IN ('confirmed', 'assisted')) AS total_confirmed_assisted,
              COUNT(*) FILTER (WHERE rmc.response_status = 'auto_predicted') AS total_auto_predicted
            FROM meal_slots ms
            LEFT JOIN resident_meal_choices rmc
              ON rmc.meal_slot_id = ms.id
            WHERE ms.service_date IN (CURRENT_DATE, CURRENT_DATE + INTERVAL '1 day')
            GROUP BY ms.id, ms.service_date, ms.meal_type, ms.status
            ORDER BY ms.service_date, ms.meal_type;
            """
        )
        return render_template("index.html", dashboard=dashboard)

    @app.route("/meal-slots/<meal_slot_id>/choices")
    def resident_choices(meal_slot_id: str):
        meal_slot = fetch_one(
            """
            SELECT id, service_date, meal_type, status, choice_deadline, production_date, service_notes
            FROM meal_slots
            WHERE id = %s;
            """,
            (meal_slot_id,),
        )
        if not meal_slot:
            flash("Repas introuvable.", "error")
            return redirect(url_for("index"))

        options = fetch_all(
            """
            SELECT
              id,
              option_number,
              display_title,
              display_description
            FROM menu_options
            WHERE meal_slot_id = %s
            ORDER BY option_number;
            """,
            (meal_slot_id,),
        )

        residents = fetch_all(
            """
            SELECT
              r.id AS resident_id,
              r.first_name,
              r.last_name,
              r.room_number,
              rmc.selected_option_number,
              rmc.wants_starter,
              rmc.wants_dessert,
              rmc.response_status
            FROM resident_meal_choices rmc
            JOIN residents r ON r.id = rmc.resident_id
            WHERE rmc.meal_slot_id = %s
            ORDER BY r.room_number;
            """,
            (meal_slot_id,),
        )

        return render_template(
            "resident_choices.html",
            meal_slot=meal_slot,
            options=options,
            residents=residents,
        )

    @app.route("/meal-slots/<meal_slot_id>/residents/<resident_id>/edit", methods=["GET", "POST"])
    def edit_choice(meal_slot_id: str, resident_id: str):
        resident = fetch_one(
            """
            SELECT
              r.id AS resident_id,
              r.first_name,
              r.last_name,
              r.room_number,
              rmc.id AS choice_id,
              rmc.selected_option_number,
              rmc.wants_starter,
              rmc.wants_dessert,
              rmc.response_status,
              rmc.comment
            FROM resident_meal_choices rmc
            JOIN residents r ON r.id = rmc.resident_id
            WHERE rmc.meal_slot_id = %s
              AND r.id = %s;
            """,
            (meal_slot_id, resident_id),
        )
        if not resident:
            flash("Résident introuvable pour ce repas.", "error")
            return redirect(url_for("resident_choices", meal_slot_id=meal_slot_id))

        options = fetch_all(
            """
            SELECT id, option_number, display_title, display_description
            FROM menu_options
            WHERE meal_slot_id = %s
            ORDER BY option_number;
            """,
            (meal_slot_id,),
        )

        if request.method == "POST":
            selected_option_number = request.form.get("selected_option_number")
            wants_starter = request.form.get("wants_starter") == "yes"
            wants_dessert = request.form.get("wants_dessert") == "yes"
            comment = request.form.get("comment", "").strip()

            if selected_option_number not in {"1", "2"}:
                flash("Choisis l'option 1 ou 2.", "error")
                return render_template(
                    "edit_choice.html",
                    resident=resident,
                    options=options,
                    meal_slot_id=meal_slot_id,
                )

            execute(
                """
                UPDATE resident_meal_choices
                SET
                  selected_option_number = %s,
                  wants_starter = %s,
                  wants_dessert = %s,
                  response_status = 'assisted',
                  response_source = 'staff',
                  responded_at = NOW(),
                  comment = %s
                WHERE id = %s;
                """,
                (
                    int(selected_option_number),
                    wants_starter,
                    wants_dessert,
                    comment or None,
                    resident["choice_id"],
                ),
            )
            flash("Choix enregistré.", "success")
            return redirect(url_for("resident_choices", meal_slot_id=meal_slot_id))

        return render_template(
            "edit_choice.html",
            resident=resident,
            options=options,
            meal_slot_id=meal_slot_id,
        )

    @app.route("/meal-slots/<meal_slot_id>/non-responders")
    def non_responders(meal_slot_id: str):
        meal_slot = fetch_one(
            """
            SELECT id, service_date, meal_type, status, choice_deadline
            FROM meal_slots
            WHERE id = %s;
            """,
            (meal_slot_id,),
        )
        if not meal_slot:
            flash("Repas introuvable.", "error")
            return redirect(url_for("index"))

        people = fetch_all(
            """
            SELECT
              r.id AS resident_id,
              r.first_name,
              r.last_name,
              r.room_number,
              r.phone,
              r.emergency_contact_name,
              r.emergency_contact_phone,
              r.emergency_contact_allowed,
              r.response_mode_default,
              COALESCE(dp.texture_level::TEXT, 'regulier') AS texture_level,
              dp.diet_type,
              rmc.response_status
            FROM resident_meal_choices rmc
            JOIN residents r ON r.id = rmc.resident_id
            LEFT JOIN diet_profiles dp ON dp.resident_id = r.id
            WHERE rmc.meal_slot_id = %s
              AND rmc.response_status = 'pending'
              AND r.active = TRUE
            ORDER BY r.room_number;
            """,
            (meal_slot_id,),
        )
        return render_template("non_responders.html", meal_slot=meal_slot, people=people)

    @app.route("/meal-slots/<meal_slot_id>/residents/<resident_id>/auto-predict", methods=["POST"])
    def auto_predict(meal_slot_id: str, resident_id: str):
        prediction = fetch_one(
            """
            SELECT predicted_option_number, predicted_starter, predicted_dessert
            FROM meal_predictions
            WHERE meal_slot_id = %s
              AND resident_id = %s;
            """,
            (meal_slot_id, resident_id),
        )
        if not prediction:
            flash("Aucune prédiction trouvée pour ce résident.", "error")
            return redirect(url_for("non_responders", meal_slot_id=meal_slot_id))

        execute(
            """
            UPDATE resident_meal_choices
            SET
              selected_option_number = %s,
              wants_starter = %s,
              wants_dessert = %s,
              response_status = 'auto_predicted',
              response_source = 'auto',
              responded_at = NOW(),
              comment = 'Choix automatique selon historique'
            WHERE meal_slot_id = %s
              AND resident_id = %s;
            """,
            (
                prediction["predicted_option_number"],
                prediction["predicted_starter"],
                prediction["predicted_dessert"],
                meal_slot_id,
                resident_id,
            ),
        )
        flash("Choix automatique appliqué.", "success")
        return redirect(url_for("non_responders", meal_slot_id=meal_slot_id))

    @app.route("/meal-slots/<meal_slot_id>/production")
    def production(meal_slot_id: str):
        meal_slot = fetch_one(
            """
            SELECT id, service_date, meal_type, status
            FROM meal_slots
            WHERE id = %s;
            """,
            (meal_slot_id,),
        )
        if not meal_slot:
            flash("Repas introuvable.", "error")
            return redirect(url_for("index"))

        summary = fetch_one(
            """
            WITH base AS (
              SELECT
                COUNT(*) AS total_residents,
                COUNT(*) FILTER (WHERE response_status IN ('confirmed', 'assisted')) AS total_confirmed_assisted,
                COUNT(*) FILTER (WHERE response_status = 'auto_predicted') AS total_auto_predicted,
                COUNT(*) FILTER (WHERE response_status = 'pending') AS total_pending,
                COUNT(*) FILTER (WHERE selected_option_number = 1) AS total_option_1,
                COUNT(*) FILTER (WHERE selected_option_number = 2) AS total_option_2,
                COUNT(*) FILTER (WHERE wants_starter = TRUE) AS total_starters,
                COUNT(*) FILTER (WHERE wants_dessert = TRUE) AS total_desserts
              FROM resident_meal_choices
              WHERE meal_slot_id = %s
            )
            SELECT
              total_residents,
              total_confirmed_assisted,
              total_auto_predicted,
              total_pending,
              total_option_1,
              total_option_2,
              total_starters,
              total_desserts,
              ROUND(
                (total_confirmed_assisted + total_auto_predicted)::NUMERIC / NULLIF(total_residents, 0),
                2
              ) AS completion_rate
            FROM base;
            """,
            (meal_slot_id,),
        )

        production_run = fetch_one(
            """
            SELECT id, response_rate, margin_rate, generated_at, notes
            FROM production_runs
            WHERE meal_slot_id = %s;
            """,
            (meal_slot_id,),
        )

        items = fetch_all(
            """
            SELECT
              item_type,
              option_number,
              texture_level,
              confirmed_count,
              predicted_count,
              margin_count,
              final_count,
              pi.notes
            FROM production_items pi
            JOIN production_runs pr ON pr.id = pi.production_run_id
            WHERE pr.meal_slot_id = %s
            ORDER BY item_type, option_number NULLS FIRST, texture_level;
            """,
            (meal_slot_id,),
        )

        ingredients = fetch_all(
            """
            SELECT ingredient_name, total_quantity, unit, pit.notes
            FROM production_ingredient_totals pit
            JOIN production_runs pr ON pr.id = pit.production_run_id
            WHERE pr.meal_slot_id = %s
            ORDER BY ingredient_name;
            """,
            (meal_slot_id,),
        )

        return render_template(
            "production.html",
            meal_slot=meal_slot,
            summary=summary,
            production_run=production_run,
            items=items,
            ingredients=ingredients,
        )

    return app


app = create_app()

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)