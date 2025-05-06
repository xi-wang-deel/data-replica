-- int_winn_ai_conversation_crm_objects.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with final as (
    select
        w.conversation_id,
        salesforce.value:id::string as crm_object_id,
        salesforce.value:type::string as crm_object_type
    from {{ ref('stg_winn_ai__conversations') }} as w,
        lateral flatten(input => parse_json(w.crm_updated_objects)) as salesforce
)

select
    {{ dbt_utils.generate_surrogate_key(['conversation_id', 'crm_object_id']) }} as unique_key,
    *
from final
