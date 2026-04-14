-- =========================================================
-- 02_seed_test_data.sql
-- Données de test V1 pour l'app gestion menus / choix résidents
-- PostgreSQL
-- =========================================================

BEGIN;

-- =========================================================
-- 1. RÉSIDENTS
-- =========================================================

INSERT INTO residents (
  id, first_name, last_name, room_number, phone,
  emergency_contact_name, emergency_contact_phone, emergency_contact_allowed,
  autonomy_level, response_mode_default, active, appetite_profile, notes
) VALUES
('11111111-1111-1111-1111-111111111111', 'Jeanne', 'Tremblay', '101', '514-555-0101', 'Luc Tremblay', '514-555-1101', TRUE, 'autonome', 'self', TRUE, 'normal', 'Répond généralement seule'),
('22222222-2222-2222-2222-222222222222', 'Marcel', 'Gagnon', '102', '514-555-0102', 'Claire Gagnon', '514-555-1102', TRUE, 'assiste', 'staff', TRUE, 'faible', 'Besoin d aide pour choisir'),
('33333333-3333-3333-3333-333333333333', 'Lise', 'Roy', '103', '514-555-0103', 'Anne Roy', '514-555-1103', TRUE, 'autonome', 'self', TRUE, 'normal', 'Prend souvent le dessert'),
('44444444-4444-4444-4444-444444444444', 'Paul', 'Bouchard', '104', '514-555-0104', 'Nathalie Bouchard', '514-555-1104', TRUE, 'non_autonome', 'staff', TRUE, 'normal', 'Choix assisté obligatoire'),
('55555555-5555-5555-5555-555555555555', 'Monique', 'Pelletier', '105', '514-555-0105', 'Sophie Pelletier', '514-555-1105', TRUE, 'autonome', 'self', TRUE, 'faible', 'Répond rarement après 10h'),
('66666666-6666-6666-6666-666666666666', 'René', 'Côté', '106', '514-555-0106', 'Julie Côté', '514-555-1106', FALSE, 'autonome', 'self', TRUE, 'eleve', 'Aime les plats traditionnels'),
('77777777-7777-7777-7777-777777777777', 'Nicole', 'Lefebvre', '107', '514-555-0107', 'Marc Lefebvre', '514-555-1107', TRUE, 'assiste', 'family', TRUE, 'normal', 'La famille aide parfois'),
('88888888-8888-8888-8888-888888888888', 'André', 'Morin', '108', '514-555-0108', 'Louise Morin', '514-555-1108', TRUE, 'autonome', 'self', TRUE, 'normal', 'Choisit souvent le poisson');

-- =========================================================
-- 2. PROFILS ALIMENTAIRES
-- =========================================================

INSERT INTO diet_profiles (
  id, resident_id, texture_level, diet_type, allergies, intolerances,
  dislikes, likes, needs_high_protein, needs_high_calorie,
  needs_low_sodium, needs_low_sugar, valid_from
) VALUES
('a1111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', 'regulier', 'standard', NULL, NULL, 'betteraves', 'poulet', FALSE, FALSE, FALSE, FALSE, CURRENT_DATE),
('a2222222-2222-2222-2222-222222222222', '22222222-2222-2222-2222-222222222222', 'mou', 'faible_sodium', NULL, NULL, 'chou', 'poisson', TRUE, FALSE, TRUE, FALSE, CURRENT_DATE),
('a3333333-3333-3333-3333-333333333333', '33333333-3333-3333-3333-333333333333', 'regulier', 'diabetique', NULL, 'lactose', 'riz brun', 'desserts fruités', FALSE, FALSE, FALSE, TRUE, CURRENT_DATE),
('a4444444-4444-4444-4444-444444444444', '44444444-4444-4444-4444-444444444444', 'puree', 'standard', NULL, NULL, NULL, 'plats doux', TRUE, TRUE, FALSE, FALSE, CURRENT_DATE),
('a5555555-5555-5555-5555-555555555555', '55555555-5555-5555-5555-555555555555', 'hache', 'enrichi', NULL, NULL, 'poisson', 'pates', TRUE, TRUE, FALSE, FALSE, CURRENT_DATE),
('a6666666-6666-6666-6666-666666666666', '66666666-6666-6666-6666-666666666666', 'regulier', 'standard', 'arachides', NULL, NULL, 'pate chinois', FALSE, FALSE, FALSE, FALSE, CURRENT_DATE),
('a7777777-7777-7777-7777-777777777777', '77777777-7777-7777-7777-777777777777', 'mou', 'faible_sodium', NULL, NULL, 'carottes', 'soupes', FALSE, FALSE, TRUE, FALSE, CURRENT_DATE),
('a8888888-8888-8888-8888-888888888888', '88888888-8888-8888-8888-888888888888', 'regulier', 'standard', NULL, NULL, NULL, 'poisson', FALSE, FALSE, FALSE, FALSE, CURRENT_DATE);

