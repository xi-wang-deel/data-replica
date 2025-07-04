-- int_deel_hr_activation_setup.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}


with cross_join as (
    select
        d.date,
        o.organization_id
    from {{ ref('int_date') }} as d
        cross join {{ ref('base_organization') }} as o
    where d.date between '2023-01-01' and current_date()
),

active_contracts_by_snapshot as (
    select
        organization_id,
        date,
        contract_type_group,
        hris_profile_id
    from {{ ref('int_contract_activity_daily') }}
    where is_active_on_date = true
),

orgs_with_gp_hris as (
    select
        organization_id,
        date,
        count(distinct hris_profile_id) as hris_profiles_count
    from active_contracts_by_snapshot
    where
        contract_type_group in ('hris', 'gp')
    group by all
    having count(distinct hris_profile_id) > 0
),

recent_hris_syncs as (
    select
        organization_id,
        sync_created_at::date as sync_date,
        sync_id
    from {{ ref('int_integration_syncs') }}
    where
        integration_category = 'hris'
        and is_synced = true
        and sync_created_at::date >= dateadd('day', -90, '2023-01-01') -- covers earliest reporting date
),

orgs_with_active_hris_integrations as (
    select
        c.date,
        c.organization_id,
        count(distinct r.sync_id) as successful_hris_sync_count
    from cross_join as c
        left join recent_hris_syncs as r
            on
                c.organization_id = r.organization_id
                and r.sync_date between dateadd('day', -90, c.date) and c.date
    group by c.organization_id, c.date

),

workforce_size_updates_cte_1 as (
    select
        organization_id,
        size,
        created_at,
        created_at::date as start_date,
        admin_user_id is not null as is_edited_by_csm
    from {{ ref('stg_deel_public__organization_workforce_size_updates') }}
    qualify row_number() over (partition by organization_id, start_date, is_edited_by_csm order by created_at desc) = 1
),

workforce_size_updates_cte_2 as (
    select
        organization_id,
        size,
        is_edited_by_csm,
        start_date,
        coalesce(
            lead(created_at) over (partition by organization_id, is_edited_by_csm order by created_at) - interval '1 day',
            current_date
        )::date as end_date
    from workforce_size_updates_cte_1
),

orgs_without_size_updates as (
    select
        s.organization_id,
        s.size,
        s.created_at::date as start_date,
        current_date as end_date
    from {{ ref('stg_deel_public__organization_workforce_sizes') }} as s
    where s.size is not null and not exists (
        select 1
        from workforce_size_updates_cte_2 as u
        where u.organization_id = s.organization_id
    )
),

admin_workforce_data as (
    select
        organization_id,
        size as user_workforce_size,
        start_date,
        end_date
    from workforce_size_updates_cte_2
    where not is_edited_by_csm
    union all
    select
        organization_id,
        size as user_workforce_size,
        start_date,
        end_date
    from orgs_without_size_updates
    order by organization_id, start_date
),

int_contract_activity_daily as (
    select
        organization_id,
        date,
        count(distinct hris_profile_id) as active_count
    from active_contracts_by_snapshot
    where contract_type_group not in ('milestone', 'payg', 'commission')
    group by all
),

account_enriched_data as (
    select
        organization_id,
        segment_enriched,
        company_size_segment,
        num_employees_enriched,
        num_employees_enriched_source,
        num_employees_sources_list
    from {{ ref('int_account_enriched') }}
    where
        num_employees_enriched >= 1 and num_employees_enriched < 100000  -- copied from existing salesforce_workforce_data cte for consistency
        and organization_id is not null
),

