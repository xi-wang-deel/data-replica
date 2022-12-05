--stg_legalpad_product__case.sql

{{
  config(
    materialized = 'view',
    schema = 'legalpad_product',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- ids
        id as questionnaire_id,
        sf_id as case_sf_id,
        case_id as case_id,
        form_id as form_id,
        user_id as user_id,
        im_spec_id as im_spec_id,
        attorney_id as attorney_id,
        petitioner_id as petitioner_id,
        parent_case_id as parent_case_id,
        migrated_case_id as migrated_case_id,
        migrated_token as migrated_case_token,

        -- strings
        state as questionnaire_state,
        status as questionnaire_status,
        visa_name as visa_type,

        -- boolean
        is_test as is_test_case,
        is_migrated as is_migrated,
        is_dependent as is_dependent,

        -- dates
        created_at as created_at,
        deleted_at as deleted_at,
        updated_at as updated_at,
        last_updated_at as last_updated_at,
        state_last_updated_at as state_last_updated_at,
        _fivetran_synced
    from {{ source('app2', 'questionnaire_customerform') }}
    where
        _fivetran_deleted = false
    )

select *
from source