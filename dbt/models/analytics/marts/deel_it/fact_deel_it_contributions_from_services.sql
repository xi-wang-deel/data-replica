-- fact_deel_it_contributions_from_services.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        invoice_entry_id,
        organization_id,

        -- strings
        invoice_entry_type,
        organization_name,

        -- numerics
        cogs_cm1_usd,
        cogs_usd_mdm,
        cogs_usd_non_hofy_device_charge,
        cogs_usd_saas,
        tcv_usd,
        tcv_usd_mdm,
        tcv_usd_non_hofy_device_charge,
        tcv_usd_saas,

        -- booleans

        -- dates
        invoice_time,
        reporting_date

    from {{ ref('stg_hofy_s3__contributions_from_services') }}

)

select * from final
