-- int_escalations_organization_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with

monthly_escalations as (
    select
        date(date_trunc('month', ijdi.created_at)) as issue_creation_month,
        coalesce(to_varchar(ic.organization_id), to_varchar(ijdi.ea_redlining_organization_id), to_varchar(ijdi.opsf_org_id)) as organization_id,
        count(distinct ijdi.issue_id) as total_escalations,
        count(distinct case when lower(ijdi.status_category) in ('to do', 'in progress') then ijdi.issue_id end) as open_escalations,
        count(distinct case when lower(ijdi.status_category) = 'done' then ijdi.issue_id end) as closed_escalations,
        sum(case when lower(ijdi.status_category) = 'done' then datediff('day', ijdi.sla_starting_timer, ijdi.resolved_at) end)
            as total_days_to_close,
        round(div0(total_days_to_close, closed_escalations), 1) as avg_days_to_close

    from {{ ref('int_jira_deel__issues') }} as ijdi
        left join {{ ref('int_contracts') }} as ic
            on to_varchar(ijdi.contract_oid) = to_varchar(ic.contract_oid)

    where
        1 = 1
        and lower(ijdi.project_key) = 'post'
        and lower(ijdi.form_name) in ('client escalations', 'global client escalations', 'scale client escalations')

    group by all
),

rolling_escalations as (
    select
        *,
        sum(total_escalations) over (
            partition by organization_id
            order by issue_creation_month asc
            rows between 6 preceding and current row
        ) as cumulative_total_escalations_6m_rolling

    from monthly_escalations
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['issue_creation_month', 'organization_id']) }} as unique_key,
        organization_id,

        -- Numeric --
        total_escalations,
        cumulative_total_escalations_6m_rolling,
        open_escalations,
        closed_escalations,
        total_days_to_close,
        avg_days_to_close,

        -- Dates / Timestamps --
        issue_creation_month

    from rolling_escalations
)

select *

from
    final
