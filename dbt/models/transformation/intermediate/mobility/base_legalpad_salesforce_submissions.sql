-- base_legalpad_salesforce_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'submission_id',
    tags = ['legalpad']
  )
}}

with
stg_legalpad_salesforce__user as (
    select
        stg_legalpad_salesforce__user.user_id,
        stg_legalpad_salesforce__user.name as sub_owner_name
    from {{ ref("stg_legalpad_salesforce__user") }}
),

stg_legalpad_salesforce__submission as (
    select
        stg_legalpad_salesforce__submission.submission_id,
        stg_legalpad_salesforce__submission.case_id,
        stg_legalpad_salesforce__submission.sub_name,
        stg_legalpad_salesforce__submission.sub_date,
        stg_legalpad_salesforce__submission.created_date,
        stg_legalpad_salesforce__submission.sub_type,
        stg_legalpad_salesforce__submission.sub_result,
        stg_legalpad_salesforce__submission.sub_result_date,
        stg_legalpad_salesforce__submission.is_approved,
        stg_legalpad_salesforce__submission.sub_owner_id
    from {{ ref("stg_legalpad_salesforce__submission") }}
),

join_all_objects as (
    select
        -- ids
        stg_legalpad_salesforce__submission.submission_id,
        stg_legalpad_salesforce__submission.case_id,
        stg_legalpad_salesforce__submission.sub_owner_id,

        -- strings
        stg_legalpad_salesforce__submission.sub_name,
        stg_legalpad_salesforce__submission.sub_type,
        stg_legalpad_salesforce__submission.sub_result,
        stg_legalpad_salesforce__user.sub_owner_name,

        -- booleans
        stg_legalpad_salesforce__submission.is_approved,

        -- dates
        stg_legalpad_salesforce__submission.sub_date,
        stg_legalpad_salesforce__submission.created_date,
        stg_legalpad_salesforce__submission.sub_result_date
    from stg_legalpad_salesforce__submission
    left join
        stg_legalpad_salesforce__user
        on
            stg_legalpad_salesforce__user.user_id = stg_legalpad_salesforce__submission.sub_owner_id
)

select *
from join_all_objects
