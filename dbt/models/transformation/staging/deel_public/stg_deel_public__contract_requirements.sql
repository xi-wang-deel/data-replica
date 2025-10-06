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
        null as legal_status,
        description,
        long_description,
        null as type,
        template,
        state,
        null as pages,
        category,

        -- Booleans
        null as is_optional,
        coalesce(deel_fillable, false) as deel_fillable,
        coalesce(deel_fillable_test_mode_enabled, false) as deel_fillable_test_mode_enabled,
        null as is_required_for_payroll,
        null as is_required_in_30_days,
        is_obsolete,
        null as exclude_for_global_payroll,

        -- Timestamps
        deletedat::timestamp_tz as deleted_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'contractrequirements') }}
    where "_meta/op" != 'd' 
      and deletedat is null
)

select *
from final
