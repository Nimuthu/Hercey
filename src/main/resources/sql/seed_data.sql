-- =====================================================================
-- Hercey reference / lookup data seed
-- Run AFTER Hibernate has created the schema (hibernate.hbm2ddl.auto).
-- NOTE: hibernate.cfg.xml currently uses hbm2ddl.auto=create, which DROPS and
-- recreates all tables on every app start. Re-run this script (and
-- admin_seed.sql) after each start, or switch hbm2ddl.auto to "update" so the
-- data survives restarts.
-- Idempotent: safe to run more than once.
-- =====================================================================

USE hercey;

-- 1. Statuses (mirrors com.hercey.entity.Status.Type; looked up by name)
INSERT INTO status (value) VALUES
    ('ACTIVE'),('DEACTIVATE'),('PENDING'),('INACTIVE'),('BLOCKED'),('DELIVERED'),
    ('PACKING'),('APPROVED'),('REJECTED'),('CANCELLED'),('VERIFIED'),('RECEIVED'),('COMPLETED')
ON DUPLICATE KEY UPDATE value = VALUES(value);   -- `value` is UNIQUE

-- 2. Product categories (icon = web-relative path under assets/images/category)
INSERT INTO category (name, icon)
SELECT v.name, v.icon
FROM (
    SELECT 'Tea' AS name, 'assets/images/category/tea.png' AS icon UNION ALL
    SELECT 'Herbal',  'assets/images/category/herbal.png'   UNION ALL
    SELECT 'Drugs',   'assets/images/category/drugs.png'    UNION ALL
    SELECT 'Perfume', 'assets/images/category/perfume.png'  UNION ALL
    SELECT 'Remedy',  'assets/images/category/remedy.png'   UNION ALL
    SELECT 'Beauty',  'assets/images/category/cosmetics.png'
) AS v
WHERE NOT EXISTS (SELECT 1 FROM category c WHERE LOWER(c.name) = LOWER(v.name));

-- 3. Delivery types. Names MUST match DeliveryType.Value display names exactly
--    (CheckoutService uses getSingleResult()). Prices in LKR - adjust as needed.
INSERT INTO delivery_types (name, price)
SELECT v.name, v.price
FROM (
    SELECT 'Within City' AS name, 350.00 AS price UNION ALL
    SELECT 'Out of City', 600.00
) AS v
WHERE NOT EXISTS (SELECT 1 FROM delivery_types d WHERE d.name = v.name);

-- 4. Default discount (value 0) - assigned to every new product stock
INSERT INTO discount (coupon_code, value, started_at, expiered_at)
SELECT 'DEFAULT', 0, '2000-01-01 00:00:00', '2099-12-31 23:59:59'
WHERE NOT EXISTS (SELECT 1 FROM discount WHERE coupon_code = 'DEFAULT');

-- 5. Cities (Sri Lanka's 25 districts)
INSERT INTO city (name)
SELECT v.name
FROM (
    SELECT 'Colombo' AS name UNION ALL SELECT 'Gampaha' UNION ALL SELECT 'Kalutara'
    UNION ALL SELECT 'Kandy' UNION ALL SELECT 'Matale' UNION ALL SELECT 'Nuwara Eliya'
    UNION ALL SELECT 'Galle' UNION ALL SELECT 'Matara' UNION ALL SELECT 'Hambantota'
    UNION ALL SELECT 'Jaffna' UNION ALL SELECT 'Kilinochchi' UNION ALL SELECT 'Mannar'
    UNION ALL SELECT 'Vavuniya' UNION ALL SELECT 'Mullaitivu' UNION ALL SELECT 'Batticaloa'
    UNION ALL SELECT 'Ampara' UNION ALL SELECT 'Trincomalee' UNION ALL SELECT 'Kurunegala'
    UNION ALL SELECT 'Puttalam' UNION ALL SELECT 'Anuradhapura' UNION ALL SELECT 'Polonnaruwa'
    UNION ALL SELECT 'Badulla' UNION ALL SELECT 'Monaragala' UNION ALL SELECT 'Ratnapura'
    UNION ALL SELECT 'Kegalle'
) AS v
WHERE NOT EXISTS (SELECT 1 FROM city c WHERE c.name = v.name);

-- 6. Preparation states (entity exists but no code references it yet)
INSERT INTO preparation_state (state)
SELECT v.state
FROM (SELECT 'PENDING' AS state UNION ALL SELECT 'PACKING' UNION ALL SELECT 'DELIVERED') AS v
WHERE NOT EXISTS (SELECT 1 FROM preparation_state p WHERE p.state = v.state);

-- Verify
SELECT 'status' AS tbl, COUNT(*) AS total FROM status
UNION ALL SELECT 'category', COUNT(*) FROM category
UNION ALL SELECT 'delivery_types', COUNT(*) FROM delivery_types
UNION ALL SELECT 'discount', COUNT(*) FROM discount
UNION ALL SELECT 'city', COUNT(*) FROM city
UNION ALL SELECT 'preparation_state', COUNT(*) FROM preparation_state;
