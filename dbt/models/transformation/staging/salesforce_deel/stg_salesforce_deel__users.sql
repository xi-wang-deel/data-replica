-- stg_salesforce_deel__users.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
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
        segment_c as segment,
        team_c as team,
        sales_lead_c as sales_lead,
        manager_c as manager,
        role_c as role,
        seniority_level_c as seniority_level,
        products_c as products,
        department,
        time_zone_sid_key as user_timezone,

        --Numerics
        datediff('hour', current_timestamp, convert_timezone('UTC', time_zone_sid_key, current_timestamp)) as hours_to_utc,

        -- Booleans
        is_manager_c as is_manager,
        is_active as is_currently_active,

        -- Timestamps
        created_date as user_created_at,
        last_modified_date as user_last_modified_at
    from {{ source('salesforce', 'user') }}
)

select * from final
