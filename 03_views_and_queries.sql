-- =========================================================
-- 03_queries_dashboard.sql
-- Requêtes utiles pour dashboard / cuisine / non-répondants
-- PostgreSQL
-- =========================================================

-- =========================================================
-- IMPORTANT
-- À lancer après:
-- 01_schema_database.sql
-- 02_seed_test_data.sql
-- =========================================================

-- =========================================================
-- 1. PARAMÈTRE CONSEILLÉ
-- Remplacer ce UUID par le meal_slot réel au besoin
-- =========================================================

-- Exemple meal_slot_id de test:
-- 'm1111111-1111-1111-1111-111111111111'

-- =========================================================
-- 2. LISTE SIMPLE DES NON-RÉPONDANTS
-- =========================================================

/*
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
  dp.texture_level,
  dp.diet_type,
  rmc.response_status
FROM resident_meal_choices rmc
JOIN residents r
  ON r.id = rmc.resident_id
LEFT JOIN diet_profiles dp
  ON dp.resident_id = r.id
WHERE rmc.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND rmc.response_status = 'pending'
  AND r.active = TRUE
ORDER BY r.room_number;
*/

-- =========================================================
-- 3. LISTE DES RÉSIDENTS SANS RÉPONSE OU À RELANCER
-- Inclut aussi les suivis déjà créés
-- =========================================================

/*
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
  dp.texture_level,
  dp.diet_type,
  rmc.response_status,
  f.id AS follow_up_id,
  f.action_type,
  f.action_status,
  f.assigned_to,
  f.outcome,
  f.outcome_notes
FROM resident_meal_choices rmc
JOIN residents r
  ON r.id = rmc.resident_id
LEFT JOIN diet_profiles dp
  ON dp.resident_id = r.id
LEFT JOIN follow_ups f
  ON f.resident_id = r.id
 AND f.meal_slot_id = rmc.meal_slot_id
WHERE rmc.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND (
    rmc.response_status = 'pending'
    OR f.action_status = 'pending'
  )
  AND r.active = TRUE
ORDER BY r.room_number, f.created_at DESC NULLS LAST;
*/

-- =========================================================
-- 4. RÉSUMÉ GLOBAL DU REPAS
-- Combien ont répondu, combien sont prédits, etc.
-- =========================================================

/*
SELECT
  ms.id AS meal_slot_id,
  ms.service_date,
  ms.meal_type,
  COUNT(rmc.id) AS total_residents,
  COUNT(*) FILTER (WHERE rmc.response_status IN ('confirmed', 'assisted')) AS total_confirmed_or_assisted,
  COUNT(*) FILTER (WHERE rmc.response_status = 'auto_predicted') AS total_auto_predicted,
  COUNT(*) FILTER (WHERE rmc.response_status = 'pending') AS total_pending,
  COUNT(*) FILTER (WHERE rmc.response_status = 'refused') AS total_refused,
  ROUND(
    COUNT(*) FILTER (WHERE rmc.response_status IN ('confirmed', 'assisted', 'auto_predicted'))::NUMERIC
    / NULLIF(COUNT(rmc.id), 0),
    2
  ) AS completion_rate
FROM meal_slots ms
JOIN resident_meal_choices rmc
  ON rmc.meal_slot_id = ms.id
WHERE ms.id = 'm1111111-1111-1111-1111-111111111111'
GROUP BY ms.id, ms.service_date, ms.meal_type;
*/

-- =========================================================
-- 5. RÉSUMÉ DES CHOIX 1 / CHOIX 2
-- =========================================================

/*
SELECT
  selected_option_number,
  COUNT(*) AS total_residents
FROM resident_meal_choices
WHERE meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND response_status IN ('confirmed', 'assisted', 'auto_predicted')
GROUP BY selected_option_number
ORDER BY selected_option_number;
*/

-- =========================================================
-- 6. RÉSUMÉ ENTRÉE / DESSERT
-- =========================================================

/*
SELECT
  COUNT(*) FILTER (WHERE wants_starter = TRUE) AS starter_yes,
  COUNT(*) FILTER (WHERE wants_starter = FALSE) AS starter_no,
  COUNT(*) FILTER (WHERE wants_dessert = TRUE) AS dessert_yes,
  COUNT(*) FILTER (WHERE wants_dessert = FALSE) AS dessert_no
FROM resident_meal_choices
WHERE meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND response_status IN ('confirmed', 'assisted', 'auto_predicted');
*/

