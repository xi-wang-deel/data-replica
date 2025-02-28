-- looker_users_by_role_daily.sql

{{ 
    config(
        materialized = 'incremental',
        schema = 'data_internal',
        transient = false,
        unique_key = 'unique_key',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        tags = ['daily'],
        on_schema_change = 'append_new_columns'
    ) 
}}

with looker_users_by_role as (
    select
        current_date as reference_date,
        coalesce(highest_value_role_billing_group, 'undefined') as highest_value_role_billing_group,
        coalesce(highest_value_role_price, 0.00) as highest_value_role_price,
        count(distinct user_id) as total_users,
        sum(coalesce(highest_value_role_price, 0.00)) as total_price
    from {{ ref('int_looker_user_role_price') }}
    where highest_value_role_billing_group is not null
    group by 1, 2, 3
)

select
    {{ dbt_utils.generate_surrogate_key(['reference_date', 'highest_value_role_billing_group', 'highest_value_role_price']) }} as unique_key,
    *
from looker_users_by_role
