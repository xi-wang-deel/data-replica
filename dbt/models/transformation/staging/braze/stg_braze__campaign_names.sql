-- stg_braze__campaign_names

{{
  config(
    materialized = 'view',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as campaign_id,
        lower(name) as campaign_name
    from
        {{ ref('base_braze__campaign_names') }} -- we utilize a base file here to get a clean list of current campaign names
)

select * from final
