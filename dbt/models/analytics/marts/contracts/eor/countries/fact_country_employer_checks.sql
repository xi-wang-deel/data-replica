-- fact_country_employer_checks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ec.eor_contract_id', 'cewi.item_id', 'cewi.updated_at']) }} as unique_key,
        ec.eor_contract_id,
        cewi.item_id,
        cewi.status as item_status,
        cewi.updated_at as item_updated_at,
        cewi.created_at as item_created_at,
        cec.check_id,
        cec.country,
        cec.are_docs_required,
        cec.description,
        cec.is_active,
        cec.title,
        cec.work_visa_applies,
        cec.stage,
        cec.category,
        cec.other_description

    from
        {{ ref('int_eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__country_employer_work_items') }} as cewi
            on cewi.employee_contract_id = ec.eor_employee_contract_id
        left join {{ ref('stg_deel_public__country_employer_checks') }} as cec
            on cewi.country_employer_check_id = cec.check_id
)

select *
from final
