-- stg_hubspot_deel__email_campaigns

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['daily', 'emails']
  )
}}


select
    property_unparsed_hs_origin_asset_id as email_content_id,
    property_hs_name as email_campaign_name,
    property_hs_type as email_campaign_type,
    property_hs_subject as email_subject
from {{ source('hubspot_deel_data_share', 'objects_marketing_emails') }}
