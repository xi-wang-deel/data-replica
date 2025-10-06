-- stg_outreach_prospect_email

{{ config(
    materialized = 'view',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    {{ dbt_utils.generate_surrogate_key(['prospect_id', 'email']) }} as unique_key,
    prospect_id,
    email as prospect_email
from {{ source('outreach', 'prospect_email') }}
