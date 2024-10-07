-- legalpad_product_cases.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_legalpad',
    unique_key = 'case_id',
    tags = ['legalpad_product'],
    enabled = false
  )
}}

with cases as (
    select
        user_id,
        user_type,
        user_state,
        user_first_name,
        user_last_name,
        user_full_name,
        email,
        date_joined,
        phone_number,
        user_last_updated_at,
        last_log_in,
        questionnaire_id,
        questionnaire_state,
        questionnaire_status,
        case_id,
        form_id,
        visa_type,
        created_at,
        deleted_at,
        im_spec_id,
        case_owner_name,
        updated_at,
        attorney_id,
        is_migrated,
        petitioner_id,
        case_last_updated_at,
        migrated_case_id,
        state_last_updated_at,
        app2_case_url
    from
        {{ ref("int_legalpad_product_users_joined_to_cases") }}
    where
        case_id is not null
)

select *
from cases
