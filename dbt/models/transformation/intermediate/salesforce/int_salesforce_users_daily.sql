-- int_salesforce_users_daily.sql

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'partition_date']) }} as user_date_id,
        id as user_id,
        manager_id,

        -- Strings
        name,
        email,
        title,
        country,
        region_c as region,
        sub_region_c as sub_region,
        region_tier_c as region_tier,
        deel_department_c as deel_department,
        sub_department_c as sub_department,
        coalesce(user_sales_segment_c, segment_c) as segment_detailed,
        case
            when segment_detailed = 'ALL' then 'SMB'
            when segment_detailed in ('SMB', 'MM', 'ENT') then segment_detailed
            else 'no_segment_attributed'
        end as segment,
        -- this case statement comes from Mario's mapping. We will have to re-do this after the salesforce-user-overhaul is finished ~ end Q2 '24.
        case
            when role_c in ('Account Executive (New Business)', 'Account Executive', 'Account Executive (Hybrid)') then 'AE'
            when role_c in ('Account Executive (Client Development)', 'Global Workforce Consultant') then 'GWC'
            when role_c in ('Sales Development Representative (Outbound)', 'Sales Development Representative (Inbound)') then 'SDR'
        end as sales_role,
        case
            when role_c = 'Global Workforce Consultant' then 'Expansion'
            when role_c = 'Account Executive' then 'New Business'
            when (
                role_c in ('Head of Sales', 'Account Executive (Hybrid)', 'Country Leader')
                or role_c like any ('Team Lead, %', 'Manager, %', 'Director, %')
            )
                then 'Both' -- this needed as there are roles that should not be credited at all e.g. Sales Engineer
        end as crediting_role, -- used for sales comp
        team_c as team,
        sales_lead_c as sales_lead,
        manager_c as manager,
        role_c as role,
        seniority_level_c as seniority_level,
        products_c as products,
        department,
        time_zone_sid_key as user_timezone,

        -- Numerics
        datediff('hour', current_timestamp, convert_timezone('UTC', time_zone_sid_key, current_timestamp)) as hours_to_utc,

        -- Booleans
        is_manager_c as is_manager,
        is_active,
        last_value(is_active) over (partition by id order by partition_date) as is_currently_active,

        -- Dates
        partition_date,
        max(partition_date) over () as max_partition_date,


        -- Timestamps
        created_date as user_created_at,
        last_modified_date as user_last_modified_at
    from {{ ref('stg_salesforce_deel__users_daily') }}
)

select * from final
