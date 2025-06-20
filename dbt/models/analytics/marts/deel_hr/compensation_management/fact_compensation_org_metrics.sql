-- fact_compensation_org_metrics

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    unique_key = 'organization_id',
    tags = ['daily']
  )
}}

with compensation_org_users as (

    select
        organization_id,
        organization_name,
        organization_default_currency,
        organization_custom_currency_count,
        is_using_custom_currencies,
        org_created_at,
        count(distinct user_id) as total_users,
        count(is_admin_user) as total_admin_users

    from {{ ref('int_deel_compensation_org_users') }}
    group by all
),

compensation_planning as (

    select
        organization_id,
        count(distinct comp_cycle_id) as total_comp_cycles_created,
        count(case when comp_cycle_ended_at is not null then comp_cycle_id end) as total_comp_cycles_closed

    from {{ ref('int_deel_compensation_planning') }}
    group by all
),

final as (

    select
        compensation_org_users.*,
        coalesce(compensation_planning.total_comp_cycles_created, 0) as total_comp_cycles_created,
        coalesce(compensation_planning.total_comp_cycles_closed, 0) as total_comp_cycles_closed

    from compensation_org_users
        left join compensation_planning on compensation_org_users.organization_id = compensation_planning.organization_id
)

select * from final