-- =========================================================
-- 3. RECETTES
-- =========================================================

INSERT INTO recipes (
  id, code, name, description, category, texture_level, diet_compatibility,
  base_yield_portions, prep_time_minutes, cook_time_minutes,
  hold_reheat_ok, cost_per_portion, instructions, production_notes, active
) VALUES
('b1111111-1111-1111-1111-111111111111', 'SOUPE-LEG-01', 'Soupe aux légumes', 'Soupe légère aux légumes de saison', 'soupe', 'regulier', 'standard;faible_sodium', 20.00, 25, 40, TRUE, 1.10, 'Cuire les légumes et mixer légèrement.', 'Bonne tenue au réchauffage.', TRUE),
('b2222222-2222-2222-2222-222222222222', 'PCH-REG-01', 'Pâté chinois', 'Boeuf, maïs et pommes de terre', 'plat_principal', 'regulier', 'standard', 12.00, 35, 45, TRUE, 3.75, 'Monter en étages et cuire.', 'Très populaire.', TRUE),
('b3333333-3333-3333-3333-333333333333', 'POIS-RIZ-01', 'Poisson sauce citron avec riz', 'Filet de poisson sauce citron douce et riz', 'plat_principal', 'regulier', 'faible_sodium;standard', 12.00, 30, 30, TRUE, 4.20, 'Cuire le poisson doucement et préparer la sauce.', 'Bonne option légère.', TRUE),
('b4444444-4444-4444-4444-444444444444', 'COMP-POM-01', 'Compote de pommes', 'Compote de pommes maison peu sucrée', 'dessert', 'regulier', 'standard;diabetique', 25.00, 15, 30, TRUE, 0.85, 'Cuire et compoter les pommes.', 'Très bonne acceptation.', TRUE),
('b5555555-5555-5555-5555-555555555555', 'PCH-PUR-01', 'Pâté chinois texture purée', 'Version adaptée en texture purée', 'plat_principal', 'puree', 'standard;enrichi', 10.00, 40, 45, TRUE, 4.10, 'Mixer séparément les composantes et dresser.', 'Servir chaud.', TRUE),
('b6666666-6666-6666-6666-666666666666', 'POIS-MOU-01', 'Poisson texture molle', 'Poisson adapté texture molle', 'plat_principal', 'mou', 'faible_sodium', 10.00, 30, 25, TRUE, 4.30, 'Cuisson douce et sauce légère.', 'Éviter surcuisson.', TRUE),
('b7777777-7777-7777-7777-777777777777', 'RIZ-BLC-01', 'Riz blanc', 'Riz blanc de service', 'accompagnement', 'regulier', 'standard', 20.00, 10, 20, TRUE, 0.45, 'Cuire le riz à absorption.', 'Peut être maintenu chaud.', TRUE),
('b8888888-8888-8888-8888-888888888888', 'SOUPE-MOU-01', 'Soupe aux légumes texture molle', 'Soupe adaptée texture molle', 'soupe', 'mou', 'faible_sodium', 20.00, 20, 35, TRUE, 1.15, 'Mixer davantage.', 'Pour résidents texture molle.', TRUE),
('b9999999-9999-9999-9999-999999999999', 'COMP-PUR-01', 'Compote texture purée', 'Compote lisse adaptée', 'dessert', 'puree', 'standard;diabetique', 20.00, 10, 20, TRUE, 0.90, 'Mixer au besoin.', 'Dessert texture purée.', TRUE);

