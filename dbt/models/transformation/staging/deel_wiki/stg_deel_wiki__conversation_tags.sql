-- stg_deel_wiki__conversation_tags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['hourly']
  )
}}

with parsed_json as (

    select
        id as conversation_content_id,
        trim(question) as question,
        saved_at as created_at,
        tag,
        try_parse_json(tag::varchar) as tag_json
    from {{ ref('stg_data_science_deel__deel_ai_conversation_tag') }}
    qualify row_number() over (partition by id order by saved_at desc) = 1 /* taking last row as some rows have multiple id's */

),

item_in_interest as (

    select
        parsed_json.conversation_content_id,
        lower(listagg(distinct f.value::string, ', ') within group (order by f.value::string)) as item_in_interest_raw
    from parsed_json,
        lateral flatten(input => parsed_json.tag_json:item_in_interest) as f
    group by 1

),

is_product_interest as (

    select
        parsed_json.conversation_content_id,
        boolor_agg(f.value::string) as is_product_interest_raw  -- true if at least one is true
    from parsed_json,
        lateral flatten(input => parsed_json.tag_json:is_product_interest) as f
    group by 1

),

line_of_business as (

    select
        parsed_json.conversation_content_id,
        lower(listagg(distinct f.value::string, ', ') within group (order by f.value::string)) as line_of_business_raw
    from parsed_json,
        lateral flatten(input => parsed_json.tag_json:line_of_business) as f
    group by 1

),

region as (

    select
        parsed_json.conversation_content_id,
        listagg(distinct f.value::string, ', ') within group (order by f.value::string) as regions_raw
    from parsed_json,
        lateral flatten(input => parsed_json.tag_json:region) as f
    group by 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['parsed_json.conversation_content_id', 'parsed_json.created_at']) }} as pk,
        parsed_json.conversation_content_id,
        parsed_json.question,

        parsed_json.tag_json,
        nullif(region.regions_raw, '') as country_codes,
        nullif(item_in_interest.item_in_interest_raw, '') as items_in_interest,
        is_product_interest.is_product_interest_raw as is_product_interest,
        nullif(line_of_business.line_of_business_raw, '') as business_lines_raw,
        case
            when business_lines_raw in ('employer of record, eor', 'eor, employer of record') then 'eor'
            when business_lines_raw in ('global payroll, gp', 'gp, global payroll') then 'gp'
            when business_lines_raw in ('employer of record, independent contractors', 'independent contractors, employer of record') then 'eor, ic'
            when business_lines_raw in ('employer of record, global payroll', 'global payroll, employer of record') then 'eor, gp'
            when
                contains(business_lines_raw, 'employer of record, eor, independent contractors, ic')
                then replace(business_lines_raw, 'employer of record, eor, independent contractors, ic', 'eor, ic')
            when contains(business_lines_raw, 'employer of record') then replace(business_lines_raw, 'employer of record', 'eor')
            when contains(business_lines_raw, 'global payroll') then replace(business_lines_raw, 'global payroll', 'gp')
            when contains(business_lines_raw, 'independent contractors') then replace(business_lines_raw, 'independent contractors', 'ic')
            else business_lines_raw
        end as business_lines,

        iff(coalesce(business_lines, items_in_interest, country_codes) is not null, true, false) as is_tagged,

        parsed_json.created_at
    from parsed_json
        left join item_in_interest on parsed_json.conversation_content_id = item_in_interest.conversation_content_id
        left join is_product_interest on parsed_json.conversation_content_id = is_product_interest.conversation_content_id
        left join line_of_business on parsed_json.conversation_content_id = line_of_business.conversation_content_id
        left join region on parsed_json.conversation_content_id = region.conversation_content_id

)

select * exclude (tag_json, business_lines_raw)
from final
