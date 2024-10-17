{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_typeform',
    tags = ['typeform'],
    unique_key = 'unique_record_id',
    on_schema_change='append_new_columns',
    full_refresh = false
) }}

select distinct
    {{ dbt_utils.generate_surrogate_key(['response_id', 'field_id']) }} as unique_record_id,
    response_id,
    field_id as answer_field_id,
    field_type as answer_field_type,
    field_ref as answer_field_ref,
    calculated_score,
    endpoint as survey_type,
    hidden_email,
    hidden_obm_email,
    hidden_pim_email,
    response_type,
    hidden_entity_id,
    hidden_admin_link,
    hidden_org_name,
    hidden_org_age,
    type,
    value,
    submitted_at,
    hidden_adhoc,
    hidden_csm_email,
    hidden_org_id,
    hidden_user_email,
    hidden_user_id,
    landed_at,
    landed_at as updated_at
from {{ source('api','typeform_api_data') }}
