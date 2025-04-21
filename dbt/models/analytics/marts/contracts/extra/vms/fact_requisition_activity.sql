-- fact_requisition_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

-- Creating Date Spine
with date_base as (
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where
        date between '2024-01-01' and current_date()
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['r.requisition_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        -- IDs
        r.requisition_id,
        r.public_id,
        r.organization_id,
        r.approval_policy_id,
        r.created_by_id,
        r.updated_by_id,

        -- Strings
        r.title,
        r.contract_length_type,
        r.employment_type,
        r.currency,
        r.rate_scale,
        r.work_mode,
        r.job_description,
        r.contract_type,
        r.close_reason,
        r.close_note,
        r.locations,

        -- Numerics
        r.quantity,
        r.yoe_min,
        r.hours_per_month,
        r.rate_max,
        r.rate_min,
        count(distinct c.candidate_id) as count_of_candidates_on_date,
        count(
            distinct case
                when d.date between date(c.contract_activated_at) and coalesce(date(c.contract_deactivated_at), current_date()) then c.candidate_id
            end
        ) as count_of_candidates_w_active_contracts_on_date,

        -- Timestamps
        r.start_date,
        r.end_date,
        r.created_at

    from date_base as d
        inner join {{ ref('int_requisitions') }} as r
            on d.date between date(r.activated_at) and coalesce(date(r.deactivated_at), current_date())
        left join {{ ref('stg_deel_vms__vendor_requisitions') }} as vr
            on r.requisition_id = vr.requisition_id
        left join {{ ref('int_candidates') }} as c
            on
                d.date between date(c.created_at) and coalesce(date(c.rejected_at), current_date())
                and vr.vendor_requisition_id = c.vendor_requisition_id
    group by all
)

select *
from final
