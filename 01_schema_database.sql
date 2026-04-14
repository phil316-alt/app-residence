-- =========================================================
-- APP GESTION MENUS / CHOIX RÉSIDENTS / PRODUCTION CUISINE
-- Version V1 PostgreSQL
-- =========================================================

-- =========================================================
-- 1. ENUMS
-- =========================================================

CREATE TYPE autonomy_level_enum AS ENUM (
  'autonome',
  'assiste',
  'non_autonome'
);

CREATE TYPE response_mode_enum AS ENUM (
  'self',
  'staff',
  'family',
  'auto'
);

CREATE TYPE appetite_profile_enum AS ENUM (
  'faible',
  'normal',
  'eleve'
);

CREATE TYPE texture_level_enum AS ENUM (
  'regulier',
  'mou',
  'hache',
  'puree'
);

CREATE TYPE meal_type_enum AS ENUM (
  'breakfast',
  'lunch',
  'dinner',
  'snack_am',
  'snack_pm'
);

CREATE TYPE meal_slot_status_enum AS ENUM (
  'draft',
  'open_for_choice',
  'locked',
  'produced',
  'served'
);

CREATE TYPE recipe_category_enum AS ENUM (
  'dejeuner',
  'soupe',
  'entree',
  'plat_principal',
  'accompagnement',
  'dessert',
  'collation'
);

CREATE TYPE response_status_enum AS ENUM (
  'pending',
  'confirmed',
  'assisted',
  'auto_predicted',
  'refused',
  'unreachable'
);

CREATE TYPE response_source_enum AS ENUM (
  'tablet',
  'staff',
  'family',
  'phone',
  'auto'
);

CREATE TYPE follow_up_reason_enum AS ENUM (
  'no_response',
  'unusual_behavior',
  'verify_wellbeing'
);

CREATE TYPE follow_up_action_enum AS ENUM (
  'phone',
  'room_visit',
  'family_call',
  'auto_default'
);

CREATE TYPE follow_up_status_enum AS ENUM (
  'pending',
  'done',
  'cancelled'
);

CREATE TYPE follow_up_outcome_enum AS ENUM (
  'reached_confirmed',
  'no_answer',
  'sleeping',
  'refused',
  'unwell',
  'escalated'
);

CREATE TYPE production_item_type_enum AS ENUM (
  'main',
  'starter',
  'dessert'
);

CREATE TYPE consumed_level_enum AS ENUM (
  'none',
  'partial',
  'most',
  'all'
);

-- =========================================================
-- 2. TABLE RESIDENTS
-- =========================================================

