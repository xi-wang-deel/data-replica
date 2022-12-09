-- int_salesforce_time_tracking_joined_to_salesforce_cases.sql

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'time_entry_id',
    tags = ['legalpad']
  )
}}

with cases as (
    select
        base_salesforce_legalpad_cases.sf_case_id,
        base_salesforce_legalpad_cases.case_create_date,
        base_salesforce_legalpad_cases.case_type,
        base_salesforce_legalpad_cases.case_status,
        base_salesforce_legalpad_cases.case_stage as current_case_stage
    from
        {{ ref("base_salesforce_legalpad_cases") }}
),

sf_time_tracking as (
    select
        base_salesforce_legalpad_time_tracking.time_entry_id,
        base_salesforce_legalpad_time_tracking.ttt_name,
        base_salesforce_legalpad_time_tracking.ttt_date,
        base_salesforce_legalpad_time_tracking.hours,
        base_salesforce_legalpad_time_tracking.ttt_details,
        base_salesforce_legalpad_time_tracking.case_stage,
        base_salesforce_legalpad_time_tracking.case_id,
        base_salesforce_legalpad_time_tracking.ttt_owner_name,
        base_salesforce_legalpad_time_tracking.ttt_type_clean
    from
        {{ ref("base_salesforce_legalpad_time_tracking") }}
),

join_time_tracking_to_cases as (
    select
        cases.sf_case_id,
        cases.case_create_date,
        cases.case_type,
        cases.case_status,
        cases.current_case_stage,
        sf_time_tracking.time_entry_id,
        sf_time_tracking.ttt_name,
        sf_time_tracking.ttt_date,
        sf_time_tracking.hours,
        sf_time_tracking.ttt_details,
        sf_time_tracking.case_stage,
        sf_time_tracking.case_id,
        sf_time_tracking.ttt_owner_name,
        sf_time_tracking.ttt_type_clean
    from
        sf_time_tracking
        left join cases
            on cases.sf_case_id = sf_time_tracking.case_id
)

select *
from join_time_tracking_to_cases
