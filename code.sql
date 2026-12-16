-- 1. Выбрать всех студентов старше 18 лет, обучающихся в платных группах.
SELECT s.*
FROM public.students AS s
JOIN public.student_groups AS sg
    ON sg.group_number = s.group_number
WHERE age(CURRENT_DATE, s.birth_date) > INTERVAL '18 years'
  AND LOWER(TRIM(sg.funding_type)) = 'платная'
ORDER BY s.student_id;


-- 2. Выбрать телефонные номера всех студентов бюджетных групп 1 курса.
SELECT s.phone
FROM public.students AS s
JOIN public.student_groups AS sg
    ON sg.group_number = s.group_number
WHERE sg.course = 1
  AND LOWER(TRIM(sg.funding_type)) = 'бюджетная'
ORDER BY s.student_id;


-- 3. Создать таблицу, содержащую данные 1 запроса с указанием номеров телефонов и адресов.
SELECT s.student_id,
       s.last_name,
       s.first_name,
       s.middle_name,
       s.birth_date,
       s.phone,
       s.address,
       s.group_number
INTO public.variant16_students
FROM public.students AS s
JOIN public.student_groups AS sg
    ON sg.group_number = s.group_number
WHERE age(CURRENT_DATE, s.birth_date) > INTERVAL '18 years'
  AND LOWER(TRIM(sg.funding_type)) = 'платная';


-- 4. В созданную таблицу добавить студентов, у которых отсутствует номер телефона.
INSERT INTO public.variant16_students
    (student_id, last_name, first_name, middle_name,
     birth_date, phone, address, group_number)
SELECT s.student_id,
       s.last_name,
       s.first_name,
       s.middle_name,
       s.birth_date,
       s.phone,
       s.address,
       s.group_number
FROM public.students AS s
WHERE (s.phone IS NULL OR TRIM(s.phone) = '')
  AND NOT EXISTS (
      SELECT 1
      FROM public.variant16_students AS v
      WHERE v.student_id = s.student_id
  );


-- 5. В созданной таблице для всех студентов не из Москвы, добавить к адресу
UPDATE public.variant16_students
SET address = CONCAT(TRIM(address), ', Московская область')
WHERE address NOT ILIKE '%Москва%'
  AND address NOT ILIKE '%Московская область%';


-- 6. Удалить из созданной таблицы все записи для студентов, у которых не указан адрес.
DELETE FROM public.variant16_students
WHERE address IS NULL
   OR TRIM(address) = '';


-- 7. Посчитать количество студентов на каждом курсе.
SELECT sg.course,
       COUNT(s.student_id) AS student_count
FROM public.student_groups AS sg
LEFT JOIN public.students AS s
    ON s.group_number = sg.group_number
WHERE sg.course IS NOT NULL
GROUP BY sg.course
ORDER BY sg.course;

