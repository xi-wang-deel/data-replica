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
        c.case_snapshot_record_id,
        c.sf_case_id,
        c.created_by_id,
        c.last_modified_by_id,
        c.account_id,
        c.beneficiary_applicant_id,
        c.contact_id,
        c.account_executive,
        c.account_name,
        c.beneficiary_applicant,
        c.snapshot_name,
        c.case_owner,
        c.collaborating_is,
        c.contact_name,
        c.engaged_attorney,
        c.priority,
        c.case_stage,
        c.case_status,
        c.case_subject,
        c.case_substage,
        c.opportunity_name,
        c.case_number,
        c.is_deleted,
        c.is_active_case,
        coalesce(d.monthly_snapshot_number = 1, false) as is_first_day_of_month,
        c.case_closed_timestamp,
        c.case_opened_timestamp,
        c.snapshot_created_date,
        c.last_modified_date,
        c.last_action_date,
        c.projected_ship_date
    from
        {{ ref("stg_salesforce_legalpad__case_snapshot") }} as c
        left join date_order as d
            on d.snapshot_created_date = c.snapshot_created_date
)

select *
from case_history