-- =========================================================
-- 7. RÉSUMÉ PAR TEXTURE
-- Super utile pour la cuisine
-- =========================================================

/*
SELECT
  COALESCE(dp.texture_level::TEXT, 'regulier') AS texture_level,
  COUNT(*) AS total_residents
FROM resident_meal_choices rmc
JOIN residents r
  ON r.id = rmc.resident_id
LEFT JOIN diet_profiles dp
  ON dp.resident_id = r.id
WHERE rmc.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND rmc.response_status IN ('confirmed', 'assisted', 'auto_predicted')
GROUP BY COALESCE(dp.texture_level::TEXT, 'regulier')
ORDER BY texture_level;
*/

-- =========================================================
-- 8. VUE COMPLÈTE POUR L'ÉCRAN CUISINE
-- Choix, textures, régime, entrée, dessert
-- =========================================================

/*
SELECT
  r.room_number,
  r.first_name,
  r.last_name,
  rmc.selected_option_number,
  rmc.wants_starter,
  rmc.wants_dessert,
  rmc.response_status,
  COALESCE(dp.texture_level::TEXT, 'regulier') AS texture_level,
  dp.diet_type,
  dp.allergies,
  dp.intolerances
FROM resident_meal_choices rmc
JOIN residents r
  ON r.id = rmc.resident_id
LEFT JOIN diet_profiles dp
  ON dp.resident_id = r.id
WHERE rmc.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND rmc.response_status IN ('confirmed', 'assisted', 'auto_predicted')
ORDER BY
  rmc.selected_option_number,
  COALESCE(dp.texture_level::TEXT, 'regulier'),
  r.room_number;
*/

-- =========================================================
-- 9. PRODUCTION FINALE PAR ITEM
-- Ce que la cuisine doit vraiment produire
-- =========================================================

/*
SELECT
  pi.item_type,
  pi.option_number,
  pi.texture_level,
  pi.confirmed_count,
  pi.predicted_count,
  pi.margin_count,
  pi.final_count,
  pi.notes
FROM production_items pi
JOIN production_runs pr
  ON pr.id = pi.production_run_id
WHERE pr.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
ORDER BY
  pi.item_type,
  pi.option_number NULLS FIRST,
  pi.texture_level;
*/

-- =========================================================
-- 10. INGRÉDIENTS TOTAUX POUR LA CUISINE
-- =========================================================

/*
SELECT
  pit.ingredient_name,
  pit.total_quantity,
  pit.unit,
  pit.notes
FROM production_ingredient_totals pit
JOIN production_runs pr
  ON pr.id = pit.production_run_id
WHERE pr.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
ORDER BY pit.ingredient_name;
*/

-- =========================================================
-- 11. DASHBOARD "AUJOURD'HUI"
-- Vue simple pour la page d'accueil
-- =========================================================

/*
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
*/

-- =========================================================
-- 12. ALERTES HUMAINES
-- Cas à surveiller
-- =========================================================

/*
SELECT
  r.id AS resident_id,
  r.first_name,
  r.last_name,
  r.room_number,
  r.phone,
  rmc.response_status,
  f.action_type,
  f.action_status,
  f.outcome,
  CASE
    WHEN rmc.response_status = 'pending' THEN 'Aucune réponse'
    WHEN f.outcome = 'unwell' THEN 'Ne semble pas aller bien'
    WHEN f.outcome = 'escalated' THEN 'Suivi escaladé'
    ELSE 'Vérification recommandée'
  END AS alert_reason
FROM resident_meal_choices rmc
JOIN residents r
  ON r.id = rmc.resident_id
LEFT JOIN follow_ups f
  ON f.resident_id = r.id
 AND f.meal_slot_id = rmc.meal_slot_id
WHERE rmc.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND (
    rmc.response_status = 'pending'
    OR f.outcome IN ('unwell', 'escalated')
  )
ORDER BY r.room_number;
*/

-- =========================================================
-- 13. TAUX DE RÉPONSE + MARGE RECOMMANDÉE
-- Tu peux brancher ça dans ta logique backend
-- =========================================================

