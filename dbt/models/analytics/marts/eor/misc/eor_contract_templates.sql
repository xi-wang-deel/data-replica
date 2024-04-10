-- eor_contract_templates.sql

{{ config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- IDs
        template_id,
        organization_id,
        deel_entity_id,

        -- Strings
        template_name,
        template_type,
        status,
        country_code,
        region_name,
        legal_owner_name,
        language,
        organization_name,

        -- Booleans
        is_auto_send_out_enabled,
        is_bilingual

    from {{ ref('int_eor_contract_templates') }}

)

select *
from final
