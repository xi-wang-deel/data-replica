-- int_sales_crediting_owner_meta.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
) }}

with
-- Get the current data
current_data as (
    select
        user_date_id,
        user_id as crediting_owner_id,
        manager as crediting_owner_manager,
        name as crediting_owner_name,
        email as crediting_owner_email,
        role as crediting_owner_job_title,
        crediting_role,
        segment,
        sub_segment,
        partition_date
    from {{ ref('int_salesforce_users_daily') }}
    where partition_date >= '2024-10-01' -- only bringing in this data as it will be used in credits from december onwardsa
    qualify row_number() over (partition by partition_date, email order by role, user_id) = 1 -- where there are 2 roles for a user on the same day
),

-- Get the most recent record per email
latest_records as (
    select
        user_date_id,
        crediting_owner_id,
        crediting_owner_manager,
        crediting_owner_name,
        crediting_owner_email,
        crediting_owner_job_title,
        crediting_role,
        segment,
        sub_segment,
        partition_date as latest_partition_date
    from current_data
    qualify row_number() over (partition by crediting_owner_id order by partition_date desc, crediting_owner_email is not null desc) = 1
),

-- Generate date series from latest date to current date
date_series as (
    select dateadd(day, seq4(), '2025-07-01')::date as date_value
    from table(generator(rowcount => 10000))
    where date_value <= current_date
),

-- Get missing dates per email
missing_dates as (
    select
        {{ dbt_utils.generate_surrogate_key(['lr.crediting_owner_id', 'ds.date_value']) }} as user_date_id,
        lr.crediting_owner_id,
        lr.crediting_owner_manager,
        lr.crediting_owner_name,
        lr.crediting_owner_email,
        lr.crediting_owner_job_title,
        lr.crediting_role,
        lr.segment,
        lr.sub_segment,
        ds.date_value as partition_date
    from latest_records as lr
        cross join date_series as ds
    where ds.date_value > lr.latest_partition_date
),

-- Union current data with replicated records
spine as (
    select * from current_data
    union all
    select * from missing_dates
),

final as (
    select *
    from spine
    qualify row_number() over (partition by crediting_owner_email, partition_date order by user_date_id desc) = 1
)

select * from final