/*
WITH stats AS (
  SELECT
    COUNT(*) AS total_count,
    COUNT(*) FILTER (
      WHERE response_status IN ('confirmed', 'assisted', 'auto_predicted')
    ) AS completed_count
  FROM resident_meal_choices
  WHERE meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
)
SELECT
  total_count,
  completed_count,
  ROUND(completed_count::NUMERIC / NULLIF(total_count, 0), 2) AS completion_rate,
  CASE
    WHEN completed_count::NUMERIC / NULLIF(total_count, 0) > 0.85 THEN 0.05
    WHEN completed_count::NUMERIC / NULLIF(total_count, 0) >= 0.60 THEN 0.08
    ELSE 0.12
  END AS recommended_margin_rate
FROM stats;
*/

-- =========================================================
-- 14. RÉSUMÉ COMPLET PRÊT POUR CARTE DASHBOARD
-- Une seule ligne synthèse
-- =========================================================

/*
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
  WHERE meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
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
*/

-- =========================================================
-- 15. RÉSIDENTS AVEC CHOIX + CONTACT
-- Bon pour un écran staff
-- =========================================================

/*
SELECT
  r.id,
  r.first_name,
  r.last_name,
  r.room_number,
  r.phone,
  r.emergency_contact_name,
  r.emergency_contact_phone,
  r.emergency_contact_allowed,
  rmc.selected_option_number,
  rmc.wants_starter,
  rmc.wants_dessert,
  rmc.response_status,
  rmc.response_source,
  rmc.responded_at
FROM resident_meal_choices rmc
JOIN residents r
  ON r.id = rmc.resident_id
WHERE rmc.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
ORDER BY r.room_number;
*/

-- =========================================================
-- 16. REQUÊTES PRÊTES À CONVERTIR EN ENDPOINTS
-- =========================================================

-- GET /meal-slots/:id/non-responders
/*
SELECT
  r.id AS resident_id,
  r.first_name,
  r.last_name,
  r.room_number,
  r.phone,
  r.emergency_contact_name,
  r.emergency_contact_phone,
  r.emergency_contact_allowed,
  COALESCE(dp.texture_level::TEXT, 'regulier') AS texture_level,
  dp.diet_type,
  r.response_mode_default
FROM resident_meal_choices rmc
JOIN residents r ON r.id = rmc.resident_id
LEFT JOIN diet_profiles dp ON dp.resident_id = r.id
WHERE rmc.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
  AND rmc.response_status = 'pending'
  AND r.active = TRUE
ORDER BY r.room_number;
*/

-- GET /meal-slots/:id/choices/summary
/*
SELECT
  COUNT(*) AS total_residents,
  COUNT(*) FILTER (WHERE selected_option_number = 1) AS option_1_total,
  COUNT(*) FILTER (WHERE selected_option_number = 2) AS option_2_total,
  COUNT(*) FILTER (WHERE wants_starter = TRUE) AS starters_total,
  COUNT(*) FILTER (WHERE wants_dessert = TRUE) AS desserts_total,
  COUNT(*) FILTER (WHERE response_status = 'pending') AS pending_total
FROM resident_meal_choices
WHERE meal_slot_id = 'm1111111-1111-1111-1111-111111111111';
*/

-- GET /meal-slots/:id/production
/*
SELECT
  pr.response_rate,
  pr.margin_rate,
  pi.item_type,
  pi.option_number,
  pi.texture_level,
  pi.confirmed_count,
  pi.predicted_count,
  pi.margin_count,
  pi.final_count,
  pi.notes
FROM production_runs pr
JOIN production_items pi
  ON pi.production_run_id = pr.id
WHERE pr.meal_slot_id = 'm1111111-1111-1111-1111-111111111111'
ORDER BY pi.item_type, pi.option_number, pi.texture_level;
*/

-- =========================================================
-- 17. NOTES PRATIQUES
-- =========================================================
-- 1. Commence avec peu de requêtes, très claires.
-- 2. Fais des endpoints simples et lisibles.
-- 3. Ne surcharge pas l'écran cuisine avec trop de détails.
-- 4. Le staff peut voir les téléphones, la cuisine pas forcément.
-- 5. L'écran le plus important:
--    non-répondants + production de demain.
