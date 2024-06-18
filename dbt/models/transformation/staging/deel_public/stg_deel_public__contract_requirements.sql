-- stg_deel_public__contract_requirements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_requirement_id,
        deel_fillable_template_id,

        -- Strings
        title,
        country,
        legalstatus as legal_status,
        description,
        long_description,
        type,
        template,
        state,
        pages,
        category,

        -- Booleans
        optional as is_optional,
        coalesce(deel_fillable, false) as deel_fillable,
        coalesce(deel_fillable_test_mode_enabled, false) as deel_fillable_test_mode_enabled,
        requiredforpayroll as is_required_for_payroll,
        requiredin30days as is_required_in_30_days,
        is_obsolete,
        exclude_for_global_payroll,

        -- Timestamps
        deletedat as deleted_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'contractrequirements') }}
    where _fivetran_deleted = false and deletedat is null
)

select *
from final
