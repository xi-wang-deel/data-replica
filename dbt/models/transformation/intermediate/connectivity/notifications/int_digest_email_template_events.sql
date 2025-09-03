-- int_digest_email_template_events

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['daily']
) }}

with digest_emails as ( -- new digest emails

    select
        email_id,
        email_address,
        email_subject,
        email_data,
        email_data:"__renderOptions":"recipientIds":"organizationId"::number as organization_id,
        email_data:"__renderOptions":"recipientIds":"profileId"::number as profile_id,
        email_created_at,
        email_updated_at
    from {{ ref('stg_aws_emails') }}
    where
        _fivetran_deleted = false
        and email_created_at::date >= '2025-08-20'  -- start of digest emails
        and email_template_name = 'DIGEST'
        and not (email_address like '%@deel.wtf%' or email_address = 'notif.deel@outlook.com')  -- exclude test emails

),

final as (  -- new digest emails flattened

    select
        {{ dbt_utils.generate_surrogate_key([
            'digest.email_id',
            'sg.value:"template"::string'
        ]) }} as unique_key,
        digest.email_id,
        digest.organization_id,
        digest.profile_id,
        digest.email_address,
        digest.email_subject,
        sg.value:"template"::string as template_name,
        sg.value:"total"::number as notification_count,
        min(digest.email_created_at) over (partition by sg.value:"template"::string) as template_first_digested_at,
        digest.email_created_at,
        digest.email_updated_at
    from digest_emails as digest,
        lateral flatten(input => digest.email_data:cards) as c,
        lateral flatten(input => c.value:subgroups) as sg

)

select *
from final
