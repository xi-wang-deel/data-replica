-- int_sales_crediting_owner_meta.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
) }}

with final as (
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
)

select * from final