-- =========================================================
-- 4. INGRÉDIENTS
-- =========================================================

INSERT INTO recipe_ingredients (id, recipe_id, ingredient_name, quantity, unit, optional) VALUES
('c1111111-1111-1111-1111-111111111111', 'b1111111-1111-1111-1111-111111111111', 'Carottes', 2.000, 'kg', FALSE),
('c1111111-1111-1111-1111-111111111112', 'b1111111-1111-1111-1111-111111111111', 'Pommes de terre', 3.000, 'kg', FALSE),
('c1111111-1111-1111-1111-111111111113', 'b1111111-1111-1111-1111-111111111111', 'Bouillon faible sodium', 5.000, 'l', FALSE),

('c2222222-2222-2222-2222-222222222221', 'b2222222-2222-2222-2222-222222222222', 'Boeuf haché', 2.500, 'kg', FALSE),
('c2222222-2222-2222-2222-222222222222', 'b2222222-2222-2222-2222-222222222222', 'Maïs', 1.500, 'kg', FALSE),
('c2222222-2222-2222-2222-222222222223', 'b2222222-2222-2222-2222-222222222222', 'Pommes de terre', 4.000, 'kg', FALSE),

('c3333333-3333-3333-3333-333333333331', 'b3333333-3333-3333-3333-333333333333', 'Filet de poisson', 2.800, 'kg', FALSE),
('c3333333-3333-3333-3333-333333333332', 'b3333333-3333-3333-3333-333333333333', 'Citron', 0.500, 'kg', FALSE),
('c3333333-3333-3333-3333-333333333333', 'b3333333-3333-3333-3333-333333333333', 'Riz blanc', 1.800, 'kg', FALSE),

('c4444444-4444-4444-4444-444444444441', 'b4444444-4444-4444-4444-444444444444', 'Pommes', 3.500, 'kg', FALSE),

('c5555555-5555-5555-5555-555555555551', 'b5555555-5555-5555-5555-555555555555', 'Boeuf haché', 2.200, 'kg', FALSE),
('c5555555-5555-5555-5555-555555555552', 'b5555555-5555-5555-5555-555555555555', 'Maïs en crème', 1.500, 'kg', FALSE),
('c5555555-5555-5555-5555-555555555553', 'b5555555-5555-5555-5555-555555555555', 'Pommes de terre', 3.500, 'kg', FALSE),

('c6666666-6666-6666-6666-666666666661', 'b6666666-6666-6666-6666-666666666666', 'Filet de poisson', 2.600, 'kg', FALSE),
('c6666666-6666-6666-6666-666666666662', 'b6666666-6666-6666-6666-666666666666', 'Sauce citron douce', 1.000, 'l', FALSE),

('c7777777-7777-7777-7777-777777777771', 'b7777777-7777-7777-7777-777777777777', 'Riz blanc', 2.000, 'kg', FALSE),

('c8888888-8888-8888-8888-888888888881', 'b8888888-8888-8888-8888-888888888888', 'Carottes', 2.000, 'kg', FALSE),
('c8888888-8888-8888-8888-888888888882', 'b8888888-8888-8888-8888-888888888888', 'Bouillon faible sodium', 5.000, 'l', FALSE),

('c9999999-9999-9999-9999-999999999991', 'b9999999-9999-9999-9999-999999999999', 'Pommes', 3.000, 'kg', FALSE);

-- =========================================================
-- 5. REPAS DE DEMAIN MIDI
-- =========================================================

INSERT INTO meal_slots (
  id, service_date, meal_type, status, choice_deadline, production_date, service_notes
) VALUES
(
  'd1111111-1111-1111-1111-111111111111',
  CURRENT_DATE + 1,
  'lunch',
  'open_for_choice',
  NOW() + INTERVAL '10 hours',
  CURRENT_DATE,
  'Repas préparé la veille et réchauffé le jour du service'
);

