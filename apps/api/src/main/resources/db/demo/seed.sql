-- Explicit demo profile only: no real users, credentials or private financial data.
INSERT INTO topics(id,code,bee_type,title,description,sort_order)
VALUES ('00000000-0000-0000-0000-000000000101','demo-saving','saving','Saving basics','Public demo content',1)
ON CONFLICT (id) DO NOTHING;
INSERT INTO lessons(id,topic_id,code,title,content_type,status,difficulty,content_body,sort_order)
VALUES ('00000000-0000-0000-0000-000000000102','00000000-0000-0000-0000-000000000101','demo-saving-first-step','Your first saving goal','exercise','published',1,'Write a small, realistic saving goal. Do not enter bank details or real account balances.',1)
ON CONFLICT (id) DO NOTHING;
INSERT INTO quizzes(id,lesson_id,code,title,quiz_type,status)
VALUES ('00000000-0000-0000-0000-000000000103','00000000-0000-0000-0000-000000000102','demo-saving-quiz','Saving basics check','lesson','published')
ON CONFLICT (id) DO NOTHING;
INSERT INTO questions(id,quiz_id,topic_id,prompt,options,correct_option_id,explanation,sort_order)
VALUES ('00000000-0000-0000-0000-000000000104','00000000-0000-0000-0000-000000000103','00000000-0000-0000-0000-000000000101','Which goal is easier to plan for?','[{"id":"A","text":"Save a small fixed amount each week"},{"id":"B","text":"Save an undefined amount someday"}]'::jsonb,'A','A concrete, realistic goal is easier to follow.',1)
ON CONFLICT (id) DO NOTHING;
