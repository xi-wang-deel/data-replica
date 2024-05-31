-- stg_deel_wiki__conversation_tags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['bi_daily']
  )
}}

with filtered as (

    select *
    from {{ source('dbt_machine_learning', 'deel_ai_conversation_tag') }}
    qualify row_number() over (partition by id order by saved_at desc) = 1 /* taking last row as some rows have multiple id's */

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['id', 'saved_at']) }} as pk,
        id as conversation_content_id,

        trim(question) as question,

        parse_json(tag) as tag_json,
        upper(
            nullif(regexp_replace(
                regexp_replace(
                    regexp_replace(tag_json:region::string, '\\[|\\]', ''), /* remove square brackets */
                    '"', ''
                ), /* remove quotes */
                ',', ', '
            ), /* add a space after each comma */
            '')
        ) as country_codes,
        lower(
            nullif(regexp_replace(
                regexp_replace(
                    regexp_replace(tag_json:item_in_interest::string, '\\[|\\]', ''), /* remove square brackets */
                    '"', ''
                ), /* remove quotes */
                ',', ', '
            ), /* add a space after each comma */
            '')
        ) as items_in_interest,
        lower(nullif(array_to_string(tag_json:line_of_business::array, ', '), '')) as business_lines_raw,
        case
            when business_lines_raw = 'employer of record, eor' then 'eor'
            when business_lines_raw = 'employer of record, independent contractors' then 'eor, ic'
            when business_lines_raw = 'employer of record, global payroll' then 'eor, gp'
            when business_lines_raw = 'global payroll, employer of record' then 'eor, gp'
            when business_lines_raw = 'independent contractors, employer of record' then 'eor, ic'
            when
                contains(business_lines_raw, 'employer of record, eor, independent contractors, ic')
                then replace(business_lines_raw, 'employer of record, eor, independent contractors, ic', 'eor, ic')
            when contains(business_lines_raw, 'employer of record') then replace(business_lines_raw, 'employer of record', 'eor')
            when contains(business_lines_raw, 'global payroll') then replace(business_lines_raw, 'global payroll', 'gp')
            when contains(business_lines_raw, 'independent contractors') then replace(business_lines_raw, 'independent contractors', 'ic')
            else business_lines_raw
        end as business_lines,

        iff(coalesce(business_lines, items_in_interest, country_codes) is not null, true, false) as is_tagged,

        saved_at as created_at
    from filtered

)

select * exclude (tag_json, business_lines_raw)
from final