-- =========================================================
-- 6. OPTIONS DE MENU
-- =========================================================

INSERT INTO menu_options (
  id, meal_slot_id, option_number,
  main_recipe_id, starter_recipe_id, dessert_recipe_id,
  display_title, display_description, active
) VALUES
(
  'e1111111-1111-1111-1111-111111111111',
  'd1111111-1111-1111-1111-111111111111',
  1,
  'b2222222-2222-2222-2222-222222222222',
  'b1111111-1111-1111-1111-111111111111',
  'b4444444-4444-4444-4444-444444444444',
  'Pâté chinois',
  'Boeuf, maïs et pommes de terre',
  TRUE
),
(
  'e2222222-2222-2222-2222-222222222222',
  'd1111111-1111-1111-1111-111111111111',
  2,
  'b3333333-3333-3333-3333-333333333333',
  'b1111111-1111-1111-1111-111111111111',
  'b4444444-4444-4444-4444-444444444444',
  'Poisson sauce citron avec riz',
  'Poisson tendre, sauce citron douce et riz',
  TRUE
);

-- =========================================================
-- 7. HISTORIQUE DE CHOIX
-- =========================================================

INSERT INTO resident_choice_history (
  id, resident_id, meal_type, preferred_option_pattern,
  starter_rate, dessert_rate, last_30_option_1_rate, last_30_option_2_rate, updated_at
) VALUES
('91111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', 'lunch', 'souvent_1', 0.80, 0.65, 0.75, 0.25, NOW()),
('92222222-2222-2222-2222-222222222222', '22222222-2222-2222-2222-222222222222', 'lunch', 'souvent_2', 0.70, 0.40, 0.30, 0.70, NOW()),
('93333333-3333-3333-3333-333333333333', '33333333-3333-3333-3333-333333333333', 'lunch', 'variable', 0.40, 0.90, 0.45, 0.55, NOW()),
('94444444-4444-4444-4444-444444444444', '44444444-4444-4444-4444-444444444444', 'lunch', 'souvent_1', 0.85, 0.75, 0.80, 0.20, NOW()),
('95555555-5555-5555-5555-555555555555', '55555555-5555-5555-5555-555555555555', 'lunch', 'souvent_1', 0.60, 0.50, 0.70, 0.30, NOW()),
('96666666-6666-6666-6666-666666666666', '66666666-6666-6666-6666-666666666666', 'lunch', 'souvent_1', 0.50, 0.40, 0.65, 0.35, NOW()),
('97777777-7777-7777-7777-777777777777', '77777777-7777-7777-7777-777777777777', 'lunch', 'souvent_2', 0.75, 0.70, 0.35, 0.65, NOW()),
('98888888-8888-8888-8888-888888888888', '88888888-8888-8888-8888-888888888888', 'lunch', 'souvent_2', 0.55, 0.55, 0.20, 0.80, NOW());

-- =========================================================
-- 8. CHOIX DES RÉSIDENTS
-- =========================================================

