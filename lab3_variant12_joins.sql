-- Лабораторная работа 3. Вариант 12
-- Преподаватели (teachers) и их нагрузка (workload)

-- ============================================================
-- 1. Снять ссылочную целостность (убрать внешний ключ workload -> teachers)
--    После этого сделайте скрин ERD (ERD For Database) — связи быть не должно.
-- ============================================================
ALTER TABLE workload
    DROP CONSTRAINT IF EXISTS workload_teacher_id_fkey;

-- ============================================================
-- 2. Нарушить ссылочную целостность
-- ============================================================
-- Нагрузка для преподавателя, которого нет в базе (teacher_id = 999)
INSERT INTO workload (teacher_id, discipline_id, hour_cost, hourly_pay)
VALUES (999, 108, 500.00, FALSE);

-- Преподаватель, для которого не определена нагрузка
INSERT INTO teachers (last_name, first_name, middle_name, education, experience, department_number, phone)
VALUES ('Безнагрузкин', 'Иван', 'Петрович', 'высшее', 5, 1, '+74995550000');

-- ============================================================
-- 3. LEFT JOIN: все преподаватели и их нагрузка
--    Если для преподавателя не определена нагрузка — поля нагрузки пустые (NULL)
--    Скрин результата -> "Скрин результатов запроса с left join"
-- ============================================================
SELECT t.teacher_id,
       t.last_name,
       t.first_name,
       t.middle_name,
       t.education,
       t.experience,
       t.department_number,
       t.phone,
       w.teacher_id    AS w_teacher_id,
       w.discipline_id,
       w.hour_cost,
       w.hourly_pay
FROM teachers t
LEFT JOIN workload w ON w.teacher_id = t.teacher_id
ORDER BY t.teacher_id;

-- ============================================================
-- 4. RIGHT JOIN: вся нагрузка и её преподаватели
--    Если нагрузка определена для несуществующего преподавателя —
--    поля преподавателя пустые (NULL)
--    Скрин результата -> "Скрин результатов запроса с right join"
-- ============================================================
SELECT t.teacher_id,
       t.last_name,
       t.first_name,
       t.middle_name,
       t.education,
       t.experience,
       t.department_number,
       t.phone,
       w.teacher_id    AS w_teacher_id,
       w.discipline_id,
       w.hour_cost,
       w.hourly_pay
FROM teachers t
RIGHT JOIN workload w ON w.teacher_id = t.teacher_id
ORDER BY w.teacher_id;

-- ============================================================
-- 5. Запрос, выявляющий нарушение ссылочной целостности
--    (нагрузка, у которой нет преподавателя)
-- ============================================================
SELECT w.*
FROM teachers t
RIGHT JOIN workload w ON w.teacher_id = t.teacher_id
WHERE t.teacher_id IS NULL;

-- ============================================================
-- 6. Восстановить ссылочную целостность
-- ============================================================
DELETE FROM workload
WHERE teacher_id NOT IN (SELECT teacher_id FROM teachers);

ALTER TABLE workload
    ADD CONSTRAINT workload_teacher_id_fkey
    FOREIGN KEY (teacher_id) REFERENCES teachers (teacher_id)
    ON UPDATE CASCADE ON DELETE CASCADE;
