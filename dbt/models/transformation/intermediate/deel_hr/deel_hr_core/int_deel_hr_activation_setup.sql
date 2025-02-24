-- int_deel_hr_activation_setup.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with date_base as ( -- import date values for date spine
    select date
    from {{ ref('int_date') }}
    where date between '2023-01-01' and current_date()
),

organizations as ( -- import organization ids
    select
        organization_id,
        company_segment,
        company_size_segment
    from
        {{ ref('base_organization') }}
),

cross_join as ( -- cross join date_spine with organization ids
    select
        date_base.date as date,
        organizations.organization_id,
        organizations.company_segment,
        organizations.company_size_segment
    from date_base
        cross join organizations
),

salesforce_workforce_data as ( -- import cognizent workforce data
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
)

select

    {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
    reporting_date,
    organization_id,
    is_deel_hr_active_on_date,
    company_size_segment,
    has_workforce_data,
    cognism_workforce_size,
    user_workforce_size,
    csm_edited_workforce_size,
    total_workforce,
    active_count,
    conditional_true_event(
        active_count >= iff(
            company_segment = 'SMB',
            total_workforce * 0.8,
            total_workforce
        )
    ) over (partition by organization_id order by reporting_date) > 0 as has_setup_moment_on_date

from aggregated_results
