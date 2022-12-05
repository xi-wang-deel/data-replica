--stg_legalpad_salesforce__submission.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- ids
        id as submission_id,
        case_c as case_id,
        submission_owner_c as sub_owner_id,

        -- strings
        name as sub_name,
        submission_type_c as sub_type,
        result_c as sub_result,
        rfe_resub_type_c,

        -- numerics
        big_ticket_amount_c,

        -- booleans
        case
            when result_c = 'Approval' then true
            else false
        end as is_approved,
        data_collected_c as is_data_collected,

        -- dates
        submission_date_c as sub_date,
        created_date,
        result_date_c as sub_result_date,
        rfe_due_date_c
    from {{ source('salesforce_legalpad', 'submission_c') }}
    where is_deleted = false
    )

select *
from source