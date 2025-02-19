-- int_deel_ai_chat_support_conversation_tags.sql

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
) }}

{% set new_tags_date = '2025-01-21' %}

with parsed_json as (

    select
        conversation_id,
        question,
        tag,
        tag_json,
        lower(coalesce(reason_for_chat_raw_first_element, reason_for_chat_raw)::string) as reason_for_chat_raw,  -- taking the first element

        case
            when array_size(ask_for_documents) > 0
                then ask_for_documents_first_element
            else ask_for_documents
        end::boolean as has_asked_for_documents,

        case
            when array_size(ask_for_knowledge) > 0
                then ask_for_knowledge_first_element
            else ask_for_knowledge
        end::boolean as has_asked_for_knowledge,

        case
            when array_size(flag_problem) > 0
                then flag_problem_first_element
            else flag_problem
        end::boolean as has_flagged_problem,

        case
            when array_size(perform_action) > 0
                then perform_action_first_element
            else perform_action
        end::boolean as has_wanted_perform_action,

        is_product_interest::boolean as is_product_interest,
        saved_at as tag_created_at
    from {{ ref('stg_data_science_deel__deel_ai_conversation_chat_support_tag') }}

),

item_in_interest as (

    select
        parsed_json.conversation_id,
        lower(listagg(distinct f.value::string, ', ') within group (order by f.value::string)) as item_in_interest_raw
    from parsed_json,
        lateral flatten(input => parsed_json.tag_json:item_in_interest) as f
    where parsed_json.tag_created_at::date >= '{{ new_tags_date }}'
    group by 1

),

line_of_business as (

    select
        parsed_json.conversation_id,
        lower(listagg(distinct f.value::string, ', ') within group (order by f.value::string)) as line_of_business_raw
    from parsed_json,
        lateral flatten(input => parsed_json.tag_json:line_of_business) as f
    where parsed_json.tag_created_at::date >= '{{ new_tags_date }}'
    group by 1

),

region as (

    select
        parsed_json.conversation_id,
        listagg(distinct f.value::string, ', ') within group (order by f.value::string) as regions_raw
    from parsed_json,
        lateral flatten(input => parsed_json.tag_json:region) as f
    where parsed_json.tag_created_at::date >= '{{ new_tags_date }}'
    group by 1

),

final as (

    select
        parsed_json.conversation_id,
        parsed_json.question,

        nullif(line_of_business.line_of_business_raw, '') as business_lines,
        nullif(item_in_interest.item_in_interest_raw, '') as items_in_interest,
        nullif(region.regions_raw, '') as country_codes,
        nullif(parsed_json.reason_for_chat_raw, '') as reason_for_chat,
        parsed_json.is_product_interest,
        parsed_json.has_asked_for_documents,
        parsed_json.has_asked_for_knowledge,
        parsed_json.has_flagged_problem,
        parsed_json.has_wanted_perform_action,
        coalesce(
            business_lines, items_in_interest, country_codes, reason_for_chat,
            parsed_json.is_product_interest,
            parsed_json.has_asked_for_documents,
            parsed_json.has_asked_for_knowledge,
            parsed_json.has_flagged_problem,
            parsed_json.has_wanted_perform_action
        ) is not null as is_chat_support_tagged,

        parsed_json.tag_created_at,
        parsed_json.tag_json

    from parsed_json
        left join item_in_interest on parsed_json.conversation_id = item_in_interest.conversation_id
        left join line_of_business on parsed_json.conversation_id = line_of_business.conversation_id
        left join region on parsed_json.conversation_id = region.conversation_id

)

select *
from final
