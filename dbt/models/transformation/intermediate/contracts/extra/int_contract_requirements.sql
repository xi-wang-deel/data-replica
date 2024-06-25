-- int_contract_requirements.sql

{{ config(
    materialized = 'table',
    schema = 'deel_contracts',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['cr.contract_requirement_id', 'pt.product_type']) }} as unique_key,
        cr.contract_requirement_id,
        cr.deel_fillable_template_id,

        -- Strings
        pt.product_type,
        cr.title,
        cr.country,
        cr.legal_status,
        cr.description,
        cr.long_description,
        cr.template,
        cr.state,
        cr.pages,
        cr.category,

        -- Booleans
        cr.is_optional,
        cr.deel_fillable,
        cr.deel_fillable_test_mode_enabled,
        cr.is_required_for_payroll,
        cr.is_required_in_30_days,
        cr.is_obsolete,
        cr.exclude_for_global_payroll,

        -- Timestamps
        cr.deleted_at,
        cr.created_at,
        cr.updated_at

    from {{ ref('stg_deel_public__contract_requirements') }} as cr
        left join {{ ref('stg_deel_public__contract_requirement_product_types') }} as pt
            on cr.contract_requirement_id = pt.contract_requirement_id
)

select *
from final