INSERT INTO resident_meal_choices (
  id, resident_id, meal_slot_id, selected_option_number,
  wants_starter, wants_dessert,
  response_status, response_source, responded_at, comment
) VALUES
(
  '61111111-1111-1111-1111-111111111111',
  '11111111-1111-1111-1111-111111111111',
  'd1111111-1111-1111-1111-111111111111',
  1, TRUE, TRUE,
  'confirmed', 'tablet', NOW() - INTERVAL '2 hours',
  'Choix fait sur tablette'
),
(
  '62222222-2222-2222-2222-222222222222',
  '22222222-2222-2222-2222-222222222222',
  'd1111111-1111-1111-1111-111111111111',
  2, TRUE, FALSE,
  'assisted', 'staff', NOW() - INTERVAL '90 minutes',
  'Choix assisté par préposé'
),
(
  '63333333-3333-3333-3333-333333333333',
  '33333333-3333-3333-3333-333333333333',
  'd1111111-1111-1111-1111-111111111111',
  2, FALSE, TRUE,
  'confirmed', 'tablet', NOW() - INTERVAL '70 minutes',
  'Choix fait seule'
),
(
  '64444444-4444-4444-4444-444444444444',
  '44444444-4444-4444-4444-444444444444',
  'd1111111-1111-1111-1111-111111111111',
  1, TRUE, TRUE,
  'assisted', 'staff', NOW() - INTERVAL '50 minutes',
  'Résident non autonome'
),
(
  '65555555-5555-5555-5555-555555555555',
  '55555555-5555-5555-5555-555555555555',
  'd1111111-1111-1111-1111-111111111111',
  NULL, NULL, NULL,
  'pending', NULL, NULL,
  'Aucune réponse pour le moment'
),
(
  '66666660-6666-6666-6666-666666666666',
  '66666666-6666-6666-6666-666666666666',
  'd1111111-1111-1111-1111-111111111111',
  1, FALSE, FALSE,
  'confirmed', 'tablet', NOW() - INTERVAL '45 minutes',
  'Ne prend ni entrée ni dessert'
),
(
  '67777777-7777-7777-7777-777777777777',
  '77777777-7777-7777-7777-777777777777',
  'd1111111-1111-1111-1111-111111111111',
  NULL, NULL, NULL,
  'pending', NULL, NULL,
  'Famille pas encore jointe'
),
(
  '68888888-8888-8888-8888-888888888888',
  '88888888-8888-8888-8888-888888888888',
  'd1111111-1111-1111-1111-111111111111',
  NULL, NULL, NULL,
  'pending', NULL, NULL,
  'Pas encore répondu'
);

-- =========================================================
-- 9. SUIVIS NON-RÉPONDANTS
-- =========================================================

INSERT INTO follow_ups (
  id, resident_id, meal_slot_id, reason, action_type, action_status,
  assigned_to, performed_by, outcome, outcome_notes, performed_at
) VALUES
(
  'f1111111-1111-1111-1111-111111111111',
  '55555555-5555-5555-5555-555555555555',
  'd1111111-1111-1111-1111-111111111111',
  'no_response', 'room_visit', 'done',
  'Préposé A', 'Préposé A', 'no_answer',
  'Résidente dormait lors du passage',
  NOW() - INTERVAL '20 minutes'
),
(
  'f2222222-2222-2222-2222-222222222222',
  '77777777-7777-7777-7777-777777777777',
  'd1111111-1111-1111-1111-111111111111',
  'no_response', 'family_call', 'pending',
  'Préposé B', NULL, NULL,
  NULL,
  NULL
),
(
  'f3333333-3333-3333-3333-333333333333',
  '88888888-8888-8888-8888-888888888888',
  'd1111111-1111-1111-1111-111111111111',
  'verify_wellbeing', 'phone', 'done',
  'Préposé C', 'Préposé C', 'no_answer',
  'Aucune réponse au téléphone, vérifier plus tard',
  NOW() - INTERVAL '10 minutes'
);

-- =========================================================
-- 10. PRÉDICTIONS POUR LES NON-RÉPONDANTS
-- =========================================================

INSERT INTO meal_predictions (
  id, meal_slot_id, resident_id, predicted_option_number,
  predicted_starter, predicted_dessert, confidence_score, prediction_reason
) VALUES
(
  '71111111-1111-1111-1111-111111111111',
  'd1111111-1111-1111-1111-111111111111',
  '55555555-5555-5555-5555-555555555555',
  1, TRUE, FALSE, 0.76,
  'Choisit habituellement option 1 dans 70% des cas'
),
(
  '72222222-2222-2222-2222-222222222222',
  'd1111111-1111-1111-1111-111111111111',
  '77777777-7777-7777-7777-777777777777',
  2, TRUE, TRUE, 0.69,
  'Choisit souvent option 2 avec aide famille'
),
(
  '73333333-3333-3333-3333-333333333333',
  'd1111111-1111-1111-1111-111111111111',
  '88888888-8888-8888-8888-888888888888',
  2, TRUE, FALSE, 0.83,
  'Historique fort pour poisson'
);

