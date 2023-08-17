-- dim_team.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly']
) }}

with final as (
    select
        team_id,
        company_id,
        organization_id,
        owner_id,
        name,
        company,
        team_countries_array,
        country,
        pic_url,
        deel_fee_percent,
        invoicereviewdays,
        is_auto_pay_enabled,
        is_deel_shield,
        is_hris_approve_enabled,
        amount_flat,
        amount_free,
        amount_per_contract,
        amount_per_equipment,
        created_at,
        updated_at
    from
        {{ ref('base_team') }}
)

select *
from final
