-- dim_deel_engage_ats_candidate_emails

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats', 'engage']
  )
}}

with final as (

    select
        -- Primary Key
        sent_candidate_emails_id,

        -- Foreign Keys
        candidate_id,
        organization_id,
        application_id,
        sent_by_hris_organization_user_id,

        -- Email Details
        subject,
        body,
        sender_name,

        -- Timestamps
        sent_at,
        created_at,
        updated_at,
        deleted_at,

        -- Recipient Data (Semi-structured)
        recipient_bcc,
        recipient_cc,
        recipient_to

    from {{ ref('stg_deel_ats__sent_candidate_emails') }}

)

select *
from final
