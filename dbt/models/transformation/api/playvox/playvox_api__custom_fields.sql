{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'custom_field_key',
    on_schema_change = 'append_new_columns'
) }}

select distinct
    coalesce(nullif(e._id, ''), nullif(s._id, '')) as custom_field_id,
    e.evaluation_id,
    coalesce(e.section_id, s.section_id) as section_id,
    nullif(s.scorecard_id, '') as scorecard_id,
    nullif(e.value, '') as value,
    nullif(s.type, '') as type,
    nullif(s.options, '') as options,
    nullif(s.required, '')::boolean as is_required,
    nullif(s.label, '') as label,
    current_timestamp as db_updated_at,
    e.platform_type as platform,
    {{ dbt_utils.generate_surrogate_key(['custom_field_id', 'evaluation_id', 'scorecard_id', 'platform']) }} as custom_field_key
from
    {{ source('api', 'playvox_evaluations_sections_custom_fields') }} as e
    full outer join {{ source('api', 'playvox_scorecards_sections_custom_fields') }} as s
        on
            nullif(e._id, '') = nullif(s._id, '')
            and nullif(e.platform_type, '') = nullif(s.platform_type, '')
