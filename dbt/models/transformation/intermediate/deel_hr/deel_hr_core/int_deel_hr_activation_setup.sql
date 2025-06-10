-- int_deel_hr_activation_setup.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}


with date_base as (
    select date
    from {{ ref('int_date') }}
    where date between '2023-01-01' and current_date()
),

organizations as (
    select
        organization_id,
        company_segment,
        company_size_segment
    from
        {{ ref('base_organization') }}
),

cross_join as (
    select
        date_base.date as date,
        organizations.organization_id,
        organizations.company_segment,
        organizations.company_size_segment
    from date_base
        cross join organizations
),

salesforce_workforce_data as (
    select
        try_to_numeric(deel_company_id_c) as organization_id,
        enr_employee_count_c as cognism_workforce_size,
        partition_date::date as start_date,
        coalesce(
            lead(partition_date) over (partition by organization_id order by partition_date) - interval '1 day',
            current_date
        )::date as end_date
    from {{ ref('stg_salesforce_deel__accounts_daily') }}
    where
        enr_employee_count_c > 1 and enr_employee_count_c < 100000
        and deel_company_id_c is not null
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

deel_hr_usage as (
    select
        organization_id,
        snapshot_date,
        active_count
    from {{ ref('stg_deel_hr__usage') }}
),

aggregated_results as (
    select
        cross_join.date as reporting_date,
        cross_join.organization_id::varchar as organization_id,
        cross_join.company_size_segment,
        cross_join.company_segment,
        deel_hr_usage.active_count,
        deel_hr_usage.snapshot_date is not null as is_deel_hr_active_on_date,

        -- checking if the organization has workforce data
        sum(
            iff(
                coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size
                ) is not null, 1, 0
            )
        ) over (partition by cross_join.organization_id)
        > 0 as has_workforce_data,
        cognism.cognism_workforce_size,
        admin_workforce_data.user_workforce_size,
        csm_edited_workforce.size as csm_edited_workforce_size,
        -- adding default values for the total workforce if the organization does not have workforce data
        case
            when cross_join.company_size_segment = '1. Lower SMB: 1-50'
                then coalesce(
                    csm_edited_workforce.size,
                    admin_workforce_data.user_workforce_size,
                    cognism.cognism_workforce_size,
                    10
                )
            when cross_join.company_size_segment = '2. Upper SMB: 51-200'
                then coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size,
                    51
                )
            when cross_join.company_size_segment = '3. MM: 201-2000'
                then coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size,
                    201
                )
            when cross_join.company_size_segment = '4. Ent: 2000+'
                then coalesce(
                    csm_edited_workforce.size,
                    cognism.cognism_workforce_size,
                    admin_workforce_data.user_workforce_size,
                    2000
                )
        end as total_workforce

    from cross_join
        left join salesforce_workforce_data as cognism
            on
                cross_join.organization_id = cognism.organization_id
                and cross_join.date between cognism.start_date and cognism.end_date
        left join admin_workforce_data
            on
                cross_join.organization_id = admin_workforce_data.organization_id
                and cross_join.date between admin_workforce_data.start_date and admin_workforce_data.end_date
        left join workforce_size_updates_cte_2 as csm_edited_workforce
            on
                csm_edited_workforce.is_edited_by_csm
                and cross_join.organization_id = csm_edited_workforce.organization_id
                and cross_join.date between csm_edited_workforce.start_date and csm_edited_workforce.end_date
        left join deel_hr_usage -- deel hr usage
            on
                cross_join.organization_id = deel_hr_usage.organization_id
                and cross_join.date = deel_hr_usage.snapshot_date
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
        min(snapshot_date) as first_deel_hr_snapshot
    from deel_hr_usage
    where snapshot_date >= '2023-01-01'
    group by organization_id
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['aggr.reporting_date', 'aggr.organization_id']) }} as unique_key,
        aggr.reporting_date,
        aggr.organization_id,
        aggr.is_deel_hr_active_on_date,
        aggr.company_size_segment,
        aggr.has_workforce_data,
        aggr.cognism_workforce_size,
        aggr.user_workforce_size,
        aggr.csm_edited_workforce_size,
        aggr.total_workforce,
        case
            when aggr.total_workforce = aggr.csm_edited_workforce_size then 'csm_data'
            when aggr.total_workforce = aggr.user_workforce_size then 'user_data'
            when aggr.total_workforce = aggr.cognism_workforce_size then 'cognism_data'
            else 'no_data'
        end as workforce_source,
        aggr.active_count,
        aggr.active_count / aggr.total_workforce as percentage_workers_on_deel,
        percentage_workers_on_deel >= iff(
            aggr.company_segment = 'SMB',
            0.8,
            1
        ) as is_percentage_workers_on_deel_above_threshold,
        conditional_true_event(
            is_percentage_workers_on_deel_above_threshold
        )
            over (partition by aggr.organization_id order by aggr.reporting_date)
        > 0 as has_setup_moment_on_date,
        coalesce(
            aggr.total_workforce < lag(aggr.total_workforce) over (partition by aggr.organization_id order by aggr.reporting_date),
            false
        ) as has_workforce_decreased,
        coalesce(
            aggr.active_count > coalesce(lag(aggr.active_count) over (partition by aggr.organization_id order by aggr.reporting_date), 0),
            false
        ) as have_active_workers_increased,
        min(iff(is_percentage_workers_on_deel_above_threshold, aggr.reporting_date, null))
            over (partition by aggr.organization_id order by aggr.reporting_date)
            as setup_reached_date,
        datediff('day', dhr.first_deel_hr_snapshot, aggr.reporting_date) as n_days_from_deel_hr_first_snapshot,
        datediff('day', fwf.first_workforce_data, aggr.reporting_date) as n_days_from_first_workforce_data


    from aggregated_results as aggr
        left join first_workforce_data_cte as fwf
            on aggr.organization_id = fwf.organization_id
        left join first_deel_hr_snapshot_cte as dhr
            on aggr.organization_id = dhr.organization_id
),

setup_date_source as (
    select
        organization_id,
        case
            when has_workforce_decreased then 'workforce_decreased'
            when have_active_workers_increased then 'worker_increased'
            when n_days_from_deel_hr_first_snapshot = 0 then 'first_deel_hr_snapshot'
            when n_days_from_first_workforce_data = 0 then 'first_workforce_data'
        end as setup_reached_reason,
        workforce_source as workforce_source_on_setup_date
    from final
    where reporting_date = setup_reached_date
)

select
    final.unique_key,
    final.reporting_date,
    final.organization_id,
    final.is_deel_hr_active_on_date,
    final.company_size_segment,
    final.has_workforce_data,
    final.cognism_workforce_size,
    final.user_workforce_size,
    final.csm_edited_workforce_size,
    final.total_workforce,
    final.workforce_source,
    final.active_count,
    final.percentage_workers_on_deel,
    final.is_percentage_workers_on_deel_above_threshold,
    final.has_workforce_decreased,
    final.have_active_workers_increased,
    final.n_days_from_deel_hr_first_snapshot,
    final.n_days_from_first_workforce_data,
    final.has_setup_moment_on_date,
    setup_date_source.setup_reached_reason,
    setup_date_source.workforce_source_on_setup_date

from final
    left join setup_date_source on final.organization_id = setup_date_source.organization_id
