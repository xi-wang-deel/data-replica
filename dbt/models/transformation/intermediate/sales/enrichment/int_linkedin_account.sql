--int_linkedin_account.sql
{{ config(
   materialized = 'table',
   schema = 'sales',
   tags = ['salesforce']
 )
}}

with linkedin_account as (
    select *
    from {{ ref('stg_linkedin_scraper_account') }}
),

linkedin_properties as (
    select *
    from {{ ref('stg_linkedin_scraper_accounts_properties') }}
    qualify 1 = row_number() over (partition by profile_id, linkedin_page_name order by created_at desc) --only get the latest information
),

final as (
    select
        a.salesforce_object_id as account_id,
        a.linkedin_url,
        --combine all text sources into one
        array_agg(concat(ap.linkedin_page_name, ': ', ap.full_text)) as full_text,

        --aggregate to remove null values
        max(ap.created_at) as last_enrichment_date,
        max(ap.associated_members) as associated_members,
        max(ap.employee_count) as employee_count,
        max(ap.headquarters) as headquarters,
        max(ap.website) as website,
        max(ap.industry) as industry,
        max(ap.year_founded) as year_founded,
        max(ap.job_openings_count) as job_openings_count
    from linkedin_properties as ap
        inner join linkedin_account as a
            on ap.profile_id = a.profile_id
    where ap.linkedin_page_name in ('isHiring', 'about', 'totalHeadcount') --not list outputs
    group by all
)

select * from final
