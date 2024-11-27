-- dim_worker_terminations_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source'],
    )
}}

with final as (

    select

        -- Primary Key
        t.termination_id,

        -- ID's
        c.contract_oid as contract_id,
        t.termination_reason_id,
        t.termination_impact_id,
        c.deel_people_id,
        c.organization_uuid as organization_id,

        -- Strings
        -- To-Do: Include Worker Name
        t.contract_type,
        c.contract_category,
        t.termination_reason,
        t.termination_impact,
        t.termination_initiated_by,
        t.termination_description,

        -- Booleans
        t.is_termination_executed,

        -- Dates
        -- If termination_end_date is in the past but termination has not yet been executed, nullify termination_end_date
        t.termination_end_date,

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
