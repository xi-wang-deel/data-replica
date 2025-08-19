-- stg_linkedin_scraper_accounts_properties.sql

{{ config(
   materialized = 'table',
   schema = 'api',
   tags = ['hourly']
) }}

with final as (
    select
        id as profile_property_id,
        profile_id,
        name as linkedin_page_name,
        parse_json(value) as json_data,
        --clean json column when the output is not a list
        case
            when
                linkedin_page_name in ('about', 'isHiring', 'totalHeadcount')
                then trim(regexp_replace(regexp_replace(json_data, '\\\\n', ' '), '\\s+', ' '))
        end as full_text,

        --get the datapoints from the text field
        case
            when linkedin_page_name = 'about' then replace(regexp_substr(full_text, '(\\d{1,3},*\\d*) associated members', 1, 1, 'i', 1), ',', '')
        end as associated_members,
        case when linkedin_page_name = 'about' then regexp_substr(full_text, 'Company size? (.+?) employees', 1, 1, 'i', 1) end as employee_count,
        case when linkedin_page_name = 'about' then regexp_substr(full_text, 'Headquarters[:]? (.+?) Founded', 1, 1, 'i', 1) end as headquarters,
        case when linkedin_page_name = 'about' then regexp_substr(regexp_substr(full_text, 'Website? (.+?) Industry', 1, 1, 'i', 1), '^[^ ]+') end
            as website,
        case when linkedin_page_name = 'about' then regexp_substr(full_text, 'Industry? (.+?) Company size', 1, 1, 'e', 1) end as industry,
        case when linkedin_page_name = 'about' then regexp_substr(full_text, '(\\d{1,3},*\\d*) Specialties', 1, 1, 'i', 1) end as year_founded,
        case when linkedin_page_name = 'isHiring' then regexp_substr(full_text, '\\b(\\d+)\\s+job opening', 1, 1, 'i', 1) end as job_openings_count,
        case when linkedin_page_name = 'totalHeadcount' then try_cast(replace(regexp_substr(full_text, '\\d[,\\d]*'), ',', '') as int) end
            as total_headcount,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    from {{ source('deel_enrichment_stream','enrichment_profile_properties') }}
    qualify 1 = row_number() over (partition by profile_id, linkedin_page_name order by created_at desc) --only get the latest information
)

select *
from final
