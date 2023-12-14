-- int_salesforce_users_daily.sql

{{ config(
    schema = 'marketing',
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
        segment_c as segment,
        team_c as team,
        sales_lead_c as sales_lead,
        manager_c as manager,
        role_c as role,
        seniority_level_c as seniority_level,
        products_c as products,
        department,

        -- Booleans
        is_manager_c as is_manager,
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
