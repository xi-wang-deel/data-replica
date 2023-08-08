-- int_salesforce_users_daily.sql

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    unique_key = 'user_date_id',
    tags = ['salesforce']
) }}

with users as (
    select *
    from {{ ref('stg_salesforce_deel__users_daily') }}

    {% if is_incremental() %}
    where partition_date > (select max(partition_date) from {{ this }})
    {% endif %}
),

final as (
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['id', 'partition_date']) }} as user_date_id,
        id as user_id,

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

        -- Dates
        partition_date,

        -- Timestamps
        created_date as user_created_at,
        last_modified_date as user_last_modified_at
    from users
)

select * from final
