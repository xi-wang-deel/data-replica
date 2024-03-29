{{ config(
    schema = 'hubspot',
    tags = ['hubspot'],
    enabled = false
) }}

/*
DR-2192
Growth team advertise gated assets on LI and people download content directly on LI. They are not redirected to our website.
That is why, we cannot see them on heap but on hubspot. I wrote an overwrite rule to have their marketing campaign directly from Hubspot.
This is not a perfect way but the only way to attribute them to advertised campaign.
Overwrite rule also continue on "resource_downloads_attribution" query.
 */

with oldest_download_per_piece_and_user as (
    select
        cfs.conversion_id,
        cfs.contact_id,
        cfs.timestamp as submitted_at,
        cfs.title,
        cfs.form_id,
        cfs.portal_id,
        case when (cfs.page_url ilike '%download%' and cfs.page_url ilike '%linkedin%') then split_part(split_part(cfs.page_url, 'utm_campaign=', 2), '&', 1) end as linkedin_download_camp,
        case when (cfs.page_url ilike '%download%' and cfs.page_url ilike '%linkedin%') then coalesce(c.property_utm_content, '/resources/international-hiring')
            else split_part(split_part(cfs.page_url,'deel.com',2),'?',1) end as page_url,
        case when cfs.page_url ilike '%download%' and cfs.page_url ilike '%linkedin%' and c.property_utm_content ilike '%recursos%' then coalesce(initcap(replace(split_part(c.property_utm_content, '/recursos/', 2), '-', ' ')), 'International Hiring')
            when (cfs.page_url ilike '%download%' and cfs.page_url ilike '%linkedin%') then coalesce(initcap(replace(split_part(c.property_utm_content, '/resources/', 2), '-', ' ')), 'International Hiring')
            when cfs.page_url ilike '%recursos%' then initcap(replace(split_part(split_part(cfs.page_url, '?', 1), '/', 6), '-', ' '))
            else iff(split_part(split_part(cfs.page_url, '?', 1), '/', 4) = 'state-of-global-hiring-2021',
                initcap(replace(split_part(split_part(cfs.page_url, '?', 1), '/', 4), '-', ' ')),
                initcap(replace(split_part(split_part(cfs.page_url, '?', 1), '/', 5), '-', ' ')) ) end as gated_asset,
        case when cfs.page_url ilike '%download%' and cfs.page_url ilike '%linkedin%' and c.property_utm_content ilike '%recursos%' then coalesce(split_part(c.property_utm_content, '/recursos/', 1), 'en')
            when cfs.page_url ilike '%download%' and cfs.page_url ilike '%linkedin%' then 'en'
            else iff(split_part(split_part(cfs.page_url, '?', 1), '/', 4) in ('deel-resources', 'state-of-global-hiring-2021', 'resources'),
                'en',
                split_part(split_part(cfs.page_url, '?', 1), '/', 4)) end as language_variant
    from --raw.hubspot.contact_form_submission cfs
        {{ source('hubspot','contact_form_submission') }} as cfs
    left join --raw.hubspot.contact c
        {{ source('hubspot','contact') }} as c
        on cfs.contact_id = c.id
    where
        cfs.title ilike '%download%'
        and (cfs.page_url ilike '%deel%' or (cfs.page_url ilike '%download%' and cfs.page_url ilike '%linkedin%'))
        qualify row_number() over (partition by cfs.contact_id,gated_asset order by cfs.timestamp) = 1
)

select
    op.conversion_id,
    op.contact_id,
    lower(c.property_email) as contact_email,
    c.property_phone as contact_phone,
    c.property_hs_latest_source as hubspot_lastest_source,
    coalesce(c.property_headquarters, c.property_country) as contact_headquarters,
    coalesce(c.property_how_many_people_work_at_your_company_, c.property_business_type) as contact_details,
    c.property_company as contact_company,
    op.submitted_at,
    op.title,
    op.form_id,
    op.portal_id,
    op.page_url,
    op.gated_asset,
    op.language_variant,
    op.linkedin_download_camp
from
    oldest_download_per_piece_and_user op
    left join --raw.hubspot.contact c
        {{ source('hubspot','contact') }} as c
        on op.contact_id = c.id
    where not contact_email ilike any('%deel.com%', 'asd@sad.com', 'asdas@asdsa.com')
