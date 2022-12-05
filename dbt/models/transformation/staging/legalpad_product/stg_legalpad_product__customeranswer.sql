--stg_legalpad_product__customeranswer.sql

{{
  config(
    materialized = 'view',
    schema = 'legalpad_product',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        ID as answer_id,
        CASE_ID as case_id,
        FORM_ID as form_id,
        USER_ID as user_id,
        PARENT_ID as parent_id,
        QUESTION_ID as question_id,
        SECTION_ID as section_id,

        -- Strings
        GROUP_NAME as group_name,
        FIELD_NAME as field_name,
        FIELD_TYPE as field_type,
        FIELD_VALUE as field_value,
        ITERATION_KEY as iteration_key,
        FIELD_PLACEHOLDER as field_placeholder,

        -- Boolean
        IS_REQUIRED as is_required,

        -- Dates
        CREATED_AT as created_at,
        DELETED_AT as deleted_at,
        UPDATED_AT as updated_at,
        _fivetran_synced
    from {{ source('app2', 'questionnaire_customeranswer') }}
    where
        _fivetran_deleted = false AND question_id not in ('25', '6', '7')
    -- Excluding these questions and answers per product team request
    )
select
    *
from
    source