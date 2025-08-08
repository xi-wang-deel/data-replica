-- dim_worker_terminations_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with final as (

    select

        -- Primary Key
        t.termination_id,

        -- ID's
        c.contract_oid as contract_id,
        c.deel_people_id,
        c.organization_uuid as organization_id,
        c.legal_entity_id,
        c.group_id,

        -- Strings
        -- To-Do: Include Worker Name
        t.contract_type,
        c.contract_category,
        t.termination_reason,
        t.custom_termination_reason,
        t.custom_termination_description,
        t.termination_impact,
        t.termination_initiated_by,
        t.termination_description,
        t.contractor_termination_letter_status,
        t.termination_executed_by_deel_people_id,
        t.termination_executed_by_name,
        t.termination_type,

        -- Numerics
        t.number_of_offboarding_reminders_sent,
        t.severance_amount,
        t.deposit_refund_amount,
        t.hris_confirmed_vacation_days_used,
        t.eor_time_off_used_last_year,
        t.eor_time_off_used_current_year,

        -- Booleans
        t.is_termination_executed,
        t.is_eligible_for_rehire,

        -- Dates
        -- If termination_end_date is in the past but termination has not yet been executed, nullify termination_end_date
        t.termination_end_date,
        t.eor_desired_end_date,

        -- Timestamps
        t.termination_created_at,
        t.termination_updated_at

    from {{ ref('ddd_int_terminations') }} as t
        left join {{ ref('ddd_int_worker_contracts') }} as c
            on t.contract_id = c.contract_id
    where c.organization_id is not null
)

select *
from final