CREATE TABLE residents (
  id UUID PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  room_number VARCHAR(20),
  phone VARCHAR(30),
  emergency_contact_name VARCHAR(150),
  emergency_contact_phone VARCHAR(30),
  emergency_contact_allowed BOOLEAN NOT NULL DEFAULT FALSE,

  autonomy_level autonomy_level_enum NOT NULL DEFAULT 'autonome',
  response_mode_default response_mode_enum NOT NULL DEFAULT 'self',
  active BOOLEAN NOT NULL DEFAULT TRUE,

  appetite_profile appetite_profile_enum NOT NULL DEFAULT 'normal',
  notes TEXT,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_residents_active ON residents(active);
CREATE INDEX idx_residents_room_number ON residents(room_number);

-- =========================================================
-- 3. TABLE PROFIL ALIMENTAIRE
-- =========================================================

CREATE TABLE diet_profiles (
  id UUID PRIMARY KEY,
  resident_id UUID NOT NULL UNIQUE REFERENCES residents(id) ON DELETE CASCADE,

  texture_level texture_level_enum NOT NULL DEFAULT 'regulier',
  diet_type VARCHAR(50), -- standard, diabetique, faible_sodium, enrichi, etc.
  allergies TEXT,
  intolerances TEXT,
  dislikes TEXT,
  likes TEXT,

  needs_high_protein BOOLEAN NOT NULL DEFAULT FALSE,
  needs_high_calorie BOOLEAN NOT NULL DEFAULT FALSE,
  needs_low_sodium BOOLEAN NOT NULL DEFAULT FALSE,
  needs_low_sugar BOOLEAN NOT NULL DEFAULT FALSE,

  valid_from DATE,
  valid_to DATE,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_diet_profiles_texture_level ON diet_profiles(texture_level);
CREATE INDEX idx_diet_profiles_diet_type ON diet_profiles(diet_type);

-- =========================================================
-- 4. TABLE PLAGES DE REPAS
-- =========================================================

CREATE TABLE meal_slots (
  id UUID PRIMARY KEY,
  service_date DATE NOT NULL,
  meal_type meal_type_enum NOT NULL,
  status meal_slot_status_enum NOT NULL DEFAULT 'draft',

  choice_deadline TIMESTAMP,
  production_date DATE,
  service_notes TEXT,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW(),

  UNIQUE(service_date, meal_type)
);

CREATE INDEX idx_meal_slots_service_date ON meal_slots(service_date);
CREATE INDEX idx_meal_slots_status ON meal_slots(status);

-- =========================================================
-- 5. TABLE RECETTES
-- =========================================================

CREATE TABLE recipes (
  id UUID PRIMARY KEY,
  code VARCHAR(50) UNIQUE,
  name VARCHAR(200) NOT NULL,
  description TEXT,

  category recipe_category_enum NOT NULL,
  texture_level texture_level_enum NOT NULL DEFAULT 'regulier',
  diet_compatibility TEXT, -- JSON plus tard si tu veux

  base_yield_portions NUMERIC(10,2) NOT NULL CHECK (base_yield_portions > 0),
  prep_time_minutes INT CHECK (prep_time_minutes >= 0),
  cook_time_minutes INT CHECK (cook_time_minutes >= 0),
  hold_reheat_ok BOOLEAN NOT NULL DEFAULT TRUE,

  cost_per_portion NUMERIC(10,2) CHECK (cost_per_portion >= 0),
  instructions TEXT,
  production_notes TEXT,

  active BOOLEAN NOT NULL DEFAULT TRUE,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_recipes_active ON recipes(active);
CREATE INDEX idx_recipes_category ON recipes(category);
CREATE INDEX idx_recipes_texture_level ON recipes(texture_level);

-- =========================================================
-- 6. INGRÉDIENTS DES RECETTES
-- =========================================================

CREATE TABLE recipe_ingredients (
  id UUID PRIMARY KEY,
  recipe_id UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,

  ingredient_name VARCHAR(200) NOT NULL,
  quantity NUMERIC(12,3) NOT NULL CHECK (quantity >= 0),
  unit VARCHAR(30) NOT NULL,
  optional BOOLEAN NOT NULL DEFAULT FALSE,

  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_recipe_ingredients_recipe_id ON recipe_ingredients(recipe_id);

-- =========================================================
-- 7. OPTIONS DE MENU (CHOIX 1 / CHOIX 2)
-- =========================================================

CREATE TABLE menu_options (
  id UUID PRIMARY KEY,
  meal_slot_id UUID NOT NULL REFERENCES meal_slots(id) ON DELETE CASCADE,

  option_number INT NOT NULL CHECK (option_number IN (1, 2)),
  main_recipe_id UUID REFERENCES recipes(id),
  starter_recipe_id UUID REFERENCES recipes(id),
  dessert_recipe_id UUID REFERENCES recipes(id),

  display_title VARCHAR(200) NOT NULL,
  display_description TEXT,
  active BOOLEAN NOT NULL DEFAULT TRUE,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW(),

  UNIQUE(meal_slot_id, option_number)
);

CREATE INDEX idx_menu_options_meal_slot_id ON menu_options(meal_slot_id);

-- =========================================================
-- 8. CHOIX DES RÉSIDENTS
-- =========================================================

CREATE TABLE resident_meal_choices (
  id UUID PRIMARY KEY,
  resident_id UUID NOT NULL REFERENCES residents(id) ON DELETE CASCADE,
  meal_slot_id UUID NOT NULL REFERENCES meal_slots(id) ON DELETE CASCADE,

  selected_option_number INT CHECK (selected_option_number IN (1, 2)),
  wants_starter BOOLEAN,
  wants_dessert BOOLEAN,

  response_status response_status_enum NOT NULL DEFAULT 'pending',
  response_source response_source_enum,
  responded_at TIMESTAMP,
  comment TEXT,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW(),

  UNIQUE(resident_id, meal_slot_id)
);

CREATE INDEX idx_resident_meal_choices_meal_slot_id ON resident_meal_choices(meal_slot_id);
CREATE INDEX idx_resident_meal_choices_resident_id ON resident_meal_choices(resident_id);
CREATE INDEX idx_resident_meal_choices_status ON resident_meal_choices(response_status);

-- =========================================================
-- 9. SUIVI DES NON-RÉPONDANTS
-- =========================================================

CREATE TABLE follow_ups (
  id UUID PRIMARY KEY,
  resident_id UUID NOT NULL REFERENCES residents(id) ON DELETE CASCADE,
  meal_slot_id UUID NOT NULL REFERENCES meal_slots(id) ON DELETE CASCADE,

  reason follow_up_reason_enum NOT NULL,
  action_type follow_up_action_enum NOT NULL,
  action_status follow_up_status_enum NOT NULL DEFAULT 'pending',

  assigned_to VARCHAR(150),
  performed_by VARCHAR(150),

  outcome follow_up_outcome_enum,
  outcome_notes TEXT,
  performed_at TIMESTAMP,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_follow_ups_meal_slot_id ON follow_ups(meal_slot_id);
CREATE INDEX idx_follow_ups_resident_id ON follow_ups(resident_id);
CREATE INDEX idx_follow_ups_action_status ON follow_ups(action_status);

-- =========================================================
-- 10. HISTORIQUE / PRÉFÉRENCES
-- =========================================================

CREATE TABLE resident_choice_history (
  id UUID PRIMARY KEY,
  resident_id UUID NOT NULL REFERENCES residents(id) ON DELETE CASCADE,

  meal_type meal_type_enum NOT NULL,
  preferred_option_pattern VARCHAR(50), -- souvent_1, souvent_2, variable
  starter_rate NUMERIC(5,2) CHECK (starter_rate >= 0 AND starter_rate <= 1),
  dessert_rate NUMERIC(5,2) CHECK (dessert_rate >= 0 AND dessert_rate <= 1),

  last_30_option_1_rate NUMERIC(5,2) CHECK (last_30_option_1_rate >= 0 AND last_30_option_1_rate <= 1),
  last_30_option_2_rate NUMERIC(5,2) CHECK (last_30_option_2_rate >= 0 AND last_30_option_2_rate <= 1),

  updated_at TIMESTAMP NOT NULL DEFAULT NOW(),

  UNIQUE(resident_id, meal_type)
);

CREATE INDEX idx_resident_choice_history_resident_id ON resident_choice_history(resident_id);

-- =========================================================
-- 11. PRÉDICTIONS
-- =========================================================

CREATE TABLE meal_predictions (
  id UUID PRIMARY KEY,
  meal_slot_id UUID NOT NULL REFERENCES meal_slots(id) ON DELETE CASCADE,
  resident_id UUID NOT NULL REFERENCES residents(id) ON DELETE CASCADE,

  predicted_option_number INT CHECK (predicted_option_number IN (1, 2)),
  predicted_starter BOOLEAN,
  predicted_dessert BOOLEAN,

  confidence_score NUMERIC(5,2) CHECK (confidence_score >= 0 AND confidence_score <= 1),
  prediction_reason TEXT,

  created_at TIMESTAMP NOT NULL DEFAULT NOW(),

  UNIQUE(meal_slot_id, resident_id)
);

CREATE INDEX idx_meal_predictions_meal_slot_id ON meal_predictions(meal_slot_id);
CREATE INDEX idx_meal_predictions_resident_id ON meal_predictions(resident_id);

-- =========================================================
-- 12. LANCEMENT DE PRODUCTION
-- =========================================================

CREATE TABLE production_runs (
  id UUID PRIMARY KEY,
  meal_slot_id UUID NOT NULL UNIQUE REFERENCES meal_slots(id) ON DELETE CASCADE,

  response_rate NUMERIC(5,2) CHECK (response_rate >= 0 AND response_rate <= 1),
  margin_rate NUMERIC(5,2) CHECK (margin_rate >= 0 AND margin_rate <= 1),
  generated_by VARCHAR(150),
  generated_at TIMESTAMP NOT NULL DEFAULT NOW(),

  notes TEXT
);

CREATE INDEX idx_production_runs_meal_slot_id ON production_runs(meal_slot_id);

-- =========================================================
-- 13. ITEMS À PRODUIRE
-- =========================================================

CREATE TABLE production_items (
  id UUID PRIMARY KEY,
  production_run_id UUID NOT NULL REFERENCES production_runs(id) ON DELETE CASCADE,

  item_type production_item_type_enum NOT NULL,
  option_number INT CHECK (option_number IN (1, 2)),
  recipe_id UUID REFERENCES recipes(id),

  texture_level texture_level_enum NOT NULL DEFAULT 'regulier',
  confirmed_count INT NOT NULL DEFAULT 0 CHECK (confirmed_count >= 0),
  predicted_count INT NOT NULL DEFAULT 0 CHECK (predicted_count >= 0),
  margin_count INT NOT NULL DEFAULT 0 CHECK (margin_count >= 0),
  final_count INT NOT NULL DEFAULT 0 CHECK (final_count >= 0),

  notes TEXT
);

CREATE INDEX idx_production_items_production_run_id ON production_items(production_run_id);

-- =========================================================
-- 14. TOTAUX INGRÉDIENTS PRODUCTION
-- =========================================================

CREATE TABLE production_ingredient_totals (
  id UUID PRIMARY KEY,
  production_run_id UUID NOT NULL REFERENCES production_runs(id) ON DELETE CASCADE,

  ingredient_name VARCHAR(200) NOT NULL,
  total_quantity NUMERIC(12,3) NOT NULL CHECK (total_quantity >= 0),
  unit VARCHAR(30) NOT NULL,

  notes TEXT
);

CREATE INDEX idx_production_ingredient_totals_run_id ON production_ingredient_totals(production_run_id);

-- =========================================================
-- 15. REPAS SERVIS
-- =========================================================

CREATE TABLE served_meals (
  id UUID PRIMARY KEY,
  resident_id UUID NOT NULL REFERENCES residents(id) ON DELETE CASCADE,
  meal_slot_id UUID NOT NULL REFERENCES meal_slots(id) ON DELETE CASCADE,

  served_option_number INT CHECK (served_option_number IN (1, 2)),
  served_starter BOOLEAN,
  served_dessert BOOLEAN,
  texture_level texture_level_enum,

  consumed_level consumed_level_enum,
  refused BOOLEAN NOT NULL DEFAULT FALSE,
  service_notes TEXT,

  served_at TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_served_meals_meal_slot_id ON served_meals(meal_slot_id);
CREATE INDEX idx_served_meals_resident_id ON served_meals(resident_id);

-- =========================================================
-- 16. AUDIT MENUS
-- =========================================================

CREATE TABLE menu_audit_logs (
  id UUID PRIMARY KEY,
  meal_slot_id UUID NOT NULL REFERENCES meal_slots(id) ON DELETE CASCADE,
  snapshot_json TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_menu_audit_logs_meal_slot_id ON menu_audit_logs(meal_slot_id);

-- =========================================================
-- 17. TRIGGER updated_at
-- =========================================================

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_residents_updated_at
BEFORE UPDATE ON residents
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_diet_profiles_updated_at
BEFORE UPDATE ON diet_profiles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_meal_slots_updated_at
BEFORE UPDATE ON meal_slots
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_recipes_updated_at
BEFORE UPDATE ON recipes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_menu_options_updated_at
BEFORE UPDATE ON menu_options
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_resident_meal_choices_updated_at
BEFORE UPDATE ON resident_meal_choices
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_follow_ups_updated_at
BEFORE UPDATE ON follow_ups
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 18. VUES UTILES
-- =========================================================

-- Vue des non-répondants pour un repas
CREATE OR REPLACE VIEW vw_non_repondants AS
SELECT
  r.id AS resident_id,
  r.first_name,
  r.last_name,
  r.room_number,
  r.phone,
  r.emergency_contact_name,
  r.emergency_contact_phone,
  r.emergency_contact_allowed,
  ms.id AS meal_slot_id,
  ms.service_date,
  ms.meal_type,
  rmc.response_status
FROM residents r
JOIN resident_meal_choices rmc ON r.id = rmc.resident_id
JOIN meal_slots ms ON ms.id = rmc.meal_slot_id
WHERE r.active = TRUE
  AND rmc.response_status = 'pending';

-- Vue résumé des choix confirmés
CREATE OR REPLACE VIEW vw_resume_choix_confirmes AS
SELECT
  ms.id AS meal_slot_id,
  ms.service_date,
  ms.meal_type,
  rmc.selected_option_number,
  COUNT(*) AS total_residents
FROM resident_meal_choices rmc
JOIN meal_slots ms ON ms.id = rmc.meal_slot_id
WHERE rmc.response_status IN ('confirmed', 'assisted')
GROUP BY
  ms.id,
  ms.service_date,
  ms.meal_type,
  rmc.selected_option_number;

-- =========================================================
-- 19. REQUÊTES UTILES
-- =========================================================

-- A. Lister les non-répondants pour un repas donné
-- Remplacer :meal_slot_id par un UUID réel
/*
SELECT
  r.first_name,
  r.last_name,
  r.room_number,
  r.phone,
  r.emergency_contact_name,
  r.emergency_contact_phone
FROM resident_meal_choices rmc
JOIN residents r ON r.id = rmc.resident_id
WHERE rmc.meal_slot_id = :meal_slot_id
  AND rmc.response_status = 'pending'
ORDER BY r.room_number;
*/

-- B. Compter choix 1 et choix 2 confirmés
/*
SELECT
  selected_option_number,
  COUNT(*) AS total
FROM resident_meal_choices
WHERE meal_slot_id = :meal_slot_id
  AND response_status IN ('confirmed', 'assisted')
GROUP BY selected_option_number
ORDER BY selected_option_number;
*/

-- C. Taux de réponse
/*
SELECT
  COUNT(*) FILTER (WHERE response_status IN ('confirmed', 'assisted'))::DECIMAL
  / NULLIF(COUNT(*), 0) AS response_rate
FROM resident_meal_choices
WHERE meal_slot_id = :meal_slot_id;
*/

-- D. Générer une liste de non-répondants à appeler
/*
SELECT
  r.id,
  r.first_name,
  r.last_name,
  r.room_number,
  r.phone,
  r.emergency_contact_name,
  r.emergency_contact_phone,
  r.emergency_contact_allowed
FROM resident_meal_choices rmc
JOIN residents r ON r.id = rmc.resident_id
WHERE rmc.meal_slot_id = :meal_slot_id
  AND rmc.response_status = 'pending'
ORDER BY r.room_number;
*/

-- E. Répartition finale production par texture
/*
SELECT
  pi.item_type,
  pi.option_number,
  pi.texture_level,
  pi.final_count
FROM production_items pi
JOIN production_runs pr ON pr.id = pi.production_run_id
WHERE pr.meal_slot_id = :meal_slot_id
ORDER BY pi.item_type, pi.option_number, pi.texture_level;
*/

-- =========================================================
-- 20. NOTES MÉTIER IMPORTANTES
-- =========================================================
-- 1. Production finale = confirmed_count + predicted_count + margin_count
-- 2. Si taux de réponse > 85% -> marge conseillée 5%
-- 3. Si taux de réponse entre 60% et 85% -> marge conseillée 8%
-- 4. Si taux de réponse < 60% -> marge conseillée 10% à 12%
-- 5. Les non-répondants doivent apparaître dans un écran simple:
--    nom, chambre, téléphone, appeler, visite, choix assisté, choix auto
-- 6. La cuisine ne voit pas forcément tous les téléphones, selon les permissions
-- 7. Garder un historique des repas servis et des menus affichés pour audit