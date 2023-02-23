-- legalpad_visa_case_history.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_snapshot_record_id',
    tags = ['legalpad']
  )
}}

with date_order as (
    select distinct
        snapshot_month,
        snapshot_created_date,
        rank() over (partition by snapshot_month order by snapshot_created_date asc) as monthly_snapshot_number
    from {{ ref("stg_salesforce_legalpad__case_snapshot") }}
),

case_history as (
    select
        case_snapshot_record_id,
        sf_case_id,
        created_by_id,
        last_modified_by_id,
        account_id,
        beneficiary_applicant_id,
        contact_id,
        account_executive,
        account_name,
        beneficiary_applicant,
        snapshot_name,
        case_owner,
        collaborating_is,
        contact_name,
        engaged_attorney,
        priority,
        case_stage,
        case_status,
        case_subject,
        case_substage,
        opportunity_name,
        case_number,
        is_deleted,
        is_active_case,
        coalesce(d.monthly_snapshot_number = 1, false) as is_first_day_of_month,
        case_closed_timestamp,
        case_opened_timestamp,
        c.snapshot_created_date,
        last_modified_date,
        last_action_date,
        projected_ship_date
    from
        {{ ref("stg_salesforce_legalpad__case_snapshot") }} as c
        left join date_order as d
            on d.snapshot_created_date = c.snapshot_created_date
)

select *
from case_history
