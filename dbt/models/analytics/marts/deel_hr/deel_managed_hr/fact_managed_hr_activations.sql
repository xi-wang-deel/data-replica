-- fact_managed_hr_activations.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}

with
final as (
    select
        -- IDs
        unique_key,
        country_activation_id,
        product_activation_id,
        organization_id,
        country_status_changed_by_user_id,

        -- Strings
        country_status,
        product_status,
        country_code,

        -- Timestamps
        country_start_at,
        country_end_at,
        product_start_at,
        product_end_at,
        country_created_at,
        country_updated_at,
        first_organization_managed_hr_revenue_date

    from
        {{ ref('int_managed_hr_activations') }}
)

select *
from final
