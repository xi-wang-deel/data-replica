-- int_deel_it_organization_penetration_by_month

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with hris_data as (

    select
        id,
        hofy_user_id,
        organization_id,
        employee_latest_start_date,
        employee_end_date,
        was_ever_hofy_user,
        employee_onboarded_to_hofy_at,
        true as was_hris_enabled
    from {{ ref('int_deel_it_hris_employees') }}

),

non_hris_data as (

    select
        organization_id,
        company_headcount_salesforce as salesforce_active_employees,
        company_headcount_linkedin as linkedin_active_employees
    from {{ ref('int_deel_it_accounts') }}
    where idx_org_linked_reverse_seq = 1

),

hofy_user_data as (

    select
        date_trunc('month', date_day) as date_month,
        organization_id,
        sum(count_users) as platform_employees_on_hofy
    from {{ ref('int_deel_it_users_active_by_organization_by_month') }}
    group by date_trunc('month', date_day), organization_id

),

laptop_contract_by_user as (

    select
        user_id,
        organization_id,
        user_first_laptop_contract_date,
        user_last_laptop_contract_end_date
    from {{ ref('int_deel_it_users') }}

),

months as (

    select distinct date_month
    from {{ ref('int_deel_it_calender') }}
    where date_month <= current_date()

),

orgs as (

    select
        organization_id,
        min(date_trunc('month', created_at)) as org_first_active_month
    from {{ ref('int_deel_it_organization_log_events') }}
    where status in ('active', 'trial')
    group by organization_id

),

month_org_spine as (

    select
        months.date_month,
        orgs.organization_id
    from months
        cross join orgs
    where months.date_month >= orgs.org_first_active_month

),

hris_headcounts as (

    select
        month_org_spine.date_month,
        month_org_spine.organization_id,
        coalesce(hris_data.was_hris_enabled, false) as was_hris_enabled,
        count(distinct hris_data.id) as hris_active_employees,
        count(
            distinct case
                when hris_data.employee_onboarded_to_hofy_at <= month_org_spine.date_month
                    then hris_data.id
            end
        ) as hris_employees_on_hofy
    from month_org_spine
        left join hris_data
            on
                month_org_spine.organization_id = hris_data.organization_id
                and month_org_spine.date_month >= hris_data.employee_latest_start_date
                and (
                    hris_data.employee_end_date is null
                    or month_org_spine.date_month <= hris_data.employee_end_date
                )
    group by 1,2,3

),

equipped_headcount as (

    select
        month_org_spine.date_month,
        month_org_spine.organization_id,
        count(distinct laptop_contract_by_user.user_id) as platform_employees_with_laptop
    from month_org_spine
        left join laptop_contract_by_user
            on
                month_org_spine.organization_id
                = laptop_contract_by_user.organization_id
                and month_org_spine.date_month
                >= laptop_contract_by_user.user_first_laptop_contract_date
                and month_org_spine.date_month
                <= laptop_contract_by_user.user_last_laptop_contract_end_date
    group by month_org_spine.date_month, month_org_spine.organization_id

),

org_headcounts as (

    select
        hris_headcounts.date_month,
        hris_headcounts.organization_id,
        hris_headcounts.was_hris_enabled,
        hris_headcounts.hris_active_employees,
        non_hris_data.salesforce_active_employees,
        non_hris_data.linkedin_active_employees,
        hris_headcounts.hris_employees_on_hofy,
        hofy_user_data.platform_employees_on_hofy,
        equipped_headcount.platform_employees_with_laptop,
        case
            when hofy_user_data.platform_employees_on_hofy = 0 then 0
            else equipped_headcount.platform_employees_with_laptop::float / hofy_user_data.platform_employees_on_hofy::float
        end as frac_employees_equipped_with_laptop,
        /*
        To determine active employees
        - If we have a real value for either of HRIS or
        salesforce / linkedin then use that
        - If we have a real employee count from hris or salesforce/linkedin
        AND we see there are more hofy users than that, then use
        hofy user count
        */
        greatest(
            coalesce(hris_headcounts.hris_active_employees, 0),
            coalesce(
                non_hris_data.salesforce_active_employees,
                non_hris_data.linkedin_active_employees,
                0
            ),
            coalesce(hofy_user_data.platform_employees_on_hofy, 0)
        ) as active_employees,
        hofy_user_data.platform_employees_on_hofy as employees_on_hofy
    from hris_headcounts
        left join non_hris_data
            on hris_headcounts.organization_id = non_hris_data.organization_id
        left join hofy_user_data
            on
                hris_headcounts.date_month = hofy_user_data.date_month
                and hris_headcounts.organization_id = hofy_user_data.organization_id
        left join equipped_headcount
            on
                hris_headcounts.date_month = equipped_headcount.date_month
                and hris_headcounts.organization_id = equipped_headcount.organization_id

),

org_penetrations as (

    select
        date_month,
        organization_id,
        was_hris_enabled,
        hris_active_employees,
        salesforce_active_employees,
        linkedin_active_employees,
        active_employees,
        hris_employees_on_hofy,
        platform_employees_on_hofy,
        platform_employees_with_laptop,
        frac_employees_equipped_with_laptop,
        employees_on_hofy,
        case
            when active_employees = hris_active_employees
                then 'hris'
            when active_employees = salesforce_active_employees
                then 'salesforce'
            when active_employees = linkedin_active_employees
                then 'linkedin'
            when active_employees = platform_employees_on_hofy
                then 'hofy_platform'
        end as headcounts_source,
        case
            when active_employees = 0 then 0
            else employees_on_hofy::float / active_employees::float
        end as frac_penetration
    from org_headcounts

),

hofy_quarters as (

    select
        date_day,
        hofy_quarter_start_date
    from {{ ref('int_deel_it_calender') }}

),

latest_org_months as (

    select
        organization_id,
        max(date_month) as latest_org_month
    from org_penetrations
    group by organization_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['org_penetrations.date_month', 'org_penetrations.organization_id']) }} as unique_key,
        org_penetrations.date_month,
        hofy_quarters.hofy_quarter_start_date,
        org_penetrations.organization_id,
        org_penetrations.was_hris_enabled,
        org_penetrations.hris_active_employees,
        org_penetrations.salesforce_active_employees,
        org_penetrations.linkedin_active_employees,
        org_penetrations.hris_employees_on_hofy,
        org_penetrations.platform_employees_on_hofy,
        org_penetrations.platform_employees_with_laptop,
        org_penetrations.frac_employees_equipped_with_laptop,
        org_penetrations.active_employees,
        org_penetrations.employees_on_hofy,
        org_penetrations.headcounts_source,
        org_penetrations.frac_penetration,
        percentile_cont(0.5) within group (order by org_penetrations.frac_penetration) over () as penetration_50th_ptile,
        percentile_cont(0.8) within group (order by org_penetrations.frac_penetration) over () as penetration_80th_ptile,
        coalesce(org_penetrations.date_month = latest_org_months.latest_org_month, false) as is_latest_org_month
    from org_penetrations
        inner join hofy_quarters
            on org_penetrations.date_month = hofy_quarters.date_day
        left join latest_org_months
            on org_penetrations.organization_id = latest_org_months.organization_id

)

select * from final
