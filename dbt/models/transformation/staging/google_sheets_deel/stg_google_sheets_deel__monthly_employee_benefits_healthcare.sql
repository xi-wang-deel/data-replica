-- stg_google_sheets_deel__monthly_employee_benefits_healthcare.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        _row as record_id,
        nullif(oid, '')::string as contract_oid,
        nullif(allianz_only_contract_oid, '')::string as allianz_only_contract_oid,

        -- Strings
        employee_name,
        employee_health_insurance_provider_name as health_insurance_provider_name,
        employee_health_insurance_plan_name as health_insurance_plan_name,
        prefix as country_prefix,
        nullif(country, '#N/A') as country,
        gf_currency,

        -- Numbers
        nullif(number_of_dependents_on_plan, '')::number as number_of_dependents_on_plan,
        nullif(employee_coverage_cost, '#N/A')::float as employee_coverage_cost_usd,
        nullif(adult_dependent_coverage_cost, '#N/A')::float as adult_dependent_coverage_cost_usd,
        nullif(child_dependent_coverage_cost, '#N/A')::float as child_dependent_coverage_cost_usd,
        nullif(allianz_total_cost_usd, '#N/A')::float as allianz_total_cost_usd,
        nullif(allianz_only_total, '')::float as allianz_only_total,
        nullif(gf_fx_rate_to_usd, '')::float as gf_fx_rate_to_usd,
        -- Booleans

        -- Dates
        try_to_date(year || '-' || month || '-01') as reported_month,
        try_to_date(allianz_only_year || '-' || allianz_only_month || '-01') as allianz_only_reported_month,
        try_to_date(gf_month) as gf_fx_date,

        -- Timestamps
        inserted_at::timestamp_tz as fivetran_synced_at

    from {{ source('google_sheets_inhouse_ingestion', 'employee_benefits_healthcare') }}
)

select *
from final
