-- fact_mastertax_company_tax.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        -- There are edge cases where legal_entity_id || tax_code has 2+ tax_ids. slack discussion:
            -- https://letsdeel.slack.com/archives/C096QE7TNL8/p1755870041686109?thread_ts=1753780229.569859&cid=C096QE7TNL8
        {{ dbt_utils.generate_surrogate_key(['mct.legal_entity_id', 'mct.tax_code','tax_map.tax_id']) }} as unique_key,
        mct.legal_entity_id,
        tax_map.tax_id,

        -- strings
        mct.legal_entity_name,
        mct.tax_code,
        mct.tax_status,
        mct.ein,
        mct.ein_type,
        mct.file_name,

        -- numerics
        mct.tax_rate,

        -- booleans

        -- dates
        mct.reporting_date,

        -- timestamps
        tax_map.effective_from,
        mct.data_ingested_at

    from {{ ref('stg_api__mastertax_company_tax') }} as mct
        left join {{ ref('stg_deel_payroll_processing_api__tax_vendor_code_mapping') }} as tax_map
            on
                mct.tax_code = tax_map.vendor_tax_code
                and tax_map.effective_to is null
)

select *
from final