-- =========================================================
-- 11. CHOIX AUTOMATIQUES APPLIQUÉS
-- =========================================================

UPDATE resident_meal_choices
SET
  selected_option_number = 1,
  wants_starter = TRUE,
  wants_dessert = FALSE,
  response_status = 'auto_predicted',
  response_source = 'auto',
  responded_at = NOW(),
  comment = 'Choix automatique selon historique'
WHERE id = '65555555-5555-5555-5555-555555555555';

UPDATE resident_meal_choices
SET
  selected_option_number = 2,
  wants_starter = TRUE,
  wants_dessert = TRUE,
  response_status = 'auto_predicted',
  response_source = 'auto',
  responded_at = NOW(),
  comment = 'Choix automatique selon historique'
WHERE id = '67777777-7777-7777-7777-777777777777';

UPDATE resident_meal_choices
SET
  selected_option_number = 2,
  wants_starter = TRUE,
  wants_dessert = FALSE,
  response_status = 'auto_predicted',
  response_source = 'auto',
  responded_at = NOW(),
  comment = 'Choix automatique selon historique'
WHERE id = '68888888-8888-8888-8888-888888888888';

-- =========================================================
-- 12. LANCEMENT DE PRODUCTION
-- =========================================================

INSERT INTO production_runs (
  id, meal_slot_id, response_rate, margin_rate, generated_by, generated_at, notes
) VALUES
(
  '81111111-1111-1111-1111-111111111111',
  'd1111111-1111-1111-1111-111111111111',
  1.00,
  0.05,
  'Système',
  NOW(),
  'Production générée après confirmations, choix assistés et prédictions'
);

INSERT INTO production_items (
  id, production_run_id, item_type, option_number, recipe_id, texture_level,
  confirmed_count, predicted_count, margin_count, final_count, notes
) VALUES
(
  '91111110-1111-1111-1111-111111111111',
  '81111111-1111-1111-1111-111111111111',
  'main', 1, 'b2222222-2222-2222-2222-222222222222', 'regulier',
  3, 1, 1, 5,
  'Pâté chinois régulier'
),
(
  '92222220-2222-2222-2222-222222222222',
  '81111111-1111-1111-1111-111111111111',
  'main', 2, 'b3333333-3333-3333-3333-333333333333', 'regulier',
  2, 2, 1, 5,
  'Poisson régulier'
),
(
  '93333330-3333-3333-3333-333333333333',
  '81111111-1111-1111-1111-111111111111',
  'starter', 1, 'b1111111-1111-1111-1111-111111111111', 'regulier',
  3, 3, 1, 7,
  'Soupes totales'
),
(
  '94444440-4444-4444-4444-444444444444',
  '81111111-1111-1111-1111-111111111111',
  'dessert', 1, 'b4444444-4444-4444-4444-444444444444', 'regulier',
  3, 1, 1, 5,
  'Desserts totaux'
),
(
  '95555550-5555-5555-5555-555555555555',
  '81111111-1111-1111-1111-111111111111',
  'main', 1, 'b5555555-5555-5555-5555-555555555555', 'puree',
  1, 0, 0, 1,
  'Version purée pour Paul'
),
(
  '96666660-6666-6666-6666-666666666666',
  '81111111-1111-1111-1111-111111111111',
  'main', 2, 'b6666666-6666-6666-6666-666666666666', 'mou',
  1, 1, 0, 2,
  'Version molle pour Marcel et Nicole'
);

-- =========================================================
-- 13. TOTAUX INGRÉDIENTS
-- =========================================================

