-- base_salesforce_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with
    stg_salesforce_user as (
        select
            stg_salesforce_user.user_id as u_id,
            stg_salesforce_user.name as sub_owner_name
        from {{ ref("stg_legalpad_salesforce__user") }}
    ),
    stg_salesforce_submission as (
        select
            stg_salesforce_submission.id,
            stg_salesforce_submission.case_id,
            stg_salesforce_submission.sub_name,
            stg_salesforce_submission.sub_date,
            stg_salesforce_submission.created_date,
            stg_salesforce_submission.sub_type,
            stg_salesforce_submission.sub_result,
            stg_salesforce_submission.sub_result_date,
            stg_salesforce_submission.is_approved,
            stg_salesforce_submission.sub_owner_id
        from {{ ref("stg_legalpad_salesforce__submission") }}
    ),
    join_all_objects as (
        select *
        from stg_salesforce_submission
        left join
            stg_salesforce_user
            on stg_salesforce_user.u_id = stg_salesforce_submission.sub_owner_id
    )
select *
from join_all_objects