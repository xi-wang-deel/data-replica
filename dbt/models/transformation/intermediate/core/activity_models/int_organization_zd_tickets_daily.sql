-- int_organization_zd_tickets_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with zd_tickets_daily as ( -- import zendesk activity model
    select
        *,
        coalesce(ticket_linked_organization_id::text, 'no_organization_attributed') as organization_id
    from {{ ref('int_zendesk_support_deel__daily_activity') }}
),

ticket_metrics_daily as ( -- group by day and create zendesk KPI
    select
        {{ dbt_utils.generate_surrogate_key(['d_date', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        d_date as date,
        organization_id,
        business_unit,
        primary_product_code,
        count(distinct iff(is_created = true, ticket_id, null)) as zd_tickets_created,
        count(distinct iff(is_first_escalated = true, ticket_id, null)) as zd_tickets_first_escalated,
        count(distinct iff(is_solved = true, ticket_id, null)) as zd_tickets_solved
    from zd_tickets_daily
    group by all
)

select *
from ticket_metrics_daily
