{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    {{ dbt_utils.surrogate_key(['ec.eor_contract_id', 'cewi.item_id', 'cewi.updated_at']) }} as unique_key,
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
    {{ ref('base_eor_contracts') }} ec
    left join {{ active_snapshot('country_employer_work_items_snapshot') }} cewi
        on cewi.employee_contract_id = ec.employee_contract_id
    left join {{ active_snapshot('country_employer_checks_snapshot') }} cec
        on cewi.country_employer_check_id = cec.check_id