INSERT INTO production_ingredient_totals (
  id, production_run_id, ingredient_name, total_quantity, unit, notes
) VALUES
('a9111111-1111-1111-1111-111111111111', '81111111-1111-1111-1111-111111111111', 'Boeuf haché', 1.800, 'kg', 'Inclut version régulière et purée'),
('a9222222-2222-2222-2222-222222222222', '81111111-1111-1111-1111-111111111111', 'Maïs', 0.800, 'kg', 'Production menu 1'),
('a9333333-3333-3333-3333-333333333333', '81111111-1111-1111-1111-111111111111', 'Pommes de terre', 3.200, 'kg', 'Menu 1 et soupe'),
('a9444444-4444-4444-4444-444444444444', '81111111-1111-1111-1111-111111111111', 'Filet de poisson', 1.900, 'kg', 'Menu 2 régulier et mou'),
('a9555555-5555-5555-5555-555555555555', '81111111-1111-1111-1111-111111111111', 'Riz blanc', 0.900, 'kg', 'Menu 2'),
('a9666666-6666-6666-6666-666666666666', '81111111-1111-1111-1111-111111111111', 'Carottes', 1.000, 'kg', 'Soupes'),
('a9777777-7777-7777-7777-777777777777', '81111111-1111-1111-1111-111111111111', 'Bouillon faible sodium', 2.500, 'l', 'Soupes'),
('a9888888-8888-8888-8888-888888888888', '81111111-1111-1111-1111-111111111111', 'Pommes', 1.400, 'kg', 'Compotes');

-- =========================================================
-- 14. AUDIT MENU
-- =========================================================

INSERT INTO menu_audit_logs (
  id, meal_slot_id, snapshot_json, created_at
) VALUES
(
  'deadbeef-1111-1111-1111-111111111111',
  'd1111111-1111-1111-1111-111111111111',
  '{
    "service_date": "demain",
    "meal_type": "lunch",
    "options": [
      {
        "option_number": 1,
        "title": "Pâté chinois",
        "starter": "Soupe aux légumes",
        "dessert": "Compote de pommes"
      },
      {
        "option_number": 2,
        "title": "Poisson sauce citron avec riz",
        "starter": "Soupe aux légumes",
        "dessert": "Compote de pommes"
      }
    ]
  }',
  NOW()
);

-- =========================================================
-- 15. EXEMPLES DE REPAS SERVIS
-- =========================================================

INSERT INTO served_meals (
  id, resident_id, meal_slot_id, served_option_number,
  served_starter, served_dessert, texture_level,
  consumed_level, refused, service_notes, served_at
) VALUES
(
  '51111111-1111-1111-1111-111111111111',
  '11111111-1111-1111-1111-111111111111',
  'd1111111-1111-1111-1111-111111111111',
  1, TRUE, TRUE, 'regulier',
  'all', FALSE, 'Exemple historique de service', NOW()
),
(
  '52222222-2222-2222-2222-222222222222',
  '22222222-2222-2222-2222-222222222222',
  'd1111111-1111-1111-1111-111111111111',
  2, TRUE, FALSE, 'mou',
  'partial', FALSE, 'A mangé partiellement', NOW()
);

COMMIT;

-- =========================================================
-- 16. REQUÊTES DE TEST RAPIDES
-- =========================================================

-- SELECT first_name, last_name, room_number FROM residents ORDER BY room_number;

-- SELECT r.first_name, r.last_name, rmc.selected_option_number, rmc.wants_starter, rmc.wants_dessert, rmc.response_status
-- FROM resident_meal_choices rmc
-- JOIN residents r ON r.id = rmc.resident_id
-- WHERE rmc.meal_slot_id = 'd1111111-1111-1111-1111-111111111111'
-- ORDER BY r.room_number;

-- SELECT r.first_name, r.last_name, f.action_type, f.action_status, f.outcome
-- FROM follow_ups f
-- JOIN residents r ON r.id = f.resident_id
-- WHERE f.meal_slot_id = 'd1111111-1111-1111-1111-111111111111'
-- ORDER BY r.room_number;

-- SELECT item_type, option_number, texture_level, final_count, notes
-- FROM production_items
-- WHERE production_run_id = '81111111-1111-1111-1111-111111111111'
-- ORDER BY item_type, option_number, texture_level;