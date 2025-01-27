-- eor_contract_templates.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- IDs
        template_id,
        organization_id,
        origin_template_id,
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
        last_update_type,
        last_update_actioner_name,
        last_update_actioner_email,

        -- Booleans
        is_auto_send_out_enabled,
        is_bilingual,

        -- Timestamps
        last_updated_at

    from {{ ref('int_eor_contract_templates') }}

)

select *
from final
