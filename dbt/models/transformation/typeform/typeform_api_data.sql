{{ config(
    materialized = 'incremental',
    schema = "typeform",
    tags = ["typeform"],
    unique_key = "unique_record_id",
    on_schema_change='sync_all_columns'
) }}

select 
    {{ dbt_utils.surrogate_key(['response_id', 'field_id']) }} as unique_record_id,
    response_id,
    field_id as answer_field_id,
    field_type as answer_field_type,
    field_ref as answer_field_ref,
    calculated_score,
    case 
        when endpoint = 'mgUwvsKu' then 'Scale CSAT'
        when endpoint = 'dMKUxHlw' then 'CSM CSAT'
        when endpoint = 'fiTacGjM' then 'OBM CSAT'
        else endpoint
    end as survey_type,
    hidden_email,
    hidden_obm_email,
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