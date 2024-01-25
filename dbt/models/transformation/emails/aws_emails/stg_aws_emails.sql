--stg_aws_emails.sql
{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

with union_emails as (
    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2022_06') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2022_07') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2022_08') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2022_09') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2022_10') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2022_11') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2022_12') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_01') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_02') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_03') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_04') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_05') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_06') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_07') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_08') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_09') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_10') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_11') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2023_12') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2024_01') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2024_02') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2024_03') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2024_04') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2024_05') }}
    where _fivetran_deleted = false
),

final as (
    select
        email_id,
        email_created_at,
        email_address,
        email_template_name,
        email_subject,
        email_data,
        other_recipients,
        email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from union_emails
    qualify row_number() over (partition by email_id order by email_created_at) = 1
)

select * from final
