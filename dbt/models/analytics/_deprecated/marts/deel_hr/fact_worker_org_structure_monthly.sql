-- fact_worker_org_structure_monthly.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly'],
    enabled = False
  )
}}

with date_base as (
    select distinct date_trunc(month, date) as month
    from {{ ref('dim_date') }}
    where date between '2023-01-01' and current_date()
),

active_contract_stats as (
    select
        aca.organization_id,
        count(distinct aca.contract_id) as count_total_contracts_active
    from
        {{ ref('int_contract_activity_daily') }} as aca
    group by aca.organization_id
),

active_workers as (
    select
        organization_id as organization_id,
        date_trunc(month, date) as activated_month,
        count(distinct worker_profile_id) as active_count
    from
        {{ ref('int_contract_activity_daily') }}
    where organization_id is not null
    group by organization_id, date_trunc(month, date)
),

relationships as (
    select
        date_base.month,
        active_workers.organization_id,
        active_workers.active_count,
        count(distinct case when hris_rel.name in ('direct manager', 'manager') then hris_rel.child_profile_id end) as count_manager_relationships,
        div0(count(distinct hris_rel.child_profile_id), active_workers.active_count) as relationship_to_worker_ratio
    from date_base
        left join {{ ref('int_deel_hr__hris_relationships') }} as hris_rel
            on date_base.month >= hris_rel.created_at::date
        left join active_workers
            on
                hris_rel.organization_id = active_workers.organization_id
                and date_base.month = active_workers.activated_month
    group by
        date_base.month,
        active_workers.organization_id,
        active_workers.active_count
    qualify row_number() over (partition by active_workers.organization_id, date_base.month order by date_base.month desc) = 1
),

total_relationships as (
    select
        month,
        count(distinct case when relationship_to_worker_ratio >= 0.5 then organization_id end) as count_orgs_with_worker_relations_setup,
        avg(relationship_to_worker_ratio) as avg_pct_workers_with_assigned_worker_relation,
        median(relationship_to_worker_ratio) as median_pct_workers_with_assigned_worker_relation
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
        date_base.month,
        active_workers.active_count as active_workers,
        count(distinct case when contains(employments.hiring_status, 'active') and employments.is_primary then positions.hris_position_id end)
            as count_workers_assigned,
        div0(
            count(distinct case when contains(employments.hiring_status, 'active') and employments.is_primary then positions.hris_position_id end),
            active_workers
        ) as ratio_of_workers_with_structure_assigned
    from date_base
        left join {{ ref('stg_deel_public__hris_positions') }} as positions
            on date_base.month >= positions.created_at::date
        left join {{ ref('stg_deel_public__hris_teams') }} as team
            on positions.hris_team_id = team.hris_team_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as profiles
            on positions.hris_profile_id = profiles.hris_profile_oid
        left join {{ ref('stg_deel_public__hris_employments') }} as employments
            on profiles.hris_profile_id = employments.hris_profile_id
        left join {{ ref('stg_deel_public__hris_org_structures') }} as org_structs
            on team.hris_org_structure_id = org_structs.hris_org_structure_id
        left join active_workers
            on
                org_structs.organization_id = active_workers.organization_id
                and date_base.month = active_workers.activated_month
    group by
        org_structs.organization_id,
        date_base.month,
        active_workers.active_count
),

total_workers_assigned as (
    select
        waos.month,
        count(
            distinct case
                when
                    waos.ratio_of_workers_with_structure_assigned >= 0.5 or relationships.relationship_to_worker_ratio >= 0.5
                    then waos.organization_id
            end
        )
            as count_orgs_with_org_structure_setup
    from workers_assigned_to_org_structure as waos
        left join relationships
            on
                waos.organization_id = relationships.organization_id
                and waos.month = relationships.month
    group by waos.month
),

okr_criteria as (
    select
        profiles.organization_id,
        date_base.month,
        case
            when
                count(distinct org_structs.hris_org_structure_id) > 0
                and count(distinct positions.hris_profile_id) > 0
                and sum(
                    distinct case
                        when relationships.parent_hris_profile_id is not null or relationships.child_hris_profile_id is not null then 1 else 0
                    end
                )
                > 0
                then 1
            else 0
        end as meets_okr_criteria
    from date_base
        left join {{ ref('stg_deel_public__hris_positions') }} as positions
            on date_base.month = positions.created_at::date
        left join {{ ref('stg_deel_public__hris_teams') }} as team
            on positions.hris_team_id = team.hris_team_id
        left join {{ ref('stg_deel_public__hris_org_structures') }} as org_structs
            on team.hris_org_structure_id = org_structs.hris_org_structure_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as profiles
            on positions.hris_profile_id = profiles.hris_profile_oid
        left join {{ ref('stg_deel_public__hris_relationships') }} as relationships
            on
                profiles.hris_profile_id = relationships.parent_hris_profile_id
                or profiles.hris_profile_id = relationships.child_hris_profile_id
    -- where org_structs.organization_id is not null
    group by
        profiles.organization_id,
        date_base.month
),

unique_okr_criteria as (
    select
        month,
        sum(meets_okr_criteria) as count_orgs_with_org_structures
    from okr_criteria
    group by
        month
),

final as (
    select
        total_relationships.month,
        total_relationships.count_orgs_with_worker_relations_setup,
        total_relationships.avg_pct_workers_with_assigned_worker_relation,
        total_relationships.median_pct_workers_with_assigned_worker_relation,
        total_workers_assigned.count_orgs_with_org_structure_setup,
        total_orgs.active_orgs_on_month,
        coalesce(unique_okr_criteria.count_orgs_with_org_structures, 0) as count_orgs_with_org_structures,
        div0(total_relationships.count_orgs_with_worker_relations_setup, total_orgs.active_orgs_on_month) as ratio_orgs_with_worker_relations_setup,
        div0(total_workers_assigned.count_orgs_with_org_structure_setup, total_orgs.active_orgs_on_month) as ratio_orgs_with_org_structure_setup,
        div0(unique_okr_criteria.count_orgs_with_org_structures, total_orgs.active_orgs_on_month) as ratio_orgs_with_org_structures
    from total_relationships
        inner join total_orgs
            on total_relationships.month = total_orgs.month
        inner join total_workers_assigned
            on total_relationships.month = total_workers_assigned.month
        left join unique_okr_criteria
            on total_relationships.month = unique_okr_criteria.month
    where total_relationships.month < date_trunc(month, current_date)
)

select * from final
