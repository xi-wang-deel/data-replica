-- stg_deel_it_public__emails

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        identity_id,
        type as email_type,
        email_address,
        -- Extract valid domain from email address (alphanumeric, dots, hyphens + TLD)
        regexp_substr(email_address, '@([a-zA-Z0-9.-]+\.[a-zA-Z]{2,})', 1, 1, 'c', 1) as email_domain,
        invited_at,
        last_login_at,
        login_enabled,
        organization_id,
        sign_in_provider,
        row_number() over (
            partition by identity_id, type, login_enabled
            order by last_login_at desc nulls last
        ) as idx_identity_type_login_seq
    from {{ source('deelit_public_stream', 'emails') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
