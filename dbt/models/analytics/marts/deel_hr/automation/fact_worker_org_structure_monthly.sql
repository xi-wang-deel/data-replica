-- fact_worker_org_structure_monthly.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date between '2023-01-01' and current_date()
),

active_contract_stats as (
    select
        aca.organization_id,
        count(distinct aca.contract_id) as count_total_contracts_active
    from
        {{ ref('int_all_contracts_activity') }} as aca
    group by aca.organization_id
),

relationships as (
    select
        date_trunc(month, date_base.date) as month,
        dhru.organization_id,
        dhru.active_count,
        count(distinct case when hris_rel.name in ('direct manager', 'manager') then hris_rel.child_profile_id end) as count_manager_relationships,
        div0(count(distinct hris_rel.child_profile_id), dhru.active_count) as relationship_to_worker_ratio
    from date_base
        left join {{ ref('int_deel_hr__hris_relationships') }} as hris_rel
            on date_base.date >= hris_rel.created_at::date
        left join {{ ref("deel_hr_usage") }} as dhru
            on
                hris_rel.organization_id = dhru.organization_id
                and date_base.date = dhru.snapshot_date
    group by
        date_base.date,
        dhru.organization_id,
        dhru.active_count
    qualify row_number() over (partition by dhru.organization_id, date_trunc(month, date_base.date) order by date_base.date desc) = 1
),

total_relationships as (
    select
        month,
        count(distinct case when relationship_to_worker_ratio >= 0.5 then organization_id end) as orgs_with_50pct_assigned_managers,
        avg(relationship_to_worker_ratio) as average_pct_workers_with_assigned_managers,
        median(relationship_to_worker_ratio) as median_pct_workers_with_assigned_managers
    from relationships
    group by month
),

total_orgs as (
    select
        date_trunc('month', deel_hr_daily.reporting_date) as month,
        count(distinct case when deel_hr_daily.is_deel_hr_feature_active_on_date then deel_hr_daily.organization_id end) as active_orgs_on_month
    from {{ ref('int_organization_deelhr_daily') }} as deel_hr_daily
        left join {{ ref('base_organization') }} as organizations
            on deel_hr_daily.organization_id = to_char(organizations.organization_id)
        left join active_contract_stats
            on organizations.organization_id = active_contract_stats.organization_id
    where
        active_contract_stats.count_total_contracts_active > 0
        and date_trunc(month, deel_hr_daily.reporting_date) >= '2023-01-01'
    group by month
),

workers_assigned_to_org_structure as (
    select
        org_structs.organization_id,
        date_trunc(month, date_base.date) as month,
        dhru.active_count as active_workers,
        count(distinct positions.hris_profile_id) as count_workers_asssigned,
        div0(count_workers_asssigned, active_workers) as ratio_of_workers_with_structure_assigned
    from date_base
        left join {{ ref('stg_deel_public__hris_positions') }} as positions
            on date_base.date >= positions.created_at::date
        left join {{ ref('stg_deel_public__hris_teams') }} as team
            on positions.hris_team_id = team.hris_team_id
        left join {{ ref('stg_deel_public__hris_org_structures') }} as org_structs
            on team.hris_org_structure_id = org_structs.hris_org_structure_id
        left join {{ ref('deel_hr_usage') }} as dhru
            on
                org_structs.organization_id = dhru.organization_id
                and dhru.snapshot_date = date_trunc(month, date_base.date)
    where date_base.is_month_last_day_or_now = 1
    group by
        org_structs.organization_id,
        date_base.date,
        dhru.active_count
),

total_workers_assigned as (
    select
        month,
        count(distinct case when ratio_of_workers_with_structure_assigned >= 0.5 then organization_id end)
            as count_orgs_with_50pct_workers_assigned_structure
    from workers_assigned_to_org_structure
    group by month
),

final as (
    select distinct
        total_relationships.month,
        total_relationships.orgs_with_50pct_assigned_managers,
        total_relationships.average_pct_workers_with_assigned_managers,
        total_relationships.median_pct_workers_with_assigned_managers,
        total_workers_assigned.count_orgs_with_50pct_workers_assigned_structure,
        total_orgs.active_orgs_on_month,
        div0(total_relationships.orgs_with_50pct_assigned_managers, total_orgs.active_orgs_on_month) as ratio
    from total_relationships
        inner join total_orgs
            on total_relationships.month = total_orgs.month
        inner join total_workers_assigned
            on total_relationships.month = total_workers_assigned.month
    where total_relationships.month < date_trunc(month, current_date)
)

select * from final
