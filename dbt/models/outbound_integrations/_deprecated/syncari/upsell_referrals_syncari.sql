-- upsell_referrals_syncari.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari',
    tags = ['daily'],
    on_schema_change = 'append_new_columns',
    enabled = false
) }}

with amplitude_events as (
    select *
    from {{ ref('int_amplitude_events') }}
    {% if is_incremental() %}
        where event_at > (select max(event_at) from {{ this }})
    {% endif %}
),

upsell_referrals as (
    select
        {{ dbt_utils.generate_surrogate_key(['sf.sf_account_id', 'a.event_at']) }} as unique_key,
        org.organization_id,
        to_variant(coalesce(a.details, pr.profile_id::varchar)) as details,
        sf.sf_account_id,
        a.campaign_name as referral_name,
        coalesce(a.upsell_product, 'Core') as product,
        'Upsell' as referral_type,
        a.event_at,
        current_timestamp as updated_at
    from amplitude_events as a
        left join {{ ref('stg_deel_public__organizations') }} as org
            on a.organization_uuid = org.organization_uuid
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as sf
            on org.organization_id = sf.organization_id
        left join {{ ref('stg_deel_public__profile') }} as pr
            on a.profile_uuid = pr.profile_uuid
    where
        a.event_action = 'Referral'
        and a.event_product = 'Upsell'

)

select *
from upsell_referrals
