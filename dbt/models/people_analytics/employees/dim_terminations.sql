-- dim_terminations.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with termination_reasons_mapping as (
    select *
    from {{ ref ('stg_deel__termination_reasons_mapping') }}
),

last_date_of_work as (
    select
        c.contract_oid,
        s.worker_termination_last_date_of_work as last_date_of_work
    from {{ ref('stg_deel_public__hris_profile_static') }} as s
        inner join {{ ref('stg_deel_public__contract') }} as c
            on s.primary_contract_id = c.contract_id
    where last_date_of_work is not null
),

final as (
    select
        -- Primary Key
        t.termination_id,

        -- ID's
        t.contract_id,
        t.deel_people_id,
        t.termination_executed_by_deel_people_id,

        -- Strings
        t.termination_executed_by_name,
        t.termination_initiated_by,

        case
            when not t.is_termination_executed then null
            else t.termination_impact
        end as termination_impact,
        case
            when not t.is_termination_executed then null
            else t.custom_termination_reason
        end as custom_termination_reason,
        case
            when not t.is_termination_executed then null
            else coalesce(tm.new_reason, t.custom_termination_reason, t.termination_reason)
        end as termination_reason, -- replacing the old termination reasons to the new ones
        case
            when not t.is_termination_executed then null
            when trt.termination_reason is not null then trt.termination_type
            when t.termination_type = 'TERMINATION' then 'Involuntary'
            when t.termination_type = 'RESIGNATION' then 'Voluntary'
        end as termination_type,

        -- Numerics
        t.severance_amount,
        t.deposit_refund_amount,

        -- Booleans
        t.is_eligible_for_rehire,
        t.is_termination_executed,

        -- Dates
        t.termination_created_at,
        t.termination_end_date,
        dw.last_date_of_work

    from {{ source('ddd_people', 'dim_worker_terminations_source') }} as t
        left join termination_reasons_mapping as tm
            on lower(tm.old_reason) = lower(coalesce(t.custom_termination_reason, t.termination_reason))
        left join {{ ref('termination_reasons_types') }} as trt
            on coalesce(tm.new_reason, t.custom_termination_reason, t.termination_reason) = trt.termination_reason
        left join last_date_of_work as dw
            on t.contract_id = dw.contract_oid
    where t.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
)

select *
from final
