-- Run once in MySQL Workbench / mysql CLI against the student_marketplace database.
USE student_marketplace;

-- 1) Passwords must be stored as bcrypt hashes (60 chars) and emails must be unique.
ALTER TABLE student MODIFY password VARCHAR(255) NOT NULL;
ALTER TABLE student ADD CONSTRAINT uq_student_email UNIQUE (email);

-- 2) Extra listing details shown in the app (condition, pickup location, description, photo link).
ALTER TABLE product
  ADD COLUMN item_condition VARCHAR(30)  NOT NULL DEFAULT 'Used',
  ADD COLUMN location       VARCHAR(100) NOT NULL DEFAULT 'Campus',
  ADD COLUMN description    TEXT NULL,
  ADD COLUMN image_url      VARCHAR(500) NULL;

-- 3) Checkout details on orders.
ALTER TABLE orders
  ADD COLUMN status        VARCHAR(30)  NOT NULL DEFAULT 'Pending confirmation',
  ADD COLUMN meeting_point VARCHAR(150) NULL,
  ADD COLUMN phone         VARCHAR(30)  NULL,
  ADD COLUMN note          VARCHAR(255) NULL;

-- 4) Old test students have plain-text passwords and can no longer log in.
--    Delete them (and anything that points to them) and register again from the app, e.g.:
-- DELETE FROM order_items; DELETE FROM orders; DELETE FROM product; DELETE FROM student;
