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
        -- IDs
        ID as questionnaire_id,
        SF_ID as case_sf_id,
        CASE_ID as case_id,
        FORM_ID as form_id,
        USER_ID as user_id,
        IM_SPEC_ID as im_spec_id,
        ATTORNEY_ID as attorney_id,
        PETITIONER_ID as petitioner_id,
        PARENT_CASE_ID as parent_case_id,
        MIGRATED_CASE_ID as migrated_case_id,
        migrated_token as migrated_case_token,

        -- Strings
        STATE as questionnaire_state,
        STATUS as questionnaire_status,
        VISA_NAME as visa_type,

        -- Boolean
        IS_TEST as is_test_case,
        IS_MIGRATED as is_migrated,
        IS_DEPENDENT as is_dependent,

        -- Dates
        CREATED_AT as created_at,
        DELETED_AT as deleted_at,
        UPDATED_AT as updated_at,
        LAST_UPDATED_AT as last_updated_at,
        STATE_LAST_UPDATED_AT as state_last_updated_at,
        _fivetran_synced
    from {{ source('app2', 'questionnaire_customerform') }}
    where
        _fivetran_deleted = false
    )
select
    *
from
    source