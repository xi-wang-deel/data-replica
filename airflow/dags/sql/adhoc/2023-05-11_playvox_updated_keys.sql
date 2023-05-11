alter table TRANSFORMATION.DBT_PLAYVOX.PLAYVOX_EVALUATIONS 
    add column distinct_key_column varchar;

alter table TRANSFORMATION.DBT_PLAYVOX.playvox_scorecards 
    add column distinct_key_column varchar;

alter table TRANSFORMATION.DBT_PLAYVOX.playvox_teams 
    add column distinct_key_column varchar;

alter table TRANSFORMATION.DBT_PLAYVOX.playvox_users 
    add column distinct_key_column varchar;

alter table TRANSFORMATION.DBT_PLAYVOX.playvox_workloads 
    add column distinct_key_column varchar;

update TRANSFORMATION.DBT_PLAYVOX.playvox_assignment_interactions 
set interaction_key = md5(cast(coalesce(cast(workload_assignment_id as 
    varchar
), '') || '-' || coalesce(cast(interaction_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;

update TRANSFORMATION.DBT_PLAYVOX.playvox_assignment_skipped 
set interaction_key = md5(cast(coalesce(cast(workload_assignment_id as 
    varchar
), '') || '-' || coalesce(cast(interaction_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;


update TRANSFORMATION.DBT_PLAYVOX.playvox_assignments 
set workload_key = md5(cast(coalesce(cast(workload_assignment_id as 
    varchar
), '') || '-' || coalesce(cast(user_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;

update TRANSFORMATION.DBT_PLAYVOX.playvox_custom_fields 
set custom_field_key = md5(cast(coalesce(cast(custom_field_id as 
    varchar
), '') || '-' || coalesce(cast(evaluation_id as 
    varchar
), '') || '-' || coalesce(cast(scorecard_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;

update TRANSFORMATION.DBT_PLAYVOX.playvox_evaluation_sections 
set section_key = md5(cast(coalesce(cast(evaluation_id as 
    varchar
), '') || '-' || coalesce(cast(section_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;

update TRANSFORMATION.DBT_PLAYVOX.playvox_evaluations 
set distinct_key_column = md5(cast(coalesce(cast(evaluation_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;


update TRANSFORMATION.DBT_PLAYVOX.playvox_evaluations_answers 
set answer_key = md5(cast(coalesce(cast(answer_id as 
    varchar
), '') || '-' || coalesce(cast(evaluation_id as 
    varchar
), '') || '-' || coalesce(cast(section_id as 
    varchar
), '') || '-' || coalesce(cast(question_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;


update TRANSFORMATION.DBT_PLAYVOX.playvox_scorecards 
set distinct_key_column = md5(cast(coalesce(cast(scorecard_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;


update TRANSFORMATION.DBT_PLAYVOX.playvox_scorecards_answers 
set scorecard_answer_key = md5(cast(coalesce(cast(scorecard_id as 
    varchar
), '') || '-' || coalesce(cast(answer_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
)) 
;


update TRANSFORMATION.DBT_PLAYVOX.playvox_scorecards_questions 
set scorecard_question_key = md5(cast(coalesce(cast(scorecard_id as 
    varchar
), '') || '-' || coalesce(cast(question_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;


update TRANSFORMATION.DBT_PLAYVOX.playvox_scorecards_sections 
set scorecard_section_key = md5(cast(coalesce(cast(section_id as 
    varchar
), '') || '-' || coalesce(cast(scorecard_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;


update TRANSFORMATION.DBT_PLAYVOX.playvox_teams 
set distinct_key_column = md5(cast(coalesce(cast(team_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;

update TRANSFORMATION.DBT_PLAYVOX.playvox_users
set distinct_key_column = md5(cast(coalesce(cast(user_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;

update TRANSFORMATION.DBT_PLAYVOX.playvox_workloads 
set distinct_key_column = md5(cast(coalesce(cast(workload_id as 
    varchar
), '') || '-' || coalesce(cast(platform as 
    varchar
), '') as 
    varchar
))
;