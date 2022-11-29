--stg_app2_questionnaire_customeranswer.sql

{{ config(materialized='view') }}

with source as (
    select * from {{ source('app2', 'questionnaire_customeranswer') }}
    where
        question_id not in ('25', '6', '7')
    )
select
    *
from
    source