aggregated_results as (
    select
        cross_join.date as reporting_date,
        cross_join.organization_id::varchar as organization_id,
        account_enriched.company_size_segment,
        account_enriched.segment_enriched as company_segment,
        int_contract_activity_daily.active_count,
        int_contract_activity_daily.date is not null as is_deel_hr_active_on_date,
        max(iff(account_enriched.num_employees_enriched > 0, 1, 0))
            over (partition by cross_join.organization_id) = 1
            as has_workforce_data,
        account_enriched.num_employees_enriched_source as account_enriched_workforce_source,
        admin_workforce_data.user_workforce_size,
        csm_edited_workforce.size as csm_edited_workforce_size,
        account_enriched.num_employees_enriched as total_workforce,
        iff(orgs_with_gp_hris.hris_profiles_count > 0, true, false) as has_gp_or_hris_active_workers,
        iff(integrations.successful_hris_sync_count > 0, true, false) as has_used_hris_integration_l90d

    from cross_join
        left join account_enriched_data as account_enriched
            on
                cross_join.organization_id = account_enriched.organization_id -- date filter to follow once snapshots are live
        left join admin_workforce_data
            on
                cross_join.organization_id = admin_workforce_data.organization_id
                and cross_join.date between admin_workforce_data.start_date and admin_workforce_data.end_date
        left join workforce_size_updates_cte_2 as csm_edited_workforce
            on
                csm_edited_workforce.is_edited_by_csm
                and cross_join.organization_id = csm_edited_workforce.organization_id
                and cross_join.date between csm_edited_workforce.start_date and csm_edited_workforce.end_date
        left join int_contract_activity_daily
            on
                cross_join.organization_id = int_contract_activity_daily.organization_id
                and cross_join.date = int_contract_activity_daily.date
        left join orgs_with_gp_hris
            on
                cross_join.organization_id = orgs_with_gp_hris.organization_id
                and cross_join.date = orgs_with_gp_hris.date
        left join orgs_with_active_hris_integrations as integrations
            on
                cross_join.organization_id = integrations.organization_id
                and cross_join.date = integrations.date

),

first_workforce_data_cte as (
    select
        organization_id,
        min(reporting_date) as first_workforce_data
    from aggregated_results
    where total_workforce is not null
    group by organization_id
),

first_deel_hr_snapshot_cte as (
    select
        organization_id,
        min(date) as first_deel_hr_snapshot
    from int_contract_activity_daily
    where date >= '2023-01-01'
    group by organization_id
),

setup_logic as (

    select
        aggr.reporting_date,
        aggr.organization_id,
        aggr.is_deel_hr_active_on_date,
        aggr.company_size_segment,
        aggr.has_gp_or_hris_active_workers,
        aggr.has_used_hris_integration_l90d,
        aggr.has_workforce_data,
        aggr.user_workforce_size,
        aggr.csm_edited_workforce_size,
        aggr.total_workforce,
        aggr.account_enriched_workforce_source as workforce_source,
        aggr.active_count,
        aggr.active_count / aggr.total_workforce as percentage_workers_on_deel,
        percentage_workers_on_deel >= 0.8 as is_percentage_workers_on_deel_above_threshold,
        iff(
            is_percentage_workers_on_deel_above_threshold and aggr.has_gp_or_hris_active_workers
            and aggr.has_used_hris_integration_l90d = false, true, false
        ) as is_matching_setup_conditions,
        datediff('day', dhr.first_deel_hr_snapshot, aggr.reporting_date) as n_days_from_deel_hr_first_snapshot,
        datediff('day', fwf.first_workforce_data, aggr.reporting_date) as n_days_from_first_workforce_data

    from aggregated_results as aggr
        left join first_workforce_data_cte as fwf
            on aggr.organization_id = fwf.organization_id
        left join first_deel_hr_snapshot_cte as dhr
            on aggr.organization_id = dhr.organization_id
),

setup_immutability as (
    select
        setup_logic.*,
        conditional_true_event(setup_logic.is_matching_setup_conditions)
            over (partition by setup_logic.organization_id order by setup_logic.reporting_date)
        > 0 as has_setup_moment_on_date,
        coalesce(
            setup_logic.total_workforce
            < lag(setup_logic.total_workforce) over (partition by setup_logic.organization_id order by setup_logic.reporting_date),
            false
        ) as has_workforce_decreased,
        coalesce(
            setup_logic.active_count
            > coalesce(lag(setup_logic.active_count) over (partition by setup_logic.organization_id order by setup_logic.reporting_date), 0),
            false
        ) as have_active_workers_increased,
        min(iff(setup_logic.is_matching_setup_conditions, setup_logic.reporting_date, null))
            over (partition by setup_logic.organization_id order by setup_logic.reporting_date)
            as setup_reached_date

    from setup_logic
),

setup_date_source as (
    select
        organization_id,
        workforce_source as workforce_source_on_setup_date,
        case
            when has_workforce_decreased then 'workforce_decreased'
            when have_active_workers_increased then 'worker_increased'
            when n_days_from_deel_hr_first_snapshot = 0 then 'first_deel_hr_snapshot'
            when n_days_from_first_workforce_data = 0 then 'first_workforce_data'
        end as setup_reached_reason
    from setup_immutability
    where reporting_date = setup_reached_date
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['setup_immutability.reporting_date', 'setup_immutability.organization_id']) }} as unique_key,
        setup_immutability.*,
        setup_date_source.setup_reached_reason,
        setup_date_source.workforce_source_on_setup_date

    from setup_immutability
        left join setup_date_source on setup_immutability.organization_id = setup_date_source.organization_id
)

select * from final
