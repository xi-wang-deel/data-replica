-- int_salesforce_legalpad_case_stage_duration

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'case_history_record_id',
    tags = ['legalpad'],
    enabled = false
  )
}}

with sf_cases as (
    select
        int_salesforce_legalpad_cases.sf_case_id,
        int_salesforce_legalpad_cases.case_type,
        int_salesforce_legalpad_cases.case_status,
        int_salesforce_legalpad_cases.case_create_date
    from
        {{ ref("int_salesforce_legalpad_cases") }}
    where int_salesforce_legalpad_cases.case_create_date >= '2021-07-06' --Date of LP Stage Change in SF
),

sf_case_history as (
    select *
    from {{ ref("stg_salesforce_legalpad__casehistory") }}
    where stg_salesforce_legalpad__casehistory.field = 'Stage__c'
),

join_cases_to_case_history as (
    select
        sf_case_history.case_history_record_id,
        sf_cases.sf_case_id,
        sf_cases.case_type,
        sf_cases.case_status,
        sf_cases.case_create_date,
        sf_case_history.old_value,
        sf_case_history.new_value,
        sf_case_history.created_date,
        date_part(epoch_second, sf_case_history.created_date) as stage_duration_in_epoch
    from
        sf_cases
        left join sf_case_history
            on sf_case_history.sf_case_id = sf_cases.sf_case_id
    order by sf_cases.sf_case_id, sf_case_history.created_date
)

select *
from join_cases_to_case_history
where case_history_record_id is not null
