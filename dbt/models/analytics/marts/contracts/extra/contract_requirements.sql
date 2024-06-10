-- contract_requirements.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_contracts',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        contract_requirement_id,
        deel_fillable_template_id,

        -- Strings
        product_type,
        title,
        country,
        legal_status,
        description,
        long_description,
        template,
        state,
        pages,
        category,

        -- Booleans
        is_optional,
        deel_fillable,
        deel_fillable_test_mode_enabled,
        is_required_for_payroll,
        is_required_in_30_days,
        is_obsolete,
        exclude_for_global_payroll,

        -- Timestamps
        deleted_at,
        created_at,
        updated_at

    from {{ ref('int_contract_requirements') }}
)

select *
from final
