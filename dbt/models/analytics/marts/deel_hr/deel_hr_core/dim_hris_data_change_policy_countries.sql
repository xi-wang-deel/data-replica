-- dim_hris_data_change_policy_countries.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}


with final as (

    select
        data_change_policy_field_country_id,
        data_change_policy_field_id,
        country_code,
        country_status
    from
        {{ ref('int_deel_hr__hris_data_change_policy_countries') }}

)

select *


from final
