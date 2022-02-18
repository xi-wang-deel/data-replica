{{ config({
    "schema": "hubspot",
    "tags": ["hubspot", "att_model"]
  })
 }}

with oldest_download_per_piece_and_user as (
    select
        cfs.conversion_id,
        cfs.contact_id,
        cfs.timestamp as submitted_at,
        cfs.title,
        cfs.form_id,
        cfs.portal_id,
        split_part(split_part(cfs.page_url,'www.letsdeel.com',2),'?',1) as page_url,
        iff(split_part(split_part(cfs.page_url, '?', 1), '/', 4) = 'state-of-global-hiring-2021',
            initcap(replace(split_part(split_part(cfs.page_url, '?', 1), '/', 4), '-', ' ')),
            initcap(replace(split_part(split_part(cfs.page_url, '?', 1), '/', 5), '-', ' ')) ) as gated_asset,
        iff(split_part(split_part(cfs.page_url, '?', 1), '/', 4) in ('deel-resources', 'state-of-global-hiring-2021'),
            'en',
            split_part(split_part(cfs.page_url, '?', 1), '/', 4)) as language_variant
    from
        {{ source('hubspot','contact_form_submission') }} as cfs
    where
        title ilike '%download%'
        and page_url ilike '%letsdeel%'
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
    op.language_variant
from
    oldest_download_per_piece_and_user op
    left join {{ source('hubspot','contact') }} as c
        on op.contact_id = c.id
    where not contact_email ilike any('%letsdeel.com%','asd@sad.com','asdas@asdsa.com')