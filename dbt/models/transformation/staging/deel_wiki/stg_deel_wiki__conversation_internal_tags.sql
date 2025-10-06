-- stg_deel_wiki__conversation_internal_tags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['hourly']
  )
}}

with parsed_json as (

    select
        conversation_id,
        trim(question) as question,

        try_parse_json(tag::varchar) as tag_json,
        tag_json['is_personal_question']::boolean as is_personal_question,
        tag_json['is_sop_related']::boolean as is_sop_related,
        tag_json['sop_required']::string as sop_required,

        saved_at as tag_created_at

    from {{ ref('stg_data_science_deel__deel_ai_conversation_internal_tag') }}
    qualify row_number() over (partition by conversation_id order by saved_at desc) = 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['conversation_id', 'tag_created_at']) }} as unique_key,
        conversation_id,

        question,

        is_personal_question,
        is_sop_related,
        sop_required,

        coalesce(
            is_personal_question is not null,
            is_sop_related is not null,
            sop_required is not null
        ) as is_internal_tagged,

        tag_created_at,
        tag_json

    from parsed_json

)

select *
from final
